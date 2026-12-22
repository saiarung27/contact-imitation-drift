"""Close contacts on OPPOSITE walls (a mass rattling in a channel), the case where an impact pushes the learner
TOWARD the next contact. close_coupling.py measured, in its one-wall setup, that an overshoot made the next tap a miss
(the next margin shifted by a negative multiple of the deviation there).
Here walls sit at x = +W and x = -W and taps alternate direction, so an overshoot on one wall may
throw the learner harder at the other in this setup; that is measured, not assumed. Same exact event integrator: each control step uses S.physics on whichever half the mass is
in, mirrored for the left wall (valid because the mass cannot cross the channel within one 0.05 s step).
"""
import numpy as np, json, sys
import exact_sim as S

def physics2(x, v, u, E):
    right = x >= 0
    xr, vr, ir = S.physics(x, v, u, E)
    xl, vl, il = S.physics(-x, -v, -u, E)
    return np.where(right, xr, -xl), np.where(right, vr, -vl), np.where(right, ir, il)

def signs(n_tap): return np.array([1.0 if j % 2 == 0 else -1.0 for j in range(n_tap)])

def free_extremes(amps, n_tap):
    """Free (no walls) extreme of each tap in its own direction, exact vertex tracking."""
    n = amps.shape[0]; x = np.zeros(n); v = np.zeros(n); h = S.DT/S.SUB; sg = signs(n_tap)
    ext = np.full((n, n_tap), -np.inf)
    for step in range(S.horizon(n_tap)):
        t = step*S.DT; u = S.expert_action(x, v, step, amps)
        j = int((t - S.T0)//S.TAP_D); j = min(max(j, 0), n_tap - 1); s = sg[j]
        for _ in range(S.SUB):
            acc = S.KP*(u - x) - S.KD*v
            with np.errstate(divide='ignore', invalid='ignore'):
                sv = np.where(acc*s < 0, -v/acc, -1.0)
            inside = (sv > 0) & (sv < h)
            xv = np.where(inside, s*(x + v*sv + 0.5*acc*sv*sv), -np.inf)
            x = x + v*h + 0.5*acc*h*h; v = v + acc*h
            ext[:, j] = np.maximum(ext[:, j], np.maximum(xv, s*x))
    return ext

def grazing_amps2(n_tap, iters=70):
    amps = np.zeros((1, n_tap)); sg = signs(n_tap)
    for j in range(n_tap):
        lo, hi = 0.3, 8.0
        for _ in range(iters):
            mid = 0.5*(lo + hi); a = amps.copy(); a[0, j] = sg[j]*mid
            if free_extremes(a, n_tap)[0, j] < S.W: lo = mid
            else: hi = mid
        amps[0, j] = sg[j]*0.5*(lo + hi)
    return amps[0]

def traj(amps, E, T, eps=0.0, rng=None):
    n = amps.shape[0]; x = np.zeros(n); v = np.zeros(n); X = []; I = []
    for step in range(T):
        u = S.expert_action(x, v, step, amps)
        if eps: u = u + eps*rng.standard_normal(n)
        x, v, imp = physics2(x, v, u, E); X.append(x.copy()); I.append(imp)
    return np.array(X), np.array(I)

def per_tap_dev(Xl, Xe, n_tap):
    out = []
    for j in range(n_tap):
        a = int((S.T0 + j*S.TAP_D)/S.DT); b = int((S.T0 + (j+1)*S.TAP_D)/S.DT) + 1
        out.append(np.abs(Xl[a:b] - Xe[a:b]).max(0))
    return np.array(out)

if __name__ == "__main__":
    eps_list = [1e-4, 1e-5, 1e-6, 1e-7, 1e-8]; N = 5; out = {}
    for E in (0.0, 0.5):
        for tap_d in (4.0, 1.0, 0.5):
            S.TAP_D = tap_d; g = grazing_amps2(N); T = S.horizon(N)
            for label, spread, R in (("graze", 0.0, 300), ("spread2pct", 0.02, 4000)):
                rng0 = np.random.default_rng(3)
                amps = g[None, :]*(1 + spread*rng0.uniform(-1, 1, (R, N))) if spread else np.repeat(g[None, :], R, 0)
                Xe, Ie = traj(amps, E, T)
                res = {}
                for eps in eps_list:
                    Xl, Il = traj(amps, E, T, eps, np.random.default_rng(11))
                    d = per_tap_dev(Xl, Xe, N); res[eps] = d
                le = np.log10(eps_list)
                amax = [np.polyfit(le, np.log10([res[e][j].max() for e in eps_list]), 1)[0] for j in range(N)]
                amean = [np.polyfit(le, np.log10([res[e][j].mean() for e in eps_list]), 1)[0] for j in range(N)]
                key = f"{label}_E{E}_tapd{tap_d}"
                out[key] = dict(amps=g.tolist(), alpha_max=amax, alpha_mean=amean,
                                max_over_eps={str(e): (res[e].max(1)/e).tolist() for e in eps_list},
                                mean_over_eps={str(e): (res[e].mean(1)/e).tolist() for e in eps_list})
                print(f"{label} E={E} spacing {tap_d}s amps {np.round(g,3)}")
                print("   exponent of max dev per tap :", " ".join(f"{a:.3f}" for a in amax))
                print("   exponent of mean dev per tap:", " ".join(f"{a:.3f}" for a in amean))
                for e in eps_list:
                    print(f"   eps={e:.0e} max/eps:", " ".join(f"{v:10.1f}" for v in res[e].max(1)/e), "| mean/eps:", " ".join(f"{v:7.2f}" for v in res[e].mean(1)/e))
                sys.stdout.flush()
    json.dump(out, open("two_walls.json", "w"), indent=1)
