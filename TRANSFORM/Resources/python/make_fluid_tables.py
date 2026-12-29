"""Makes the property tables of the fluids in TRANSFORM.Media.Fluids that have some, from CoolProp.

    python make_fluid_tables.py Helium ../Include/TRANSFORM_Helium.h

and those of a further pure fluid for a library of your own, with its Modelica package:

    python make_fluid_tables.py --new Ammonia --package MyLibrary.Media.Ammonia --out folder

The second form writes Ammonia.mo, for the folder of MyLibrary.Media, and TRANSFORM_Ammonia.h with
TRANSFORM_FluidTables.h, for MyLibrary/Resources/Include. The fluid is any pure fluid for which CoolProp has viscosity
and thermal conductivity; its name is that of CoolProp. The range is that of the equations of CoolProp, from 0.1 bar or
the triple point to 400 bar; --p-min, --p-max (Pa), --T-min and --T-max (K) change it. At the end the tables are compared with
CoolProp at points between their own. The exit code is 0 if all differences are within the limits in LIMITS, and 1 with a
sentence that says what is wrong if not. The comparison needs a C compiler (gcc or clang; CC names another one).

Needs numpy, scipy and CoolProp. Writes a C header with the tables as text; Resources/Include/TRANSFORM_FluidTables.h
reads them.
Five patches in pressure and specific enthalpy, each a cubic B-spline in two coordinates:
  0, 1: liquid and vapor side below the critical pressure pc, first coordinate ln(pc/p)^(1/3)
  2, 3: the same above it, first coordinate ln(p/pc)^(1/3)
  4:    only for a fluid that has no liquid at the lowest pressure: gas, first coordinate ln(p/p_min). Its cold end lies
        0.2 to 0.5 K above the sublimation line, and at p_liquid it meets the saturation line.
The second coordinate is the distance in enthalpy from the saturation line (above pc: from the critical isentrope),
relative to the distance of the far end (cold: just above the melting line; hot: h_max) and stretched so that the
points lie close together at the line.
The coefficients are stored as 32-bit integers, scaled for each patch and property.
"""
import argparse, io, json, os, re, shlex, shutil, struct, subprocess, sys, tempfile
os.environ.setdefault("OMP_NUM_THREADS", "1")
from concurrent.futures import ProcessPoolExecutor
import numpy as np
import CoolProp.CoolProp as C
from scipy.interpolate import BSpline, make_interp_spline
from scipy.optimize import brentq

# name in CoolProp; lowest pressure, lowest pressure with liquid, highest pressure in Pa; highest specific enthalpy in J/kg;
# stretching of the cold and the hot side; points in pressure and in enthalpy
FLUIDS = {
    "CarbonDioxide": dict(name="CO2", p=(0.5e5, 5.3e5, 400e5), h_max=1500e3, stretch=(5.0, 5.0), n=(120, 120)),
    "Helium": dict(name="Helium", p=(0.1e5, 0.1e5, 400e5), h_max=10.4e6, stretch=(2.5, 9.0), n=(120, 160)),
    "Nitrogen": dict(name="Nitrogen", p=(0.2e5, 0.2e5, 400e5), h_max=2.3e6, stretch=(5.0, 6.0), n=(120, 120)),
    "Hydrogen": dict(name="Hydrogen", p=(0.1e5, 0.1e5, 400e5), h_max=15.0e6, stretch=(5.0, 7.0), n=(120, 120)),
    "ParaHydrogen": dict(name="ParaHydrogen", p=(0.1e5, 0.1e5, 400e5), h_max=15.5e6, stretch=(5.0, 7.0), n=(120, 120)),
    # In the last interval of the pressure the splines are less exact, too much for the density of cold water, which
    # hardly depends on the pressure: the package Water_ph stops at 1000 Pa.
    "Water": dict(name="Water", p=(620, 620, 1000e5), h_max=7.4e6, stretch=(2.5, 5.5), n=(150, 120)),
}
# for a further fluid: stretching and points, tried in this order until the tables follow CoolProp within LIMITS
GRIDS = (dict(stretch=(5.0, 6.0), n=(120, 120)), dict(stretch=(3.5, 6.0), n=(120, 160)), dict(stretch=(3.5, 6.0), n=(160, 200)))
LAMBDA_MAX = 1.0  # the conductivity has no upper bound at the critical point
PROCESSES = min(16, os.cpu_count() or 1)
INCLUDE = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "Include")


class Refused(Exception):
    """Something the user has to know or change, in one sentence"""


