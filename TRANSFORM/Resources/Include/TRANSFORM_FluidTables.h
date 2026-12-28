/* Properties of a pure fluid from a table file: cubic B-splines in pressure and specific enthalpy.
   The file and its layout come from Resources/python/make_co2_tables.py.
   The derivatives are those of the splines. Outside the range of the table the values go on in a simple form,
   so that a solver can try such a point; the medium stops the run if a result lies there. */
#ifndef TRANSFORM_FLUIDTABLES_H
#define TRANSFORM_FLUIDTABLES_H

#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "ModelicaUtilities.h"

#define TRANSFORM_FT_ID 20261228
#define TRANSFORM_FT_N 5 /* T, ln d, s, ln eta, ln lambda */

typedef struct TRANSFORM_FT_Table {
  char* name;
  int nu[5], nx; /* points in pressure of each patch, points in enthalpy */
  double pc, hc, Tc, um, wm, pmin, plow, pmax, fa, fb, hmax, a, R, gm, E;
  double um_[5];
  double *M[5], *Mx; /* splines of each interval as cubics */
  double *o[5], *ox; /* first spline of each interval */
  double* edge[5];
  int* c[5];     /* coefficients, scaled */
  double* sc[5]; /* offset and step of each property */
  struct TRANSFORM_FT_Table* next;
} TRANSFORM_FT_Table;

/* order of the values given to Modelica */
enum { FT_T, FT_D, FT_S, FT_ETA, FT_LAM, FT_DDH, FT_DDP, FT_CP, FT_DTH, FT_DTP, FT_X, FT_PHASE, FT_NOUT };

static TRANSFORM_FT_Table* TRANSFORM_FT_first = NULL;

static void* TRANSFORM_FT_read(FILE* f, size_t n, const char* name) {
  void* p = malloc(n);
  if (p == NULL || fread(p, 1, n, f) != n) {
    free(p);
    fclose(f);
    ModelicaFormatError("The fluid property table \"%s\" is too short.", name);
  }
  return p;
}

static TRANSFORM_FT_Table* TRANSFORM_FT_get(const char* name) {
  TRANSFORM_FT_Table* t;
  FILE* f;
  int n[6], k;
  double d[14];
  for (t = TRANSFORM_FT_first; t != NULL; t = t->next)
    if (strcmp(t->name, name) == 0) return t;
  f = fopen(name, "rb");
  if (f == NULL) ModelicaFormatError("The fluid property table \"%s\" cannot be opened.", name);
  if (fread(n, 4, 6, f) != 6 || fread(d, 8, 14, f) != 14 || n[0] != TRANSFORM_FT_ID || n[5] != TRANSFORM_FT_N) {
    fclose(f);
    ModelicaFormatError("\"%s\" is not a fluid property table of this version.", name);
  }
  t = (TRANSFORM_FT_Table*)calloc(1, sizeof(TRANSFORM_FT_Table));
  if (t == NULL) ModelicaError("No memory for the fluid property table.");
  t->name = (char*)malloc(strlen(name) + 1);
  if (t->name == NULL) ModelicaError("No memory for the fluid property table.");
  strcpy(t->name, name);
  t->nu[0] = t->nu[1] = n[1];
  t->nu[2] = t->nu[3] = n[2];
  t->nu[4] = n[3];
  t->nx = n[4];
  t->pc = d[0]; t->hc = d[1]; t->Tc = d[2]; t->um = d[3]; t->wm = d[4]; t->pmin = d[5]; t->plow = d[6];
  t->pmax = d[7]; t->fa = d[8]; t->fb = d[9]; t->hmax = d[10]; t->a = d[11]; t->R = d[12]; t->gm = d[13];
  t->E = exp(t->a) - 1;
  for (k = 0; k < 6; k += 2) { /* patches 0 and 1, 2 and 3 share their pressures */
    int m = t->nu[k] - 1;
    t->M[k] = (double*)TRANSFORM_FT_read(f, 128 * (size_t)m, name);
    t->o[k] = (double*)TRANSFORM_FT_read(f, 8 * (size_t)m, name);
    if (k < 4) { t->M[k + 1] = t->M[k]; t->o[k + 1] = t->o[k]; }
  }
  t->Mx = (double*)TRANSFORM_FT_read(f, 128 * (size_t)(t->nx - 1), name);
  t->ox = (double*)TRANSFORM_FT_read(f, 8 * (size_t)(t->nx - 1), name);
  for (k = 0; k < 5; k++) {
    t->um_[k] = k < 2 ? t->um : k < 4 ? t->wm : t->gm;
    if (k < 2 || k == 4) t->edge[k] = (double*)TRANSFORM_FT_read(f, 8 * (size_t)t->nu[k], name);
  }
  for (k = 0; k < 5; k++) {
    t->sc[k] = (double*)TRANSFORM_FT_read(f, 16 * TRANSFORM_FT_N, name);
    t->c[k] = (int*)TRANSFORM_FT_read(f, 4 * (size_t)TRANSFORM_FT_N * (size_t)t->nu[k] * (size_t)t->nx, name);
  }
  fclose(f);
  t->next = TRANSFORM_FT_first;
  TRANSFORM_FT_first = t; /* last: another thread sees a whole table or none */
  return t;
}

