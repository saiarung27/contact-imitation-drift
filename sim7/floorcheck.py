"""Is the small-eps drift floor near contact physical or the solver's stopping rule? Rerun one window (seed 2001,
t* = t_c - 6) with MuJoCo's default solver settings and with very tight ones (tolerance 1e-14, 1000 iterations,
line-search tolerance 1e-10). Same perturbation protocol as drift.py. Historical output from this script is not saved in this repository and is not verified here."""
import numpy as np, sys, policy as P, expert as E, collect as C
r = P.Runner("policy_mlp.pt"); EPS = np.logspace(-6, -2, 9); W = 40; T = 160; sd = int(sys.argv[1]); tp = int(sys.argv[2])
def roll(tight, du=None):
    env = E.make_env(seed=sd, horizon=T + 5); o = env.reset(); r.reset()
    if tight: env.sim.model.opt.tolerance = 1e-14; env.sim.model.opt.iterations = 1000; env.sim.model.opt.ls_tolerance = 1e-10
    S = []
    for t in range(T):
        a = r(C.obs_vec(o)).copy()
        if du is not None and t == tp: a[:3] += du
        o, _, _, _ = env.step(a); S.append(np.r_[o["robot0_eef_pos"], o["SquareNut_pos"]])
    return np.array(S)
rng = np.random.default_rng(sd); u = rng.normal(size=3); u /= np.linalg.norm(u)
for tight in [False, True]:
    Sb = roll(tight); D = [np.linalg.norm(roll(tight, e*u)[tp:tp+W] - Sb[tp:tp+W], axis=1).max() for e in EPS]
    print("tight" if tight else "default", "D/eps:", " ".join(f"{d/e:.3g}" for d, e in zip(D, EPS)), flush=True)
