"""Drift of a learned chunked policy around contact, in robosuite/MuJoCo (default contact parameters unless set).
For each held-out seed: roll the policy out once (baseline), find the first step where the nut touches the peg (t_c),
then rerun from the same reset with a one-step action perturbation eps*u at step t* (u a fixed random unit vector in
the 3 position-command dims; 1 action unit = 5 cm commanded). D(eps) = max over steps t*..t*+W of the change in
[eef pos, nut pos, 0.05*nut yaw]. Windows are labeled by whether the nut-peg contact count changes inside them.
Reruns from reset are exactly repeatable (checked: baseline rerun gives D = 0).
TIGHT=1 sets MuJoCo solver tolerance 1e-14, 1000 iterations, line-search tolerance 1e-10 (robosuite defaults:
1e-8, 100, 1e-2), which removes a numerical floor caused by the solver stopping early (see floorcheck.py)."""
import numpy as np, sys, json, time, os, policy as P, expert as E, collect as C
pol, nseed, s0, tag = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4]
EPS = np.logspace(-6, -2, 9); W = 40; T = 260; OFFS = [-24, -12, -6, -3, -1, 0, 2]
r = P.Runner(pol); TIGHT = os.environ.get("TIGHT") == "1"
def rollout(seed, tp=None, du=None):
    env = E.make_env(seed=seed, horizon=T + 5); o = env.reset(); r.reset(); m, d = env.sim.model, env.sim.data
    if TIGHT: m.opt.tolerance = 1e-14; m.opt.iterations = 1000; m.opt.ls_tolerance = 1e-10
    nut_b = m.body_name2id(env.nuts[env.nut_id].root_body); peg_b = env.peg1_body_id; S, NC = [], []
    for t in range(T):
        a = r(C.obs_vec(o)).copy()
        if tp is not None and t == tp: a[:3] += du
        o, _, _, _ = env.step(a)
        q = d.body_xquat[nut_b]; yaw = 2*np.arctan2(q[3], q[0])
        S.append(np.r_[o["robot0_eef_pos"], o["SquareNut_pos"], 0.05*yaw])
        nc = 0
        for i in range(d.ncon):
            b1, b2 = m.geom_bodyid[d.contact[i].geom1], m.geom_bodyid[d.contact[i].geom2]
            if {b1, b2} == {nut_b, peg_b}: nc += 1
        NC.append(nc)
    ok = bool(env._check_success()); env.close(); del env
    return np.array(S), np.array(NC), ok
out = []; t0 = time.time()
for sd in range(s0, s0 + nseed):
    rng = np.random.default_rng(sd); u = rng.normal(size=3); u /= np.linalg.norm(u)
    Sb, NCb, ok = rollout(sd)
    Sb2, _, _ = rollout(sd); rep = float(np.abs(Sb2 - Sb).max())
    tc = int(np.argmax(NCb > 0)) if (NCb > 0).any() else None
    rec = dict(seed=sd, success=ok, repeat_err=rep, t_contact=tc, windows=[])
    times = [] if tc is None else [tc + k for k in OFFS if 0 <= tc + k < T - W]
    if tc is not None and tc - 60 >= 0: times.append(tc - 60)     # far from contact (carrying)
    for tp in times:
        Ds = []
        for e in EPS:
            Sp, NCp, _ = rollout(sd, tp, e*u)
            Ds.append(float(np.linalg.norm(Sp[tp:tp+W] - Sb[tp:tp+W], axis=1).max()))
        ch = bool(len(set(NCb[tp:tp+W].tolist())) > 1)
        sl = np.diff(np.log(np.maximum(Ds, 1e-300)))/np.diff(np.log(EPS))
        rec["windows"].append(dict(t=tp, rel=tp - tc, contact_change=ch, D=Ds, slopes=sl.tolist()))
        print(f"seed {sd} t*={tp} (t_c{tp-tc:+d}) contact change {ch}: D/eps", " ".join(f"{x/e:.3g}" for x, e in zip(Ds, EPS)),
              "| slopes", " ".join(f"{x:.2f}" for x in sl), f"({time.time()-t0:.0f}s)", flush=True)
    print(f"seed {sd}: success {ok}, t_contact {tc}, repeat error {rep:.1e}", flush=True)
    out.append(rec); json.dump(out, open(f"drift_{tag}_{s0}.json", "w"), indent=1)
