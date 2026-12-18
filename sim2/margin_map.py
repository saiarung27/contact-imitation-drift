"""Deviation as a function of contact margin m and policy error eps (one tap, k=1).
amp = graze*(1+m): m>0 hits the wall (free peak above it), m<0 misses.
For each (m, eps) run R noise seeds; record mean and max of Dx = sup_t|x_l-x_e| and of the
timing-robust velocity deviation. Tests the predicted law D ~ eps/sqrt(|m|) for |m|>>eps
and D ~ sqrt(eps) scale for |m|<~eps."""
import numpy as np, json, sys
import exact_sim as S
from experiments import expert_traj, learner_traj, robust_dv
R = 200
ms = np.concatenate([-np.logspace(-1, -7, 25), np.logspace(-7, -1, 25)])
graze = S.grazing_amps(1); T = S.horizon(1); out = {}
for E in (0.0, 0.5):
    for eps in (1e-3, 1e-4, 1e-5):
        amps = (graze[None, :]*(1 + np.repeat(ms, R))[:, None])
        n = len(amps); x0 = np.zeros(n); v0 = np.zeros(n)
        Xe, Ve, Ie = expert_traj(amps, E, x0, v0, T)
        Xl, Vl = learner_traj(amps, E, x0, v0, T, 1, eps, np.random.default_rng(5))
        Il = learner_traj.last_impacts
        Dx = np.abs(Xl - Xe).max(0).reshape(len(ms), R)
        Dv = robust_dv(Vl, Ve, Il, Ie).reshape(len(ms), R)
        rows = []
        for i, m in enumerate(ms):
            rows.append({"m": float(m), "dx_mean": float(Dx[i].mean()/eps), "dx_max": float(Dx[i].max()/eps),
                         "dv_mean": float(Dv[i].mean()/eps), "dv_max": float(Dv[i].max()/eps)})
        out[f"E{E}_eps{eps:.0e}"] = rows
        print(f"E={E} eps={eps:.0e}")
        for r in rows[::2]:
            print(f"  m={r['m']:+.1e}  dx mean {r['dx_mean']:8.2f} max {r['dx_max']:9.2f} | dv mean {r['dv_mean']:8.2f} max {r['dv_max']:9.2f}")
        sys.stdout.flush()
json.dump(out, open("margin_map.json", "w"), indent=1)
