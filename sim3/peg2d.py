"""Exact-event 2D simulator: a point peg descending into a chamfered (V-shaped) hole.

Geometry. Walls are half-planes n_i . p <= d_i with unit normals. Right wall: x - y tan(beta) <= c, left wall:
-x - y tan(beta) <= c, so the gap narrows as the peg descends (y < 0). Normals are tilted by beta from the
x axis, so an impact changes both the lateral and the vertical velocity: the x and y dynamics are coupled through
the contacts (unlike the 1D two-wall test).
Dynamics. Unit mass, frictionless. A PD loop tracks an action u (2D position target): acc = KP (u - p) - KD v,
held constant within each physics substep, so the motion within a substep is an exact parabola and each wall
function phi_i(s) = d_i - n_i . p(s) is an exact quadratic in time: first crossings are found by solving it,
including a vertex check (the v1 1D bug). Impact: v -> v - (1 + E)(n . v) n. Plastic resting rule (E = 0 or
pressing): on a wall with no inward speed and the acceleration pushing in, the peg slides along it (normal
components of v and acc removed for that substep). Corners (both walls at once) are not modelled; the V apex is far
below the region used.
Task. Reference: steady descent y_r = -VY t plus lateral taps x_r = sum_j A_j sin^2(pi (t - t0_j)/TAP_D),
A_j signed (+ toward the right wall, - toward the left). Expert action u = r + FB (r - p) + FBV (dr - v).
"""
import numpy as np

DT, SUB = 0.05, 10
KP, KD = 40.0, 10.0
FB, FBV = 0.8, 0.3
C0, BETA = 1.0, np.deg2rad(5.0)
VY, T0 = 0.05, 1.0
TAP_D = 1.0

def walls():
    tb = np.tan(BETA); s = np.sqrt(1 + tb*tb)
    N = np.array([[1.0, -tb], [-1.0, -tb]])/s     # unit normals (right, left)
    d = np.array([C0, C0])/s
    return N, d

def ref(t, amps):
    """amps (n, n_tap) signed. Returns r (n,2), dr (n,2)."""
    n, n_tap = amps.shape
    r = np.zeros((n, 2)); dr = np.zeros((n, 2))
    r[:, 1] = -VY*t; dr[:, 1] = -VY
    for j in range(n_tap):
        t0 = T0 + j*TAP_D; q = (t - t0)/TAP_D
        if 0.0 < q < 1.0:
            r[:, 0] += amps[:, j]*np.sin(np.pi*q)**2
            dr[:, 0] += amps[:, j]*np.pi*np.sin(2*np.pi*q)/TAP_D
    return r, dr

def horizon(n_tap): return int(round((T0 + n_tap*TAP_D + 1.0)/DT))

def expert_action(p, v, step, amps):
    r, dr = ref(step*DT, amps)
    return r + FB*(r - p) + FBV*(dr - v)

def first_root(c0, c1, c2, rem):
    """Smallest s in [0, rem] where c0 + c1 s + c2 s^2 goes negative (c0 >= 0); inf if none. Vectorised.
    v2 (bug fix): a run sitting on the wall (c0 <= 1e-12) is handled by its slope, not by roundoff in the
    root formula. v1 could report a spurious hit at the end of the substep when the normal velocity after an
    impact was -1e-17 instead of 0, then snap the run back onto the wall (an eps-independent jump)."""
    TOL0, TOL1 = 1e-12, 1e-12
    s_end = c0 + c1*rem + c2*rem*rem
    with np.errstate(divide='ignore', invalid='ignore'):
        sv = np.where(c2 > 0, -c1/(2*c2), -1.0)
    phiv = c0 + c1*sv + c2*sv*sv
    hit = (s_end < 0) | ((sv > 0) & (sv < rem) & (phiv < 0))
    disc = np.maximum(c1*c1 - 4*c2*c0, 0.0); sq = np.sqrt(disc)
    with np.errstate(divide='ignore', invalid='ignore'):
        q = -0.5*(c1 + np.where(c1 >= 0, 1.0, -1.0)*sq)
        r1 = np.where(q != 0, c0/q, np.inf)
        r2 = np.where(c2 != 0, q/c2, np.where(c1 != 0, -c0/c1, np.inf))
        r1 = np.where((r1 >= 0) & np.isfinite(r1), r1, np.inf)
        r2 = np.where((r2 >= 0) & np.isfinite(r2), r2, np.inf)
        off = np.where(hit, np.minimum(np.minimum(r1, r2), rem), np.inf)
        # on the wall: phi(s) = c1 s + c2 s^2
        away_back = np.where((c2 < 0), -c1/c2, np.inf)                     # leaves, then comes back at -c1/c2
        on = np.where(c1 > TOL1, np.where(away_back <= rem, away_back, np.inf),
             np.where(c1 < -TOL1, 0.0, np.inf))                             # entering now -> 0; tangent -> rest logic
    return np.where(c0 > TOL0, off, on)

