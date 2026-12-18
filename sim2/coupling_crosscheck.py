"""Cross-check of the coupling explanation, 2 taps only. Learner gets Gaussian action noise eps ONLY during tap 1,
none afterwards. Report the tap-2 max deviation exponent over eps and the fraction of runs that hit the wall on
tap 1 and on tap 2. Overdamped (default) one wall vs lightly damped (KD = 1, FB_V = 0) one wall, spacing 0.5 s.
"""
import numpy as np, sys
import exact_sim as S
from close_contacts import grazing_amps
def go(label):
    S.TAP_D = 0.5; N = 2; g = grazing_amps(N); T = S.horizon(N); R = 400
    amps = np.repeat(g[None, :], R, 0); x0 = np.zeros(R)
    pk = S.free_peaks(g[None, :], N)[0] - S.W
    t1_end = int((S.T0 + S.TAP_D)/S.DT)
    def traj(eps, rng):
        x = np.zeros(R); v = np.zeros(R); X = []; I = []
        for k in range(T):
            u = S.expert_action(x, v, k, amps)
            if eps and k < t1_end: u = u + eps*rng.standard_normal(R)
            x, v, imp = S.physics(x, v, u, 0.0); X.append(x.copy()); I.append(imp)
        return np.array(X), np.array(I)
    Xe, Ie = traj(0, None)
    a2 = t1_end; b2 = int((S.T0 + 2*S.TAP_D)/S.DT) + 1
    rows = []
    for eps in (1e-4, 1e-6, 1e-8):
        Xl, Il = traj(eps, np.random.default_rng(2))
        d1 = np.abs(Xl[:a2] - Xe[:a2]).max(0); d2 = np.abs(Xl[a2:b2] - Xe[a2:b2]).max(0)
        rows.append((eps, d1.max(), d2.max(), Il[:a2].any(0).mean(), Il[a2:b2].any(0).mean()))
    le = np.log10([r[0] for r in rows])
    a1 = np.polyfit(le, np.log10([r[1] for r in rows]), 1)[0]; a2_ = np.polyfit(le, np.log10([r[2] for r in rows]), 1)[0]
    print(f"{label}: amps {np.round(g,3)}, expert free peaks - W {pk}, expert impacts tap1/tap2 {Ie[:a2].any()}/{Ie[a2:b2].any()}")
    for r in rows:
        print(f"   eps={r[0]:.0e}: tap-1 max dev {r[1]:.2e}, tap-2 max dev {r[2]:.2e}, learner runs hitting on tap 1 {r[3]:.2f}, on tap 2 {r[4]:.2f}")
    print(f"   exponents: tap 1 {a1:.3f}, tap 2 {a2_:.3f}"); sys.stdout.flush()
go("overdamped (KD=10, FB_V=0.3)")
S.KD = 1.0; S.FB_V = 0.0
go("lightly damped (KD=1, FB_V=0)")
