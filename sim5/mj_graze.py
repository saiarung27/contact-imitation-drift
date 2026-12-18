"""Square-root law in MuJoCo: one tap toward the right wall; wall placed so the free apex would pass it by h.
D(h) = max |x_with_wall - x_free| over the run. Rigid theory: D ~ sqrt(h). Compliant contact: sqrt(h) for h above
a crossover near a/k (a = deceleration at the apex, k = stiffness per unit mass), smoother below."""
import numpy as np, json, mj1d as M
TAPD = 1.0; AMP = 1.0; NS = int(round((M.T0 + TAPD + 1.0)/M.DT)); DTE = 1e-5
free = M.Sim(5.0, 5.0, walls_on=False, dt=DTE)
Xf, fine = free.run([AMP], TAPD, NS, record_fine=True)
apex = M.apex_of(fine, DTE); i = int(np.argmax(fine))
acc_apex = -(fine[i+1] - 2*fine[i] + fine[i-1])/DTE**2
print(f"free apex {apex:.12f}, deceleration at apex {acc_apex:.3f}")
H = np.logspace(-10, -2, 33)
cases = {"k1e8_b0": ((-1e8, 0.0), (0.9999, 0.9999, 0.001, 0.5, 2)),
         "k1e6_b0": ((-1e6, 0.0), (0.9999, 0.9999, 0.001, 0.5, 2)),
         "k1e4_b0": ((-1e4, 0.0), (0.9999, 0.9999, 0.001, 0.5, 2)),
         "k1e6_b200": ((-1e6, -200.0), (0.9999, 0.9999, 0.001, 0.5, 2)),
         "k1e8_b2000": ((-1e8, -2000.0), (0.9999, 0.9999, 0.001, 0.5, 2)),
         "mujoco_default": (None, None)}
out = dict(apex=apex, acc_apex=acc_apex, H=H.tolist())
for name, (sr, si) in cases.items():
    D = []
    for h in H:
        s = M.Sim(apex + M.RAD - h, 5.0, sr, si, dt=DTE)
        X, _ = s.run([AMP], TAPD, NS)
        D.append(np.abs(X - Xf).max())
    D = np.array(D); slopes = np.diff(np.log(D))/np.diff(np.log(H))
    k = -sr[0] if sr else None
    out[name] = dict(D=D.tolist(), local_slope=slopes.tolist(), crossover_pred=(acc_apex/k if k else None))
    print(f"{name:15s} crossover a/k={'%.1e' % (acc_apex/k) if k else 'n/a':>8s}  D/sqrt(h):", " ".join(f"{x:.2g}" for x in D/np.sqrt(H)))
    print(f"{'':15s} local slope d logD/d logh:", " ".join(f"{x:.2f}" for x in slopes))
json.dump(out, open("mj_graze.json", "w"), indent=1)