def physics(p, v, u, E, use_walls=True):
    """One control step for n runs. p, v, u: (n, 2). Returns p, v, impacts (n, 2) booleans per wall."""
    N, d = walls(); h = DT/SUB
    p = p.astype(float).copy(); v = v.astype(float).copy(); n = p.shape[0]
    imp = np.zeros((n, 2), dtype=bool)
    for _ in range(SUB):
        acc = KP*(u - p) - KD*v
        rem = np.full(n, h)
        for _it in range(50):
            act = rem > 0
            if not act.any(): break
            a = acc.copy()
            if use_walls:
                phi = d[None, :] - p @ N.T                     # (n, 2)
                nv = v @ N.T; na = acc @ N.T
                for i in range(2):
                    rest = act & (phi[:, i] <= 1e-12) & (nv[:, i] >= -1e-12) & (na[:, i] >= 0)
                    if rest.any():
                        v[rest] -= np.outer(nv[rest, i], N[i]); a[rest] -= np.outer(na[rest, i], N[i])
                        p[rest] -= np.outer(-phi[rest, i], N[i])   # put exactly on the wall
                phi = d[None, :] - p @ N.T; nv = v @ N.T; na = a @ N.T
                s = np.full((n, 2), np.inf)
                for i in range(2):
                    on = (phi[:, i] <= 1e-12) & (np.abs(nv[:, i]) <= 1e-12) & (np.abs(na[:, i]) <= 1e-9)  # sliding on i
                    si = first_root(np.maximum(phi[:, i], 0.0), -nv[:, i], -0.5*na[:, i], rem)
                    s[:, i] = np.where(on | ~act, np.inf, si)
                smin = s.min(1); wall = s.argmin(1)
            else:
                smin = np.full(n, np.inf); wall = np.zeros(n, int)
            dt_ = np.where(np.isfinite(smin), smin, rem); dt_ = np.where(act, dt_, 0.0)
            p = p + v*dt_[:, None] + 0.5*a*(dt_*dt_)[:, None]
            v = v + a*dt_[:, None]
            rem = rem - dt_
            hitm = act & np.isfinite(smin)
            if hitm.any():
                idx = np.where(hitm)[0]; w = wall[idx]; Nw = N[w]
                phiw = d[w] - np.einsum('ij,ij->i', p[idx], Nw)
                p[idx] += Nw*phiw[:, None]                       # exactly on the wall
                vn = np.einsum('ij,ij->i', v[idx], Nw)
                into = vn > 0
                v[idx] -= np.where(into, (1 + E)*vn, 0.0)[:, None]*Nw
                imp[idx, w] |= into
        if use_walls:
            phi = d[None, :] - p @ N.T
            for i in range(2):                                  # numerical safety: never end inside a wall
                bad = phi[:, i] < 0
                p[bad] += np.outer(phi[bad, i], N[i])
    return p, v, imp

def traj(amps, E, T, eps=0.0, rng=None, use_walls=True, noise_until=None):
    n = amps.shape[0]; p = np.zeros((n, 2)); v = np.zeros((n, 2)); P = []; I = []
    for k in range(T):
        u = expert_action(p, v, k, amps)
        if eps and (noise_until is None or k < noise_until):
            u = u + eps*rng.standard_normal((n, 2))
        p, v, imp = physics(p, v, u, E, use_walls)
        P.append(p.copy()); I.append(imp)
    return np.array(P), np.array(I)

def free_violation(amps, n_tap, wall_of_tap):
    """Wall removed: for tap j, max over its window of (n_w . p - d_w) for its target wall, exact vertex tracking."""
    N, d = walls(); n = amps.shape[0]; h = DT/SUB
    p = np.zeros((n, 2)); v = np.zeros((n, 2)); out = np.full((n, n_tap), -np.inf)
    for k in range(horizon(n_tap)):
        t = k*DT; u = expert_action(p, v, k, amps)
        j = int((t - T0)//TAP_D); j = min(max(j, 0), n_tap - 1); Nw = N[wall_of_tap[j]]; dw = d[wall_of_tap[j]]
        for _ in range(SUB):
            acc = KP*(u - p) - KD*v
            g0 = p @ Nw - dw; g1 = v @ Nw; g2 = 0.5*(acc @ Nw)
            with np.errstate(divide='ignore', invalid='ignore'):
                sv = np.where(g2 < 0, -g1/(2*g2), -1.0)
            gv = np.where((sv > 0) & (sv < h), g0 + g1*sv + g2*sv*sv, -np.inf)
            p = p + v*h + 0.5*acc*h*h; v = v + acc*h
            out[:, j] = np.maximum(out[:, j], np.maximum(gv, p @ Nw - dw))
    return out

def grazing_amps(n_tap, wall_of_tap, iters=70):
    amps = np.zeros((1, n_tap))
    for j in range(n_tap):
        sgn = 1.0 if wall_of_tap[j] == 0 else -1.0
        lo, hi = 0.2, 8.0
        for _ in range(iters):
            mid = 0.5*(lo + hi); a = amps.copy(); a[0, j] = sgn*mid
            if free_violation(a, n_tap, wall_of_tap)[0, j] < 0: lo = mid
            else: hi = mid
        amps[0, j] = sgn*0.5*(lo + hi)
    return amps[0]
