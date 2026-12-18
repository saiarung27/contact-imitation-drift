import numpy as np, exact_sim as S
from experiments import expert_traj, learner_traj, margins_amps
graze = S.grazing_amps(1); T = S.horizon(1); n = 4000; eps = 1e-5
amps = margins_amps(n, 1, graze, 0.02, np.random.default_rng(19))
x0 = np.zeros(n); v0 = np.zeros(n)
Xe, Ve, Ie = expert_traj(amps, 0.5, x0, v0, T)
Xl, Vl = learner_traj(amps, 0.5, x0, v0, T, 1, eps, np.random.default_rng(23)); Il = learner_traj.last_impacts
Dx = np.abs(Xl-Xe).max(0); order = np.argsort(-Dx)[:6]
for i in order:
    te = np.where(Ie[:, i])[0]; tl = np.where(Il[:, i])[0]
    print(f"ep {i} margin {amps[i,0]/graze[0]-1:+.3e} Dx/eps {Dx[i]/eps:.1f} expert impacts at {te.tolist()[:12]} (n={len(te)}) learner at {tl.tolist()[:12]} (n={len(tl)})")
    t = np.argmax(np.abs(Xl[:, i]-Xe[:, i])); print(f"   worst at step {t}: xe {Xe[t,i]:.6f} xl {Xl[t,i]:.6f} ve {Ve[t,i]:+.5f} vl {Vl[t,i]:+.5f}")
