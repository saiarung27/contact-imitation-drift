"""2D chamfered-hole close-contact measurements. Proposition 3b is a one-step statement about the learner's own margin and does not predict these outcomes; they are observations about this setup. Taps toward the walls while descending; expert tuned to graze exactly.
Patterns: 'both' (alternate right/left) and 'one' (always the right wall).
Spacings 0.5, 1.0 and 4.0 s; restitution E = 0 and 0.5. Gaussian action noise eps (both axes, every step).
Per tap: sup of |p_l - p_e| over the tap window; exponent of the max over seeds fitted over eps = 1e-4..1e-8.
Average case: same with tap amplitudes spread +-2% (the margins), mean deviation exponent.
Also records each tuned tap's free violation and whether the expert's wall run equals its free run.
"""
import numpy as np, json, sys, time
import peg2d as G
EPS = [1e-4, 1e-5, 1e-6, 1e-7, 1e-8]; NT = 5
def per_tap(P, Pe):
    out = []
    for j in range(NT):
        a = int((G.T0 + j*G.TAP_D)/G.DT); b = int((G.T0 + (j+1)*G.TAP_D)/G.DT) + 1
        out.append(np.linalg.norm(P[a:b] - Pe[a:b], axis=2).max(0))
    return np.array(out)
out = {}
for pattern in ("both", "one"):
    wot = [j % 2 for j in range(NT)] if pattern == "both" else [0]*NT
    for E in (0.0, 0.5):
        for tap_d in (0.5, 1.0, 4.0):
            t0 = time.time()
            G.TAP_D = tap_d; g = G.grazing_amps(NT, wot); T = G.horizon(NT)
            viol = G.free_violation(g[None, :], NT, wot)[0]
            Pe1, Ie1 = G.traj(g[None, :], E, T); Pf1, _ = G.traj(g[None, :], E, T, use_walls=False)
            rec = dict(amps=g.tolist(), free_violation=viol.tolist(), expert_vs_free=float(np.abs(Pe1 - Pf1).max()))
            for label, spread, R in (("graze", 0.0, 300), ("spread2pct", 0.02, 2000)):
                rng0 = np.random.default_rng(3)
                amps = g[None, :]*(1 + spread*rng0.uniform(-1, 1, (R, NT))) if spread else np.repeat(g[None, :], R, 0)
                Pe, _ = G.traj(amps, E, T)
                res = {e: per_tap(G.traj(amps, E, T, e, np.random.default_rng(11))[0], Pe) for e in EPS}
                le = np.log10(EPS)
                amax = [float(np.polyfit(le, np.log10([res[e][j].max() for e in EPS]), 1)[0]) for j in range(NT)]
                amean = [float(np.polyfit(le, np.log10([res[e][j].mean() for e in EPS]), 1)[0]) for j in range(NT)]
                rec[label] = dict(alpha_max=amax, alpha_mean=amean,
                                  max_over_eps={str(e): (res[e].max(1)/e).tolist() for e in EPS},
                                  mean_over_eps={str(e): (res[e].mean(1)/e).tolist() for e in EPS})
            out[f"{pattern}_E{E}_tapd{tap_d}"] = rec
            print(f"{pattern} walls, E={E}, spacing {tap_d}s  (amps {np.round(g,3)}, max free violation {np.abs(viol).max():.1e}, expert vs free {rec['expert_vs_free']:.1e}, {time.time()-t0:.0f}s)")
            print("   exact grazes: exponent of max dev per tap :", " ".join(f"{a:.3f}" for a in rec['graze']['alpha_max']))
            print("   exact grazes: max dev/eps at eps=1e-8     :", " ".join(f"{v:.3g}" for v in rec['graze']['max_over_eps']['1e-08']))
            print("   +-2% margins: exponent of mean dev per tap:", " ".join(f"{a:.3f}" for a in rec['spread2pct']['alpha_mean']))
            print("   +-2% margins: mean dev/eps at 1e-4 / 1e-8 :", " ".join(f"{v:.2f}" for v in rec['spread2pct']['mean_over_eps']['0.0001']), "/",
                  " ".join(f"{v:.2f}" for v in rec['spread2pct']['mean_over_eps']['1e-08']))
            sys.stdout.flush()
            json.dump(out, open("peg2d_close.json", "w"), indent=1)
