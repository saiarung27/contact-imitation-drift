"""Self-tests for rigidpeg.py. Each test prints what it checks and the number that decides it."""
import numpy as np, rigidpeg as R, setupA as S
np.set_printoptions(precision=6)
W = S.walls()
far = R.Walls([[1, 0]], [100.0])
# 1. free flight matches exact constant-acceleration motion over one substep
st = (np.array([[0.1, 0.2]]), np.array([0.05]), np.array([[0.3, -0.1]]), np.array([0.7]), np.zeros((1, 1, 4), bool))
R.SUB, keep = 1, R.SUB
u = np.array([[0.4, -0.3]]); a = (R.KP*(u - st[0]) - R.KD*st[2]); al = (-R.KTH*st[1] - R.DTH*st[3])/R.INER
st2, _ = R.physics(st, u, far, 0.0, 0.3); R.SUB = keep
h = R.DT
print("1. free flight error p, theta:", np.abs(st2[0] - (st[0] + st[2]*h + 0.5*a*h*h)).max(), abs(st2[1][0] - (st[1][0] + st[3][0]*h + 0.5*al[0]*h*h)))
# 2. elastic frictionless impact conserves kinetic energy and keeps tangential contact velocity
wall = R.Walls([[1, 0]], [0.0])
v = np.array([[2.0, 0.5]]); w = np.array([0.3]); th = np.array([0.1]); q = np.array([0]); i = np.array([0])
ke = lambda v, w: 0.5*R.MASS*(v**2).sum() + 0.5*R.INER*w**2
v2, w2, vn2 = R.impulse_at(wall, v, w, th, i, q, 1.0, 0.0)
rp = R.perp(R.corners_world(th)[0, 0])
print("2. E=1 mu=0: energy before/after", ke(v, w)[0], ke(v2, w2)[0], " normal contact vel before/after", (v + w[:, None]*rp)[0, 0], vn2[0])
# 3. sticking impact (large mu): tangential contact velocity becomes 0
v2, w2, vn2 = R.impulse_at(wall, v, w, th, i, q, 0.0, 5.0)
vc2 = v2 + w2[:, None]*rp
print("3. E=0 mu=5 (stick): contact velocity after", vc2[0], " (expect both ~0)")
# 4. sliding impact (small mu): normal = -E vn, tangential impulse = mu * normal impulse
v2, w2, vn2 = R.impulse_at(wall, v, w, th, i, q, 0.5, 0.1)
P = (v2 - v)*R.MASS; vc = v + w[:, None]*rp
print("4. E=.5 mu=.1 (slide): normal after", vn2[0], "expect", -0.5*vc[0, 0], "| |Pt|/Pn =", abs(P[0, 1])/(-P[0, 0]), "expect 0.1")
# 5. resting under a steady push with friction: no penetration, no creep, angle settles
n = 1
st = (np.array([[0.0, 0.0]]), np.zeros(1), np.zeros((1, 2)), np.zeros(1), np.zeros((1, W.K, 4), bool))
xs = []
for k in range(200):
    u = np.array([[3.0, -0.05*k*R.DT]])
    st, _ = R.physics(st, u, W, 0.0, 0.3)
    xs.append((R.gaps(W, st[0], st[1]).min(), st[1][0], st[0][0, 1]))
xs = np.array(xs)
print("5. steady push into wall: min gap last 50 steps", xs[-50:, 0].min(), " angle drift", np.ptp(xs[-50:, 1]), " held pairs", st[4].sum(), " stats", R.STATS)
print("   final angle (deg)", np.degrees(st[1][0]), " wall tilt 5 deg; held pairs (wall, corner):", np.argwhere(st[4][0]).tolist())
# 6. square-root law at a graze, with friction and rotation
import peg2d as P2
P2.TAP_D = 1.0; NT = 1; wot = [0]
g = S.grazing_amps(NT, wot); T = S.horizon(NT)
print("6. tuned amplitude", g, " free violation", S.free_violation(g[None, :], NT, wot)[0])
for mu in (0.0, 0.3):
    offs = np.array([1e-10, 1e-9, 1e-8, 1e-7, 1e-6, 1e-5]); Aa = np.repeat(g[None, :], len(offs) + 1, 0); Aa[1:, 0] *= (1 + offs)
    viol = S.free_violation(Aa, NT, wot)[:, 0]
    Pp, TH, I = R.traj(Aa, S.ref, W, 0.0, mu, T)
    Pf, THf, _ = R.traj(Aa, S.ref, W, 0.0, mu, T, use_walls=False)
    dev = np.sqrt(((Pp - Pf)**2).sum(2) + R.B**2*(TH - THf)**2).max(0)
    hh = viol[1:]; rr = dev[1:]/np.sqrt(hh)
    print(f"   mu={mu}: tuned expert dev vs free {dev[0]:.1e};  dev/sqrt(h):", " ".join(f"{x:.4f}" for x in rr), " fitted exponent %.6f" % np.polyfit(np.log(hh), np.log(dev[1:]), 1)[0])  # rounded: last digits vary across BLAS builds
# 7. continuity: average-case deviation must shrink in proportion to the noise
wot = [0, 1, 0]; NT = 3; P2.TAP_D = 0.5; g = S.grazing_amps(NT, wot); T = S.horizon(NT)
Rn = 300; Aa = g[None, :]*(1 + 0.02*np.random.default_rng(3).uniform(-1, 1, (Rn, NT)))
for mu in (0.0, 0.3):
    for E in (0.0, 0.5):
        Pe, THe, _ = R.traj(Aa, S.ref, W, E, mu, T)
        meds = []
        for e in (1e-10, 1e-12, 1e-14):
            Pl, THl, _ = R.traj(Aa, S.ref, W, E, mu, T, e, np.random.default_rng(11))
            d = np.sqrt(((Pl - Pe)**2).sum(2) + R.B**2*(THl - THe)**2).max(0)
            meds.append((np.median(d)/e, d.max()/e))
        print(f"7. mu={mu} E={E}: median dev/eps at 1e-10,1e-12,1e-14:", " ".join(f"{m:.3f}" for m, _ in meds), "| max dev/eps:", " ".join(f"{x:.3g}" for _, x in meds))
print("stats", R.STATS)
