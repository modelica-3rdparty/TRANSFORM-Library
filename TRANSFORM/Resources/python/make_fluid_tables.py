"""Makes the property tables of the fluids in TRANSFORM.Media.Fluids that have some, from CoolProp.

    python make_fluid_tables.py Helium ../Include/TRANSFORM_Helium.h

Needs numpy, scipy and CoolProp. Writes a C header with the tables as text; Resources/Include/TRANSFORM_FluidTables.h
reads them. A new fluid needs an entry in FLUIDS and a package like TRANSFORM.Media.Fluids.Helium.Helium_ph.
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
import io, os, struct, sys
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
LAMBDA_MAX = 1.0  # the conductivity has no upper bound at the critical point


class Fluid:
    def __init__(self, key):
        f = FLUIDS[key]
        self.name, self.h_max, self.stretch, self.n = f["name"], f["h_max"], f["stretch"], f["n"]
        self.p_min, self.p_liquid, self.p_max = f["p"]
        s = self.s = C.AbstractState("HEOS", self.name)
        self.pc, self.Tc, self.dc = s.p_critical(), s.T_critical(), s.rhomass_critical()
        # the melting line of hydrogen in CoolProp lies below its triple point: that of parahydrogen, moved to it
        self.melting = C.AbstractState("HEOS", "ParaHydrogen") if key == "Hydrogen" else s
        self.R = s.gas_constant() / s.molar_mass()
        s.update(C.DmassT_INPUTS, self.dc, self.Tc)
        self.hc, self.sc, self.p_crit = s.hmass(), s.smass(), s.p()  # the equation of state at its critical point
        self.Tt, self.pt = s.Ttriple(), s.trivial_keyed_output(C.iP_triple)
        self.gas = self.p_liquid > self.p_min
        if self.gas:
            self.T_low = self.saturation(self.p_liquid, 1).T()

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

    def coldest(self, p):
        """Cold end of the liquid: 0.05 % above the melting line"""
        if self.name == "Water":  # so that 0 degC lies inside: at low pressure the liquid is there a little below freezing
            return 272.15
        try:
            T = self.melting.melting_line(C.iT, C.iP, p) + self.Tt - self.melting.Ttriple()
        except ValueError:  # below the triple pressure of the melting line
            T = 0
        if self.name == "Helium":  # melts below its lowest temperature up to 22 bar: without a kink
            return 1.002 * 0.5 * (T + self.Tt + np.sqrt((T - self.Tt) ** 2 + 0.2**2))
        return 1.0005 * max(T, self.Tt)

    def edge(self, p, patch):
        """Specific enthalpy at the saturation line, or what continues it"""
        if patch == 4 and p < self.p_liquid * (1 - 1e-12):
            return self.at_T(p, self.coldest_gas(p), C.iphase_gas).hmass()
        if patch in (2, 3) or p >= self.pc * (1 - 1e-9):
            if p <= self.pc * 1.001:  # there the search from p and s is not exact
                return self.hc + (p - self.pc) / self.dc
            self.s.unspecify_phase()
            self.s.update(C.PSmass_INPUTS, p, self.sc)
            return self.s.hmass()
        T = self.saturation(p, 0 if patch == 0 else 1).T()
        return self.at_T(p, T, C.iphase_liquid if patch == 0 else C.iphase_gas).hmass() if p < 0.99 * self.pc else self.s.hmass()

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

    def state(self, p, patch, h, first):
        """Sets the state at p and h; first: on the edge of the patch"""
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
        return s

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


def row(job):
    key, p, patch, x = job
    if key not in _fluids:
        _fluids[key] = Fluid(key)
    f = _fluids[key]
    hot = patch in (1, 3, 4)
    e, far, a = f.edge(p, patch), f.far(p, patch), f.stretch[1 if hot else 0]
    out = np.empty((5, len(x)))
    for i, q in enumerate((np.exp(a * x) - 1) / (np.exp(a) - 1)):
        s = f.state(p, patch, e + (far - e) * q, i == 0)
        # vapor: without the logarithm of the pressure in density and entropy
        g = np.log(p) if hot else 0.0
        out[:, i] = (s.T(), np.log(s.rhomass()) - g, s.smass() + f.R * g, np.log(f.viscosity()), np.log(min(f.conductivity(), LAMBDA_MAX)))
    if not np.isfinite(out).all():
        raise ValueError("%s: no value at %g Pa in patch %d, points %s" % (key, p, patch, np.unique(np.where(~np.isfinite(out))[1])))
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


def main():
    key, out = sys.argv[1:3]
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
    with ProcessPoolExecutor(16) as ex:
        rows = list(ex.map(row, jobs, chunksize=4))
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
    s = f.at_T(101325, 293.15, C.iphase_not_imposed)
    print(key, os.path.getsize(out), "bytes; constants for the package: p_critical %.10g T_critical %.10g d_critical %.8g molar mass %.8g h_default %.7g triple %.7g K %.8g Pa" % (f.pc, f.Tc, f.dc, f.s.molar_mass(), s.hmass(), f.Tt, f.pt),
          "\n  cold end: %s" % ["%.3g bar %.2f K %.4g J/kg, line %.4g" % (r / 1e5, f.coldest(r), f.far(r, 2 if r > f.pc else 0), f.edge(r, 2 if r > f.pc else 0)) for r in (f.p_liquid, 0.5 * f.pc, 2 * f.pc, 50e5, 200e5, 400e5)],
          "\n  hot end: %s" % ["%.3g bar %.1f K" % (r / 1e5, f.T_hot(r)) for r in (f.p_min, 50e5, 400e5)])


if __name__ == "__main__":
    main()
