"""Controlled-error experiments on the exact-contact simulator.

Learner model: at each replanning step the learner outputs the expert's next
k actions (computed by rolling the expert forward from the current state in
the true contact model) plus i.i.d. Gaussian error of size eps per action.
This isolates what the dynamics do to a given policy error, which is the
object the compounding-error theorems bound. It is not a trained network.

Deviation metric per episode: D = max_t |v_learner(t) - v_expert(t)| over the
whole horizon (velocity is where contact discontinuities show), and the same
for position. Reported as D/eps statistics across episodes.
"""
import numpy as np, json, sys, time
import exact_sim as S

def expert_traj(amps, E, x0, v0, n_steps):
    x, v = x0.copy(), v0.copy(); X = [x]; V = [v]; imp = []
    for t in range(n_steps):
        u = S.expert_action(x, v, t, amps); x, v, im = S.physics(x, v, u, E)
        X.append(x); V.append(v); imp.append(im)
    return np.array(X), np.array(V), np.array(imp)

def learner_traj(amps, E, x0, v0, n_steps, k, eps, rng, event_replan=False):
    n = len(x0); x, v = x0.copy(), v0.copy(); X = [x]; V = [v]
    plan = np.zeros((n, k)); pos = np.full(n, k)   # pos = index into current plan; k means replan
    IMP = []
    for t in range(n_steps):
        need = pos >= k
        if need.any():
            idx = np.where(need)[0]
            xp, vp = x[idx].copy(), v[idx].copy(); a_sub = amps[idx]
            for j in range(k):
                u = S.expert_action(xp, vp, t + j, a_sub); plan[idx, j] = u
                xp, vp, _ = S.physics(xp, vp, u, E)
            plan[idx] += eps*rng.standard_normal((len(idx), k))
            pos[idx] = 0
        u = plan[np.arange(n), pos]
        x, v, im = S.physics(x, v, u, E)
        pos = pos + 1
        if event_replan:
            pos[im] = k
        X.append(x); V.append(v); IMP.append(im)
    learner_traj.last_impacts = np.array(IMP)
    return np.array(X), np.array(V)

def robust_dv(Vl, Ve, Il, Ie, pad=1):
    """Max |dv| over time, skipping steps within `pad` steps of an impact in either trajectory.
    Between the two impacts, when one trajectory has bounced and the other has not, the
    equal-time velocity difference is about (1+E) times the impact speed. That size is
    approximate, and after both trajectories have impacted the term is gone. It is
    arbitrarily small for a small impact speed. This mask removes that timing artifact."""
    imp = np.zeros((Vl.shape[0], Vl.shape[1]), bool)
    imp[1:] = Il | Ie
    m = imp.copy()
    for d in range(1, pad + 1):
        m[d:] |= imp[:-d]; m[:-d] |= imp[d:]
    dv = np.abs(Vl - Ve); dv[m] = 0.0
    return dv.max(0)

def stats(D, eps):
    r = D/eps
    q = lambda p: float(np.quantile(r, p))
    return {"mean": float(r.mean()), "p50": q(0.5), "p90": q(0.9), "p99": q(0.99), "p999": q(0.999), "max": float(r.max())}

def tail_exponent(r, lo_q=0.9, hi_q=0.999):
    """Log-log slope of the survival function P(R > y) between two quantiles (Pareto index estimate)."""
    r = np.sort(r); n = len(r)
    ys = np.quantile(r, np.linspace(lo_q, hi_q, 12)); sf = [(r > y).mean() for y in ys]
    lx, ly = np.log(ys), np.log(np.maximum(sf, 1.0/n))
    return float(-np.polyfit(lx, ly, 1)[0])

def margins_amps(n, n_tap, graze, sigma, rng, grazing_mask=None, miss_scale=0.9):
    amps = np.tile(graze, (n, 1))
    jit = 1 + sigma*rng.uniform(-1, 1, (n, n_tap))
    if grazing_mask is None: grazing_mask = np.ones(n_tap, bool)
    amps = np.where(grazing_mask[None, :], amps*jit, amps*miss_scale)
    return amps

