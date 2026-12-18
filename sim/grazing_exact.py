"""Exact-event version of the hard wall (scalar). Within each physics substep
the acceleration is held constant, so position is an exact parabola and the
wall crossing time is solved exactly; velocity is reflected (v -> -E v) at the
crossing and the rest of the substep continues. This removes the time-grid
artifact, so the grazing law can be measured down to tiny perturbations.

Measures: perturb one action by delta at step t_p, record the largest later
|dv| and |dx|. Fits the log-log slope of |dv| against delta.
Prediction (grazing-impact theory, Nordmark 1991): slope 1/2 at zero margin,
slope 1 when the nominal trajectory clearly hits or clearly misses."""
import math, json
import contact_bc as C

def step_exact(x, v, a, sub=C.SUB):
    h = C.DT/sub
    for _ in range(sub):
        acc = C.KP*(a - x) - C.KD*v
        rem = h
        while rem > 0:
            xn = x + v*rem + 0.5*acc*rem*rem
            if xn <= C.W or (x >= C.W and v <= 0):
                vn = v + acc*rem; x, v = xn, vn; rem = 0; break
            # solve x + v s + 0.5 acc s^2 = W for smallest s in (0, rem]
            A2, B, Cc = 0.5*acc, v, x - C.W
            if abs(A2) < 1e-15:
                s = -Cc/B
            else:
                disc = max(B*B - 4*A2*Cc, 0.0)
                r1 = (-B - math.sqrt(disc))/(2*A2); r2 = (-B + math.sqrt(disc))/(2*A2)
                cands = [r for r in (r1, r2) if 1e-14 < r <= rem + 1e-15]
                s = min(cands) if cands else rem
            vh = v + acc*s
            x, v = C.W, -C.E*vh if vh > 0 else vh
            rem -= s
            if rem < 1e-14: break
    return x, v

def traj(amp, t_p=None, d=0.0, steps=110):
    C.AMP = amp
    x, v = 0.0, 0.0; acts = []
    for t in range(steps):
        a = C.expert(x, v, t) if t_p is None else None
        acts.append(a); x, v = step_exact(x, v, a)
    return acts

def run(amp, t_p, deltas, steps=110):
    C.AMP = amp
    x, v = 0.0, 0.0; acts = []; xs = []
    for t in range(steps):
        a = float(C.expert(x, v, t)); acts.append(a); x, v = step_exact(x, v, a); xs.append(x)
    margin = max(xs) - C.W  # <=0 means nominal touches/clips the wall (positions are clamped at W)
    out = {}
    for d in deltas:
        best = (0.0, 0.0)
        for sg in (1, -1):
            xa, va, xb, vb = 0.0, 0.0, 0.0, 0.0; mdx = mdv = 0.0
            for t in range(steps):
                xa, va = step_exact(xa, va, acts[t])
                xb, vb = step_exact(xb, vb, acts[t] + (sg*d if t == t_p else 0.0))
                if t >= t_p: mdx = max(mdx, abs(xb-xa)); mdv = max(mdv, abs(vb-va))
            best = (max(best[0], mdx), max(best[1], mdv))
        out[d] = best
    return out

def slope(pts):
    xs = [math.log10(d) for d, _ in pts]; ys = [math.log10(max(y, 1e-300)) for _, y in pts]
    n = len(xs); mx = sum(xs)/n; my = sum(ys)/n
    return sum((a-mx)*(b-my) for a, b in zip(xs, ys))/sum((a-mx)**2 for a in xs)

if __name__ == "__main__":
    deltas = [10**(-e) for e in (3, 4, 5, 6, 7, 8)]
    # Find the grazing amplitude with the wall removed: nominal free peak == W.
    def free_peak(amp):
        C.AMP = amp; x, v = 0.0, 0.0; m = -1e9
        for t in range(110):
            a = float(C.expert(x, v, t)); h = C.DT/C.SUB
            for _ in range(C.SUB):
                acc = C.KP*(a-x) - C.KD*v
                if acc < 0 and 0 < -v/acc < h:  # parabola vertex inside this substep
                    s_ = -v/acc; m = max(m, x + v*s_ + 0.5*acc*s_*s_)
                x = x + v*h + 0.5*acc*h*h; v = v + acc*h
                m = max(m, x)
        return m
    lo, hi = 0.8, 1.2
    for _ in range(60):
        mid = 0.5*(lo+hi)
        if free_peak(mid) < C.W: lo = mid
        else: hi = mid
    graze = 0.5*(lo+hi)
    rep = {"graze_amp": graze, "cases": {}}
    import sys
    C.E = float(sys.argv[1]) if len(sys.argv) > 1 else C.E
    rep["restitution"] = C.E
    for label, amp in (("clear_miss", graze*0.97), ("graze", graze), ("graze_plus_1e-6", graze*(1+1e-6)), ("clear_hit", C.W + 0.15)):
        r = run(amp, 60, deltas)
        rep["cases"][label] = {"dv_slope": slope([(d, r[d][1]) for d in deltas]),
                               "dx_slope": slope([(d, r[d][0]) for d in deltas]),
                               "dv": {f"{d:.0e}": r[d][1] for d in deltas},
                               "dx": {f"{d:.0e}": r[d][0] for d in deltas}}
    print(json.dumps(rep, indent=1))
