"""Where does a tight-solver run with a 1e-6 perturbation first jump away from the baseline? Compare per substep
the contact list (geom pairs, count) and the state difference, for seed sd, perturbation at control step tp."""
import numpy as np, sys, mujoco, policy as P, expert as E, collect as C
r = P.Runner(sys.argv[1]); sd, tp, eps = int(sys.argv[2]), int(sys.argv[3]), float(sys.argv[4]); T = tp + 40
def roll(du):
    env = E.make_env(seed=sd, horizon=T + 5); o = env.reset(); r.reset(); m, d = env.sim.model, env.sim.data
    m.opt.tolerance = 1e-14; m.opt.iterations = 1000; m.opt.ls_tolerance = 1e-10
    rec = []; ex = E.Expert(env, 0)
    for t in range(T):
        a = r(C.obs_vec(o)).copy()
        if du is not None and t == tp: a[:3] += du
        o, _, _, _ = env.step(a)
        pairs = sorted((m.geom(d.contact[i].geom1).name or str(d.contact[i].geom1), m.geom(d.contact[i].geom2).name or str(d.contact[i].geom2)) for i in range(d.ncon))
        pairs = [p for p in pairs if "SquareNut" in p[0] or "SquareNut" in p[1]]
        rec.append((np.r_[o["robot0_eef_pos"], o["SquareNut_pos"]], pairs, d.solver_niter[0] if hasattr(d, "solver_niter") else -1, o["robot0_eef_pos"].copy()))
    return rec
rng = np.random.default_rng(sd); u = rng.normal(size=3); u /= np.linalg.norm(u)
A = roll(None); B = roll(eps*u)
for t in range(tp, T):
    dq = np.abs(A[t][0] - B[t][0]).max(); same = A[t][1] == B[t][1]
    ca = sorted(set(A[t][1])); cb = sorted(set(B[t][1]))
    print(t, f"|d(eef,nut)| {dq:.2e}", "nut contacts same" if A[t][1] == B[t][1] else f"DIFFER base {len(A[t][1])} vs pert {len(B[t][1])}: only-base {sorted(set(A[t][1])-set(B[t][1]))} only-pert {sorted(set(B[t][1])-set(A[t][1]))}", "| nut contact pairs", len(A[t][1]))
