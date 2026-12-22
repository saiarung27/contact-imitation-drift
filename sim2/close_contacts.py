"""Closely spaced contacts: does a physical task show exponent loss at fixed spacing? (Proposition 3 is conditional on its step inequalities and Proposition 1b needs K > 0 and 0 < rho < 1; neither by itself predicts this setup.)
Sequence of N taps, each tuned so the EXPERT grazes the wall exactly (the worst-case geometry). The tap
duration TAP_D sets the spacing between contacts. Closed-loop decay rate is about 5 per second (KP=40, KD=10),
so with TAP_D = 4 s the error from one graze is gone (factor ~e^-20) before the next, while with TAP_D = 0.5 s
only a factor ~e^-2.5 decays between grazes.
Learner: same policy plus Gaussian action noise eps per step (k = 1). For each tap we record the sup of
|x_l - x_e| over that tap's window, then fit the exponent alpha in max_dev ~ eps^alpha across eps.
Question: separated taps -> alpha ~ 1/2 for every tap; close taps -> does alpha fall with the tap
index, as the conditional iteration would give if its step inequalities held?
Second part: the same spacings with margins spread uniformly +-2% (the average case) -> mean dev/eps should
stay flat in eps for every tap.
"""
import numpy as np, json, sys
import exact_sim as S
from experiments import expert_traj, learner_traj

def grazing_amps(n_tap, iters=70, lo0=0.3, hi0=8.0):
    amps = np.zeros((1, n_tap))
    for j in range(n_tap):
        lo, hi = lo0, hi0
        for _ in range(iters):
            mid = 0.5*(lo + hi); a = amps.copy(); a[0, j] = mid
            if S.free_peaks(a, n_tap)[0, j] < S.W: lo = mid
            else: hi = mid
        amps[0, j] = 0.5*(lo + hi)
    return amps[0]

def per_tap_dev(Xl, Xe, n_tap):
    out = []
    for j in range(n_tap):
        a = int((S.T0 + j*S.TAP_D)/S.DT); b = int((S.T0 + (j+1)*S.TAP_D)/S.DT) + 1
        out.append(np.abs(Xl[a:b] - Xe[a:b]).max(0))
    return np.array(out)   # (n_tap, n_runs)

def run(tap_d, n_tap, E, eps_list, R, margin_spread=0.0, seed=0):
    S.TAP_D = tap_d
    g = grazing_amps(n_tap)
    T = S.horizon(n_tap); rng = np.random.default_rng(seed)
    if margin_spread > 0:
        amps = g[None, :]*(1 + margin_spread*rng.uniform(-1, 1, (R, n_tap)))
    else:
        amps = np.repeat(g[None, :], R, 0)
    x0 = np.zeros(R); v0 = np.zeros(R)
    Xe, Ve, Ie = expert_traj(amps, E, x0, v0, T)
    res = {}
    for eps in eps_list:
        Xl, Vl = learner_traj(amps, E, x0, v0, T, 1, eps, np.random.default_rng(seed + 1))
        d = per_tap_dev(Xl, Xe, n_tap)
        res[eps] = dict(max=d.max(1), mean=d.mean(1))
    return g, res

if __name__ == "__main__":
    eps_list = [1e-4, 1e-5, 1e-6, 1e-7]; N = 5; out = {}
    for E in (0.0, 0.5):
        for tap_d in (4.0, 1.0, 0.5):
            g, res = run(tap_d, N, E, eps_list, R=300)
            le = np.log10(eps_list)
            alpha_max = [np.polyfit(le, np.log10([res[e]['max'][j] for e in eps_list]), 1)[0] for j in range(N)]
            alpha_mean = [np.polyfit(le, np.log10([res[e]['mean'][j] for e in eps_list]), 1)[0] for j in range(N)]
            key = f"graze_E{E}_tapd{tap_d}"
            out[key] = dict(amps=g.tolist(), alpha_max=alpha_max, alpha_mean=alpha_mean,
                            max_over_eps={str(e): (res[e]['max']/e).tolist() for e in eps_list})
            print(f"exact grazes, E={E}, tap spacing {tap_d}s, amps {np.round(g,3)}")
            print("   fitted exponent of max dev per tap :", " ".join(f"{a:.3f}" for a in alpha_max))
            print("   fitted exponent of mean dev per tap:", " ".join(f"{a:.3f}" for a in alpha_mean))
            for e in eps_list:
                print(f"   eps={e:.0e} max dev per tap:", " ".join(f"{v:.2e}" for v in res[e]['max']))
            sys.stdout.flush()
            g2, res2 = run(tap_d, N, E, eps_list, R=4000, margin_spread=0.02, seed=7)
            out[f"spread_E{E}_tapd{tap_d}"] = dict(mean_over_eps={str(e): (res2[e]['mean']/e).tolist() for e in eps_list},
                                                  max_over_eps={str(e): (res2[e]['max']/e).tolist() for e in eps_list})
            print(f"   margins +-2%: mean dev/eps per tap:")
            for e in eps_list:
                print(f"     eps={e:.0e}:", " ".join(f"{v:7.2f}" for v in res2[e]['mean']/e), "  max/eps:", " ".join(f"{v:8.1f}" for v in res2[e]['max']/e))
            sys.stdout.flush()
    json.dump(out, open("close_contacts.json", "w"), indent=1)
