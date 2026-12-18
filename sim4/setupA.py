"""Experiment A geometry: chamfered hole (as sim3/peg2d.py) with the rigid peg, lateral taps while descending."""
import os, sys, numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'sim3'))  # repo copy: was an absolute working path
import peg2d as P2
import rigidpeg as R

def walls():
    N, d = P2.walls()
    return R.Walls(N*np.linalg.norm([1, np.tan(P2.BETA)]), d*np.linalg.norm([1, np.tan(P2.BETA)]))

def ref(k, amps, p, v):
    return P2.expert_action(p, v, k, amps)

def horizon(n_tap): return P2.horizon(n_tap)

def free_violation(amps, n_tap, wall_of_tap):
    """Walls removed, theta stays 0, so corner = p + r_k exactly; max over corners and the tap window of n.c - d."""
    W = walls(); N, d = W.N, W.d; n = amps.shape[0]; h = R.DT/R.SUB
    shift = (R.RB @ N.T).max(0)                                  # max_k n_i . r_k per wall
    p = np.zeros((n, 2)); v = np.zeros((n, 2)); out = np.full((n, n_tap), -np.inf)
    for k in range(horizon(n_tap)):
        t = k*R.DT; u = ref(k, amps, p, v)
        j = int((t - P2.T0)//P2.TAP_D); j = min(max(j, 0), n_tap - 1); i = wall_of_tap[j]; Nw = N[i]; dw = d[i] - shift[i]
        for _ in range(R.SUB):
            acc = (R.KP*(u - p) - R.KD*v)/R.MASS
            g0 = p @ Nw - dw; g1 = v @ Nw; g2 = 0.5*(acc @ Nw)
            with np.errstate(divide='ignore', invalid='ignore'):
                sv = np.where(g2 < 0, -g1/(2*g2), -1.0)
            gv = np.where((sv > 0) & (sv < h), g0 + g1*sv + g2*sv*sv, -np.inf)
            p = p + v*h + 0.5*acc*h*h; v = v + acc*h
            out[:, j] = np.maximum(out[:, j], np.maximum(gv, p @ Nw - dw))
    return out

def grazing_amps(n_tap, wall_of_tap, iters=70):
    sgn = np.array([1.0 if w == 0 else -1.0 for w in wall_of_tap]); g = np.zeros(n_tap)
    for j in range(n_tap):
        lo, hi = 0.2, 8.0
        for _ in range(iters):
            mid = 0.5*(lo + hi); a = g.copy(); a[j] = sgn[j]*mid
            viol = free_violation(a[None, :], n_tap, wall_of_tap)[0, j]
            if viol > 0: hi = mid
            else: lo = mid
        g[j] = sgn[j]*lo
    return g