class Fluid:
    def __init__(self, key):
        f = FLUIDS[key]
        self.name, self.h_max, self.stretch, self.n = f["name"], f["h_max"], f["stretch"], f["n"]
        self.p_min, self.p_liquid, self.p_max = f["p"]
        s = self.s = C.AbstractState("HEOS", self.name)
        self.pc, self.Tc, self.dc = s.p_critical(), s.T_critical(), s.rhomass_critical()
        # the melting line of hydrogen in CoolProp lies below its triple point: that of parahydrogen, moved to it
        self.melting = C.AbstractState("HEOS", "ParaHydrogen") if self.name == "Hydrogen" else s
        self.R = s.gas_constant() / s.molar_mass()
        s.update(C.DmassT_INPUTS, self.dc, self.Tc)
        self.hc, self.sc, self.p_crit = s.hmass(), s.smass(), s.p()  # the equation of state at its critical point
        self.Tt, self.pt = s.Ttriple(), s.trivial_keyed_output(C.iP_triple)
        self.gas = self.p_liquid > self.p_min
        if self.gas:
            self.T_low = self.saturation(self.p_liquid, 1).T()
        # lowest temperature; a melting line that starts below it goes over to it without a kink
        self.T_floor = max(self.Tt, f.get("T_min") or 0)
        self.smooth = 0 < self.melts(self.p_min) < self.T_floor * (1 - 1e-4)

    def viscosity(self):
        """Dynamic viscosity. For helium the correlation of Arp, McCarty and Friend (NIST Technical Note 1334) goes over
        from its formula for low to that for high temperatures between 100 and 110 K. CoolProp 8.2 changes at 100 K,
        with a jump of 2 %; the NIST Chemistry WebBook has the transition."""
        eta, T = self.s.viscosity(), self.s.T()
        if self.name == "Helium" and 100 < T < 110:
            x = np.log(T)
            low = np.exp(-0.135311743 / x + 1.00347841 + 1.20654649 * x - 0.149564551 * x**2 + 0.012520841 * x**3)
            high = 196 * T**0.71938 * np.exp(12.451 / T - 295.67 / T**2 - 4.1249)
            eta += (low - high) * 1e-7 * (110 - T) / 10
        return eta

    def conductivity(self):
        """Thermal conductivity. The equation of Hands and Arp (Cryogenics 21, 1981, 697) for helium has a term next to
        the critical point that CoolProp 8.2 calculates with 1/beta and 2/beta in place of the exponents of a scaled
        equation of state, x = dT/dd**(1/beta) and (1 + x/x0)**(2*beta): it gives other values or none.
        With them the values are those of the NIST Chemistry WebBook."""
        s = self.s
        if self.name != "Helium":
            return s.conductivity()
        T, d, x0, E1, E2, b, g = s.T(), s.rhomass(), 0.392, 2.8461, 0.27156, 0.3554, 1.1743
        dT, dd = abs(1 - T / 5.18992), max(abs(1 - d / 69.158), 1e-6)
        w = (dT / 0.2) ** 2 + (dd / 0.25) ** 2
        if w >= 1:
            return s.conductivity()
        x = dT / dd ** (1 / b)
        z = 1 + x / x0
        q = 1 + E2 * z ** (2 * b)
        h = E1 * z * q ** ((g - 1) / (2 * b))
        dh = E1 / x0 * q ** ((g - 1) / (2 * b)) * (1 + (g - 1) * E2 * z ** (2 * b) / q)
        compressibility = 1 / (dd ** (4.304 - 1) * (4.304 * h - x / b * dh) * (d / 69.158) ** 2 * 2.2746e5)
        k = w * s.isothermal_compressibility() + (1 - w) * compressibility
        t = T ** (1 / 3)
        dilute = 2.7870034e-3 * T**0.7034007057 * np.exp(3.739232544 / T - 26.20316969 / T**2 + 59.82252246 / T**3 - 49.26397634 / T**4)
        dense = (1.86297053e-4 - 7.275964435e-7 * T - 1.427549651e-4 * t + 3.290833592e-5 * t * t) * d
        dense += (-5.213335363e-8 + 4.492659933e-8 * t - 5.924416513e-9 * t * t) * d**3
        dense += (7.087321137e-6 - 6.013335678e-6 * t + 8.067145814e-7 * t * t + 3.995125013e-7 / T) * d * d * np.log(d / 68)
        critical = 3.4685233e-17 * 3.726229668 * np.sqrt(k) * T**2 / (d * s.viscosity()) * s.first_partial_deriv(C.iP, C.iT, C.iDmolar) ** 2
        return dilute + dense + critical * np.exp(-18.66 * dT**2 - 4.25 * dd**4)

    def saturation(self, p, q):
        self.s.unspecify_phase()
        self.s.update(C.PQ_INPUTS, p, q)
        return self.s

    def at_T(self, p, T, phase):
        self.s.unspecify_phase()
        if phase != C.iphase_not_imposed:
            self.s.specify_phase(phase)
        self.s.update(C.PT_INPUTS, p, T)
        self.s.unspecify_phase()
        return self.s

    def sublimation(self, p):
        """Temperature at which solid carbon dioxide forms from gas (Span and Wagner, 1996, equation 3.12)"""
        if p >= self.pt:
            return self.Tt

        def f(T):
            x = 1 - T / self.Tt
            return self.Tt / T * (-14.740846 * x + 2.4327015 * x**1.9 - 5.3061778 * x**2.9) - np.log(p / self.pt)

        return brentq(f, 120, self.Tt, xtol=1e-12)

    def coldest_gas(self, p):
        """Cold end of the gas where there is no liquid"""
        return self.sublimation(p * self.pt / self.p_liquid) + self.T_low - self.Tt

    def melts(self, p):
        """Temperature of the melting line, 0 where CoolProp has none"""
        try:
            return self.melting.melting_line(C.iT, C.iP, p) + self.Tt - self.melting.Ttriple()
        except ValueError:  # below the triple pressure of the melting line
            return 0

    def coldest(self, p):
        """Cold end of the liquid: 0.05 % above the melting line"""
        if self.name == "Water" and self.T_floor == self.Tt:  # so that 0 degC lies inside: at low pressure the liquid is there a little below freezing
            return 272.15
        T = self.melts(p)
        if self.name == "Helium":  # melts below its lowest temperature up to 22 bar: without a kink
            return 1.002 * 0.5 * (T + self.T_floor + np.sqrt((T - self.T_floor) ** 2 + 0.2**2))
        if self.smooth:
            return 1.0005 * 0.5 * (T + self.T_floor + np.sqrt((T - self.T_floor) ** 2 + (0.01 * self.T_floor) ** 2))
        return 1.0005 * max(T, self.T_floor)

    def isentrope(self, p):
        """Specific enthalpy at the entropy of the critical point"""
        s = self.s
        try:
            s.unspecify_phase()
            s.update(C.PSmass_INPUTS, p, self.sc)
            h, T, d = s.hmass(), s.T(), s.rhomass()
            s.specify_phase(C.iphase_gas)  # evaluates the equation of state as it is
            s.update(C.DmassT_INPUTS, d, T)
            if abs(s.p() / p - 1) < 1e-6 and abs(s.smass() - self.sc) < 2e-5 * self.R and s.first_partial_deriv(C.iP, C.iDmass, C.iT) > 0:
                return h
        except ValueError:
            pass
        T, d = self.Tc, self.dc  # the search failed: in small steps from the critical point
        s.specify_phase(C.iphase_gas)
        for q in self.p_crit * (p / self.p_crit) ** (np.arange(1, 201) / 200):
            for _ in range(4):
                s.update(C.DmassT_INPUTS, d, T)
                a, b = s.first_partial_deriv(C.iP, C.iT, C.iDmass), s.first_partial_deriv(C.iP, C.iDmass, C.iT)
                e, f = s.first_partial_deriv(C.iSmass, C.iT, C.iDmass), s.first_partial_deriv(C.iSmass, C.iDmass, C.iT)
                x, y, det = q - s.p(), self.sc - s.smass(), a * f - b * e
                T, d = T + (f * x - b * y) / det, d + (a * y - e * x) / det
        s.update(C.DmassT_INPUTS, d, T)
        if not abs(s.p() / p - 1) < 1e-6:
            raise ValueError("CoolProp finds no state at %.4g bar and the entropy of the critical point" % (p / 1e5))
        return s.hmass()

    def edge(self, p, patch):
        """Specific enthalpy at the saturation line, or what continues it"""
        if patch == 4 and p < self.p_liquid * (1 - 1e-12):
            return self.at_T(p, self.coldest_gas(p), C.iphase_gas).hmass()
        if patch in (2, 3) or p >= self.pc * (1 - 1e-9):
            if p <= self.pc * 1.001:  # there the search from p and s is not exact
                return self.hc + (p - self.pc) / self.dc
            return self.isentrope(p)
        T = self.saturation(p, 0 if patch == 0 else 1).T()
        h = self.s.hmass()
        try:
            return self.at_T(p, T, C.iphase_liquid if patch == 0 else C.iphase_gas).hmass() if p < 0.99 * self.pc else h
        except ValueError:  # the search from p and T fails for some fluids a little below the critical point
            return h

    def far(self, p, patch):
        if patch in (1, 3, 4):
            return self.h_max
        return self.at_T(p, self.coldest(p), C.iphase_liquid if p < self.pc else C.iphase_not_imposed).hmass()

    def near_critical(self, p, h):
        """State at p and h from density and temperature: next to the critical point a search from p and h is not exact"""
        s = self.s

        def bracket(f, lo, hi):
            """Widens lo..hi in small steps: far below the critical temperature the critical terms of the equation blow up"""
            sign = 1 if f(hi) > f(lo) else -1
            while sign * f(lo) > 0:
                lo *= 0.98
            while sign * f(hi) < 0:
                hi *= 1.03
            return lo, hi

        def at(d):
            def f(T):
                s.update(C.DmassT_INPUTS, d, T)
                return s.p() - p

            f(brentq(f, *bracket(f, 0.9864 * self.Tc, 1.052 * self.Tc), xtol=1e-13, rtol=1e-15))
            return s.hmass() - h

        near = p >= self.pc * (1 - 1e-8)
        edge = None if near else self.saturation(p, 0 if h < self.hc else 1).rhomass()
        s.specify_phase(C.iphase_gas)  # evaluates the equation of state as it is
        lo, hi = bracket(at, 0.65 * self.dc, 1.5 * self.dc) if near else (edge, 1.5 * self.dc) if h < self.hc else (0.65 * self.dc, edge)
        if not near and h < self.hc:
            while at(hi) > 0:
                hi *= 1.03
        elif not near:
            while at(lo) < 0:
                lo *= 0.98
        at(brentq(at, lo, hi, xtol=1e-11, rtol=1e-15))
        s.unspecify_phase()

    def by_temperature(self, p, h, patch, T0, T1):
        """State at p and h from pressure and temperature"""
        phase = {0: C.iphase_liquid, 1: C.iphase_gas, 4: C.iphase_gas}.get(patch, C.iphase_supercritical)
        if patch == 2:
            phase = C.iphase_not_imposed
        f = lambda T: self.at_T(p, T, phase).hmass() - h
        f(brentq(f, T0, T1, xtol=1e-12, rtol=1e-15))

    def polish(self, p, h):
        """Takes the state of a search to p and h as exactly as the equation of state allows: where the liquid is close
        to freezing its layer in the table is thin, and small errors would show in the derivatives"""
        s = self.s
        T, d = s.T(), s.rhomass()
        s.specify_phase(C.iphase_gas)  # evaluates the equation of state as it is
        for _ in range(3):
            s.update(C.DmassT_INPUTS, d, T)
            a, b = s.first_partial_deriv(C.iP, C.iT, C.iDmass), s.first_partial_deriv(C.iP, C.iDmass, C.iT)
            e, f = s.first_partial_deriv(C.iHmass, C.iT, C.iDmass), s.first_partial_deriv(C.iHmass, C.iDmass, C.iT)
            x, y, det = p - s.p(), h - s.hmass(), a * f - b * e
            T, d = T + (f * x - b * y) / det, d + (a * y - e * x) / det
        s.update(C.DmassT_INPUTS, d, T)
        s.unspecify_phase()
        if not s.first_partial_deriv(C.iP, C.iDmass, C.iT) > 0:  # some equations have such a state at the same p and h too
            raise ValueError("CoolProp finds a state that is not stable at %.4g bar and %.6g J/kg" % (p / 1e5, h))

    def from_neighbor(self, p, h):
        """State at p and h, reached in small steps from the last one at the same pressure. It needs no search, so it works
        where those of CoolProp fail"""
        s = self.s
        h0, T, d = self.last
        s.specify_phase(C.iphase_gas)  # evaluates the equation of state as it is
        s.update(C.DmassT_INPUTS, d, T)
        for x in np.linspace(h0, h, 21)[1:]:
            self.polish(p, x)
        s.unspecify_phase()
        if not (abs(s.p() / p - 1) < 1e-6 and abs(s.hmass() - h) < 1e-6 * self.R * self.Tc and s.rhomass() > 0):
            raise ValueError("CoolProp finds no state at %.4g bar and %.6g J/kg" % (p / 1e5, h))

    def state(self, p, patch, h, first):
        """Sets the state at p and h; first: on the edge of the patch"""
        try:
            self.search(p, patch, h, first)
        except ValueError:
            if first:
                self.near_critical(p, h)
            else:
                self.from_neighbor(p, h)
        self.last = h, self.s.T(), self.s.rhomass()
        return self.s

    def search(self, p, patch, h, first):
        s = self.s
        crit = abs(p / self.pc - 1) < 1e-9
        if first and crit:
            s.unspecify_phase()
            s.update(C.DmassT_INPUTS, self.dc, self.Tc)
        elif first and patch == 4 and p < self.p_liquid * (1 - 1e-12):
            self.at_T(p, self.coldest_gas(p), C.iphase_gas)
        elif first and patch in (0, 1, 4):
            self.saturation(p, 0 if patch == 0 else 1)
        elif patch == 4:
            self.by_temperature(p, h, 4, self.coldest_gas(p) - 1, 1.2 * self.T_hot(p))
        elif abs(p / self.pc - 1) < 0.02 and abs(h - self.hc) < 0.7 * self.R * self.Tc:
            self.near_critical(self.p_crit if crit else p, h)
        else:
            s.unspecify_phase()
            q = self.pc * (1 + 1e-9) if crit else p
            try:
                s.update(C.HmassP_INPUTS, h, q)
                if abs(s.hmass() - h) > 1e-6 * self.R * self.Tc:
                    raise ValueError
            except ValueError:
                T = self.coldest(p) / 1.001, self.saturation(p, 0).T() if patch == 0 and not crit else self.Tc * 1.6
                if patch in (1, 3):
                    T = self.Tc * 0.3, 1.2 * self.T_hot(p)
                self.by_temperature(q, h, patch, *T)
        if not (abs(p / self.pc - 1) < 0.02 and abs(s.T() / self.Tc - 1) < 0.1):
            self.polish(p, h)

    def T_hot(self, p):
        self.s.unspecify_phase()
        T = self.h_max / (3.4 * self.R)
        for _ in range(60):
            self.s.update(C.PT_INPUTS, p, T)
            step = (self.h_max - self.s.hmass()) / self.s.cpmass()
            T += step
            if abs(step) < 1e-9 * T:
                break
        return T


