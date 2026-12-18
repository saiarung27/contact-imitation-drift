import numpy as np, policy as P, expert as E, collect as C
r = P.Runner("policy_mlp.pt"); sd, tp, eps = 2100, 38, 1e-6
def roll(du):
    env = E.make_env(seed=sd, horizon=90); o = env.reset(); r.reset(); m, d = env.sim.model, env.sim.data
    m.opt.tolerance = 1e-14; m.opt.iterations = 1000; m.opt.ls_tolerance = 1e-10
    rob = env.robots[0]; R = []
    for t in range(80):
        a = r(C.obs_vec(o)).copy()
        if du is not None and t == tp: a[:3] += du
        o, _, _, _ = env.step(a)
        R.append(dict(a=a, jq=d.qpos[rob._ref_joint_pos_indexes].copy(), gq=o["robot0_gripper_qpos"].copy(),
                      eef=o["robot0_eef_pos"].copy(), nut=o["SquareNut_pos"].copy(), tq=d.ctrl.copy(), obs=C.obs_vec(o)))
    return R
rng = np.random.default_rng(sd); u = rng.normal(size=3); u /= np.linalg.norm(u)
A = roll(None); B = roll(eps*u)
for t in range(70, 80):
    print(t, " ".join(f"{k}:{np.abs(A[t][k]-B[t][k]).max():.1e}" for k in ["a", "jq", "gq", "eef", "nut", "tq", "obs"]))