/* the four splines at x and their slopes; returns the number of the first one */
static int TRANSFORM_FT_basis(double x, double xm, int n, const double* M, const double* o, double* b, double* db) {
  double k = (n - 1) / xm, s = x * k, r;
  int c = (int)s, i;
  if (c < 0) c = 0;
  if (c > n - 2) c = n - 2;
  r = s - c;
  M += 16 * c;
  for (i = 0; i < 4; i++, M += 4) {
    b[i] = M[0] + r * (M[1] + r * (M[2] + r * M[3]));
    db[i] = k * (M[1] + r * (2 * M[2] + 3 * r * M[3]));
  }
  return (int)o[c];
}

typedef struct { /* position in pressure */
  int k, i;      /* patch of the liquid side (or 4), first spline */
  double b[4], db[4], up, lp, p;
} TRANSFORM_FT_Pos;

static void TRANSFORM_FT_pressure(const TRANSFORM_FT_Table* t, double p, int gas, TRANSFORM_FT_Pos* q) {
  double z = log(p / t->pc), u;
  q->p = p;
  if (gas) {
    q->k = 4;
    u = log(p / t->pmin);
    q->up = 1 / p;
  } else {
    q->k = z < 0 ? 0 : 2;
    u = cbrt(fabs(z));
    if (u < 1e-5) u = 1e-5;
    q->up = (z < 0 ? -1 : 1) / (3 * u * u * p);
  }
  q->i = TRANSFORM_FT_basis(u, t->um_[q->k], t->nu[q->k], t->M[q->k], t->o[q->k], q->b, q->db);
}

/* enthalpy of the edge of patch k and its slope with pressure */
static double TRANSFORM_FT_edge(const TRANSFORM_FT_Table* t, const TRANSFORM_FT_Pos* q, int k, double* dp) {
  double h = 0, d = 0;
  int i;
  if (k == 2 || k == 3) { *dp = 0; return t->hc; }
  for (i = 0; i < 4; i++) { h += q->b[i] * t->edge[k][q->i + i]; d += q->db[i] * t->edge[k][q->i + i]; }
  *dp = d * q->up;
  return h;
}

/* values and slopes of one patch at the stretched distance x: y, by pressure at constant x, by x */
static void TRANSFORM_FT_eval(const TRANSFORM_FT_Table* t, const TRANSFORM_FT_Pos* q, int k, double x, double* y, double* yp, double* yx) {
  double g[4], dg[4];
  const int* c;
  int it = TRANSFORM_FT_basis(x, 1, t->nx, t->Mx, t->ox, g, dg), a, e, j;
  for (j = 0; j < TRANSFORM_FT_N; j++) y[j] = yp[j] = yx[j] = 0;
  c = t->c[k] + (size_t)TRANSFORM_FT_N * ((size_t)q->i * (size_t)t->nx + (size_t)it);
  for (a = 0; a < 4; a++, c += (size_t)TRANSFORM_FT_N * (size_t)t->nx)
    for (e = 0; e < 4; e++) {
      const int* v = c + TRANSFORM_FT_N * e;
      double w = q->b[a] * g[e], wp = q->db[a] * g[e], wx = q->b[a] * dg[e];
      for (j = 0; j < TRANSFORM_FT_N; j++) { y[j] += w * v[j]; yp[j] += wp * v[j]; yx[j] += wx * v[j]; }
    }
  for (j = 0; j < TRANSFORM_FT_N; j++) {
    double s = t->sc[k][TRANSFORM_FT_N + j];
    y[j] = t->sc[k][j] + s * y[j];
    yp[j] *= s * q->up;
    yx[j] *= s;
  }
  if (k == 1 || k == 3 || k == 4) { /* the pressure taken out of density and entropy */
    y[1] += log(q->p); yp[1] += 1 / q->p;
    y[2] -= t->R * log(q->p); yp[2] -= t->R / q->p;
  }
}