_fluids = {}


def start(key, entry):
    """Tells a new process the entry of a fluid that is not in FLUIDS"""
    FLUIDS[key] = entry


def fluid(key):
    if key not in _fluids:
        _fluids[key] = Fluid(key)
    return _fluids[key]


def value(calculate):
    """A viscosity or conductivity from CoolProp, or nan where its equation has none"""
    try:
        v = calculate()
    except ValueError:
        return np.nan
    return v if v > 0 else np.nan


def row(job):
    key, p, patch, x = job
    f = fluid(key)
    hot = patch in (1, 3, 4)
    e, far, a = f.edge(p, patch), f.far(p, patch), f.stretch[1 if hot else 0]
    out = np.empty((5, len(x)))
    for i, q in enumerate((np.exp(a * x) - 1) / (np.exp(a) - 1)):
        s = f.state(p, patch, e + (far - e) * q, i == 0)
        # vapor: without the logarithm of the pressure in density and entropy
        g = np.log(p) if hot else 0.0
        out[:, i] = (s.T(), np.log(s.rhomass()) - g, s.smass() + f.R * g, np.log(value(f.viscosity)), np.log(min(value(f.conductivity), LAMBDA_MAX)))
    return e, far, out


def local(x):
    """For each interval of x: the four splines that are not zero there, as cubics of the local coordinate 0..1"""
    n = len(x)
    knots = make_interp_spline(x, np.zeros(n), k=3).t
    r = np.array([0, 1 / 3, 2 / 3, 1.0])
    inv = np.linalg.inv(np.vander(r, 4, increasing=True))
    m, first = np.zeros((n - 1, 4, 4)), np.zeros(n - 1, int)
    for c in range(n - 1):
        k = np.searchsorted(knots, 0.5 * (x[c] + x[c + 1])) - 1
        first[c] = k - 3
        for b in range(4):
            e = np.zeros(n)
            e[k - 3 + b] = 1
            m[c, b] = inv @ BSpline(knots, e, 3)(x[c] + r * (x[c + 1] - x[c]))
    return m, first


