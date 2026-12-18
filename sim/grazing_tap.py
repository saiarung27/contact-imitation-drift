"""Grazing test with a 'tap' reference: the expert moves toward the wall and
straight back, so the nominal path has a genuine turning point (parabola
vertex). Amplitude is tuned so that turning point sits exactly at the wall.
Exact-event hard wall from grazing_exact.py. Prediction from grazing-impact
theory: |dv| ~ delta^(1/2) at zero margin (non-Lipschitz), |dv| ~ delta when
the path clearly misses, and Lipschitz with a large constant ~ margin^(-1/2)
when it clearly hits."""
import math, json, sys
import numpy as np
import contact_bc as C, grazing_exact as G

def tap_ref(t):
    t = np.asarray(t, dtype=float)
    u = np.clip((t - 2.0)/4.0, 0, 1)
    r = C.AMP*np.sin(np.pi*u)**2
    dr = np.where((u > 0) & (u < 1), C.AMP*np.pi*np.sin(2*np.pi*u)/4.0, 0.0)
    return r, dr
C.ref = tap_ref
STEPS = 140

def free_peak(amp):
    C.AMP = amp; x, v = 0.0, 0.0; m = -1e9; h = C.DT/C.SUB
    for t in range(STEPS):
        a = float(C.expert(x, v, t))
        for _ in range(C.SUB):
            acc = C.KP*(a-x) - C.KD*v
            if acc < 0 and 0 < -v/acc < h:
                s = -v/acc; m = max(m, x + v*s + 0.5*acc*s*s)
            x = x + v*h + 0.5*acc*h*h; v = v + acc*h; m = max(m, x)
    return m

def peak_step(amp):
    C.AMP = amp; x, v = 0.0, 0.0; best = (-1e9, 0)
    for t in range(STEPS):
        a = float(C.expert(x, v, t)); x, v = G.step_exact(x, v, a); best = max(best, (x, t))
    return best[1]

def sens(amp, t_p, deltas, t_after):
    C.AMP = amp; x, v = 0.0, 0.0; acts = []
    for t in range(STEPS):
        a = float(C.expert(x, v, t)); acts.append(a); x, v = G.step_exact(x, v, a)
    out = {}
    for d in deltas:
        mdv = mdx = 0.0
        for sg in (1, -1):
            xa = va = xb = vb = 0.0
            for t in range(STEPS):
                xa, va = G.step_exact(xa, va, acts[t])
                xb, vb = G.step_exact(xb, vb, acts[t] + (sg*d if t == t_p else 0.0))
                if t >= t_after: mdx = max(mdx, abs(xb-xa)); mdv = max(mdv, abs(vb-va))
        out[d] = (mdx, mdv)
    return out

if __name__ == "__main__":
    C.E = float(sys.argv[1]) if len(sys.argv) > 1 else 0.5
    lo, hi = 0.8, 1.6
    for _ in range(80):
        mid = 0.5*(lo+hi)
        if free_peak(mid) < C.W: lo = mid
        else: hi = mid
    graze = hi
    deltas = [10**(-e) for e in range(2, 10)]
    rep = {"E": C.E, "graze_amp": graze, "free_peak_minus_W": free_peak(graze) - C.W, "cases": {}}
    for label, amp in (("miss_1pct", graze*0.99), ("graze", graze), ("hit_1e-4", graze*(1+1e-4)), ("hit_1pct", graze*1.01)):
        pk = peak_step(graze*0.999)
        r = sens(amp, pk - 3, deltas, pk + 3)
        rep.setdefault("peak_step", pk)
        tail = [d for d in deltas if d <= 1e-5]
        rep["cases"][label] = {"dv_slope_small_delta": G.slope([(d, r[d][1]) for d in tail]),
                               "dv_over_delta": {f"{d:.0e}": r[d][1]/d for d in deltas},
                               "dx_over_delta": {f"{d:.0e}": r[d][0]/d for d in deltas}}
    print(json.dumps(rep, indent=1))
