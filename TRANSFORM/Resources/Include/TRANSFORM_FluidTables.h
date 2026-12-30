/* Properties of a pure fluid from tables: cubic B-splines in pressure and specific enthalpy.
   The tables of a fluid are in a header of their own (for example TRANSFORM_CarbonDioxide.h), as text, so that a compiled model
   needs no file. The layout comes from Resources/python/make_fluid_tables.py.
   The derivatives are those of the splines. Outside the range of the table the values go on in a simple form,
   so that a solver can try such a point; the medium stops the run if a result lies there. */
#ifndef TRANSFORM_FLUIDTABLES_H
#define TRANSFORM_FLUIDTABLES_H

#include <math.h>
#include <stdlib.h>
#include <string.h>
#include "ModelicaUtilities.h"

#define TRANSFORM_FT_N 5 /* T, ln d, s, ln eta, ln lambda */

typedef struct TRANSFORM_FT_Table {
  const char* const* key;
  int nu[5], nx; /* points in pressure of each patch, points in enthalpy */
  double pc, hc, Tc, um, wm, pmin, plow, pmax, a[2], E[2], hmax, R, gm, hlow; /* a: stretching, cold and hot side */
  double um_[5];
  const double *M[5], *Mx; /* splines of each interval as cubics */
  const double *o[5], *ox; /* first spline of each interval */
  const double *edge[5], *cold[5]; /* specific enthalpy at the edge and at the cold end */
  const int* c[5];     /* coefficients, scaled */
  const double* sc[5]; /* offset and step of each property */
  struct TRANSFORM_FT_Table* next;
} TRANSFORM_FT_Table;

/* order of the values given to Modelica */
enum { FT_T, FT_D, FT_S, FT_ETA, FT_LAM, FT_DDH, FT_DDP, FT_CP, FT_DTH, FT_DTP, FT_X, FT_PHASE, FT_HLOW, FT_DDH1, FT_DDP1, FT_NOUT };

static TRANSFORM_FT_Table* TRANSFORM_FT_first = NULL;
/* reads and extends the list of tables so that several threads can do it at the same time */
#if defined(_MSC_VER)
#include <intrin.h>
#define TRANSFORM_FT_READ() ((TRANSFORM_FT_Table*)_InterlockedCompareExchangePointer((void* volatile*)&TRANSFORM_FT_first, NULL, NULL))
#define TRANSFORM_FT_ADD(t) (_InterlockedCompareExchangePointer((void* volatile*)&TRANSFORM_FT_first, (t), (t)->next) == (void*)(t)->next)
#else
#define TRANSFORM_FT_READ() __atomic_load_n(&TRANSFORM_FT_first, __ATOMIC_ACQUIRE)
#define TRANSFORM_FT_ADD(t) __sync_bool_compare_and_swap(&TRANSFORM_FT_first, (t)->next, (t))
#endif

static const char* TRANSFORM_FT_take(const char** at, size_t n) {
  const char* p = *at;
  *at += n;
  return p;
}

