"""Check Lemma 1's square-root law on the exact simulator: overshoot h -> post-event velocity jump."""
import numpy as np, exact_sim as S
from experiments import expert_traj
g = S.grazing_amps(1); T = S.horizon(1)
hs = np.logspace(-9, -3, 13)
results = {}
for E in (0.0, 0.5):
    # find amplitude whose free (no-wall) peak overshoots W by h, by bisection on amplitude
    amps = []
    for h in hs:
        lo, hi = g[0], g[0]*1.1
        for _ in range(200):
            mid = (lo+hi)/2
            pk = S.free_peaks(np.array([[mid]]), 1)[0, 0]
            lo, hi = (mid, hi) if pk < S.W + h else (lo, mid)
        amps.append(hi)
    A = np.array(amps)[:, None]; Ag = np.tile(g, (len(hs), 1))
    n = len(hs); z = np.zeros(n)
    Xh, Vh, Ih = expert_traj(A, E, z, z, T); Xg, Vg, Ig = expert_traj(Ag, E, z, z, T)
    t_imp = np.argmax(Ih, axis=0)            # control step index of first impact
    dv = np.array([abs(Vh[t_imp[i]+2, i] - Vg[t_imp[i]+2, i]) for i in range(n)])
    slope = np.polyfit(np.log(hs[:9]), np.log(dv[:9]), 1)[0]
    print(f"E={E}: dv one step after impact for h=1e-9..1e-3:", " ".join(f"{d:.2e}" for d in dv))
    print(f"   fitted exponent (h<=1e-5): {slope:.3f}  (Lemma 1 predicts 0.5); dv/sqrt(h): " + " ".join(f"{d/np.sqrt(x):.3f}" for d, x in zip(dv, hs)))

    results[E] = (dv / np.sqrt(hs), slope)
# Quoted values are asserted so reproduce.sh fails if they change.
assert abs(results[0.0][0][0] - 0.088) < 0.0005
assert abs(results[0.5][0][0] - 0.132) < 0.0005
assert abs(results[0.5][0][0] / results[0.0][0][0] - 1.50) < 0.005
assert abs(results[0.0][0][6] - 0.083) < 0.0005
assert abs(results[0.5][0][6] - 0.124) < 0.0005
assert abs(results[0.0][1] - 0.475) < 0.0005
print("lemma1 quoted values asserted")