/* one-phase state in patch k at the distance h - e from its edge */
static void TRANSFORM_FT_single(const TRANSFORM_FT_Table* t, const TRANSFORM_FT_Pos* q, int k, double h, double e, double ep, double* o) {
  int hot = k == 1 || k == 3 || k == 4;
  double y[TRANSFORM_FT_N], yp[TRANSFORM_FT_N], yx[TRANSFORM_FT_N];
  double f = hot ? t->hmax : t->fa + t->fb * q->p, fp = hot ? 0 : t->fb;
  double qh = 1 / (f - e), r = (h - e) * qh, over = 0, a, xr, d;
  if (r > 1) { over = h - f; r = 1; }
  if (r < 0) { over = h - e; r = 0; }
  a = 1 + r * t->E;
  xr = t->E / (t->a * a);
  TRANSFORM_FT_eval(t, q, k, log(a) / t->a, y, yp, yx);
  d = exp(y[1]);
  o[FT_T] = y[0]; o[FT_D] = d; o[FT_S] = y[2]; o[FT_ETA] = exp(y[3]); o[FT_LAM] = exp(y[4]);
  o[FT_CP] = 1 / (yx[0] * xr * qh);
  o[FT_DDH] = d * yx[1] * xr * qh;
  o[FT_DDP] = d * (yp[1] - yx[1] * xr * ((1 - r) * ep + r * fp) * qh);
  o[FT_DTH] = 1 / o[FT_CP];
  o[FT_DTP] = yp[0] - yx[0] * xr * ((1 - r) * ep + r * fp) * qh;
  o[FT_X] = hot; o[FT_PHASE] = 1;
  if (over != 0) { /* outside: constant heat capacity; density constant, for the gas falling with the temperature */
    double T = o[FT_T];
    o[FT_T] += over / o[FT_CP];
    if (o[FT_T] < 50) o[FT_T] = 50;
    o[FT_S] += over / o[FT_T];
    T = over > 0 && hot ? T / o[FT_T] : 1;
    o[FT_D] = d * T;
    o[FT_DDH] = T < 1 ? -o[FT_D] / (o[FT_T] * o[FT_CP]) : 0;
    o[FT_DDP] = d * T * yp[1];
    o[FT_DTP] = 0;
  }
}

