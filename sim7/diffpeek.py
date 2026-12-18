import numpy as np, policy as P, expert as E, collect as C
r = P.Runner("policy_diff.pt"); env = E.make_env(seed=2100, horizon=300); o = env.reset(); r.reset()
for t in range(200):
    a = r(C.obs_vec(o)); o, _, _, _ = env.step(a)
    if t % 20 == 0: print(t, "eef", np.round(o["robot0_eef_pos"], 3), "nut", np.round(o["SquareNut_pos"], 3), "grip", np.round(o["robot0_gripper_qpos"], 3), "a", np.round(a, 2))
