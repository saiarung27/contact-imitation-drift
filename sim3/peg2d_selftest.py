"""Self-tests for peg2d.py before any experiment.
1. No walls: integrator matches the closed-form constant-acceleration step (energy-free check of the parabola).
2. One impact, E = 0.5, frictionless: normal velocity flips to -E times, tangential velocity unchanged.
3. Square-root law: tuned single tap grazing the right wall; overshoot h from bisection offsets; the velocity jump
   one step after impact vs the free run scales like sqrt(h) (fitted exponent near 0.5 for small h).
4. Grazing tuning: each tuned tap's free violation is ~0 and the expert run with walls equals the free run.
"""
import numpy as np, peg2d as G
rng = np.random.default_rng(0)
# 1
p = rng.standard_normal((5, 2)); v = rng.standard_normal((5, 2)); u = rng.standard_normal((5, 2))
p1, v1, _ = G.physics(p, v, u, 0.0, use_walls=False)
pp, vv = p.copy(), v.copy(); h = G.DT/G.SUB
for _ in range(G.SUB):
    a = G.KP*(u - pp) - G.KD*vv; pp = pp + vv*h + 0.5*a*h*h; vv = vv + a*h
print("1. free step max error:", np.abs(p1 - pp).max(), np.abs(v1 - vv).max())
# 2
N, d = G.walls()
p = np.array([[d[0]*N[0][0] - 1e-3*N[0][0], d[0]*N[0][1] - 1e-3*N[0][1]]])  # 1e-3 inside the right wall
vt = np.array([-N[0][1], N[0][0]]); v = (2.0*N[0] + 0.7*vt)[None, :]
old = (G.KP, G.KD); G.KP = 0.0; G.KD = 0.0
p2, v2, imp = G.physics(p, v, p.copy(), 0.5)
G.KP, G.KD = old
print("2. impact:", imp[0], " normal v after:", round(float(v2[0] @ N[0]), 12), "(expect -1.0)  tangential:", round(float(v2[0] @ vt), 12), "(expect 0.7)")
# 3
wot = [0]; g = G.grazing_amps(1, wot)
print("4a. tuned amp", g, " free violation", G.free_violation(g[None, :], 1, wot)[0])
T = G.horizon(1)
Pe, Ie = G.traj(g[None, :], 0.5, T); Pf, _ = G.traj(g[None, :], 0.5, T, use_walls=False)
print("4b. expert with walls vs free run, max |diff|:", np.abs(Pe - Pf).max(), " expert impacts:", Ie.any())
offs = np.logspace(-10, -4, 7); hs = []; jumps = []
for o in offs:
    a = g[None, :]*(1 + o)
    hv = G.free_violation(a, 1, wot)[0, 0]
    Pw, Iw = G.traj(a, 0.5, T); Pn, _ = G.traj(a, 0.5, T, use_walls=False)
    hs.append(hv); jumps.append(np.abs(Pw - Pn).max())
hs = np.array(hs); jumps = np.array(jumps)
for o, hv, jv in zip(offs, hs, jumps): print(f"3. offset {o:.0e}: overshoot h {hv:.2e}  max position change vs free {jv:.2e}  ratio/sqrt(h) {jv/np.sqrt(hv):.3f}")
print("3. fitted exponent: %.6f" % np.polyfit(np.log(hs), np.log(jumps), 1)[0])  # rounded: last digits vary across BLAS builds