def e1(n=20000, sigma=0.02):
    """Deviation vs eps, grazing-distributed margins vs clear miss; k in {1, 10}; E in {0, 0.5}."""
    graze = S.grazing_amps(1); out = {}
    for E in (0.0, 0.5):
        for regime in ("margins_pm2pct", "clear_miss"):
            rng = np.random.default_rng(7)
            amps = margins_amps(n, 1, graze, sigma, rng) if regime == "margins_pm2pct" else np.tile(graze*0.9, (n, 1))
            T = S.horizon(1); x0 = np.zeros(n); v0 = np.zeros(n)
            Xe, Ve, Ie = expert_traj(amps, E, x0, v0, T)
            for k in (1, 10):
                for eps in (1e-2, 1e-3, 1e-4, 1e-5):
                    Xl, Vl = learner_traj(amps, E, x0, v0, T, k, eps, np.random.default_rng(11))
                    Il = learner_traj.last_impacts
                    Dv = np.abs(Vl - Ve).max(0); Dx = np.abs(Xl - Xe).max(0)
                    Dvr = robust_dv(Vl, Ve, Il, Ie)
                    key = f"E{E}_{regime}_k{k}_eps{eps:.0e}"
                    out[key] = {"dv_equal_time": stats(Dv, eps), "dv_robust": stats(Dvr, eps), "dx": stats(Dx, eps),
                                "dx_tail_index": tail_exponent(Dx/eps), "dvr_tail_index": tail_exponent(Dvr/eps)}
                    f = lambda d: json.dumps({kk: round(vv, 2) for kk, vv in d.items()})
                    print(key, "dx", f(out[key]["dx"]), "tail", round(out[key]["dx_tail_index"], 2), "| dv_robust", f(out[key]["dv_robust"]), flush=True)
    return out

def _metrics(Xl, Vl, Xe, Ve, Ie, eps):
    Il = learner_traj.last_impacts
    Dx = np.abs(Xl - Xe).max(0); Dv = robust_dv(Vl, Ve, Il, Ie)
    return {"dx": stats(Dx, eps), "dv_robust": stats(Dv, eps), "dx_end": stats(np.abs(Xl[-1]-Xe[-1]), eps)}

def _fmt(d):
    return " ".join(f"{kk}={vv:.2f}" for kk, vv in d.items())

def e2(n=4000, sigma=2e-6, eps=1e-5):
    """Four taps; N_g of them sit inside the grazing window (|margin| <= sigma), the rest clear misses.
    Tests whether deviation adds or multiplies across contact events. k in {1, 10}."""
    graze = S.grazing_amps(4); out = {}; T = S.horizon(4)
    for E in (0.0, 0.5):
        for ng in range(5):
            mask = np.array([j < ng for j in range(4)])
            amps = margins_amps(n, 4, graze, sigma, np.random.default_rng(13), mask)
            x0 = np.zeros(n); v0 = np.zeros(n)
            Xe, Ve, Ie = expert_traj(amps, E, x0, v0, T)
            for k in (1, 10):
                Xl, Vl = learner_traj(amps, E, x0, v0, T, k, eps, np.random.default_rng(17))
                key = f"E{E}_Ng{ng}_k{k}"; out[key] = _metrics(Xl, Vl, Xe, Ve, Ie, eps)
                print(key, "| dx", _fmt(out[key]["dx"]), "| dv", _fmt(out[key]["dv_robust"]), flush=True)
    return out

def e3(n=4000, eps=1e-5):
    """Fixed-length chunks vs chunks that restart right after an impact, in two margin regimes."""
    graze = S.grazing_amps(1); out = {}; T = S.horizon(1)
    for regime, sigma in (("window", 2e-6), ("pm2pct", 0.02)):
        for E in (0.0, 0.5):
            amps = margins_amps(n, 1, graze, sigma, np.random.default_rng(19))
            x0 = np.zeros(n); v0 = np.zeros(n)
            Xe, Ve, Ie = expert_traj(amps, E, x0, v0, T)
            for k in (1, 5, 10, 20):
                for ev in ((False,) if k == 1 else (False, True)):
                    Xl, Vl = learner_traj(amps, E, x0, v0, T, k, eps, np.random.default_rng(23), event_replan=ev)
                    key = f"{regime}_E{E}_k{k}_{'event' if ev else 'fixed'}"; out[key] = _metrics(Xl, Vl, Xe, Ve, Ie, eps)
                    print(key, "| dx", _fmt(out[key]["dx"]), "| dv", _fmt(out[key]["dv_robust"]), flush=True)
    return out

if __name__ == "__main__":
    which = sys.argv[1]
    t = time.time()
    res = {"e1": e1, "e2": e2, "e3": e3}[which]()
    json.dump(res, open(f"{which}.json", "w"), indent=1)
    print("done in %.0fs" % (time.time() - t))
