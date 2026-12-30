"""Makes the property tables of the fluids in TRANSFORM.Media.Fluids that have some, from CoolProp.

    python make_fluid_tables.py Helium ../Include/TRANSFORM_Helium.h

and those of a further pure fluid for a library of your own, with its Modelica package:

    python make_fluid_tables.py --new Ammonia --package MyLibrary.Media.Ammonia --out folder

The second form writes Ammonia.mo, for the folder of MyLibrary.Media, and TRANSFORM_MyLibrary_Media_Ammonia.h with
TRANSFORM_FluidTables.h, for MyLibrary/Resources/Include. The name of the fluid is that of CoolProp, which has to have equations
for its viscosity and thermal conductivity. For some fluids these give values in a part of the range only: then the script
says where they are missing, and a smaller range may do. The range is that of the equation of state, from 0.1 bar or a little
above the triple point to 400 bar; --p-min, --p-max (Pa), --T-min and --T-max (K) change it. At the end the package and its
tables are compared with CoolProp at points between their own. A few fluids do not pass this comparison. Only if all differences
are within the limits in LIMITS are the files written, and the exit code is 0; if not it is 1, with a sentence that says what is
wrong. Files that are there already stay as they are, unless --overwrite is given. The comparison needs a C compiler (gcc or
clang; CC names another one).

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
import argparse, filecmp, io, json, os, re, shlex, shutil, struct, subprocess, sys, tempfile
os.environ.setdefault("OMP_NUM_THREADS", "1")
from concurrent.futures import ProcessPoolExecutor
import numpy as np
import CoolProp.CoolProp as C
from scipy.interpolate import BSpline, make_interp_spline
from scipy.optimize import brentq, least_squares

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
GRIDS = (dict(stretch=(5.0, 6.0), n=(120, 120)), dict(stretch=(1.5, 6.0), n=(120, 160)), dict(stretch=(2.5, 5.5), n=(150, 120)),
         dict(stretch=(2.0, 6.0), n=(150, 240)))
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


def fluid_data(name):
    """What CoolProp has on file for a fluid"""
    return json.loads(C.get_fluid_param_string(name, "JSON"))[0]


def find_fluid(name):
    """The name CoolProp uses for a pure fluid with equations for all properties the tables need"""
    mixtures = C.get_global_param_string("predefined_mixtures").upper().split(",")
    if "&" in name or "[" in name or name.upper() in mixtures:
        raise Refused("%s is a mixture. Tables can be made for pure fluids only." % name)
    try:
        if "::" in name:
            raise ValueError
        data = fluid_data(name)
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


def check_names(package):
    parts = package.split(".")
    for part in parts:
        if not re.fullmatch(r"[A-Za-z_]\w*", part, flags=re.ASCII):
            good = re.sub(r"\W", "", part, flags=re.ASCII)
            raise Refused("'%s' cannot be the name of a Modelica package: only letters, digits and _ can, and no digit at the start. Try %s (--package)."
                          % (part, good if good[:1].isalpha() else "Fluid" + good))
    if len(parts) < 2:
        raise Refused("The name of the package needs that of your library in front, for example MyLibrary.%s (--package)." % package)


def new_entry(name, p_min=None, p_max=None, T_max=None, T_min=None):
    """Range and grid for a fluid: that of the equations in CoolProp, from 0.1 bar or a little above the triple point to 400 bar.
    The tables begin at a lower pressure than the package where the triple point leaves room: in the last intervals of the
    pressure the splines are less exact"""
    s = C.AbstractState("HEOS", name)
    pc, Tc, Tt = s.p_critical(), s.T_critical(), s.Ttriple()
    if T_min is not None and not Tt <= T_min < 0.95 * Tc:
        raise Refused("The lowest temperature of %s has to lie between the triple point, %.6g K, and 0.95 times the critical temperature, %.6g K (--T-min)." % (name, Tt, 0.95 * Tc))
    s.update(C.QT_INPUTS, 0, 1.0025 * (T_min or Tt))
    low = s.p()  # here the liquid of the tables spans 0.2 % of the temperature
    if p_min is None:
        p_min = float("%.4g" % max(1.2 * low, 0.1e5))
    if p_max is None:
        p_max = min(400e5, s.pmax())
    if T_max is None:
        T_max = s.Tmax()
    if not low <= p_min < 0.9 * pc:
        raise Refused("The lowest pressure of %s has to lie between %.6g and %.6g Pa (--p-min): at the first it boils 0.25 %% above its lowest temperature, %.6g K, the second is 0.9 times the critical pressure."
                      % (name, 1.0001 * low, 0.9 * pc, T_min or Tt))
    if not p_max > 1.05 * pc:
        raise Refused("The highest pressure of %s has to be more than 1.05 times the critical pressure, %.6g Pa (--p-max). The equation in CoolProp is made for up to %g Pa." % (name, 1.05 * pc, s.pmax()))
    low = max(low, p_min / 1.4)
    vapor = []
    for p in low * (0.99 * pc / low) ** np.linspace(0, 1, 30):
        s.update(C.PQ_INPUTS, p, 1)
        vapor.append(s.hmass())
    try:
        s.update(C.PT_INPUTS, p_min, 0.999 * T_max)
    except ValueError as e:
        raise Refused("CoolProp has no state of %s at %g Pa and the highest temperature, %g K (--T-max): %s" % (name, p_min, T_max, e)) from None
    h_max = float("%.6g" % s.hmass())
    if not h_max > max(vapor) + 0.2 * s.gas_constant() / s.molar_mass() * Tc:
        raise Refused("The highest temperature of %s, %g K, is too low: the gas has to be hotter than saturated vapor at every pressure (--T-max)." % (name, T_max))
    return dict(name=name, p=(low, low, p_max), p_min=p_min, h_max=h_max, T_min=T_min, **GRIDS[0])


PACKAGE = """within OUTER;
package NAME "FLUID from property tables, with pressure and specific enthalpy as states"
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
    annotation (Include="#include \\"TRANSFORM_KEY.h\\"", IncludeDirectory="modelica://LIBRARY/Resources/Include");
    annotation (Documentation(info="<html>
<p>This function @text.</p>
</html>"));
  end @name;
"""
CALLS = (
    ("props_ph", "All properties from pressure and specific enthalpy", "TRANSFORM_KEY_ph(p, h, y)", "reads all properties from the tables in one call"),
    ("sat_p", "Properties of boiling liquid and saturated vapor from pressure", "TRANSFORM_KEY_sat(p, y)", "reads the saturation line from the tables in one call"),
    ("find_h_pT", "Specific enthalpy from pressure and temperature", "h = TRANSFORM_KEY_h_pT(p, T)", "searches the specific enthalpy in the tables"),
    ("find_h_ps", "Specific enthalpy from pressure and specific entropy", "h = TRANSFORM_KEY_h_ps(p, s)", "searches the specific enthalpy in the tables"),
    ("find_p_T", "Boiling pressure from temperature", "p = TRANSFORM_KEY_psat(T)", "searches the boiling pressure in the tables"),
    ("find_p_dT", "Pressure from density and temperature", "p = TRANSFORM_KEY_p_dT(d, T)", "searches the pressure in the tables"),
    ("find_h_dT", "Specific enthalpy from density and temperature", "h = TRANSFORM_KEY_h_dT(d, T)", "searches the specific enthalpy in the tables"),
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
<ul>
<li>The variable phase of a state is 0, not known, so that boiling starts no event. With <code>smoothModel = false</code> it is 1 or 2.</li>
<li>Within 0.005&nbsp;% of the critical pressure, density and temperature at a given specific enthalpy change in a straight line with the pressure. At the critical point itself heat capacity, conductivity and velocity of sound are not exact; the conductivity ends at 1 W/(m.K) there.</li>
<li>Next to the line where boiling starts and to that where it ends, over 10 J/kg or less, the kinks of temperature and density are rounded, so that a solver can pass them without an event.</li>
<li>In OpenModelica a <code>constant</code>, a parameter that fixes the structure of a model, or a state from fixed numbers, as in <code>setState_pT(5e5, 300)</code>, cannot be calculated with this medium: it cannot call C code while it translates. A state from parameters, as in <code>setState_pT(p, T)</code>, can.</li>
<li>In a mixture of liquid and vapor the heat capacity at constant pressure is the mean of both, weighted by mass. The heat capacity at constant volume, the expansion coefficient and the isothermal compressibility return 0 there.</li>
@more</ul>
<h4>References</h4>
<p>The tables are made with <code>Resources/python/make_fluid_tables.py</code> of TRANSFORM from CoolProp @version (I. H. Bell et al., Ind. Eng. Chem. Res. 53 (2014) 2498-2508). The sources of the equations, as in the bibliography of CoolProp:</p>
<ul>
@sources
</ul>
</html>"));
end NAME;
"""


def surface_tension(name, T):
    return np.array([C.PropsSI("I", "T", t, "Q", 0, name) for t in T])


def package_text(key, package):
    """The Modelica package of a fluid with new tables"""
    f, p_min = fluid(key), FLUIDS[key]["p_min"]
    s, info = f.s, fluid_data(f.name)
    more, note, default = [], "", ""
    p0, T0 = 101325, 293.15
    if not p_min <= p0 <= f.p_max:
        p0 = float("%.4g" % (1.1 * p_min))
        default += "    p_default=%r,\n" % p0
    T_low, T_high = 1.01 * f.coldest(p0), 0.99 * f.T_hot(p0)
    if not T_low <= T0 <= T_high:
        T0 = float("%.5g" % min(max(T0, T_low), T_high))
        default += "    T_default=%r,\n" % T0
    h_default = f.at_T(p0, T0, C.iphase_not_imposed).hmass()
    p = max(p_min, 0.1 * f.pc)
    latent = f.saturation(p, 1).hmass() - f.saturation(p, 0).hmass()
    if f.pt < 101325:
        Tb = f.saturation(101325, 0).T()
    else:
        Tb, note = f.Tt, ". It does not boil at 1 atm: the triple point stands for the normal boiling point"
    if not s.has_melting_line():
        more.append("CoolProp has no melting line for this fluid: at high pressure the coldest states of the tables can lie below the temperature at which it freezes.")
    keys = [("Equation of state", "EOS"), ("Viscosity", "VISCOSITY"), ("Thermal conductivity", "CONDUCTIVITY")]
    tension = info["ANCILLARIES"].get("surface_tension")
    if tension:
        # fitted again, because the base package takes the critical temperature of the equation of state, and CoolProp another one
        keys.append(("Surface tension", "SURFACE_TENSION"))
        T = np.linspace(f.T_floor, 0.96 * f.Tc, 60)
        sigma = surface_tension(f.name, T)
        fit = np.ravel([tension["a"], tension["n"]], "F")
        for more_terms in ([], [0, 2.5]):
            fit = least_squares(lambda v: np.sum(v[::2] * (1 - T[:, None] / f.Tc) ** v[1::2], 1) / sigma - 1, [*fit, *more_terms], x_scale="jac", xtol=1e-12)
            error, fit = np.abs(fit.fun).max(), fit.x
            if error < 2e-3:
                break
        a, n = ("{%s}" % ", ".join("%.8g" % v for v in fit[i::2]) for i in (0, 1))
    else:
        more.append(NO_SURFACE_TENSION)
        a = n = "fill(0.0, 0)"
    digit = lambda x: "%g" % float("%.0e" % x)  # for nominal values
    formula = info["INFO"].get("FORMULA", "")
    values = dict(
        h_nominal=digit(latent), d_nominal=digit(1.5 * f.dc), p_nominal=digit(0.3 * f.pc), T_nominal=digit(f.Tc), default=default, h_default="%.8g" % h_default,
        pc=repr(f.pc), Tc=repr(f.Tc), p_min=repr(p_min), p_max=repr(f.p_max), h_max=repr(f.h_max), sigma_a=a, sigma_n=n,
        absent="" if tension else '  constant Boolean hasSurfaceTension=false "= false: the surface tension is not known and given as 0";\n\n',
        formula="" if formula == "N/A" else re.sub(r"_\{1\}|[_{}]", "", formula), structure=info["INFO"].get("SMILES", "").replace("\\", "\\\\"), cas=info["INFO"]["CAS"],
        M=repr(s.molar_mass()), dc="%.8g" % f.dc, Tt=repr(f.Tt), pt=repr(f.pt), Tb="%.7g" % Tb, acentric=repr(s.acentric_factor()), note=note,
        Tc_short="%.6g" % f.Tc, h_short="%.4g" % f.h_max, pc_bar="%.4g" % (f.pc / 1e5), p_low="%.4g" % (p_min / 1e5), p_high="%.4g" % (f.p_max / 1e5), T_eos="%.5g" % s.Tmax(), p_eos="%.4g" % (s.pmax() / 1e5),
        cold="%.4g K (%.4g K at the highest pressure)" % (f.coldest(p_min), f.coldest(f.p_max)), hot_low="%.4g" % f.T_hot(p_min), hot_high="%.4g" % f.T_hot(f.p_max),
        more="".join("<li>%s</li>\n" % m for m in more), version=C.get_global_param_string("version"),
        sources="\n".join("<li>%s: %s</li>" % (title, C.get_BibTeXKey(f.name, k)) for title, k in keys))
    functions = "".join(FUNCTION.replace("@name", n).replace("@title", t).replace("@call", c).replace("@text", d) for n, t, c, d in CALLS)
    text = re.sub(r"@(\w+)", lambda m: values[m.group(1)], PACKAGE + functions + DOCUMENTATION)
    names = dict(OUTER=package.rpartition(".")[0], NAME=package.split(".")[-1], LIBRARY=package.split(".")[0], KEY=key, FLUID=f.name)
    return re.sub(r"(?<![A-Za-z])(%s)(?![A-Za-z])" % "|".join(names), lambda m: names[m.group(1)], text)


# ---- comparison of a package and its tables with CoolProp ----

# Largest differences allowed away from the critical point and next to it: |p/pc - 1| < 0.1 and |T/Tc - 1| < 0.03 together.
# Specific enthalpies and entropies count as the change of temperature they stand for at constant pressure; the slope of the
# density by h is measured against that of an ideal gas, d/(cp T), where it is smaller than that: it is zero where water is densest.
# The limits next to the critical point are a little above what the fluids of TRANSFORM reach there. Two of these are beyond a
# limit: the heat capacity of helium at the critical point, and slope by p and speed of sound of water at its lowest pressure.
LIMITS = {
    "temperature": ("K", 0.01, 0.01),
    "density": ("%", 0.05, 0.5),
    "entropy": ("K", 0.01, 0.01),
    "viscosity": ("%", 2.0, 2.0),
    "conductivity": ("%", 2.0, 5.0),
    "heat capacity": ("%", 2.0, 15.0),
    "slope of density by h": ("%", 0.5, 0.5),
    "slope of density by p": ("%", 5.0, 10.0),
    "speed of sound": ("%", 3.0, 6.0),
    "boiling temperature": ("K", 0.01, 0.01),
    "density, boiling line": ("%", 0.05, 0.5),
    "enthalpy, boiling line": ("K", 0.01, 0.01),
    "h from p and T": ("K", 0.01, 0.01),
    "h from p and s": ("K", 0.01, 0.01),
    "p, h from d and T": ("%", 0.05, 0.5),
    "surface tension": ("%", 0.5, 0.5),
}
CRITICAL = 1e-4  # part of the critical pressure
LINE = 10.0  # J/kg
LEFT_OUT = """Left out: single states within %g J/kg of the boiling line, where the tables are rounded; functions of the temperature within
0.01 K of the boiling point; within %g %% of the critical pressure, where the tables are straight lines over the pressure, slopes
and speed of sound, and viscosity, conductivity and heat capacity next to the critical temperature, where they have no bound;
surface tension above 0.95 times the critical temperature.""" % (LINE, 100 * CRITICAL)
PROGRAM = """#include <stdio.h>
@include
void ModelicaError(const char* s) { fprintf(stderr, "%s", s); exit(1); }
int main(void) {
  char c;
  double a, b, p, h, y[16];
  int i, n;
  while (scanf(" %c %lf %lf", &c, &a, &b) == 3) {
    n = 1;
    p = a;
    if (c == 'h') { h = b; @props_ph; n = 15; }
    if (c == 'l') { @sat_p; n = 14; }
    if (c == 'T') { double T = b; @find_h_pT; y[0] = h; }
    if (c == 's') { double s = b; @find_h_ps; y[0] = h; }
    if (c == 'p') { double T = a; @find_p_T; y[0] = p; }
    if (c == 'd') { double d = a, T = b; @find_p_dT; y[0] = p; @find_h_dT; y[1] = h; n = 2; }
    for (i = 0; i < n; i++) printf("%.17g ", y[i]);
    printf("\\n");
  }
  return 0;
}
"""


def compiler():
    """The command of the C compiler: that in CC, a path or a command with options, or one that is there"""
    cc = os.environ.get("CC", "")
    command = [cc] if shutil.which(cc) else shlex.split(cc.replace("\\", "/")) or [c for c in ("gcc", "clang", "cc") if shutil.which(c)][:1]
    if not command or not shutil.which(command[0]):
        raise Refused("The comparison with CoolProp needs a C compiler, and there is none (gcc or clang; the environment variable CC names another one).")
    return command


class Tables:
    """The C functions as the functions of a Modelica package call them"""

    def __init__(self, package, include):
        self.folder = tempfile.TemporaryDirectory()
        folder = self.folder.name
        calls = dict(re.findall(r'function extends (\w+) .*\n +external "C" (.*)\n', package))
        source, self.program = os.path.join(folder, "tables.c"), os.path.join(folder, "tables.exe")
        calls["include"] = re.search(r'#include \\"\w+\.h\\"', package).group().replace("\\", "")
        with open(source, "w") as h:
            h.write(re.sub(r"@(\w+)", lambda m: calls[m.group(1)], PROGRAM))
        with open(os.path.join(folder, "ModelicaUtilities.h"), "w") as h:
            h.write("void ModelicaError(const char* s);\n")
        command = compiler()
        # on Windows a compiler that is not on the PATH does not find its own libraries, and waits without a message
        path = os.path.dirname(shutil.which(command[0])) + os.pathsep + os.environ.get("PATH", "")
        r = subprocess.run([*command, "-O2", "-w", "-I", folder, "-I", include, source, "-o", self.program, "-lm"], capture_output=True, text=True,
                           env={**os.environ, "PATH": path})
        if r.returncode:
            raise Refused("The tables were not compared with CoolProp: the C compiler stopped with " + (r.stderr[:1000] or "code %d" % r.returncode))

    def __call__(self, what, a, b=0.0):
        a, b = np.broadcast_arrays(np.asarray(a, float), b)
        lines = "".join("%s %.17g %.17g\n" % (what, x, y) for x, y in zip(a.ravel(), b.ravel()))
        r = subprocess.run([self.program], input=lines, capture_output=True, text=True)
        if r.returncode:
            raise Refused("The C code of the tables stopped: " + (r.stderr or "code %d" % r.returncode))
        return np.array([x.split() for x in r.stdout.splitlines()], float).T.reshape(-1, *a.shape)


def between(job):
    """Specific enthalpies at one pressure in the middle between the points of a table, and at the edge of the patch"""
    key, p, patch, x = job
    f = fluid(key)
    e, far, a = f.edge(p, patch), f.far(p, patch), f.stretch[patch % 2]
    return e + (far - e) * (np.exp(a * x) - 1) / (np.exp(a) - 1), np.full(len(x), e)


def exact(job):
    """Properties from CoolProp at p and h: T, d, s, viscosity, conductivity, cp, derivatives of the density by h and by p, speed of
    sound. The state that CoolProp finds is put into its equation of state again, because the search sometimes ends at another
    state or at one that is not stable. Where that happens, or it finds none, the search starts at the state of the tables (T, d)"""
    key, p, h, T, d = job
    f = fluid(key)
    s, out = f.s, np.full((9, len(h)), np.nan)
    own = f if f.name == "Helium" else s  # only helium has corrections in this script
    for i in range(len(h)):
        for search in (True, False):
            try:
                if search:
                    s.unspecify_phase()
                    s.update(C.HmassP_INPUTS, h[i], p)
                    if s.phase() == C.iphase_twophase:
                        break
                else:
                    s.specify_phase(C.iphase_gas)
                    s.update(C.DmassT_INPUTS, d[i], T[i])
                f.polish(p, h[i])
                if abs(s.hmass() - h[i]) < 1e-7 * f.R * f.Tc and abs(s.p() / p - 1) < 1e-7:
                    out[:, i] = (s.T(), s.rhomass(), s.smass(), value(own.viscosity), value(own.conductivity), s.cpmass(),
                                 s.first_partial_deriv(C.iDmass, C.iHmass, C.iP), s.first_partial_deriv(C.iDmass, C.iP, C.iHmass), s.speed_sound())
                    break
            except ValueError:
                pass
    return out


def exact_line(job):
    """For boiling liquid and saturated vapor T, h, d, s, cp at p from CoolProp"""
    key, p = job
    try:
        return [v for q in (0, 1) for s in [fluid(key).saturation(p, q)] for v in (s.T(), s.hmass(), s.rhomass(), s.smass(), s.cpmass())]
    except ValueError:
        return [np.nan] * 10


def compare(key, package, include):
    """Largest differences between the tables of a package and CoolProp: for each quantity of LIMITS those away from the
    critical point and next to it, each with pressure and temperature; and the share of points without a state in CoolProp"""
    f = fluid(key)
    nu, nx = f.n
    # between the pressures of the tables, in the middle and at a quarter in turn: a spline is least exact in the middle of an
    # interval, but its slope is exact there and at the ends
    middle = (np.arange(nu - 1) + np.resize((0.5, 0.25), nu - 1)) / (nu - 1)
    x = np.append((np.arange(nx - 1) + 0.5) / (nx - 1), 0.9999)  # and next to the melting line
    p_min = float(re.search(r"\bp_min=([^,]+),", package).group(1))
    below = f.pc * np.exp(-np.log(f.pc / f.p_liquid) * middle**3)
    below = np.append(below[below > p_min], p_min)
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

    tables = Tables(package, include)
    with ProcessPoolExecutor(PROCESSES, initializer=start, initargs=(key, FLUIDS[key])) as ex:
        jobs = [(key, p, k, x) for k in range(4) for p in (below if k < 2 else above)]
        h, edge = np.moveaxis(np.array(list(ex.map(between, jobs, chunksize=4))), 1, 0)
        p = np.array([j[1] for j in jobs])[:, None] + 0 * h
        y = tables("h", p, h)
        T, d, s, eta, lam, cp, ddh, ddp, w = np.moveaxis(np.array(list(ex.map(exact, [(key, *j) for j in zip(p[:, 0], h, y[0], y[1])], chunksize=4))), 1, 0)
        line = np.array(list(ex.map(exact_line, [(key, q) for q in below], chunksize=4))).T
    known = np.isfinite(T) & ~((np.abs(h - edge) < LINE) & (p < f.pc))
    straight = np.abs(p / f.pc - 1) < CRITICAL
    finite = known & ~(straight & (np.abs(T / f.Tc - 1) < 0.03))
    note("temperature", y[0] - T, p, T, known)
    note("density", 100 * (y[1] / d - 1), p, T, known)
    note("entropy", (y[2] - s) * T / cp, p, T, known)
    note("heat capacity", 100 * (y[7] / cp - 1), p, T, finite)
    note("viscosity", 100 * (y[3] / eta - 1), p, T, finite)
    note("conductivity", 100 * (y[4] / np.minimum(lam, LAMBDA_MAX) - 1), p, T, finite)
    note("slope of density by h", 100 * (y[13] - ddh) / np.maximum(np.abs(ddh), d / (cp * T)), p, T, known & ~straight)
    note("slope of density by p", 100 * (y[14] / ddp - 1), p, T, known & ~straight)
    note("speed of sound", 100 * (np.maximum(y[14] + y[13] / y[1], 1e-8) ** -0.5 / w - 1), p, T, known & ~straight)
    # reverse functions; a temperature next to the boiling point could belong to liquid and vapor
    boil = np.concatenate([line[0], line[0], np.full(2 * len(above), np.nan)])[:, None]
    apart = known & ~(np.abs(T - boil) < 0.01)
    t = np.where(known, T, f.Tc)
    note("h from p and T", (tables("T", p, t)[0] - h) / cp, p, T, apart)
    note("h from p and s", (tables("s", p, np.where(known, s, f.sc))[0] - h) / cp, p, T, known)
    state = tables("d", np.where(known, d, f.dc), t)
    back = tables("h", *state)
    note("p, h from d and T", 100 * (back[1] / d - 1), p, T, apart)
    note("p, h from d and T", 100 * (state[0] - p) * ddp / d, p, T, apart & ~straight)  # as a difference of the density
    note("temperature", back[0] - T, p, T, apart)
    # boiling line, and mixtures on it
    o, there = tables("l", below), np.isfinite(line).all(0)
    note("boiling temperature", o[0] - line[0], below, line[0], there)
    note("boiling temperature", (tables("p", line[0])[0] - below) * o[1], below, line[0], there)
    for k in (0, 1):
        note("density, boiling line", 100 * (o[4 + 6 * k] / line[2 + 5 * k] - 1), below, line[0], there)
        note("enthalpy, boiling line", (o[2 + 6 * k] - line[1 + 5 * k]) / line[4 + 5 * k], below, line[0], there)
        note("entropy", (o[6 + 6 * k] - line[3 + 5 * k]) * line[0] / line[4 + 5 * k], below, line[0], there)
    for q in (0.1, 0.5, 0.9):
        m = tables("h", below, line[1] + q * (line[6] - line[1]))
        apart = there & (np.minimum(q, 1 - q) * (line[6] - line[1]) > LINE)
        note("density", 100 * (m[1] * ((1 - q) / line[2] + q / line[7]) - 1), below, line[0], apart)
        note("temperature", m[0] - line[0], below, line[0], apart)
    if fluid_data(f.name)["ANCILLARIES"].get("surface_tension"):
        a, n = (np.array(re.findall(r"[-.\de]*\d", re.search(k + "=(.*)", package).group(1)), float) for k in ("sigma_a", "sigma_n"))
        T = np.linspace(f.T_floor, 0.95 * f.Tc, 50)
        note("surface tension", 100 * (np.sum(a * (1 - T[:, None] / f.Tc) ** n, 1) / surface_tension(f.name, T) - 1), 0, T)
    return found, 1 - np.mean(np.isfinite(d)), h.size


def constants(key, package):
    """Constants of the package that are not those of CoolProp or of the tables"""
    e, bad = FLUIDS[key], []
    get = lambda what, *state: C.PropsSI(what, *state, e["name"])
    number = {k: float(a) / float(b or 1) for k, a, b in re.findall(r"\b(\w+)=([-+]?\d[-+.\de]*)(?:/([.\de]+))?[,)]", package)}
    right = dict(p_critical=get("pcrit"), T_critical=get("Tcrit"), molarMass=get("molar_mass"), criticalMolarVolume=1 / get("rhomolar_critical"), acentricFactor=get("acentric"),
                 triplePointTemperature=get("Ttriple"), meltingPoint=get("Ttriple"), triplePointPressure=get("ptriple"), p_min=e["p_min"], p_max=e["p"][2], h_max=e["h_max"],
                 normalBoilingPoint=get("T", "P", 101325, "Q", 0) if get("ptriple") < 101325 else get("Ttriple"))
    for what, x in right.items():
        if not abs(number.get(what, np.nan) / x - 1) < 1e-6:
            bad.append("%s is %.8g in the package and has to be %.8g" % (what, number.get(what, np.nan), x))
    p = number.get("p_default", 101325)
    if not e["p_min"] <= p <= e["p"][2]:
        bad.append("p_default is %.8g in the package and has to be between %.8g and %.8g" % (p, e["p_min"], e["p"][2]))
    h = get("H", "P", p, "T", number.get("T_default", 293.15))
    if not abs(number["h_default"] - h) < 1:
        bad.append("h_default is %.8g in the package and has to be %.8g" % (number["h_default"], h))
    return bad


def report(key, model, include):
    """Prints the comparison of the package in the file model, with its header in the folder include, with CoolProp and
    returns what is beyond its limit, in words"""
    with open(model, encoding="utf-8") as h:
        package = h.read()
    bad = constants(key, package)
    found, missing, n = compare(key, package, include)
    print("Largest differences from CoolProp %s at %d points between those of the tables" % (C.get_global_param_string("version"), n))
    print("%-24s %-34s %-34s %s" % ("", "away from the critical point", "next to the critical point", "limits"))
    for what, (unit, *limits) in LIMITS.items():
        cells = []
        for value, limit, where in zip(found.get(what, (None, None)), limits, ("", ", next to the critical point")):
            place = "" if value is None else "(%s%.4g K)" % ("%.4g bar, " % (value[1] / 1e5) if value[1] else "", value[2])
            cells.append("-" if value is None else "%.2g %s %s" % (value[0], unit, place))
            if value is not None and not value[0] <= limit:
                bad.append("%s %s, limit %g %s%s" % (what, cells[-1], limit, unit, where))
        print("%-24s %-34s %-34s %g, %g %s" % (what, *cells, *limits, unit))
    print(LEFT_OUT)
    if missing > 0:
        print("At %.2g %% of the points CoolProp gives no state." % (100 * missing))
    if missing > 0.01:
        bad.append("CoolProp gives no state at %.1f %% of the points" % (100 * missing))
    return bad


def advice(bad):
    """What may help against these differences: another range changes neither a constant of the package nor the critical point"""
    if all("has to be" in b or "critical" in b for b in bad):
        return ""
    return " If they are next to an end of the range, a smaller range may do (--p-min, --p-max, --T-min, --T-max)."


def new_fluid(name, package, out, overwrite=False, **limits):
    """Tables and package of a further fluid, compared with CoolProp. The files are made in a temporary folder and go to out at the end"""
    source = find_fluid(name)
    check_names(package)
    compiler()
    key = package.replace(".", "_")
    FLUIDS[key] = new_entry(source, **limits)
    model, header, reader = files = package.split(".")[-1] + ".mo", "TRANSFORM_%s.h" % key, "TRANSFORM_FluidTables.h"
    if os.path.exists(out) and not os.path.isdir(out):
        raise Refused("%s is a file: --out has to name a folder." % out)
    there = [x for x in files if os.path.exists(os.path.join(out, x)) and not (x == reader and filecmp.cmp(os.path.join(out, x), os.path.join(INCLUDE, x), False))]
    if there and not overwrite:
        raise Refused("The folder %s has other files with the names %s. They are not changed; --overwrite replaces them." % (out, ", ".join(there)))
    bad = []
    with tempfile.TemporaryDirectory() as folder:
        shutil.copy(os.path.join(INCLUDE, reader), folder)
        for grid in GRIDS:
            FLUIDS[key].update(grid)
            _fluids.pop(key, None)
            try:
                make_header(key, os.path.join(folder, header))
                text = package_text(key, package)
            except (ValueError, RuntimeError) as e:
                if bad:
                    break
                raise Refused("No tables for %s: %s" % (source, str(e).split("\n")[0])) from None
            with open(os.path.join(folder, model), "w", encoding="utf-8", newline="\n") as h:
                h.write(text)
            print("Tables with %d x %d points for each part, %.4g to %.4g bar" % (*grid["n"], FLUIDS[key]["p_min"] / 1e5, FLUIDS[key]["p"][2] / 1e5), flush=True)
            if "hasSurfaceTension=false" in text:
                print(NO_SURFACE_TENSION)
            bad = report(key, os.path.join(folder, model), folder)
            if not bad:
                break
        if bad:
            raise Refused("The tables of %s do not follow CoolProp within the limits: %s. No file was written.%s" % (source, "; ".join(bad), advice(bad)))
        os.makedirs(out, exist_ok=True)
        for x in files:
            shutil.copyfile(os.path.join(folder, x), os.path.join(out, x))
    print("%s follows CoolProp within the limits. Written to %s: %s for the folder of the package %s, whose package.order needs the name too, and %s and %s for the folder Resources/Include of %s."
          % (source, out, model, package.rpartition(".")[0], header, reader, package.split(".")[0]))


def main(argv=None):
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument("fluid", nargs="?", help="fluid of TRANSFORM: " + ", ".join(FLUIDS))
    a.add_argument("header", nargs="?", help="C header to write for it")
    a.add_argument("--new", metavar="NAME", help="name in CoolProp of a further pure fluid")
    a.add_argument("--package", help="full name of the package to make for it, with that of your library")
    a.add_argument("--out", metavar="FOLDER", help="folder for the files of the new fluid")
    a.add_argument("--overwrite", action="store_true", help="replace files that are in this folder already")
    a.add_argument("--p-min", type=float, help="lowest pressure in Pa")
    a.add_argument("--p-max", type=float, help="highest pressure in Pa")
    a.add_argument("--T-min", type=float, help="lowest temperature in K, if not the freezing point")
    a.add_argument("--T-max", type=float, help="highest temperature at the lowest pressure in K")
    o = a.parse_args(argv)
    if o.new:
        if o.fluid or not (o.package and o.out):
            a.error("--new needs --package and --out, and no other name")
        try:
            new_fluid(o.new, o.package, o.out, o.overwrite, p_min=o.p_min, p_max=o.p_max, T_max=o.T_max, T_min=o.T_min)
        except (Refused, OSError) as e:
            sys.stdout.flush()
            print(e, file=sys.stderr)
            return 1
    else:
        if not o.header or o.fluid not in FLUIDS:
            a.error("give a fluid of TRANSFORM and a header, or --new with --package and --out")
        print_constants(make_header(o.fluid, o.header), o.fluid, o.header)
    return 0


if __name__ == "__main__":
    sys.exit(main())