/* the tables from their text: five characters hold four bytes; done at the first use */
static const TRANSFORM_FT_Table* TRANSFORM_FT_get(const char* const* text) {
  TRANSFORM_FT_Table* t;
  const char *at, *s;
  char *data, *w;
  size_t size = 0;
  int n[6], k;
  double d[14];
  for (t = TRANSFORM_FT_READ(); t != NULL; t = t->next)
    if (t->key == text) return t;
  for (k = 0; text[k] != NULL; k++) size += strlen(text[k]) / 5 * 4;
  t = (TRANSFORM_FT_Table*)calloc(1, sizeof(TRANSFORM_FT_Table));
  data = (char*)malloc(size);
  if (t == NULL || data == NULL) ModelicaError("No memory for the fluid property tables.");
  for (k = 0, w = data; text[k] != NULL; k++)
    for (s = text[k]; *s != 0; w += 4) {
      unsigned int v = 0;
      int i;
      for (i = 0; i < 5; i++, s++) v = 85 * v + (unsigned int)(*s - 35 - (*s > 63) - (*s > 92));
      memcpy(w, &v, 4);
    }
  at = data;
  memcpy(n, TRANSFORM_FT_take(&at, 24), 24);
  memcpy(d, TRANSFORM_FT_take(&at, 112), 112);
  t->key = text;
  t->nu[0] = t->nu[1] = n[1];
  t->nu[2] = t->nu[3] = n[2];
  t->nu[4] = n[3];
  t->nx = n[4];
  t->pc = d[0]; t->hc = d[1]; t->Tc = d[2]; t->um = d[3]; t->wm = d[4]; t->pmin = d[5]; t->plow = d[6];
  t->pmax = d[7]; t->a[0] = d[8]; t->a[1] = d[9]; t->hmax = d[10]; t->R = d[11]; t->gm = d[12];
  for (k = 0; k < 2; k++) t->E[k] = exp(t->a[k]) - 1;
  for (k = 0; k < 6; k += 2) { /* patches 0 and 1, 2 and 3 share their pressures */
    size_t m = (size_t)t->nu[k] - 1;
    if (t->nu[k] == 0) break; /* liquid down to the lowest pressure: no patch 4 */
    t->M[k] = (const double*)TRANSFORM_FT_take(&at, 128 * m);
    t->o[k] = (const double*)TRANSFORM_FT_take(&at, 8 * m);
    if (k < 4) { t->M[k + 1] = t->M[k]; t->o[k + 1] = t->o[k]; }
  }
  t->Mx = (const double*)TRANSFORM_FT_take(&at, 128 * ((size_t)t->nx - 1));
  t->ox = (const double*)TRANSFORM_FT_take(&at, 8 * ((size_t)t->nx - 1));
  for (k = 0; k < 5; k++) {
    t->um_[k] = k < 2 ? t->um : k < 4 ? t->wm : t->gm;
    if (k != 3 && t->nu[k] > 0) t->edge[k] = (const double*)TRANSFORM_FT_take(&at, 8 * (size_t)t->nu[k]);
  }
  t->edge[3] = t->edge[2];
  t->hlow = t->hc;
  for (k = 0; k < 4; k += 2) {
    int i;
    t->cold[k] = t->cold[k + 1] = (const double*)TRANSFORM_FT_take(&at, 8 * (size_t)t->nu[k]);
    for (i = 0; i < t->nu[k]; i++) if (t->cold[k][i] < t->hlow) t->hlow = t->cold[k][i];
  }
  t->hlow -= 7 * t->R * t->Tc; /* a search for the specific enthalpy starts here */
  for (k = 0; k < 5 && t->nu[k] > 0; k++) {
    t->sc[k] = (const double*)TRANSFORM_FT_take(&at, 16 * TRANSFORM_FT_N);
    t->c[k] = (const int*)TRANSFORM_FT_take(&at, 4 * (size_t)TRANSFORM_FT_N * (size_t)t->nu[k] * (size_t)t->nx);
  }
  do t->next = TRANSFORM_FT_READ(); while (!TRANSFORM_FT_ADD(t)); /* last: another thread sees whole tables or none */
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

/* specific enthalpy of an edge or a cold end and its slope with pressure */
static double TRANSFORM_FT_edge(const double* c, const TRANSFORM_FT_Pos* q, double* dp) {
  double h = 0, d = 0;
  int i;
  for (i = 0; i < 4; i++) { h += q->b[i] * c[q->i + i]; d += q->db[i] * c[q->i + i]; }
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
  double fp = 0, f = hot ? t->hmax : TRANSFORM_FT_edge(t->cold[k], q, &fp);
  double qh = 1 / (f - e), r = (h - e) * qh, over = 0, E = t->E[hot], a, xr, d;
  if (r > 1) { over = h - f; r = 1; }
  if (r < 0) { over = h - e; r = 0; }
  a = 1 + r * E;
  xr = E / (t->a[hot] * a);
  TRANSFORM_FT_eval(t, q, k, log(a) / t->a[hot], y, yp, yx);
  d = exp(y[1]);
  o[FT_T] = y[0]; o[FT_D] = d; o[FT_S] = y[2]; o[FT_ETA] = exp(y[3]); o[FT_LAM] = exp(y[4]);
  o[FT_DTH] = yx[0] * xr * qh;
  if (o[FT_DTH] < 1e-9) o[FT_DTH] = 1e-9; /* at the critical point it goes to 0 */
  o[FT_CP] = 1 / o[FT_DTH];
  o[FT_DDH] = d * yx[1] * xr * qh;
  o[FT_DDP] = d * (yp[1] - yx[1] * xr * ((1 - r) * ep + r * fp) * qh);
  o[FT_DTP] = yp[0] - yx[0] * xr * ((1 - r) * ep + r * fp) * qh;
  o[FT_X] = hot; o[FT_PHASE] = 1;
  if (over != 0) { /* outside: constant heat capacity; density constant, for the gas falling with the temperature */
    double T = o[FT_T];
    o[FT_T] += over / o[FT_CP];
    if (o[FT_T] < 0.16 * t->Tc) o[FT_T] = 0.16 * t->Tc;
    o[FT_S] += over / o[FT_T];
    T = over > 0 && hot ? T / o[FT_T] : 1;
    o[FT_D] = d * T;
    o[FT_DDH] = T < 1 ? -o[FT_D] / (o[FT_T] * o[FT_CP]) : 0;
    o[FT_DDP] = d * T * yp[1];
    o[FT_DTP] = 0;
  }
}

/* heat capacity at the edge of patch k, from the slope of the temperature there; h: specific enthalpy of the edge */
static double TRANSFORM_FT_edge_cp(const TRANSFORM_FT_Table* t, const TRANSFORM_FT_Pos* q, int k, double h, double slope) {
  int hot = k != 0;
  double x, d = slope * t->E[hot] / (t->a[hot] * ((hot ? t->hmax : TRANSFORM_FT_edge(t->cold[k], q, &x)) - h));
  return d < 1e-9 ? 1e9 : 1 / d;
}

/* both ends of a mixture at p, below the critical pressure: values y and z, enthalpies h, with their slopes, heat capacities c.
   Below the lowest pressure with liquid the cold end of the gas is the line at which solid forms. A state colder than
   that is outside the range; it goes on like a mixture with that liquid, so that nothing jumps. */
static void TRANSFORM_FT_ends(const TRANSFORM_FT_Table* t, double p, double* y, double* yp, double* z, double* zp, double* h, double* hp, double* c, TRANSFORM_FT_Pos* q) {
  double w[TRANSFORM_FT_N];
  int gas = p < t->plow, j;
  TRANSFORM_FT_pressure(t, gas ? t->plow : p, 0, q);
  h[0] = TRANSFORM_FT_edge(t->edge[0], q, hp);
  TRANSFORM_FT_eval(t, q, 0, 0, y, yp, w);
  c[0] = TRANSFORM_FT_edge_cp(t, q, 0, h[0], w[0]);
  if (gas) TRANSFORM_FT_pressure(t, p, 1, q);
  h[1] = TRANSFORM_FT_edge(t->edge[gas ? 4 : 1], q, hp + 1);
  TRANSFORM_FT_eval(t, q, gas ? 4 : 1, 0, z, zp, w);
  c[1] = TRANSFORM_FT_edge_cp(t, q, gas ? 4 : 1, h[1], w[0]);
  if (gas) {
    double r = h[1] - h[0];
    for (j = 0; j < TRANSFORM_FT_N; j++) yp[j] = 0;
    hp[0] = 0;
    y[0] = z[0]; yp[0] = zp[0];
    y[2] = z[2] - r / z[0]; yp[2] = zp[2] - hp[1] / z[0] + r * zp[0] / (z[0] * z[0]);
  }
}

/* the mixture at p, h between its ends */
static void TRANSFORM_FT_mixture(const double* y, const double* yp, const double* z, const double* zp, const double* e, const double* ep, const double* c, double h, double* o) {
  double x = (h - e[0]) / (e[1] - e[0]), xp = -(ep[0] * (1 - x) + x * ep[1]) / (e[1] - e[0]);
  double v1 = exp(-y[1]), v2 = exp(-z[1]), v = v1 + x * (v2 - v1), vp = -v1 * yp[1] * (1 - x) - x * v2 * zp[1] + xp * (v2 - v1);
  o[FT_T] = y[0]; o[FT_D] = 1 / v; o[FT_S] = y[2] + x * (z[2] - y[2]);
  /* transport properties of the mixture: weighted by mass, fluidity as in the homogeneous model */
  o[FT_ETA] = 1 / ((1 - x) * exp(-y[3]) + x * exp(-z[3]));
  o[FT_LAM] = (1 - x) * exp(y[4]) + x * exp(z[4]);
  o[FT_DDH] = -(v2 - v1) / (e[1] - e[0]) / (v * v);
  o[FT_DDP] = -vp / (v * v);
  o[FT_CP] = c[0] + x * (c[1] - c[0]); /* so that it does not jump where boiling starts or ends */
  o[FT_DTH] = 0; o[FT_DTP] = yp[0]; o[FT_X] = x; o[FT_PHASE] = 2;
}

/* the state on the cold side of the mixture */
static void TRANSFORM_FT_liquid(const TRANSFORM_FT_Table* t, const TRANSFORM_FT_Pos* q, int gas, double h, const double* e, const double* ep, const double* y, double* o) {
  TRANSFORM_FT_Pos at;
  if (gas) { TRANSFORM_FT_pressure(t, t->plow, 0, &at); q = &at; }
  TRANSFORM_FT_single(t, q, 0, h, e[0], ep[0], o);
  if (gas) { /* outside the range: moved to meet the mixture */
    double w[TRANSFORM_FT_N], wp[TRANSFORM_FT_N], wx[TRANSFORM_FT_N];
    TRANSFORM_FT_eval(t, q, 0, 0, w, wp, wx);
    o[FT_T] += y[0] - w[0];
    o[FT_S] += y[2] - w[2];
    o[FT_DDP] = o[FT_DTP] = 0;
  }
}

/* The slopes of temperature and density jump where boiling starts or ends. A solver can stay at such a corner for
   thousands of steps when a volume moves slowly along it. The corner is rounded over w on both sides:
   with u = h - edge and S(u) = (u + w)^2 / (4 w), y = one-phase(edge + u - S) + mixture(edge + S) - y(edge). The change is largest at
   the edge, where one side is taken w / 4 further, and the slopes stay exactly those of the values.
   At low pressure little heat makes much vapor: where boiling starts, w is smaller, so that the density of the liquid changes
   by less than TRANSFORM_FT_ROUND_D. */
#define TRANSFORM_FT_ROUND 10.0 /* J/kg */
#define TRANSFORM_FT_ROUND_D 5e-4

static void TRANSFORM_FT_inside(const TRANSFORM_FT_Table* t, double p, double h, double* o) {
  TRANSFORM_FT_Pos q;
  double y[TRANSFORM_FT_N], yp[TRANSFORM_FT_N], z[TRANSFORM_FT_N], zp[TRANSFORM_FT_N], e[2], ep[2], c[2], x, w, wp;
  int gas = p < t->plow, k;
  if (p >= t->pc) {
    TRANSFORM_FT_pressure(t, p, 0, &q);
    o[FT_HLOW] = TRANSFORM_FT_edge(t->cold[2], &q, ep);
    e[0] = TRANSFORM_FT_edge(t->edge[2], &q, ep);
    TRANSFORM_FT_single(t, &q, h <= e[0] ? 2 : 3, h, e[0], ep[0], o);
    o[FT_DDH1] = o[FT_DDH]; o[FT_DDP1] = o[FT_DDP];
    return;
  }
  TRANSFORM_FT_ends(t, p, y, yp, z, zp, e, ep, c, &q);
  o[FT_HLOW] = gas ? e[1] : TRANSFORM_FT_edge(t->cold[0], &q, &x);
  if (h >= e[1])
    TRANSFORM_FT_single(t, &q, gas ? 4 : 1, h, e[1], ep[1], o);
  else if (h <= e[0])
    TRANSFORM_FT_liquid(t, &q, gas, h, e, ep, y, o);
  else
    TRANSFORM_FT_mixture(y, yp, z, zp, e, ep, c, h, o);
  o[FT_DDH1] = o[FT_DDH]; o[FT_DDP1] = o[FT_DDP]; /* of the fluid itself, for its properties */
  k = h < 0.5 * (e[0] + e[1]) ? 0 : 1;
  w = TRANSFORM_FT_ROUND; wp = 0;
  if (k == 0) { /* 1 / w = 1 / w + 1 / b with the width b that changes the density by TRANSFORM_FT_ROUND_D */
    double v1 = exp(-y[1]), v2 = exp(-z[1]), v1p = -v1 * yp[1], v2p = -v2 * zp[1], r = e[1] - e[0], b = 4 * TRANSFORM_FT_ROUND_D * v1 * r / (v2 - v1);
    double bp = b * (v1p / v1 + (ep[1] - ep[0]) / r - (v2p - v1p) / (v2 - v1));
    w = 1 / (1 / w + 1 / b); wp = w * w * bp / (b * b);
  }
  if (e[1] - e[0] < 8 * w) { w = (e[1] - e[0]) / 8; wp = (ep[1] - ep[0]) / 8; } /* next to the critical point */
  if (fabs(h - e[k]) >= w) k = -1;
  if (k >= 0) {
    static const int value[3] = {FT_T, FT_D, FT_S}, by_p[2] = {FT_DTP, FT_DDP}, by_h[2] = {FT_DTH, FT_DDH};
    double a[FT_NOUT], b[FT_NOUT], r[FT_NOUT], u = h - e[k];
    double S = (u + w) * (u + w) / (4 * w), Su = (u + w) / (2 * w), Sp = -Su * ep[k] + (w * w - u * u) / (4 * w * w) * wp;
    int i;
    /* the part in one phase, moved by v, and that in the mixture, moved by u - v; both with their slopes by p and h */
    double v = k == 0 ? u - S : S, vh = k == 0 ? 1 - Su : Su, vp = k == 0 ? -ep[0] - Sp : Sp;
    if (k == 1) {
      TRANSFORM_FT_single(t, &q, gas ? 4 : 1, e[1] + v, e[1], ep[1], a);
      TRANSFORM_FT_single(t, &q, gas ? 4 : 1, e[1], e[1], ep[1], r);
    } else {
      TRANSFORM_FT_liquid(t, &q, gas, e[0] + v, e, ep, y, a);
      TRANSFORM_FT_liquid(t, &q, gas, e[0], e, ep, y, r);
    }
    TRANSFORM_FT_mixture(y, yp, z, zp, e, ep, c, e[k] + u - v, b);
    for (i = 0; i < 3; i++) o[value[i]] = a[value[i]] + b[value[i]] - r[value[i]];
    for (i = 0; i < 2; i++) {
      double ah = a[by_h[i]], bh = b[by_h[i]];
      o[by_h[i]] = ah * vh + bh * (1 - vh);
      o[by_p[i]] = a[by_p[i]] + ah * (ep[k] + vp) + b[by_p[i]] + bh * (-vp) - r[by_p[i]] - r[by_h[i]] * ep[k];
    }
  }
}

/* all values at p, h */
static void TRANSFORM_FT_ph(const TRANSFORM_FT_Table* t, double p, double h, double* o) {
  if (p > t->pmax) { /* on with the same slopes: a volume passes the limit, and its model can stop the run with a message */
    double x = p < 2 * t->pmax ? p - t->pmax : t->pmax;
    TRANSFORM_FT_inside(t, t->pmax, h, o);
    o[FT_S] -= x / (o[FT_D] * o[FT_T]);
    o[FT_D] += o[FT_DDP] * x;
    o[FT_T] += o[FT_DTP] * x;
  } else if (p < t->pmin) { /* like an ideal gas */
    double r = (p > 1 ? p : 1) / t->pmin;
    TRANSFORM_FT_inside(t, t->pmin, h, o);
    o[FT_D] *= r; o[FT_DDH] *= r; o[FT_DDH1] *= r; o[FT_DDP] = o[FT_DDP1] = p > 1 ? o[FT_D] / p : 0;
    o[FT_S] -= t->R * log(r);
  } else {
    double w = 5e-5 * t->pc;
    TRANSFORM_FT_inside(t, p, h, o);
    if (fabs(p - t->pc) < w) { /* the coordinate has no slope at the critical pressure: straight between both sides of a narrow band */
      static const int line[5] = {FT_T, FT_D, FT_S, FT_DTH, FT_DDH};
      double a[FT_NOUT], b[FT_NOUT], r = (p - t->pc + w) / (2 * w);
      int i;
      TRANSFORM_FT_inside(t, t->pc - w, h, a);
      TRANSFORM_FT_inside(t, t->pc + w, h, b);
      for (i = 0; i < 5; i++) o[line[i]] = a[line[i]] + r * (b[line[i]] - a[line[i]]);
      o[FT_DDP] = (b[FT_D] - a[FT_D]) / (2 * w);
      o[FT_DDP1] = o[FT_DDP]; o[FT_DDH1] = o[FT_DDH];
      o[FT_DTP] = (b[FT_T] - a[FT_T]) / (2 * w);
    }
  }
}

/* saturation at p: T, dT/dp, and for liquid and vapor h, d, s with their slopes, 14 values.
   Below the lowest pressure with liquid: the cold end of the gas. */
static void TRANSFORM_FT_sat(const TRANSFORM_FT_Table* t, double p, double* o) {
  double y[2][TRANSFORM_FT_N], yp[2][TRANSFORM_FT_N], h[2], hp[2], c[2], pmax = t->pc * (1 - 1e-9);
  TRANSFORM_FT_Pos q;
  int k, out = p < t->pmin || p > pmax;
  p = p < t->pmin ? t->pmin : p > pmax ? pmax : p;
  TRANSFORM_FT_ends(t, p, y[0], yp[0], y[1], yp[1], h, hp, c, &q);
  o[0] = y[0][0];
  o[1] = out ? 0 : yp[0][0];
  for (k = 0; k < 2; k++) {
    double* r = o + 2 + 6 * k;
    r[0] = h[k]; r[1] = hp[k];
    r[2] = exp(y[k][1]); r[3] = r[2] * yp[k][1];
    r[4] = y[k][2]; r[5] = yp[k][2];
    if (out) r[1] = r[3] = r[5] = 0;
  }
}

/* specific enthalpy from pressure and temperature (what = FT_T) or specific entropy (what = FT_S).
   A temperature gives liquid up to the boiling point and vapor above it; where there is no liquid, gas. */
static double TRANSFORM_FT_h(const TRANSFORM_FT_Table* t, double p, double v, int what) {
  double o[FT_NOUT], lo = t->hlow, hi = 2.4 * t->hmax, h = t->hc, step;
  int i;
  if (p < t->pmin) {
    if (what == FT_S) v += t->R * log((p > 1 ? p : 1) / t->pmin);
    p = t->pmin;
  }
  if (p < t->pc) { /* on which side of the mixture */
    double s[14], y, z;
    TRANSFORM_FT_sat(t, p, s);
    y = what == FT_T ? s[0] : s[6];
    z = what == FT_T ? s[0] : s[12];
    if (what == FT_T && p < t->plow && v < z) { /* colder than gas can be: below its cold end, where the medium stops the run */
      TRANSFORM_FT_ph(t, p, s[8], o);
      return s[8] + o[FT_CP] * (v - z);
    }
    if (what == FT_T && p < t->plow && v == z) return s[8];
    if (v > y && v < z) return s[2] + (v - y) / (z - y) * (s[8] - s[2]);
    if (v <= y) h = hi = s[2]; else h = lo = s[8];
  }
  for (i = 0; i < 100; i++) { /* Newton's method, kept between two bounds */
    TRANSFORM_FT_ph(t, p, h, o);
    if (o[what] > v) hi = h; else lo = h;
    step = (v - o[what]) * (what == FT_S ? o[FT_T] : o[FT_DTH] > 0 ? 1 / o[FT_DTH] : o[FT_CP]);
    if (fabs(step) < 1.5e-4 || hi - lo < 1.5e-4) {
      h += step;
      return h < lo ? lo : h > hi ? hi : h;
    }
    h += step;
    if (!(h > lo && h < hi) || i > 30) h = 0.5 * (lo + hi);
  }
  return h;
}

/* boiling pressure for a state of density and temperature. Where boiling starts, the rounded temperature is a little below the
   boiling point: at the lowest pressure with liquid this still means that pressure. */
static double TRANSFORM_FT_psat(const TRANSFORM_FT_Table* t, double T);
static double TRANSFORM_FT_psat_dT(const TRANSFORM_FT_Table* t, double T) {
  double p = TRANSFORM_FT_psat(t, T);
  return p < t->plow && p > (1 - 1e-3) * t->plow ? t->plow : p;
}

static double TRANSFORM_FT_psat(const TRANSFORM_FT_Table* t, double T) {
  double o[14], lo = t->pmin, hi = t->pc, p, step;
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
static void TRANSFORM_FluidTables_ph(const char* const* text, double p, double h, double* o) {
  typedef struct { const TRANSFORM_FT_Table* t; double p, h, o[FT_NOUT]; } Entry;
  TRANSFORM_FT_LOCAL Entry memory[TRANSFORM_FT_MEMORY];
  const TRANSFORM_FT_Table* t = TRANSFORM_FT_get(text);
  Entry* e = memory + TRANSFORM_FT_place(p, h);
  if (e->t != t || e->p != p || e->h != h) {
    TRANSFORM_FT_ph(t, p, h, e->o);
    e->p = p; e->h = h; e->t = t;
  }
  memcpy(o, e->o, sizeof(e->o));
}
static void TRANSFORM_FluidTables_sat(const char* const* text, double p, double* o) {
  typedef struct { const TRANSFORM_FT_Table* t; double p, o[14]; } Entry;
  TRANSFORM_FT_LOCAL Entry memory[TRANSFORM_FT_MEMORY];
  const TRANSFORM_FT_Table* t = TRANSFORM_FT_get(text);
  Entry* e;
  if (p > t->pc) p = t->pc;
  e = memory + TRANSFORM_FT_place(p, 0);
  if (e->t != t || e->p != p) {
    TRANSFORM_FT_sat(t, p, e->o);
    e->p = p; e->t = t;
  }
  memcpy(o, e->o, sizeof(e->o));
}
static double TRANSFORM_FluidTables_psat(const char* const* text, double T) { return TRANSFORM_FT_psat(TRANSFORM_FT_get(text), T); }
static double TRANSFORM_FluidTables_h_pT(const char* const* text, double p, double T) { return TRANSFORM_FT_h(TRANSFORM_FT_get(text), p, T, FT_T); }
static double TRANSFORM_FluidTables_h_ps(const char* const* text, double p, double s) { return TRANSFORM_FT_h(TRANSFORM_FT_get(text), p, s, FT_S); }

/* pressure from density and temperature; unfrozen: only a pressure at which the liquid is not frozen, or -1 */
static double TRANSFORM_FT_p_dT(const TRANSFORM_FT_Table* t, double d, double T, int unfrozen) {
  double o[FT_NOUT], s[14], lo = 1, hi = 10 * t->pmax, p = d * t->R * T, step, g, ps = 0;
  int i, cold = 0, frozen = 0;
  if (T < t->Tc) {
    ps = TRANSFORM_FT_psat_dT(t, T);
    TRANSFORM_FT_sat(t, ps, s);
    cold = t->pmin == t->plow && T < s[0] * (1 - 1e-9); /* colder than boiling liquid at the lowest pressure: compared with liquid at that T */
    if (cold) {
      TRANSFORM_FT_ph(t, ps, TRANSFORM_FT_h(t, ps, T, FT_T), o);
      s[4] = o[FT_D];
    }
    if (d <= s[4] && d >= s[10]) return ps;
    if (d > s[4]) lo = p = ps > t->plow ? ps : t->plow; /* a liquid is not below the lowest pressure with liquid */
    else { hi = ps; if (p > ps) p = ps; }
  }
  for (i = 0; i < 200; i++) {
    double dT, dhp, h;
    if (!(p > lo && p < hi) || i > 30) p = 0.5 * (lo + hi); /* Newton can jump to and fro between two pressures */
    h = T < t->Tc && d <= s[10] && p >= ps ? s[8] : TRANSFORM_FT_h(t, p, T, FT_T);
    TRANSFORM_FT_ph(t, p, h, o);
    if (unfrozen && p > ps && h < o[FT_HLOW] - 0.01) { /* below the melting line, where the tables only go on: the pressure is lower */
      frozen = 1;
      hi = p;
      p = 0.5 * (lo + hi);
      if (hi - lo < 1e-13 * hi) return -1;
      continue;
    }
    if (T < t->Tc && !cold && d > s[4] && p <= ps) o[FT_D] = s[4];
    if (o[FT_D] > d) hi = p; else lo = p;
    dhp = (1 + T * o[FT_DDH] * o[FT_CP] / o[FT_D]) / o[FT_D]; /* dh/dp at constant T */
    g = o[FT_DDP] + o[FT_DDH] * dhp;
    dT = d - o[FT_D];
    step = g > 0 ? dT / g : 0;
    if (g > 0 && fabs(step) < 1e-10 * p) break;
    if (hi - lo < 1e-13 * hi) break;
    p = g > 0 ? p + step : 0.5 * (lo + hi);
  }
  if (frozen && fabs(o[FT_D] / d - 1) > 1e-6) return -1;
  return p;
}
static double TRANSFORM_FluidTables_p_dT(const char* const* text, double d, double T) {
  const TRANSFORM_FT_Table* t = TRANSFORM_FT_get(text);
  double p = TRANSFORM_FT_p_dT(t, d, T, 1);
  return p > 0 ? p : TRANSFORM_FT_p_dT(t, d, T, 0); /* the medium stops the run there */
}

/* specific enthalpy from density and temperature: in a mixture from the specific volume */
static double TRANSFORM_FluidTables_h_dT(const char* const* text, double d, double T) {
  const TRANSFORM_FT_Table* t = TRANSFORM_FT_get(text);
  double s[14], p;
  if (T < t->Tc) {
    p = TRANSFORM_FT_psat_dT(t, T);
    TRANSFORM_FT_sat(t, p, s);
    if (d <= s[4] && d >= s[10] && T >= s[0] * (1 - 1e-9)) return s[2] + (1 / d - 1 / s[4]) / (1 / s[10] - 1 / s[4]) * (s[8] - s[2]);
  }
  p = TRANSFORM_FluidTables_p_dT(text, d, T);
  return TRANSFORM_FT_h(t, p, T, FT_T);
}
#endif