HEADER = """/* Tables of NAME, made by Resources/python/make_fluid_tables.py. Do not edit. */
#ifndef TRANSFORM_KEY_H
#define TRANSFORM_KEY_H
#include "TRANSFORM_FluidTables.h"
static const char* const TRANSFORM_NAME_text[] = {
"""
FUNCTIONS = """0};
static void TRANSFORM_NAME_ph(double p, double h, double* y) { TRANSFORM_FluidTables_ph(TRANSFORM_NAME_text, p, h, y); }
static void TRANSFORM_NAME_sat(double p, double* y) { TRANSFORM_FluidTables_sat(TRANSFORM_NAME_text, p, y); }
static double TRANSFORM_NAME_psat(double T) { return TRANSFORM_FluidTables_psat(TRANSFORM_NAME_text, T); }
static double TRANSFORM_NAME_h_pT(double p, double T) { return TRANSFORM_FluidTables_h_pT(TRANSFORM_NAME_text, p, T); }
static double TRANSFORM_NAME_h_ps(double p, double s) { return TRANSFORM_FluidTables_h_ps(TRANSFORM_NAME_text, p, s); }
static double TRANSFORM_NAME_p_dT(double d, double T) { return TRANSFORM_FluidTables_p_dT(TRANSFORM_NAME_text, d, T); }
static double TRANSFORM_NAME_h_dT(double d, double T) { return TRANSFORM_FluidTables_h_dT(TRANSFORM_NAME_text, d, T); }
#endif
"""


