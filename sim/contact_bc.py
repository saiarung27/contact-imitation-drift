"""Toy study: behavior cloning with and without action chunking on a 1D mass
under three contact models. Question: does the action-chunking benefit that
holds for smooth, open-loop stable dynamics survive a contact boundary?

Systems (state s=(x,v), action a = position target for a low-level PD loop):
  S0 smooth   : acc = kp(a-x) - kd v
  S1 soft wall: S0 plus spring -kw(x-w) when x>w   (continuous piecewise affine)
  S2 hard wall: S0 plus impact reset at x=w, v -> -e v (discontinuous)

Expert tracks a reference that pushes past the wall and comes back, with
feedback. Learner: random-Fourier-feature ridge regression (a smooth learner).
Chunk length k: learner maps (x,v,t) -> next k actions, executed open loop.
All randomness is seeded. numpy only.
"""
import numpy as np, json, sys

DT, SUB, T = 0.05, 10, 200          # control step, physics substeps, horizon
KP, KD, KW, W, E = 40.0, 10.0, 400.0, 1.0, 0.5
AMP = W + 0.15   # reference peak; W+0.15 presses into the wall, W only grazes it

def ref(t):
    """Reference position r(t) and velocity: 0 -> W+0.15 (t in [2,4]) hold -> 0 (t in [6,8])."""
    def s(u):  # smoothstep 0..1
        u = np.clip(u, 0, 1); return u*u*(3-2*u)
    def ds(u):
        m = (u > 0) & (u < 1); return np.where(m, 6*u*(1-u), 0.0)
    A = AMP
    r = A*(s((t-2)/2) - s((t-6)/2))
    dr = A*(ds((t-2)/2) - ds((t-6)/2))/2
    return r, dr

def expert(x, v, step):
    t = step*DT
    r, dr = ref(t)
    return r + 0.8*(r - x) + 0.3*(dr - v)

def physics(x, v, a, system):
    h = DT/SUB
    for _ in range(SUB):
        acc = KP*(a - x) - KD*v
        if system == 1:
            acc = acc - KW*np.maximum(x - W, 0.0)
        v = v + h*acc
        x = x + h*v
        if system == 2:
            hit = x > W
            x = np.where(hit, W - (x - W)*E, x)
            v = np.where(hit & (v > 0), -E*v, v)
    return x, v

def feats(x, v, step, Om, b):
    Z = np.stack([x, v/3.0, step/T], axis=-1)
    return np.sqrt(2.0/Om.shape[1])*np.cos(Z@Om + b)

def demos(n, rng, system, k):
    """Expert rollouts; returns features-input arrays and k-step action targets."""
    x = rng.normal(0, 0.1, n); v = rng.normal(0, 0.1, n)
    X, V, S, A = [], [], [], []
    xs, vs, as_ = np.zeros((T+1, n)), np.zeros((T+1, n)), np.zeros((T, n))
    xs[0], vs[0] = x, v
    for t in range(T):
        a = expert(x, v, t); as_[t] = a
        x, v = physics(x, v, a, system); xs[t+1], vs[t+1] = x, v
    for t in range(T-k+1):
        X.append(xs[t]); V.append(vs[t]); S.append(np.full(n, t)); A.append(as_[t:t+k].T)
    return np.concatenate(X), np.concatenate(V), np.concatenate(S), np.concatenate(A), (xs, vs)

def fit(system, k, n_demo, rng, D=600, bw=6.0, lam=1e-4):
    X, V, S, A, _ = demos(n_demo, rng, system, k)
    Om = rng.normal(0, bw, (3, D)); b = rng.uniform(0, 2*np.pi, D)
    F = feats(X, V, S, Om, b)
    Wt = np.linalg.solve(F.T@F + lam*len(F)*np.eye(D), F.T@A)
    train_err = np.sqrt(np.mean((F@Wt - A)**2))
    return (Om, b, Wt), train_err

def rollout(policy, system, k, x0, v0):
    Om, b, Wt = policy
    x, v = x0.copy(), v0.copy()
    xs = np.zeros((T+1, len(x))); xs[0] = x
    t = 0; buf = None
    while t < T:
        if t % k == 0:
            kk = min(k, T - t)
            F = feats(x, v, np.full(len(x), t if t <= T-k else T-k), Om, b)
            buf = F@Wt  # (n, k)
        a = buf[:, t % k]
        x, v = physics(x, v, a, system); t += 1; xs[t] = x
    return xs

def expert_rollout(system, x0, v0):
    x, v = x0.copy(), v0.copy(); xs = np.zeros((T+1, len(x))); xs[0] = x
    for t in range(T):
        x, v = physics(x, v, expert(x, v, t), system); xs[t+1] = x
    return xs

def open_loop_gain(system, rng, n=400, delta=1e-3):
    """Perturb one action of the expert's open-loop action sequence and
    measure |dx_t|/delta afterwards. Max over t, median and 95th pct over starts."""
    x0 = rng.normal(0, 0.1, n); v0 = rng.normal(0, 0.1, n)
    x, v = x0.copy(), v0.copy(); acts = []
    for t in range(T):
        a = expert(x, v, t); acts.append(a); x, v = physics(x, v, a, system)
    out = {}
    for t_p in (40, 60, 80, 120, 140):
        xa, va = x0.copy(), v0.copy(); xb, vb = x0.copy(), v0.copy(); g = np.zeros(n)
        for t in range(T):
            a = acts[t]
            xa, va = physics(xa, va, a, system)
            xb, vb = physics(xb, vb, a + (delta if t == t_p else 0.0), system)
            if t >= t_p: g = np.maximum(g, np.abs(xb - xa)/delta)
        out[t_p] = (float(np.median(g)), float(np.percentile(g, 95)), float(g.max()))
    return out

if __name__ == "__main__":
    seeds = int(sys.argv[1]) if len(sys.argv) > 1 else 5
    res = {"open_loop_gain": {}, "bc": {}}
    names = {0: "smooth", 1: "soft_wall", 2: "hard_wall"}
    for sysid in (0, 1, 2):
        res["open_loop_gain"][names[sysid]] = open_loop_gain(sysid, np.random.default_rng(0))
    for sysid in (0, 1, 2):
        for k in (1, 2, 5, 10, 20):
            rows = []
            for sd in range(seeds):
                rng = np.random.default_rng(1000 + sd)
                pol, tr = fit(sysid, k, 20, rng)
                x0 = rng.normal(0, 0.1, 200); v0 = rng.normal(0, 0.1, 200)
                xe = expert_rollout(sysid, x0, v0); xl = rollout(pol, sysid, k, x0, v0)
                err = np.abs(xl - xe)
                rows.append(dict(train_rmse=tr,
                                 mean_max_dev=float(err.max(0).mean()),
                                 p95_max_dev=float(np.percentile(err.max(0), 95)),
                                 dev_by_t={str(t): float(err[t].mean()) for t in (25, 50, 100, 150, 200)}))
            agg = {key: float(np.mean([r[key] for r in rows])) for key in ("train_rmse", "mean_max_dev", "p95_max_dev")}
            agg["dev_by_t"] = {t: float(np.mean([r["dev_by_t"][t] for r in rows])) for t in rows[0]["dev_by_t"]}
            agg["amplification"] = agg["mean_max_dev"]/agg["train_rmse"]
            res["bc"][f"{names[sysid]}_k{k}"] = agg
    print(json.dumps(res, indent=1))