static void TRANSFORM_FT_inside(const TRANSFORM_FT_Table* t, double p, double h, double* o) {
  TRANSFORM_FT_Pos q;
  double el, ev, dl, dv;
  if (p < t->plow) {
    TRANSFORM_FT_pressure(t, p, 1, &q);
    ev = TRANSFORM_FT_edge(t, &q, 4, &dv);
    if (h < ev) { /* there is no liquid here: like the mixture at the lowest pressure with liquid */
      TRANSFORM_FT_pressure(t, t->plow, 0, &q);
      TRANSFORM_FT_inside(t, t->plow, h - ev + TRANSFORM_FT_edge(t, &q, 1, &dv), o);
      o[FT_DDP] = o[FT_DTP] = 0;
      return;
    }
    TRANSFORM_FT_single(t, &q, 4, h, ev, dv, o);
    return;
  }
  TRANSFORM_FT_pressure(t, p, 0, &q);
  el = TRANSFORM_FT_edge(t, &q, q.k, &dl);
  if (q.k == 2) {
    TRANSFORM_FT_single(t, &q, h <= el ? 2 : 3, h, el, dl, o);
    return;
  }
  ev = TRANSFORM_FT_edge(t, &q, 1, &dv);
  if (h <= el) TRANSFORM_FT_single(t, &q, 0, h, el, dl, o);
  else if (h >= ev) TRANSFORM_FT_single(t, &q, 1, h, ev, dv, o);
  else {
    double y[TRANSFORM_FT_N], yp[TRANSFORM_FT_N], z[TRANSFORM_FT_N], zp[TRANSFORM_FT_N], w[TRANSFORM_FT_N];
    double x = (h - el) / (ev - el), xp = -(dl * (1 - x) + x * dv) / (ev - el), v1, v2, v, vp;
    TRANSFORM_FT_eval(t, &q, 0, 0, y, yp, w);
    TRANSFORM_FT_eval(t, &q, 1, 0, z, zp, w);
    v1 = exp(-y[1]); v2 = exp(-z[1]);
    v = v1 + x * (v2 - v1);
    vp = -v1 * yp[1] * (1 - x) - x * v2 * zp[1] + xp * (v2 - v1);
    o[FT_T] = y[0]; o[FT_D] = 1 / v; o[FT_S] = y[2] + x * (z[2] - y[2]);
    /* transport properties of the mixture: weighted by mass, fluidity as in the homogeneous model */
    o[FT_ETA] = 1 / ((1 - x) * exp(-y[3]) + x * exp(-z[3]));
    o[FT_LAM] = (1 - x) * exp(y[4]) + x * exp(z[4]);
    o[FT_DDH] = -(v2 - v1) / (ev - el) / (v * v);
    o[FT_DDP] = -vp / (v * v);
    o[FT_CP] = 0; o[FT_DTH] = 0; o[FT_DTP] = yp[0]; o[FT_X] = x; o[FT_PHASE] = 2;
  }
}

/* all values at p, h */
static void TRANSFORM_FT_ph(const TRANSFORM_FT_Table* t, double p, double h, double* o) {
  if (p > t->pmax) { /* like an incompressible fluid */
    TRANSFORM_FT_inside(t, t->pmax, h, o);
    o[FT_DDP] = o[FT_DTP] = 0;
  } else if (p < t->pmin) { /* like an ideal gas */
    double r = (p > 1 ? p : 1) / t->pmin;
    TRANSFORM_FT_inside(t, t->pmin, h, o);
    o[FT_D] *= r; o[FT_DDH] *= r; o[FT_DDP] = p > 1 ? o[FT_D] / p : 0;
    o[FT_S] -= t->R * log(r);
  } else {
    double w = 3e-4 * t->pc;
    TRANSFORM_FT_inside(t, p, h, o);
    if (fabs(p - t->pc) < w) { /* the coordinate has no slope at the critical pressure: mean slope of a narrow band */
      double a[FT_NOUT], b[FT_NOUT];
      TRANSFORM_FT_inside(t, p - w, h, a);
      TRANSFORM_FT_inside(t, p + w, h, b);
      o[FT_DDP] = (b[FT_D] - a[FT_D]) / (2 * w);
      o[FT_DTP] = (b[FT_T] - a[FT_T]) / (2 * w);
    }
  }
}

/* specific enthalpy from pressure and temperature (what = FT_T) or specific entropy (what = FT_S).
   phase: 0 unknown, 1 liquid side of the boiling line, 2 vapor side (a temperature at the boiling point) */
