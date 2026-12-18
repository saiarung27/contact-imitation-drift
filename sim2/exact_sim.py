"""Event-accurate, vectorized simulator for a 1D mass with a hard wall.

Model. State (x, v). Action u is a position target for a low-level PD loop:
    acc = KP (u - x) - KD v,   held constant within each physics substep h.
Within a substep the motion is an exact parabola, so wall crossings (x = W)
are found by solving a quadratic, not by checking the grid. At impact
v -> -E v (Newton restitution). If the mass sits on the wall with
non-positive speed away from it and the acceleration pushes into it, it rests
(x = W, v = 0). This removes Zeno chatter and is the standard plastic resting
rule. All arrays are numpy vectors over independent episodes.

Tasks. A 'tap' moves toward the wall and back: r(t) = A sin^2(pi (t - t0)/D) on
[t0, t0 + D]. A sequence of taps, each with its own amplitude, is one episode.
The expert tracks r with feedback on top of the low-level loop.
"""
import numpy as np

DT, SUB = 0.05, 10
KP, KD, W = 40.0, 10.0, 1.0
TAP_D, TAP_GAP, T0 = 4.0, 0.0, 1.0
FB_X, FB_V = 0.8, 0.3

def ref(t, amps):
    """t: scalar time; amps: (n_ep, n_tap). Returns r, dr of shape (n_ep,)."""
    n_tap = amps.shape[1]
    r = np.zeros(amps.shape[0]); dr = np.zeros(amps.shape[0])
    for j in range(n_tap):
        t0 = T0 + j*(TAP_D + TAP_GAP)
        u = (t - t0)/TAP_D
        if 0.0 < u < 1.0:
            r = r + amps[:, j]*np.sin(np.pi*u)**2
            dr = dr + amps[:, j]*np.pi*np.sin(2*np.pi*u)/TAP_D
    return r, dr

def horizon(n_tap):
    return int(round((T0 + n_tap*(TAP_D + TAP_GAP) + 1.0)/DT))

def expert_action(x, v, step, amps):
    r, dr = ref(step*DT, amps)
    return r + FB_X*(r - x) + FB_V*(dr - v)

def physics(x, v, u, E, wall=True):
    """One control step. Returns x, v and a boolean array 'impact' (any impact in the step)."""
    h = DT/SUB
    x = x.astype(float).copy(); v = v.astype(float).copy()
    impact = np.zeros(x.shape, dtype=bool)
    for _ in range(SUB):
        acc = KP*(u - x) - KD*v
        rem = np.full(x.shape, h)
        for _it in range(6):
            act = rem > 0
            if not act.any():
                break
            if wall:
                rest = act & (x >= W - 1e-13) & (v >= -1e-12) & (acc >= 0)
                x[rest] = W; v[rest] = 0.0; rem[rest] = 0.0
                act = act & ~rest
            xn = x + v*rem + 0.5*acc*rem*rem
            # a crossing happens if the end point is past the wall OR the parabola's vertex inside
            # the remaining time is past it (fix, Dec 18: v1 only checked the end point and missed
            # penetrations shallower than about a*h^2/2 ~ 1e-5)
            with np.errstate(divide='ignore', invalid='ignore'):
                sv = np.where(acc < 0, -v/acc, -1.0)
            xv = x + v*sv + 0.5*acc*sv*sv
            vert = (sv > 0) & (sv < rem) & (xv > W)
            cross = act & ((xn > W) | vert) if wall else np.zeros_like(act)
            free = act & ~cross
            v[free] = v[free] + acc[free]*rem[free]; x[free] = xn[free]; rem[free] = 0.0
            if cross.any():
                a = 0.5*acc[cross]; b = v[cross]; c = x[cross] - W
                disc = np.maximum(b*b - 4*a*c, 0.0)
                sq = np.sqrt(disc)
                # roots of a s^2 + b s + c = 0 with c <= 0 (start at or below wall); want smallest s > 0
                with np.errstate(divide='ignore', invalid='ignore'):
                    q = -0.5*(b + np.sign(b + (b == 0))*sq)
                    r1 = np.where(q != 0, c/q, np.inf)
                    r2 = np.where(a != 0, q/a, np.inf)
                big = 1e300
                r1 = np.where((r1 > 1e-15) & np.isfinite(r1), r1, big)
                r2 = np.where((r2 > 1e-15) & np.isfinite(r2), r2, big)
                s = np.minimum(np.minimum(r1, r2), rem[cross])
                vh = b + 2*a*s
                idx = np.where(cross)[0]
                x[idx] = W
                v[idx] = np.where(vh > 0, -E*vh, vh)
                rem[idx] = rem[idx] - s
                impact[idx] = impact[idx] | (vh > 0)
        if wall:
            left = rem > 0  # unresolved after iterations: treat as resting on the wall
            x[left] = np.minimum(x[left], W); v[left] = np.minimum(v[left], 0.0)
    return x, v, impact

def free_peaks(amps, n_tap):
    """Peak position of each tap with the wall removed (exact parabola vertices)."""
    n = amps.shape[0]; x = np.zeros(n); v = np.zeros(n); h = DT/SUB
    peaks = np.full((n, n_tap), -np.inf)
    for step in range(horizon(n_tap)):
        t = step*DT
        u = expert_action(x, v, step, amps)
        j = int((t - T0)//(TAP_D + TAP_GAP)); j = min(max(j, 0), n_tap - 1)
        for _ in range(SUB):
            acc = KP*(u - x) - KD*v
            with np.errstate(divide='ignore', invalid='ignore'):
                sv = np.where(acc < 0, -v/acc, -1.0)
            inside = (sv > 0) & (sv < h)
            xv = np.where(inside, x + v*sv + 0.5*acc*sv*sv, -np.inf)
            x = x + v*h + 0.5*acc*h*h; v = v + acc*h
            peaks[:, j] = np.maximum(peaks[:, j], np.maximum(xv, x))
    return peaks

def grazing_amps(n_tap, iters=60):
    """Amplitudes such that each tap's free peak sits exactly on the wall, tuned tap by tap."""
    amps = np.zeros((1, n_tap))
    for j in range(n_tap):
        lo, hi = 0.5, 2.0
        for _ in range(iters):
            mid = 0.5*(lo + hi); a = amps.copy(); a[0, j] = mid
            if free_peaks(a, n_tap)[0, j] < W: lo = mid
            else: hi = mid
        amps[0, j] = 0.5*(lo + hi)
    return amps[0]
