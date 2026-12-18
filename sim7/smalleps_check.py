"""Smaller perturbations (1e-12..1e-6) on the same window, single-point contact, tight solver.
Does flat-on-flat contact (single contact point per convex pair, which can jump across a face) cause the floor?
Same window as jumpdiag (seed 2100, perturbation at step 38, D over steps 38..78), tight solver, with and without
MuJoCo's multiccd flag (several contact points per convex pair)."""
import numpy as np, mujoco, policy as P, expert as E, collect as C
r = P.Runner("policy_mlp.pt"); sd, tp, W = 2100, 38, 40; EPS = np.logspace(-12, -6, 7)
def roll(multi, du=None):
    env = E.make_env(seed=sd, horizon=90); o = env.reset(); r.reset(); m = env.sim.model
    m.opt.tolerance = 1e-14; m.opt.iterations = 1000; m.opt.ls_tolerance = 1e-10
    if multi: m.opt.enableflags |= int(mujoco.mjtEnableBit.mjENBL_MULTICCD)
    S = []
    for t in range(tp + W):
        a = r(C.obs_vec(o)).copy()
        if du is not None and t == tp: a[:3] += du
        o, _, _, _ = env.step(a); S.append(np.r_[o["robot0_eef_pos"], o["SquareNut_pos"]])
    return np.array(S)
rng = np.random.default_rng(sd); u = rng.normal(size=3); u /= np.linalg.norm(u)
for multi in [False]:
    Sb = roll(multi); D = [np.linalg.norm(roll(multi, e*u)[tp:] - Sb[tp:], axis=1).max() for e in EPS]
    print("multiccd" if multi else "single point", "D/eps:", " ".join(f"{d/e:.3g}" for d, e in zip(D, EPS)), flush=True)
