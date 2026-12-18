"""Collect scripted-expert demonstrations for NutAssemblySquare; keep successful episodes only.
Observation (low-dim, 16): eef pos, eef quat, gripper qpos, nut pos, nut quat. Action (7): OSC_POSE delta + gripper."""
import numpy as np, sys, time, expert as E
def obs_vec(o):
    return np.concatenate([o["robot0_eef_pos"], o["robot0_eef_quat"], o["robot0_gripper_qpos"], o["SquareNut_pos"], o["SquareNut_quat"]])
if __name__ == "__main__":
    s0, s1 = int(sys.argv[1]), int(sys.argv[2]); demos = []; t0 = time.time()
    for ep in range(s0, s1):
        env = E.make_env(seed=ep); o = env.reset(); ex = E.Expert(env, 0); O, A = [], []
        for t in range(400):
            a = ex.act(); O.append(obs_vec(o)); A.append(a); o, _, _, _ = env.step(a)
            if ex.phase == 6 and ex.t_phase > 15: break
        ok = bool(env._check_success())
        if ok: demos.append((np.array(O), np.array(A)))
        print(f"seed {ep} success {ok} len {len(A)} ({time.time()-t0:.0f}s)", flush=True)
    np.savez_compressed(f"demos_{s0}_{s1}.npz", **{f"o{i}": d[0] for i, d in enumerate(demos)}, **{f"a{i}": d[1] for i, d in enumerate(demos)})
