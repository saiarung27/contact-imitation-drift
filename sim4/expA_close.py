"""Experiment A: close contacts with a rigid tilting peg and Coulomb friction in the chamfered hole.
Same protocol as sim3/peg2d_close.py. Deviation = sqrt(|dp|^2 + (B dtheta)^2) (angle scaled by the peg half-length).
Patterns: 'both' (alternating walls) and 'one' (same wall). mu in {0, 0.3}, E in {0, 0.5}, spacing 0.5, 1.0, 4.0 s."""
import numpy as np, json, sys, time
import rigidpeg as R, setupA as S, peg2d as P2
EPS = [1e-4, 1e-5, 1e-6, 1e-7, 1e-8]; NT = 5; W = S.walls()
def per_tap(P, TH, Pe, THe):
    out = []
    d = np.sqrt(((P - Pe)**2).sum(2) + R.B**2*(TH - THe)**2)
    for j in range(NT):
        a = int((P2.T0 + j*P2.TAP_D)/R.DT); b = int((P2.T0 + (j+1)*P2.TAP_D)/R.DT) + 1
        out.append(d[a:b].max(0))
    return np.array(out)
out = {}
cfgs = [(pat, mu, E, td) for pat in ("both", "one") for mu in (0.0, 0.3) for E in (0.0, 0.5) for td in (0.5, 1.0, 4.0)]
if len(sys.argv) > 1: cfgs = [c for c in cfgs if c[0] == sys.argv[1]]
for pat, mu, E, td in cfgs:
    t0 = time.time(); P2.TAP_D = td
    wot = [j % 2 for j in range(NT)] if pat == "both" else [0]*NT
    g = S.grazing_amps(NT, wot); T = S.horizon(NT)
    viol = S.free_violation(g[None, :], NT, wot)[0]
    Pe1, THe1, Ie1 = R.traj(g[None, :], S.ref, W, E, mu, T); Pf1, THf1, _ = R.traj(g[None, :], S.ref, W, E, mu, T, use_walls=False)
    ef = np.sqrt(((Pe1 - Pf1)**2).sum(2) + R.B**2*(THe1 - THf1)**2)[:, 0]
    ef_tap = [float(ef[int((P2.T0 + j*td)/R.DT):int((P2.T0 + (j+1)*td)/R.DT) + 1].max()) for j in range(NT)]
    rec = dict(amps=g.tolist(), free_violation=viol.tolist(), expert_vs_free_per_tap=ef_tap,
               expert_max_tilt_deg=float(np.degrees(np.abs(THe1).max())))
    for label, spread, Rn in (("graze", 0.0, 200), ("spread2pct", 0.02, 1000)):
        A_ = g[None, :]*(1 + spread*np.random.default_rng(3).uniform(-1, 1, (Rn, NT))) if spread else np.repeat(g[None, :], Rn, 0)
        Pe, THe, _ = R.traj(A_, S.ref, W, E, mu, T)
        res = {}
        for e in EPS:
            Pl, THl, _ = R.traj(A_, S.ref, W, E, mu, T, e, np.random.default_rng(11))
            res[e] = per_tap(Pl, THl, Pe, THe)
        le = np.log10(EPS)
        rec[label] = dict(alpha_max=[float(np.polyfit(le, np.log10([res[e][j].max() for e in EPS]), 1)[0]) for j in range(NT)],
                          alpha_mean=[float(np.polyfit(le, np.log10([res[e][j].mean() for e in EPS]), 1)[0]) for j in range(NT)],
                          max_over_eps={str(e): (res[e].max(1)/e).tolist() for e in EPS},
                          mean_over_eps={str(e): (res[e].mean(1)/e).tolist() for e in EPS})
    out[f"{pat}_mu{mu}_E{E}_tapd{td}"] = rec
    print(f"{pat} walls, mu={mu}, E={E}, spacing {td}s ({time.time()-t0:.0f}s; max free violation {np.abs(viol).max():.0e}; expert tilt up to {rec['expert_max_tilt_deg']:.2f} deg)")
    print("   expert with walls minus free run, per tap:", " ".join(f"{x:.0e}" for x in ef_tap))
    print("   exact grazes: exponent of max dev per tap :", " ".join(f"{a:.3f}" for a in rec['graze']['alpha_max']))
    print("   +-2% margins: exponent of mean dev per tap:", " ".join(f"{a:.3f}" for a in rec['spread2pct']['alpha_mean']))
    print("   +-2% margins: mean dev/eps at 1e-4 / 1e-8 :", " ".join(f"{v:.2f}" for v in rec['spread2pct']['mean_over_eps']['0.0001']), "/",
          " ".join(f"{v:.2f}" for v in rec['spread2pct']['mean_over_eps']['1e-08']))
    print("   stats", R.STATS); sys.stdout.flush()
    json.dump(out, open(f"expA_close_{sys.argv[1] if len(sys.argv)>1 else 'all'}.json", "w"), indent=1)
