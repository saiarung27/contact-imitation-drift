import numpy as np, expert as E
for ep in [2, 1]:
    env = E.make_env(seed=ep); env.reset(); ex = E.Expert(env, 0)
    for t in range(260):
        a = ex.act(); env.step(a)
        if ex.phase in (1, 4) and ex.t_phase % 25 == 1:
            p, R, h, c, ny = ex.state(); peg = env.sim.data.body_xpos[env.peg1_body_id]
            print(ep, t, ex.phase, "eef", np.round(p, 4), "h", np.round(h,4), "xyerr", np.round(peg[:2]-c[:2], 4), "nutyaw", round(np.degrees(ny), 2), "a", np.round(a, 2))
