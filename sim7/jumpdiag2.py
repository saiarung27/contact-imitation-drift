"""Substep-level look at a historical diagnostic run (seed 2100, perturbation 1e-6 at step 38, tight solver) reported as a 1e-5 jump at control step 76; no saved output, not rerun, not verified."""
import numpy as np, mujoco, policy as P, expert as E, collect as C
r = P.Runner("policy_mlp.pt"); sd, tp, eps = 2100, 38, 1e-6
def roll(du):
    env = E.make_env(seed=sd, horizon=90); o = env.reset(); r.reset(); m, d = env.sim.model, env.sim.data
    m.opt.tolerance = 1e-14; m.opt.iterations = 1000; m.opt.ls_tolerance = 1e-10
    nb = m.body_name2id(env.nuts[env.nut_id].root_body); rec = []; acts = []
    for t in range(78):
        a = r(C.obs_vec(o)).copy()
        if du is not None and t == tp: a[:3] += du
        acts.append(a.copy())
        if t >= 74:
            env._pre_action(a, policy_step=True)        # replicate env.step substep by substep
            for k in range(int(env.control_timestep/env.model_timestep)):
                if k > 0: env._pre_action(a, policy_step=False)
                env.sim.step()
                cs = sorted((m.geom(d.contact[i].geom1).name, m.geom(d.contact[i].geom2).name, tuple(np.round(d.contact[i].pos, 9)), round(d.contact[i].dist, 12)) for i in range(d.ncon) if nb in (m.geom_bodyid[d.contact[i].geom1], m.geom_bodyid[d.contact[i].geom2]))
                rec.append((t, k, d.xpos[nb].copy(), cs, d.solver_niter[0]))
            env.timestep += 1; env.cur_time += env.control_timestep
            o = env._get_observations(force_update=True)
        else:
            o, _, _, _ = env.step(a)
    return rec, np.array(acts)
rng = np.random.default_rng(sd); u = rng.normal(size=3); u /= np.linalg.norm(u)
A, aA = roll(None); B, aB = roll(eps*u)
print("gripper actions 70-77 base:", np.round(aA[70:78, 6], 4)); print("action diff 70-77:", [f"{x:.1e}" for x in np.abs(aA-aB)[70:78].max(1)])
for (t, k, xa, ca, na), (_, _, xb, cb, nb_) in zip(A, B):
    dd = np.abs(xa - xb).max()
    if dd > 1e-7 or len(ca) != len(cb):
        print(f"step {t} sub {k}: nut pos diff {dd:.2e}, n contacts {len(ca)} vs {len(cb)}, solver iters {na} vs {nb_}")
        sa = set((c[0], c[1]) for c in ca); sb = set((c[0], c[1]) for c in cb)
        for c in ca[:12]: print("   base", c)
        for c in cb[:12]: print("   pert", c)
        break