static double TRANSFORM_FT_h(const TRANSFORM_FT_Table* t, double p, double v, int what) {
  double o[FT_NOUT], lo = t->fa - 2e5, hi = t->hmax + 2e6, h, step, el, ev, dl, dv, pp;
  TRANSFORM_FT_Pos q;
  int i;
  pp = p < t->pmin ? t->pmin : p > t->pmax ? t->pmax : p;
  if (pp >= t->plow && pp < t->pc) { /* on which side of the mixture */
    double y[FT_NOUT], z[FT_NOUT];
    TRANSFORM_FT_pressure(t, pp, 0, &q);
    el = TRANSFORM_FT_edge(t, &q, 0, &dl);
    ev = TRANSFORM_FT_edge(t, &q, 1, &dv);
    TRANSFORM_FT_single(t, &q, 0, el, el, dl, y);
    TRANSFORM_FT_single(t, &q, 1, ev, ev, dv, z);
    if (what == FT_S && v > y[FT_S] && v < z[FT_S]) return el + (v - y[FT_S]) / (z[FT_S] - y[FT_S]) * (ev - el);
    if (v <= y[what]) hi = el; else lo = ev;
    h = v <= y[what] ? el : ev;
  } else h = t->hc;
  for (i = 0; i < 100; i++) { /* Newton's method, kept between two bounds */
    TRANSFORM_FT_ph(t, p, h, o);
    if (o[what] > v) hi = h; else lo = h;
    step = (v - o[what]) * (what == FT_T ? (o[FT_CP] > 0 ? o[FT_CP] : 1e5) : o[FT_T]);
    if (fabs(step) < 1e-9 * t->hmax * 0.1) return h + step < lo ? lo : h + step > hi ? hi : h + step;
    h += step;
    if (!(h > lo && h < hi)) h = 0.5 * (lo + hi);
  }
  return h;
}

/* saturation at p: T, dT/dp, and for liquid and vapor h, d, s with their slopes, 14 values */
static void TRANSFORM_FT_sat(const TRANSFORM_FT_Table* t, double p, double* o) {
  TRANSFORM_FT_Pos q;
  double y[TRANSFORM_FT_N], yp[TRANSFORM_FT_N], w[TRANSFORM_FT_N], T = 0, Tp = 0, pmax = t->pc * (1 - 1e-9);
  int k, out = p < t->plow || p > pmax;
  p = p < t->plow ? t->plow : p > pmax ? pmax : p;
  TRANSFORM_FT_pressure(t, p, 0, &q);
  for (k = 0; k < 2; k++) {
    double* r = o + 2 + 6 * k;
    r[0] = TRANSFORM_FT_edge(t, &q, k, r + 1);
    TRANSFORM_FT_eval(t, &q, k, 0, y, yp, w);
    r[2] = exp(y[1]); r[3] = r[2] * yp[1];
    r[4] = y[2]; r[5] = yp[2];
    if (k == 0) { T = y[0]; Tp = yp[0]; }
    if (out) r[1] = r[3] = r[5] = 0;
  }
  o[0] = T;
  o[1] = out ? 0 : Tp;
}

static double TRANSFORM_FT_psat(const TRANSFORM_FT_Table* t, double T) {
  double o[14], lo = t->plow, hi = t->pc, p, step;
  int i;
  if (T >= t->Tc) return t->pc;
  TRANSFORM_FT_sat(t, lo, o);
  if (T <= o[0]) return lo;
  p = t->pc * exp(6.9 * (1 - t->Tc / T));
  for (i = 0; i < 100; i++) {
    if (!(p > lo && p < hi)) p = 0.5 * (lo + hi);
    TRANSFORM_FT_sat(t, p, o);
    if (o[0] > T) hi = p; else lo = p;
    step = o[1] > 0 ? (T - o[0]) / o[1] : 0;
    if (fabs(step) < 1e-11 * p || hi - lo < 1e-12 * p) break;
    p += step;
  }
  return p;
}

