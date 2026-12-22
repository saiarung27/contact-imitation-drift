"""Sign of the coupling gamma in 2D, the one-step quantity in Proposition 3b: push tap 1 just past grazing (overshoot h1), let it hit its wall,
then remove both walls at the end of tap 1's window and measure how far tap 2 now reaches past ITS target wall (h2,
exact vertex tracking). gamma > 0 means tap 2 is pushed toward its wall in this measurement; no multi-event consequence is claimed from the sign alone. dev1 = max |p - p_expert| in tap 1."""
import numpy as np, json, peg2d as G
def run(amps, E, wot, walls_until_step, NT):
    N, d = G.walls(); h = G.DT/G.SUB; n = amps.shape[0]
    p = np.zeros((n, 2)); v = np.zeros((n, 2)); viol2 = np.full(n, -np.inf); P = []
    for k in range(G.horizon(NT)):
        u = G.expert_action(p, v, k, amps); t = k*G.DT
        if k < walls_until_step:
            p, v, _ = G.physics(p, v, u, E, True)
        else:
            j = int((t - G.T0)//G.TAP_D); Nw = N[wot[1]]; dw = d[wot[1]]
            for _ in range(G.SUB):
                acc = G.KP*(u - p) - G.KD*v
                g0 = p @ Nw - dw; g1 = v @ Nw; g2 = 0.5*(acc @ Nw)
                with np.errstate(divide='ignore', invalid='ignore'):
                    sv = np.where(g2 < 0, -g1/(2*g2), -1.0)
                gv = np.where((sv > 0) & (sv < h), g0 + g1*sv + g2*sv*sv, -np.inf)
                p = p + v*h + 0.5*acc*h*h; v = v + acc*h
                if j == 1: viol2 = np.maximum(viol2, np.maximum(gv, p @ Nw - dw))
        P.append(p.copy())
    return np.array(P), viol2
out = {}
for pattern in ("both", "one"):
    wot = [0, 1] if pattern == "both" else [0, 0]
    for E in (0.0, 0.5):
        for tap_d in (0.5, 1.0, 4.0):
            G.TAP_D = tap_d; NT = 2; g = G.grazing_amps(NT, wot)
            ku = int(round((G.T0 + tap_d)/G.DT))
            offs = np.array([1e-8, 1e-6, 1e-4])
            A = np.repeat(g[None, :], len(offs) + 1, 0); A[1:, 0] *= (1 + offs)
            P, v2 = run(A, E, wot, ku, NT)
            a = int(G.T0/G.DT); dev1 = np.linalg.norm(P[a:ku+1, 1:] - P[a:ku+1, :1], axis=2).max(0)
            h2 = v2[1:] - v2[0]
            r = (h2/dev1).tolist()
            out[f"{pattern}_E{E}_tapd{tap_d}"] = dict(offsets=offs.tolist(), dev1=dev1.tolist(), h2=h2.tolist(), ratio=r)
            print(f"{pattern} walls E={E} spacing {tap_d}s: h2/dev1 =", " ".join(f"{x:+.4f}" for x in r), " (dev1", " ".join(f"{x:.1e}" for x in dev1), ")")
json.dump(out, open("peg2d_coupling.json", "w"), indent=1)
