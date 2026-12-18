"""Friction counterpart of margin_map.py: does Coulomb stick-slip give a square-root jump like impacts?
1D block, mass 1, Coulomb friction mu*g = 1, exact piecewise-constant integration with velocity-zero events.
Expert: PD tracking of a reference plus a feedforward force pulse whose peak is (1 + m) * mu*g, so m = 0 is the
exact onset of slip (the stick-slip analogue of grazing). After slipping, the block decelerates and re-sticks,
which passes through v = 0 with nonzero and near-zero deceleration depending on m.
Learner: same policy plus action error uniform in [-eps, eps] each step. Metric: sup over time of |x_l - x_e|.
Prints peak over margins of (max over seeds of the deviation) / eps for each eps. Constant across eps means
Lipschitz (no square-root effect); growth by about x3.16 per decade would mean square root.
"""
import numpy as np, json, sys
DT, SUB, MU, T = 0.05, 20, 1.0, 120
KP, KD = 2.0, 3.0
def step_block(x, v, u, h):
    """Exact Coulomb block over time h with constant force u (vectorised)."""
    rem = np.full_like(x, h)
    for _ in range(4):
        moving = v != 0
        a = np.where(moving, u - MU*np.sign(v), 0.0)
        # stuck blocks: slip if |u| > MU
        slip = (~moving) & (np.abs(u) > MU)
        a = np.where(slip, u - MU*np.sign(u), a)
        # time to v = 0 for moving blocks decelerating
        with np.errstate(divide='ignore', invalid='ignore'):
            tz = np.where(moving & (a*v < 0), -v/a, np.inf)
        hit = tz < rem
        dt_ = np.where(hit, tz, rem)
        x = x + v*dt_ + 0.5*a*dt_*dt_
        v = np.where(hit, 0.0, v + a*dt_)
        rem = rem - dt_
        if not np.any(rem > 1e-15): break
    return x, v
def pulse(t):
    return np.where((t > 1.0) & (t < 2.0), np.sin(np.pi*(t-1.0))**2, 0.0)
def run(m, eps, R, rng, err=True):
    x = np.zeros(R); v = np.zeros(R); xs = []
    for k in range(T):
        t = k*DT
        u = (1+m)*MU*pulse(t)*1.0 + KP*(0.0 - x)*0.2 - KD*v*0.2
        if err: u = u + rng.uniform(-eps, eps, R)
        for _ in range(SUB):
            x, v = step_block(x, v, np.broadcast_to(u, x.shape).copy(), DT/SUB)
        xs.append(x.copy())
    return np.array(xs)
if __name__ == "__main__":
    rng = np.random.default_rng(0)
    ms = np.concatenate([-np.logspace(-1, -7, 25), np.logspace(-7, -1, 25)])
    out = {}
    for eps in (1e-3, 1e-4, 1e-5):
        peak = 0.0; peak_m = None; means = []
        for m in ms:
            xe = run(m, eps, 1, rng, err=False)
            xl = run(m, eps, 200, rng, err=True)
            dev = np.max(np.abs(xl - xe), axis=0)
            r = dev.max()/eps; means.append(dev.mean()/eps)
            if r > peak: peak, peak_m = r, m
        out[str(eps)] = dict(peak_max_over_eps=peak, at_margin=peak_m, mean_over_eps_range=[min(means), max(means)])
        print(f"eps={eps:.0e}: peak max dev/eps = {peak:8.3f} at m = {peak_m:+.1e};  mean dev/eps range {min(means):.3f}-{max(means):.3f}", flush=True)
    json.dump(out, open(sys.argv[1] if len(sys.argv) > 1 else "friction_map.json", "w"), indent=1)