/* ---- functions called from Modelica ---- */
#if defined(_MSC_VER)
#define TRANSFORM_FT_LOCAL static __declspec(thread)
#else
#define TRANSFORM_FT_LOCAL static __thread
#endif
#define TRANSFORM_FT_MEMORY 1024
static int TRANSFORM_FT_place(double x, double y) {
  unsigned long long a, b;
  memcpy(&a, &x, 8);
  memcpy(&b, &y, 8);
  return (int)(((a ^ (b * 0x9E3779B97F4A7C15ULL)) * 0xC2B2AE3D27D4EB4FULL) >> 54);
}
/* A tool may ask for the same state several times, once for each property: the last states are kept. */
static void TRANSFORM_FluidTables_ph(const char* file, double p, double h, double* o) {
  typedef struct { const TRANSFORM_FT_Table* t; double p, h, o[FT_NOUT]; } Entry;
  TRANSFORM_FT_LOCAL Entry memory[TRANSFORM_FT_MEMORY];
  const TRANSFORM_FT_Table* t = TRANSFORM_FT_get(file);
  Entry* e = memory + TRANSFORM_FT_place(p, h);
  if (e->t != t || e->p != p || e->h != h) {
    TRANSFORM_FT_ph(t, p, h, e->o);
    e->p = p; e->h = h; e->t = t;
  }
  memcpy(o, e->o, sizeof(e->o));
}
static void TRANSFORM_FluidTables_sat(const char* file, double p, double* o) {
  typedef struct { const TRANSFORM_FT_Table* t; double p, o[14]; } Entry;
  TRANSFORM_FT_LOCAL Entry memory[TRANSFORM_FT_MEMORY];
  const TRANSFORM_FT_Table* t = TRANSFORM_FT_get(file);
  Entry* e;
  if (p > t->pc) p = t->pc;
  e = memory + TRANSFORM_FT_place(p, 0);
  if (e->t != t || e->p != p) {
    TRANSFORM_FT_sat(t, p, e->o);
    e->p = p; e->t = t;
  }
  memcpy(o, e->o, sizeof(e->o));
}
static double TRANSFORM_FluidTables_psat(const char* file, double T) { return TRANSFORM_FT_psat(TRANSFORM_FT_get(file), T); }
static double TRANSFORM_FluidTables_h_pT(const char* file, double p, double T) { return TRANSFORM_FT_h(TRANSFORM_FT_get(file), p, T, FT_T); }
static double TRANSFORM_FluidTables_h_ps(const char* file, double p, double s) { return TRANSFORM_FT_h(TRANSFORM_FT_get(file), p, s, FT_S); }

/* pressure from density and temperature */
static double TRANSFORM_FluidTables_p_dT(const char* file, double d, double T) {
  const TRANSFORM_FT_Table* t = TRANSFORM_FT_get(file);
  double o[FT_NOUT], s[14], lo = 1, hi = 10 * t->pmax, p = d * t->R * T, step, g, ps = 0;
  int i;
  if (T < t->Tc) {
    ps = TRANSFORM_FT_psat(t, T);
    TRANSFORM_FT_sat(t, ps, s);
    if (d <= s[4] && d >= s[10] && ps > t->plow) return ps;
    if (d > s[4]) { lo = ps; p = ps; } else { hi = ps; if (p > ps) p = ps; }
  }
  for (i = 0; i < 200; i++) {
    double dT, dhp;
    if (!(p > lo && p < hi)) p = 0.5 * (lo + hi);
    TRANSFORM_FT_ph(t, p, T < t->Tc && d <= s[10] && p >= ps ? s[8] : TRANSFORM_FT_h(t, p, T, FT_T), o);
    if (T < t->Tc && d > s[4] && p <= ps) o[FT_D] = s[4];
    if (o[FT_D] > d) hi = p; else lo = p;
    dhp = (1 + T * o[FT_DDH] * o[FT_CP] / o[FT_D]) / o[FT_D]; /* dh/dp at constant T */
    g = o[FT_DDP] + o[FT_DDH] * dhp;
    dT = d - o[FT_D];
    step = g > 0 ? dT / g : 0;
    if (g > 0 && fabs(step) < 1e-10 * p) break;
    if (hi - lo < 1e-13 * hi) break;
    p = g > 0 ? p + step : 0.5 * (lo + hi);
  }
  return p;
}

/* specific enthalpy from density and temperature: in a mixture from the specific volume */
static double TRANSFORM_FluidTables_h_dT(const char* file, double d, double T) {
  const TRANSFORM_FT_Table* t = TRANSFORM_FT_get(file);
  double s[14], p;
  if (T < t->Tc) {
    p = TRANSFORM_FT_psat(t, T);
    TRANSFORM_FT_sat(t, p, s);
    if (d <= s[4] && d >= s[10] && p > t->plow) return s[2] + (1 / d - 1 / s[4]) / (1 / s[10] - 1 / s[4]) * (s[8] - s[2]);
  }
  p = TRANSFORM_FluidTables_p_dT(file, d, T);
  return TRANSFORM_FT_h(t, p, T, FT_T);
}
#endif
