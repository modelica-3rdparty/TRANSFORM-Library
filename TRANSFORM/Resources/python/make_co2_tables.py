"""Makes the property tables of TRANSFORM.Media.Fluids.CarbonDioxide from CoolProp.

    python make_co2_tables.py CarbonDioxide.bin [nu nx]

Needs numpy, scipy and CoolProp. The layout of the file is read by Resources/C-Sources/TRANSFORM_FluidTables.h.
Five patches in pressure and specific enthalpy, each a cubic B-spline in two coordinates:
  0, 1: liquid and vapor side below the critical pressure pc, first coordinate ln(pc/p)^(1/3)
  2, 3: the same above it, first coordinate ln(p/pc)^(1/3)
  4:    gas at low pressure, first coordinate ln(p/p_min)
The second coordinate is the distance in enthalpy from the saturation line (above pc: from the critical enthalpy),
stretched so that the points lie close together there.
The coefficients are stored as 32-bit integers, scaled for each patch and property.
"""
import os, struct, sys
os.environ.setdefault("OMP_NUM_THREADS", "1")
from concurrent.futures import ProcessPoolExecutor
import numpy as np
import CoolProp.CoolProp as C
from scipy.interpolate import BSpline, make_interp_spline

FLUID = "CO2"
STRETCH = 5.0
P_MIN, P_LOW, P_MAX = 0.5e5, 5.3e5, 400e5  # lowest pressure, end of the liquid, highest pressure
FAR_A, FAR_B = 80e3, 8e-4  # cold end of the liquid: h = FAR_A + FAR_B*p, just above the melting line
H_MAX = 1500e3
PC, TC = C.PropsSI("pcrit", FLUID), C.PropsSI("Tcrit", FLUID)
R = C.PropsSI("gas_constant", FLUID) / C.PropsSI("molar_mass", FLUID)
_s = C.AbstractState("HEOS", FLUID)
_s.update(C.DmolarT_INPUTS, _s.rhomolar_critical(), TC)
HC = _s.hmass()
T_LOW = C.PropsSI("T", "P", P_LOW, "Q", 1, FLUID)


def edge(p, side, patch):
    """Specific enthalpy at the saturation line, or what continues it"""
    s = C.AbstractState("HEOS", FLUID)
    if patch == 4 and p < P_LOW * (1 - 1e-12):
        s.specify_phase(C.iphase_gas)
        s.update(C.PT_INPUTS, p, T_LOW)
        return s.hmass()
    if patch in (2, 3) or p >= PC * (1 - 1e-9):
        return HC
    s.update(C.PQ_INPUTS, p, side)
    return s.hmass()


def row(job):
    p, patch, x = job
    side = 0 if patch in (0, 2) else 1
    s = C.AbstractState("HEOS", FLUID)
    e = edge(p, side, patch)
    far = FAR_A + FAR_B * p if side == 0 else H_MAX
    crit = abs(p / PC - 1) < 1e-9
    out = np.empty((5, len(x)))
    for i, q in enumerate((np.exp(STRETCH * x) - 1) / (np.exp(STRETCH) - 1)):
        if i == 0 and crit:
            s.update(C.DmolarT_INPUTS, s.rhomolar_critical(), TC)
        elif i == 0 and patch in (0, 1):
            s.update(C.PQ_INPUTS, p, side)
        elif i == 0 and patch == 4 and p < P_LOW * (1 - 1e-12):
            s.specify_phase(C.iphase_gas)
            s.update(C.PT_INPUTS, p, T_LOW)
            s.unspecify_phase()
        elif i == 0 and patch == 4:
            s.update(C.PQ_INPUTS, p, 1)
        else:
            s.update(C.HmassP_INPUTS, e + (far - e) * q, PC * (1 + 1e-9) if crit else p)
        # vapor: without the logarithm of the pressure in density and entropy
        g = np.log(p) if side else 0.0
        out[:, i] = (s.T(), np.log(s.rhomass()) - g, s.smass() + R * g, np.log(s.viscosity()), np.log(min(s.conductivity(), 1.0)))
    return out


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


def main():
    out = sys.argv[1]
    nu, nx = (int(sys.argv[2]), int(sys.argv[3])) if len(sys.argv) > 3 else (160, 160)
    nl = max(12, nu // 4)
    u = np.linspace(0, np.log(PC / P_LOW) ** (1 / 3), nu)
    w = np.linspace(0, np.log(P_MAX / PC) ** (1 / 3), nu)
    g = np.linspace(0, np.log(P_LOW / P_MIN), nl)
    x = np.linspace(0, 1, nx)
    first = [u, u, w, w, g]
    press = [PC * np.exp(-(u**3)), PC * np.exp(-(u**3)), PC * np.exp(w**3), PC * np.exp(w**3), P_MIN * np.exp(g)]
    press[0][-1] = press[1][-1] = press[4][-1] = P_LOW
    jobs = [(p, k, x) for k in range(5) for p in press[k]]
    with ProcessPoolExecutor(8) as ex:
        rows = list(ex.map(row, jobs, chunksize=8))
    with open(out, "wb") as f:
        f.write(struct.pack("<6i", 20261228, nu, nu, nl, nx, 5))
        f.write(struct.pack("<14d", PC, HC, TC, u[-1], w[-1], P_MIN, P_LOW, P_MAX, FAR_A, FAR_B, H_MAX, STRETCH, R, g[-1]))
        for a in (u, w, g, x):
            m, o = local(a)
            f.write(m.astype("<f8").tobytes())
            f.write(o.astype("<f8").tobytes())
        for patch in (0, 1, 4):
            h = np.array([edge(p, 0 if patch == 0 else 1, patch) for p in press[patch]])
            f.write(make_interp_spline(first[patch], h, k=3).c.astype("<f8").tobytes())
        i = 0
        for k in range(5):
            v = np.array(rows[i : i + len(press[k])])  # pressure, property, enthalpy
            i += len(press[k])
            assert np.isfinite(v).all(), k
            c = make_interp_spline(first[k], v, k=3).c
            c = make_interp_spline(x, np.moveaxis(c, 2, 0), k=3).c  # enthalpy, pressure, property
            c = np.moveaxis(c, 0, 1)
            lo, step = c.min((0, 1)), np.ptp(c, (0, 1)) / 4e9
            f.write(np.stack([lo + 2e9 * step, step]).astype("<f8").tobytes())
            f.write(np.round((c - lo) / step - 2e9).astype("<i4").tobytes())
    print(out, os.path.getsize(out), "bytes")


if __name__ == "__main__":
    main()