def text(data):
    """Four bytes as five characters of 85, without the quote, the backslash and the question mark; 2000 in a line"""
    v = np.frombuffer(data, "<u4").astype(np.int64)
    k = np.stack([v // 85**i % 85 for i in (4, 3, 2, 1, 0)], 1).ravel() + 35
    k += k >= 63
    k += k >= 92
    s = k.astype("u1").tobytes().decode("ascii")
    return "".join('"%s",\n' % s[i : i + 2000] for i in range(0, len(s), 2000))


def make_header(key, out):
    """Writes the header with the tables of the fluid FLUIDS[key]"""
    f = Fluid(key)
    nu, nx = f.n
    nl = max(12, nu // 4) if f.gas else 0
    u = np.linspace(0, np.log(f.pc / f.p_liquid) ** (1 / 3), nu)
    w = np.linspace(0, np.log(f.p_max / f.pc) ** (1 / 3), nu)
    g = np.linspace(0, np.log(f.p_liquid / f.p_min), nl)
    x = np.linspace(0, 1, nx)
    first = [u, u, w, w, g]
    below, above = f.pc * np.exp(-(u**3)), f.pc * np.exp(w**3)
    below[-1], above[-1] = f.p_liquid, f.p_max
    press = [below, below, above, above, np.append((f.p_min * np.exp(g))[:-1], f.p_liquid) if f.gas else g]
    patches = range(5 if f.gas else 4)
    jobs = [(key, p, k, x) for k in patches for p in press[k]]
    with ProcessPoolExecutor(PROCESSES, initializer=start, initargs=(key, FLUIDS[key])) as ex:
        rows = list(ex.map(row, jobs, chunksize=4))
    none = [(j[1], r[2][0, i]) for r, j in zip(rows, jobs) for i in np.unique(np.where(~np.isfinite(r[2]))[1])]
    if none:
        lo, hi = np.min(none, 0), np.max(none, 0)
        raise ValueError("CoolProp gives no viscosity or no conductivity at %d of %d points, at %.4g to %.4g bar and %.4g to %.4g K. A smaller range may avoid them"
                         " (--p-min, --p-max, --T-min, --T-max)" % (len(none), len(jobs) * nx, lo[0] / 1e5, hi[0] / 1e5, lo[1], hi[1]))
    parts = [[r for r, j in zip(rows, jobs) if j[2] == k] for k in patches]
    with io.BytesIO() as b:
        b.write(struct.pack("<6i", 0, nu, nu, nl, nx, 5))
        b.write(struct.pack("<14d", f.pc, f.hc, f.Tc, u[-1], w[-1], f.p_min, f.p_liquid, f.p_max, *f.stretch, f.h_max, f.R, g[-1] if f.gas else 0, 0))
        for a in (u, w, g, x):
            if len(a):
                m, o = local(a)
                b.write(m.astype("<f8").tobytes())
                b.write(o.astype("<f8").tobytes())
        for k, i in ((0, 0), (1, 0), (2, 0), (4, 0), (0, 1), (2, 1)):  # edges, then cold ends
            if k in patches:
                b.write(make_interp_spline(first[k], [r[i] for r in parts[k]], k=3).c.astype("<f8").tobytes())
        for k in patches:
            v = np.array([r[2] for r in parts[k]])  # pressure, property, enthalpy
            c = make_interp_spline(first[k], v, k=3).c
            c = make_interp_spline(x, np.moveaxis(c, 2, 0), k=3).c  # enthalpy, pressure, property
            c = np.moveaxis(c, 0, 1)
            lo, step = c.min((0, 1)), np.ptp(c, (0, 1)) / 4e9
            b.write(np.stack([lo + 2e9 * step, step]).astype("<f8").tobytes())
            b.write(np.round((c - lo) / step - 2e9).astype("<i4").tobytes())
        data = b.getvalue()
    with open(out, "w", newline="\n") as h:
        # not in the tables themselves: their text may hold the same letters by chance
        h.write(HEADER.replace("KEY", key.upper()).replace("NAME", key) + text(data) + FUNCTIONS.replace("NAME", key))
    return f


def print_constants(f, key, out):
    s = f.at_T(101325, 293.15, C.iphase_not_imposed)
    print(key, os.path.getsize(out), "bytes; constants for the package: p_critical %.10g T_critical %.10g d_critical %.8g molar mass %.8g h_default %.7g triple %.7g K %.8g Pa" % (f.pc, f.Tc, f.dc, f.s.molar_mass(), s.hmass(), f.Tt, f.pt),
          "\n  cold end: %s" % ["%.3g bar %.2f K %.4g J/kg, line %.4g" % (r / 1e5, f.coldest(r), f.far(r, 2 if r > f.pc else 0), f.edge(r, 2 if r > f.pc else 0)) for r in (f.p_liquid, 0.5 * f.pc, 2 * f.pc, 50e5, 200e5, 400e5)],
          "\n  hot end: %s" % ["%.3g bar %.1f K" % (r / 1e5, f.T_hot(r)) for r in (f.p_min, 50e5, 400e5)])


# ---- a new fluid for a library of the user ----

KEYWORDS = """algorithm and annotation block break class connect connector constant constrainedby der discrete each else elseif
elsewhen encapsulated end enumeration equation expandable extends external false final flow for function if import impure in
initial inner input loop model not operator or outer output package parameter partial protected public pure record redeclare
replaceable return stream then true type when while within""".split()


def find_fluid(name):
    """The name CoolProp uses for a pure fluid with all properties the tables need"""
    mixtures = C.get_global_param_string("predefined_mixtures").upper().split(",")
    if "&" in name or "[" in name or name.upper() in mixtures:
        raise Refused("%s is a mixture. Tables can be made for pure fluids only." % name)
    try:
        if "::" in name:
            raise ValueError
        data = json.loads(C.get_fluid_param_string(name, "JSON"))[0]
    except ValueError:
        raise Refused("CoolProp has no pure fluid with the name %s. Its fluids are: %s." % (name, ", ".join(sorted(C.FluidsList(), key=str.lower)))) from None
    if data["EOS"][0]["pseudo_pure"]:
        raise Refused("%s is a mixture that CoolProp describes like a pure fluid. Tables can be made for pure fluids only." % name)
    name = data["INFO"]["NAME"]
    s = C.AbstractState("HEOS", name)
    s.specify_phase(C.iphase_gas)
    s.update(C.DmassT_INPUTS, 0.1 * s.rhomass_critical(), 1.2 * s.T_critical())
    for what, value in (("viscosity", s.viscosity), ("thermal conductivity", s.conductivity)):
        try:
            value()
        except ValueError:
            raise Refused("CoolProp has no equation for the %s of %s." % (what, name)) from None
    return name


def split_package(path):
    """Library, enclosing package and name of the new package. The name is made valid: n-Propane becomes nPropane"""
    *outer, name = path.split(".")
    name = re.sub(r"\W", "", name, flags=re.ASCII)
    if name[:1].isdigit():
        name = "_" + name
    for part in outer + [name]:
        if not re.fullmatch(r"[A-Za-z_]\w*", part, flags=re.ASCII) or part in KEYWORDS:
            raise Refused("%s is not the name of a Modelica package: '%s' cannot be a part of it." % (path, part))
    if name.lower() in [k.lower() for k in (*FLUIDS, "FluidTables", "FT")]:
        raise Refused("TRANSFORM has C code with the name TRANSFORM_%s already: give the package another name, for example My%s." % (name, name))
    return (outer + [name])[0], ".".join(outer), name


def new_entry(name, p_min=None, p_max=None, T_max=None, T_min=None):
    """Range and grid for a fluid: that of the equations in CoolProp, from 0.1 bar or the triple point to 400 bar"""
    s = C.AbstractState("HEOS", name)
    pc, pt = s.p_critical(), s.trivial_keyed_output(C.iP_triple)
    p_min = p_min or float("%.4g" % max(1.02 * pt, 0.1e5))
    p_max = p_max or min(400e5, s.pmax())
    T_max = T_max or s.Tmax()
    if not 1.001 * pt <= p_min < 0.9 * pc:
        raise Refused("The lowest pressure of %s, %g Pa, has to lie between the triple point, %g Pa, and 0.9 times the critical pressure, %g Pa (--p-min)." % (name, p_min, pt, 0.9 * pc))
    if not p_max > 1.05 * pc:
        raise Refused("The highest pressure of %s, %g Pa, has to be more than 1.05 times the critical pressure, %g Pa (--p-max). The equation in CoolProp is made for up to %g Pa." % (name, p_max, 1.05 * pc, s.pmax()))
    vapor = []
    for p in p_min * (0.99 * pc / p_min) ** np.linspace(0, 1, 30):
        s.update(C.PQ_INPUTS, p, 1)
        vapor.append(s.hmass())
    try:
        s.update(C.PT_INPUTS, p_min, 0.999 * T_max)
    except ValueError as e:
        raise Refused("CoolProp has no state of %s at %g Pa and the highest temperature, %g K (--T-max): %s" % (name, p_min, T_max, e)) from None
    h_max = float("%.6g" % s.hmass())
    if not h_max > max(vapor) + 0.2 * s.gas_constant() / s.molar_mass() * s.T_critical():
        raise Refused("The highest temperature of %s, %g K, is too low: the gas has to be hotter than saturated vapor at every pressure (--T-max)." % (name, T_max))
    if T_min:
        s.update(C.PQ_INPUTS, p_min, 0)
        if not s.Ttriple() <= T_min < 0.98 * s.T():
            raise Refused("The lowest temperature of %s, %g K, has to lie between the triple point, %g K, and 0.98 times the boiling point at the lowest pressure, %g K (--T-min)." % (name, T_min, s.Ttriple(), 0.98 * s.T()))
    return dict(name=name, p=(p_min, p_min, p_max), h_max=h_max, T_min=T_min, **GRIDS[0])


PACKAGE = """package NAME "FLUID from property tables, with pressure and specific enthalpy as states"
  extends TRANSFORM.Media.Interfaces.Fluids.PartialTabulatedTwoPhaseMedium(
    mediumName="NAME",
    substanceNames={"FLUID"},
    SpecificEnthalpy(start=h_default, nominal=@h_nominal),
    Density(start=10, nominal=@d_nominal),
    AbsolutePressure(start=p_default, nominal=@p_nominal),
    Temperature(start=T_default, nominal=@T_nominal),
    fluidConstants=constantsOfFluid,
@default    h_default=@h_default,
    p_critical=@pc,
    T_critical=@Tc,
    p_min=@p_min,
    p_max=@p_max,
    h_max=@h_max,
    sigma_a=@sigma_a,
    sigma_n=@sigma_n);

@absent  constant Modelica.Media.Interfaces.Types.TwoPhase.FluidConstants[1] constantsOfFluid(
    each chemicalFormula="@formula",
    each structureFormula="@structure",
    each iupacName="FLUID",
    each casRegistryNumber="@cas",
    each molarMass=@M,
    each criticalMolarVolume=@M/@dc,
    each triplePointTemperature=@Tt,
    each triplePointPressure=@pt,
    each meltingPoint=@Tt,
    each normalBoilingPoint=@Tb,
    each acentricFactor=@acentric,
    each criticalTemperature=T_critical,
    each criticalPressure=p_critical,
    each dipoleMoment=0,
    each hasDipoleMoment=false,
    each hasAcentricFactor=true,
    each hasCriticalData=true) "Constants of the fluid@note";
"""
FUNCTION = """
  redeclare pure function extends @name "@title"
  external "C" @call
    annotation (Include="#include \\"TRANSFORM_NAME.h\\"", IncludeDirectory="modelica://LIBRARY/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function @text.</p>
</html>"));
  end @name;
"""
CALLS = (
    ("props_ph", "All properties from pressure and specific enthalpy", "TRANSFORM_NAME_ph(p, h, y)", "reads all properties from the tables in one call"),
    ("sat_p", "Properties of boiling liquid and saturated vapor from pressure", "TRANSFORM_NAME_sat(p, y)", "reads the saturation line from the tables in one call"),
    ("find_h_pT", "Specific enthalpy from pressure and temperature", "h = TRANSFORM_NAME_h_pT(p, T)", "searches the specific enthalpy in the tables"),
    ("find_h_ps", "Specific enthalpy from pressure and specific entropy", "h = TRANSFORM_NAME_h_ps(p, s)", "searches the specific enthalpy in the tables"),
    ("find_p_T", "Boiling pressure from temperature", "p = TRANSFORM_NAME_psat(T)", "searches the boiling pressure in the tables"),
    ("find_p_dT", "Pressure from density and temperature", "p = TRANSFORM_NAME_p_dT(d, T)", "searches the pressure in the tables"),
    ("find_h_dT", "Specific enthalpy from density and temperature", "h = TRANSFORM_NAME_h_dT(d, T)", "searches the specific enthalpy in the tables"),
)
NO_SURFACE_TENSION = ("CoolProp has no surface tension for this fluid. The function surfaceTension gives 0: do not use models of boiling or of drops"
                      " that need it, unless sigma_a and sigma_n are set in the package.")
DOCUMENTATION = """
  annotation (Documentation(info="<html>
<p>FLUID as gas, liquid, mixture of both and above the critical point (@Tc_short K, @pc_bar bar). The properties come from tables in the C code of the medium.</p>
<h4>Assumptions and limits</h4>
<table border=\\"1\\" cellspacing=\\"0\\" cellpadding=\\"2\\">
<tr><th>Quantity</th><th>Range</th></tr>
<tr><td>Pressure</td><td>@p_low to @p_high bar.</td></tr>
<tr><td>Temperature</td><td>From @cold to a specific enthalpy of @h_short J/kg, which is @hot_low K at the lowest and @hot_high K at the highest pressure.</td></tr>
</table>
<p>The run stops with a message outside this range. The equation of state is made for up to @T_eos K and @p_eos bar; beyond that the values are extrapolated.</p>
@more<p>For what holds for all fluids from tables see <a href=\\"modelica://TRANSFORM.Media.Interfaces.Fluids.PartialTabulatedTwoPhaseMedium\\">PartialTabulatedTwoPhaseMedium</a>.</p>
<h4>References</h4>
<p>The tables are made with <code>Resources/python/make_fluid_tables.py</code> of TRANSFORM from CoolProp @version (I. H. Bell et al., Ind. Eng. Chem. Res. 53 (2014) 2498-2508). The sources of the equations, as in the bibliography of CoolProp:</p>
<ul>
@sources
</ul>
</html>"));
end NAME;
"""


def digit(x):
    """A number with one digit, for a nominal value"""
    return "%g" % float("%.0e" % x)


def package_text(f, library, outer, name):
    """The Modelica package of a fluid with new tables"""
    s, info = f.s, json.loads(C.get_fluid_param_string(f.name, "JSON"))[0]
    tension = info["ANCILLARIES"].get("surface_tension")
    more, note, default = "", "", ""
    p0, T0 = 101325, 293.15
    if not f.p_min <= p0 <= f.p_max:
        p0 = float("%.4g" % (1.1 * f.p_min))
        default += "    p_default=%r,\n" % p0
    T_low, T_high = 1.01 * f.coldest(p0), 0.99 * f.T_hot(p0)
    if not T_low <= T0 <= T_high:
        T0 = float("%.5g" % min(max(T0, T_low), T_high))
        default += "    T_default=%r,\n" % T0
    h_default = f.at_T(p0, T0, C.iphase_not_imposed).hmass()
    p = max(f.p_min, 0.1 * f.pc)
    latent = f.saturation(p, 1).hmass() - f.saturation(p, 0).hmass()
    if f.pt < 101325:
        Tb = f.saturation(101325, 0).T()
    else:
        Tb, note = f.Tt, ". It does not boil at 1 atm: the triple point stands for the normal boiling point"
    if not f.s.has_melting_line():
        more += "<p>CoolProp has no melting line for this fluid: at high pressure the coldest states of the tables can lie below the temperature at which it freezes.</p>\n"
    if not tension:
        more += "<p>%s</p>\n" % NO_SURFACE_TENSION
    sources = []
    for title, key in (("Equation of state", "EOS"), ("Viscosity", "VISCOSITY"), ("Thermal conductivity", "CONDUCTIVITY"), ("Surface tension", "SURFACE_TENSION")):
        if key != "SURFACE_TENSION" or tension:
            sources.append("<li>%s: %s</li>" % (title, C.get_BibTeXKey(f.name, key)))
    formula = info["INFO"].get("FORMULA", "")
    numbers = dict(
        h_nominal=digit(latent), d_nominal=digit(1.5 * f.dc), p_nominal=digit(0.3 * f.pc), T_nominal=digit(f.Tc), default=default, h_default="%.7g" % h_default,
        pc=repr(f.pc), Tc=repr(f.Tc), p_min=repr(f.p_min), p_max=repr(f.p_max), h_max=repr(f.h_max),
        sigma_a="{%s}" % ", ".join(map(repr, tension["a"])) if tension else "fill(0.0, 0)", sigma_n="{%s}" % ", ".join(map(repr, tension["n"])) if tension else "fill(0.0, 0)",
        absent="" if tension else '  constant Boolean hasSurfaceTension=false "= false: the surface tension is not known and given as 0";\n\n',
        formula="" if formula == "N/A" else re.sub(r"_\{1\}|[_{}]", "", formula), structure=info["INFO"].get("SMILES", "").replace("\\", "\\\\"), cas=info["INFO"]["CAS"],
        M=repr(s.molar_mass()), dc="%.8g" % f.dc, Tt=repr(f.Tt), pt=repr(f.pt), Tb="%.7g" % Tb, acentric=repr(s.acentric_factor()), note=note,
        Tc_short="%.6g" % f.Tc, h_short="%.4g" % f.h_max, pc_bar="%.4g" % (f.pc / 1e5), p_low="%.4g" % (f.p_min / 1e5), p_high="%.4g" % (f.p_max / 1e5), T_eos="%.5g" % s.Tmax(), p_eos="%.4g" % (s.pmax() / 1e5),
        cold="%.4g K (%.4g K at the highest pressure)" % (f.coldest(f.p_min), f.coldest(f.p_max)), hot_low="%.4g" % f.T_hot(f.p_min), hot_high="%.4g" % f.T_hot(f.p_max),
        more=more, version=C.get_global_param_string("version"), sources="\n".join(sources))
    text = "within %s;\n" % outer + PACKAGE
    for call in CALLS:
        part = FUNCTION
        for key, value in zip(("name", "title", "call", "text"), call):
            part = part.replace("@" + key, value)
        text += part
    text += DOCUMENTATION
    text = re.sub(r"@(\w+)", lambda m: numbers[m.group(1)], text)
    for key, value in (("NAME", name), ("LIBRARY", library), ("FLUID", f.name)):
        text = re.sub(r"(?<![A-Za-z])%s(?![A-Za-z])" % key, lambda m: value, text)
    return text


# ---- comparison of the tables with CoolProp ----

# Largest differences allowed away from the critical point and next to it: |p/pc - 1| < 0.1 and |T/Tc - 1| < 0.03 together.
# Specific enthalpies and entropies count as the change of temperature they stand for at constant pressure. Next to it the
# limits are those that the fluids of TRANSFORM keep.
LIMITS = {
    "temperature": ("K", 0.01, 0.01),
    "density": ("%", 0.05, 0.5),
    "entropy": ("K", 0.01, 0.01),
    "viscosity": ("%", 2.0, 2.0),
    "conductivity": ("%", 2.0, 5.0),
    "heat capacity": ("%", 2.0, 15.0),
    "boiling temperature": ("K", 0.01, 0.01),
    "density, boiling line": ("%", 0.05, 0.5),
    "enthalpy, boiling line": ("K", 0.01, 0.01),
    "h from p and T": ("K", 0.01, 0.01),
    "h from p and s": ("K", 0.01, 0.01),
    "p, h from d and T": ("%", 0.05, 0.5),
    "slope of density by h": ("%", 0.1, 0.5),
    "slope of density by p": ("%", 0.1, 0.5),
}
# Nearer to the critical pressure than this part of it the tables are a straight line over the pressure. Next to the critical
# temperature, viscosity, conductivity, heat capacity and slopes have no bound there and are not compared.
CRITICAL = 1e-4
LINE = 10.0  # J/kg: nearer to the boiling line the tables are rounded
PROGRAM = """#include <stdio.h>
#include "TRANSFORM_NAME.h"
void ModelicaError(const char* s) { fprintf(stderr, "%s", s); exit(1); }
int main(void) {
  char c;
  double a, b, y[16];
  int i, n;
  while (scanf(" %c %lf %lf", &c, &a, &b) == 3) {
    n = 1;
    if (c == 'h') { TRANSFORM_NAME_ph(a, b, y); n = FT_NOUT; }
    if (c == 'l') { TRANSFORM_NAME_sat(a, y); n = 14; }
    if (c == 'T') y[0] = TRANSFORM_NAME_h_pT(a, b);
    if (c == 's') y[0] = TRANSFORM_NAME_h_ps(a, b);
    if (c == 'p') y[0] = TRANSFORM_NAME_psat(a);
    if (c == 'd') { y[0] = TRANSFORM_NAME_p_dT(a, b); y[1] = TRANSFORM_NAME_h_dT(a, b); n = 2; }
    for (i = 0; i < n; i++) printf("%.17g ", y[i]);
    printf("\\n");
  }
  return 0;
}
"""


class Tables:
    """The tables of a header, read by the C code that a model uses"""

    def __init__(self, header, folder):
        name = re.fullmatch(r"TRANSFORM_(\w+)\.h", os.path.basename(header)).group(1)
        compiler = shlex.split(os.environ.get("CC", "")) or [c for c in ("gcc", "clang", "cc") if shutil.which(c)][:1]
        if not compiler or not shutil.which(compiler[0]):
            raise Refused("The tables were not compared with CoolProp: that needs a C compiler, and there is none (gcc or clang; the environment variable CC names another one).")
        source, self.program = os.path.join(folder, "tables.c"), os.path.join(folder, "tables.exe")
        with open(source, "w") as h:
            h.write(PROGRAM.replace("NAME", name))
        with open(os.path.join(folder, "ModelicaUtilities.h"), "w") as h:
            h.write("void ModelicaError(const char* s);\n")
        r = subprocess.run([*compiler, "-O2", "-w", "-I", folder, "-I", os.path.dirname(os.path.abspath(header)), source, "-o", self.program, "-lm"], capture_output=True, text=True)
        if r.returncode:
            raise Refused("The tables were not compared with CoolProp: the C compiler stopped with\n" + r.stderr[:1000])

    def __call__(self, what, a, b=0.0):
        a, b = np.broadcast_arrays(np.asarray(a, float), b)
        lines = "".join("%s %.17g %.17g\n" % (what, x, y) for x, y in zip(a.ravel(), b.ravel()))
        r = subprocess.run([self.program], input=lines, capture_output=True, text=True)
        if r.returncode:
            raise Refused("The C code of the tables stopped: " + (r.stderr or "code %d" % r.returncode))
        return np.array([x.split() for x in r.stdout.splitlines()], float).T.reshape(-1, *a.shape)


def between(job):
    """Points at one pressure in the middle between the points of a table: specific enthalpies, a thousandth of the distance
    of the points as step for differences, and the edge of the patch"""
    key, p, patch, x = job
    f = fluid(key)
    e, far, a = f.edge(p, patch), f.far(p, patch), f.stretch[patch % 2]
    step = 1e-3 * abs(far - e) * a * np.exp(a * x) / (np.exp(a) - 1) * (x[1] - x[0])
    return e + (far - e) * (np.exp(a * x) - 1) / (np.exp(a) - 1), step, np.full(len(x), e)


def exact(job):
    """Properties from CoolProp at p and h: T, d, s, viscosity, conductivity, cp. The state that CoolProp finds is put into its
    equation of state again, because the search sometimes ends at another state or at one that is not stable. Where that
    happens, or it finds none, the search starts at the state of the tables (T, d)"""
    key, p, h, T, d = job
    f = fluid(key)
    s, out = f.s, np.full((6, len(h)), np.nan)
    for i in range(len(h)):
        for own in (True, False):
            try:
                if own:
                    s.unspecify_phase()
                    s.update(C.HmassP_INPUTS, h[i], p)
                    if s.phase() == C.iphase_twophase:
                        break
                else:
                    s.specify_phase(C.iphase_gas)
                    s.update(C.DmassT_INPUTS, d[i], T[i])
                f.polish(p, h[i])
                if abs(s.hmass() - h[i]) < 1e-7 * f.R * f.Tc and abs(s.p() / p - 1) < 1e-7:
                    # with the corrections of this script for helium
                    out[:, i] = s.T(), s.rhomass(), s.smass(), f.viscosity(), f.conductivity(), s.cpmass()
                    break
            except ValueError:
                pass
    return out


def exact_line(job):
    """T and for boiling liquid and saturated vapor h, d, s, cp at p from CoolProp"""
    key, p = job
    f = fluid(key)
    out = []
    try:
        for q in (0, 1):
            s = f.saturation(p, q)
            out += [s.T(), s.hmass(), s.rhomass(), s.smass(), s.cpmass()]
        return out
    except ValueError:
        return [np.nan] * 10


def compare(key, header):
    """Largest differences between the tables in a header and CoolProp: for each quantity of LIMITS those away from the
    critical point and next to it, each with pressure and temperature; and the share of points without a value in CoolProp"""
    f = Fluid(key)
    nu, nx = f.n
    middle = (np.arange(nu - 1) + 0.5) / (nu - 1)
    x = (np.arange(nx - 1) + 0.5) / (nx - 1)
    below = f.pc * np.exp(-np.log(f.pc / f.p_min) * middle**3)
    above = f.pc * np.exp(np.log(f.p_max / f.pc) * middle**3)
    found = {}

    def note(what, error, p, T, valid=True):
        error, p, T, valid = np.broadcast_arrays(np.abs(error), p, T, valid)
        error = np.where(np.isfinite(error), error, np.inf)
        near = (np.abs(p / f.pc - 1) < 0.1) & (np.abs(T / f.Tc - 1) < 0.03)
        for i, part in enumerate((~near, near)):
            part = part & valid
            if part.any():
                k = np.argmax(np.where(part, error, -1))
                old = found.setdefault(what, [None, None])
                if old[i] is None or error.flat[k] > old[i][0]:
                    old[i] = float(error.flat[k]), float(p.flat[k]), float(T.flat[k])

    with tempfile.TemporaryDirectory() as folder, ProcessPoolExecutor(PROCESSES, initializer=start, initargs=(key, FLUIDS[key])) as ex:
        tables = Tables(header, folder)
        jobs = [(key, p, k, x) for k in range(4) for p in (below if k < 2 else above)]
        h, dh, edge = np.moveaxis(np.array(list(ex.map(between, jobs, chunksize=4))), 1, 0)
        p = np.array([j[1] for j in jobs])[:, None]
        y = tables("h", p + 0 * h, h)
        T, d, s, eta, lam, cp = np.moveaxis(np.array(list(ex.map(exact, [(key, *j) for j in zip(p[:, 0], h, y[0], y[1])], chunksize=4))), 1, 0)
        line = np.array(list(ex.map(exact_line, [(key, q) for q in below], chunksize=4))).T
        known = np.isfinite(T) & np.isfinite(cp)
        known &= ~((np.abs(h - edge) < LINE) & (p < f.pc))
        note("temperature", y[0] - T, p, T, known)
        note("density", 100 * (y[1] / d - 1), p, T, known)
        note("entropy", (y[2] - s) * T / cp, p, T, known)
        pole = (np.abs(p / f.pc - 1) < CRITICAL) & (np.abs(T / f.Tc - 1) < 0.03)
        note("heat capacity", 100 * (y[7] / cp - 1), p, T, known & ~pole)
        note("viscosity", 100 * (y[3] / eta - 1), p, T, known & ~pole)
        note("conductivity", 100 * (y[4] / np.minimum(lam, LAMBDA_MAX) - 1), p, T, known & ~pole)
        # reverse functions; a temperature within 0.01 K of the boiling point could belong to liquid and vapor
        boil = np.concatenate([line[0], line[0], np.full(2 * len(above), np.nan)])[:, None]
        apart = known & ~(np.abs(T - boil) < 0.01)
        t = np.where(known, T, f.Tc)
        note("h from p and T", (tables("T", p + 0 * h, t)[0] - h) / cp, p, T, apart)
        note("h from p and s", (tables("s", p + 0 * h, np.where(known, s, f.sc))[0] - h) / cp, p, T, known)
        back = tables("h", *tables("d", np.where(known, d, f.dc), t))
        note("p, h from d and T", 100 * (back[1] / d - 1), p, T, apart)
        note("temperature", back[0] - T, p, T, apart)
        # slopes of the density against differences of the density, except where it is a straight line next to pc
        slope = known & ~(np.abs(p / f.pc - 1) < CRITICAL)
        dp = 1e-3 * p * 3 * np.abs(np.log(p / f.pc)) ** (2 / 3) * np.where(p < f.pc, np.log(f.pc / f.p_min), np.log(f.p_max / f.pc)) ** (1 / 3) / (nu - 1)
        edges = edge.reshape(4, nu - 1, -1)
        for k, q in enumerate((below, below, above, above)):  # with the pressure the edge moves: no more than the step in h
            dp = dp + 0 * h
            part = slice(k * (nu - 1), (k + 1) * (nu - 1))
            dp[part] = np.minimum(dp[part], dh[part] / np.abs(np.gradient(edges[k], q, axis=0)))
        for what, k, a, b, unit in (("slope of density by h", 5, 0 * h, dh, 1e-3 / (f.R * f.Tc)), ("slope of density by p", 6, dp, 0 * h, 1e-3 / f.pc)):
            sides = tables("h", p + a, h + b), tables("h", p - a, h - b)
            rounded = np.any([side[k] != side[k + 8] for side in sides], 0)  # the boiling line is too near for a difference
            difference = (sides[0][1] - sides[1][1]) / (2 * (a + b))
            note(what, 100 * (y[k] - difference) / np.maximum(np.abs(difference), unit * d), p, T, slope & ~rounded)
        # boiling line, and mixtures on it
        o, there = tables("l", below), np.isfinite(line).all(0)
        note("boiling temperature", o[0] - line[0], below, line[0], there)
        for k in (0, 1):
            note("density, boiling line", 100 * (o[4 + 6 * k] / line[2 + 5 * k] - 1), below, line[0], there)
            note("enthalpy, boiling line", (o[2 + 6 * k] - line[1 + 5 * k]) / line[4 + 5 * k], below, line[0], there)
            note("entropy", (o[6 + 6 * k] - line[3 + 5 * k]) * line[0] / line[4 + 5 * k], below, line[0], there)
        for q in (0.1, 0.5, 0.9):
            m = tables("h", below, line[1] + q * (line[6] - line[1]))
            apart = there & (np.minimum(q, 1 - q) * (line[6] - line[1]) > LINE)
            note("density", 100 * (m[1] * ((1 - q) / line[2] + q / line[7]) - 1), below, line[0], apart)
            note("temperature", m[0] - line[0], below, line[0], apart)
        slope = (line[0] - tables("l", below * (1 - 1e-6))[0]) / 1e-6 / below  # of the boiling point over the pressure
        note("boiling temperature", (tables("p", line[0])[0] - below) * slope, below, line[0], there)
    return found, 1 - np.mean(np.isfinite(T)), h.size


def report(key, header):
    """Prints the comparison with CoolProp and returns what is beyond its limit, in words"""
    found, missing, n = compare(key, header)
    print("Largest differences from CoolProp %s at %d points between those of the tables" % (C.get_global_param_string("version"), n))
    print("%-24s %-34s %-34s %s" % ("", "away from the critical point", "next to the critical point", "limits"))
    bad = []
    for what, (unit, *limits) in LIMITS.items():
        cells = []
        for value, limit, where in zip(found.get(what, (None, None)), limits, ("", ", next to the critical point")):
            cells.append("-" if value is None else "%.2g %s (%.4g bar, %.4g K)" % (value[0], unit, value[1] / 1e5, value[2]))
            if value is not None and not value[0] <= limit:
                bad.append("%s %s, limit %g %s%s" % (what, cells[-1], limit, unit, where))
        print("%-24s %-34s %-34s %g, %g %s" % (what, *cells, *limits, unit))
    if missing > 0:
        print("Not compared: %.2g %% of the points, where CoolProp gives no state" % (100 * missing))
    if missing > 0.01:
        bad.append("CoolProp gave no state at %.1f %% of the points" % (100 * missing))
    return bad


def new_fluid(name, package, out, p_min=None, p_max=None, T_max=None, T_min=None):
    """Tables and package of a further fluid, and their comparison with CoolProp"""
    source = find_fluid(name)
    library, outer, name = split_package(package)
    FLUIDS[name] = new_entry(source, p_min, p_max, T_max, T_min)
    os.makedirs(out, exist_ok=True)
    model, header, reader = (os.path.join(out, x) for x in (name + ".mo", "TRANSFORM_%s.h" % name, "TRANSFORM_FluidTables.h"))
    if os.path.abspath(out) != INCLUDE:
        shutil.copyfile(os.path.join(INCLUDE, os.path.basename(reader)), reader)
    bad = []
    for grid in GRIDS:
        FLUIDS[name].update(grid)
        try:
            f = make_header(name, header)
            text = package_text(f, library, outer, name)
        except (ValueError, RuntimeError) as e:
            if bad:
                break
            raise Refused("No tables for %s: %s" % (source, str(e).split("\n")[0])) from None
        with open(model, "w", encoding="utf-8", newline="\n") as h:
            h.write(text)
        print("Written with %d x %d points: %s, %s, %s" % (*grid["n"], model, header, reader), flush=True)
        bad = report(name, header)
        if not bad:
            break
        print("Not within the limits: %s." % "; ".join(bad), flush=True)
    if bad:
        raise Refused("The tables of %s do not follow CoolProp within the limits: %s. The files are kept, but use them only if this does not matter to you."
                      " A smaller range may help (--p-min, --p-max, --T-min, --T-max)." % (source, "; ".join(bad)))
    if not json.loads(C.get_fluid_param_string(source, "JSON"))[0]["ANCILLARIES"].get("surface_tension"):
        print(NO_SURFACE_TENSION)
    print("The tables of %s follow CoolProp within the limits. Put %s.mo next to the package.mo of %s, its name into the package.order there, and the two .h files into the folder Resources/Include of %s."
          % (source, name, outer or "a library", library))


def main(argv=None):
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument("fluid", nargs="?", help="fluid of TRANSFORM: " + ", ".join(FLUIDS))
    a.add_argument("header", nargs="?", help="C header to write for it")
    a.add_argument("--new", metavar="NAME", help="name in CoolProp of a further pure fluid")
    a.add_argument("--package", help="full name of the package to make for it")
    a.add_argument("--out", metavar="FOLDER", help="folder for the files of the new fluid")
    a.add_argument("--p-min", type=float, help="lowest pressure in Pa")
    a.add_argument("--p-max", type=float, help="highest pressure in Pa")
    a.add_argument("--T-min", type=float, help="lowest temperature in K, if not the freezing point")
    a.add_argument("--T-max", type=float, help="highest temperature at the lowest pressure in K")
    o = a.parse_args(argv)
    if o.new:
        if o.fluid or not (o.package and o.out):
            a.error("--new needs --package and --out, and no other name")
        try:
            new_fluid(o.new, o.package, o.out, o.p_min, o.p_max, o.T_max, o.T_min)
        except Refused as e:
            sys.stdout.flush()
            print(e, file=sys.stderr)
            return 1
    else:
        if not o.header or o.fluid not in FLUIDS or o.package or o.out or o.p_min or o.p_max or o.T_max or o.T_min:
            a.error("give a fluid of TRANSFORM and a header, or --new with --package and --out")
        print_constants(make_header(o.fluid, o.header), o.fluid, o.header)
    return 0


if __name__ == "__main__":
    sys.exit(main())
