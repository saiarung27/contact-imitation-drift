"""Open-loop sensitivity near a grazing contact. Perturb one action of the
expert's open-loop action sequence by delta and record the largest later
position change divided by delta. For incrementally stable (Lipschitz) flows
this ratio stays bounded as delta -> 0. Near a grazing impact it should grow
like delta^(-1/2) (square-root singularity of the grazing map)."""
import numpy as np, json, contact_bc as C

def sens(system, amp, t_p, deltas, n=1, x0=0.0, v0=0.0):
    C.AMP = amp
    x, v = np.array([x0]), np.array([v0]); acts = []
    for t in range(C.T):
        a = C.expert(x, v, t); acts.append(a); x, v = C.physics(x, v, a, system)
    out = {}
    for d in deltas:
        res = []
        for sign in (+1, -1):
            xa, va = np.array([x0]), np.array([v0]); xb, vb = xa.copy(), va.copy(); g = 0.0; gv = 0.0
            for t in range(C.T):
                a = acts[t]
                xa, va = C.physics(xa, va, a, system)
                xb, vb = C.physics(xb, vb, a + (sign*d if t == t_p else 0.0), system)
                if t >= t_p:
                    g = max(g, float(abs(xb - xa)[0])/d); gv = max(gv, float(abs(vb - va)[0])/d)
            res.append((g, gv))
        out[f"{d:.0e}"] = {"pos_gain": max(r[0] for r in res), "vel_gain": max(r[1] for r in res)}
    return out

if __name__ == "__main__":
    deltas = [1e-2, 1e-3, 1e-4, 1e-5, 1e-6]
    # find the step where the expert's reference peak is reached, then the
    # contact margin: max_x - W of the nominal trajectory
    rep = {}
    for system, name in ((0, "smooth"), (1, "soft_wall"), (2, "hard_wall")):
        for label, amp in (("press", C.W + 0.15),):
            rep[f"{name}_{label}"] = sens(system, amp, 60, deltas)
    # grazing: tune amplitude so the nominal trajectory just touches W
    C.AMP = C.W; xs = []
    x, v = np.array([0.0]), np.array([0.0])
    for t in range(C.T):
        x, v = C.physics(x, v, C.expert(x, v, t), 0); xs.append(float(x[0]))
    peak_free = max(xs)
    # scale amp so the smooth-system peak equals W exactly (linear in amp since expert & dynamics are linear)
    amp_graze = C.W * C.W / peak_free
    rep["graze_amp"] = amp_graze
    for system, name in ((0, "smooth"), (1, "soft_wall"), (2, "hard_wall")):
        for tp in (55, 60, 65):
            rep[f"{name}_graze_tp{tp}"] = sens(system, amp_graze, tp, deltas)
    print(json.dumps(rep, indent=1))
