"""Diagnose the margin-map bands at margins m = 5.623e-4 and 1e-3 (margin_map.json, E = 0).

Only at m = 1e-3 is the absolute worst of 200 runs roughly constant across
eps = 1e-3, 1e-4, 1e-5. At m = 5.623e-4 and E = 0 it drops from 1.322e-3 to
7.835e-5 over those eps values, a factor of about 17, so it is not roughly
constant there. The control step is 0.05 s and the physics substep is 5 ms;
1e-3 and 5.623e-4 are margins, not steps.

Finding: a sampling straddle. The expert's impact falls just after a sampling instant of a loop that
reads velocity, and the learner's just before it (or the reverse). At that instant one run is sampled
before its impact and the other after, so the sampled velocities differ by the impact speed, not by
something of order sqrt(D). The held input then differs by (gain) x (impact speed) for one hold
period, which gives a deviation set by the gains and the impact speed, not by eps.
  - m = 1e-3: the control step (DT = 0.05 s, the policy's zero-order hold; velocity enters through FB_V).
  - m = 5.623e-4 at eps = 1e-5: the physics substep (h = DT/SUB = 5 ms, where exact_sim holds the PD
    acceleration; velocity enters through KD).
Checks: (1) every run above 1.6 eps at m = 1e-3 has learner and expert impacting in different control
steps; (2) a substep replay of the worst m = 5.623e-4 run; (3) the feedback term alone predicts the jump
size; (4) shifting the task by 1 ms relative to the sampling grid removes the diagnosed peaks at the diagnosed points.
Deterministic (same seeds as margin_map.py)."""
import numpy as np
import exact_sim as S
from experiments import expert_traj, learner_traj

R = 200
ms = np.concatenate([-np.logspace(-1, -7, 25), np.logspace(-7, -1, 25)])
T = S.horizon(1)


def first_imp(I):
    has = I.any(0)
    return np.where(has, I.argmax(0), -1)


def batch(eps, E=0.0):
    g = S.grazing_amps(1)
    amps = g[None, :]*(1 + np.repeat(ms, R))[:, None]
    n = len(amps)
    Xe, Ve, Ie = expert_traj(amps, E, np.zeros(n), np.zeros(n), T)
    Xl, Vl = learner_traj(amps, E, np.zeros(n), np.zeros(n), T, 1, eps, np.random.default_rng(5))
    Il = learner_traj.last_impacts
    return g, amps, Xe, Ve, Ie, Xl, Vl, Il


i3 = int(np.argmin(np.abs(ms - 1e-3)))
i56 = int(np.argmin(np.abs(ms - 5.6234e-4)))
print("== (1) m = 1e-3: runs whose first impacts fall in different control steps")
runs = {}
for eps in (1e-3, 1e-4, 1e-5):
    g, amps, Xe, Ve, Ie, Xl, Vl, Il = runs[eps] = batch(eps)
    Dx = np.abs(Xl - Xe).max(0).reshape(len(ms), R)
    fe, fl = first_imp(Ie).reshape(len(ms), R), first_imp(Il).reshape(len(ms), R)
    diff = fe[i3] != fl[i3]
    print(f"  eps={eps:.0e}: max Dx/eps {Dx[i3].max()/eps:7.2f}; straddling runs {diff.sum():3d}/{R}; "
          f"max Dx/eps among straddling {Dx[i3][diff].max()/eps if diff.any() else float('nan'):7.2f}, "
          f"among the rest {Dx[i3][~diff].max()/eps:5.2f}; runs above 1.6 eps that do not straddle: "
          f"{int(((Dx[i3]/eps > 1.6) & ~diff).sum())}")

print("== (2) m = 5.6e-4, eps = 1e-5: substep replay of the worst run (both impact in control step 62)")
g, amps, Xe, Ve, Ie, Xl, Vl, Il = runs[1e-5]
Dx = np.abs(Xl - Xe).max(0).reshape(len(ms), R)
j = int(np.argmax(Dx[i56])); i = i56*R + j
print(f"  run {j}: Dx/eps {Dx[i56, j]/1e-5:.2f}; impact steps expert {np.where(Ie[:, i])[0].tolist()} "
      f"learner {np.where(Il[:, i])[0].tolist()}")
rng = np.random.default_rng(5); n = len(amps)
for _ in range(63):
    z = rng.standard_normal((n, 1))
amp = amps[i:i+1]
u_e = S.expert_action(Xe[62:63, i], Ve[62:63, i], 62, amp)[0]
u_l = S.expert_action(Xl[62:63, i], Vl[62:63, i], 62, amp)[0] + 1e-5*z[i, 0]


def substeps(x, v, u):
    DT0, SUB0 = S.DT, S.SUB
    S.DT, S.SUB = DT0/SUB0, 1
    out = []
    try:
        for k in range(SUB0):
            x, v, im = S.physics(np.array([x]), np.array([v]), u, 0.0)
            x, v = x[0], v[0]
            out.append((k, x, v, bool(im[0])))
    finally:
        S.DT, S.SUB = DT0, SUB0
    return out


se = substeps(Xe[62, i], Ve[62, i], u_e)
sl = substeps(Xl[62, i], Vl[62, i], u_l)
for (k, xe, ve, ie), (_, xl, vl, il) in list(zip(se, sl))[:4]:
    print(f"  substep {k}: expert x {xe:.10f} v {ve:+.7f} impact {ie} | learner x {xl:.10f} v {vl:+.7f} impact {il}")
print(f"  end of step: expert v {se[-1][2]:+.7f}, learner v {sl[-1][2]:+.7f}; replay matches stored states: "
      f"{bool(np.isclose(se[-1][1], Xe[63, i]) and np.isclose(sl[-1][1], Xl[63, i]))}")

print("== (3) predicted jump at m = 1e-3: the expert's run with its step-62 action raised by FB_V x impact speed")
i = i3*R + int(np.argmax(np.abs(runs[1e-5][5] - runs[1e-5][2]).max(0).reshape(len(ms), R)[i3]))
g, amps, Xe, Ve = runs[1e-5][:4]
vimp = Ve[62, i]; du = S.FB_V*vimp
x = np.zeros(1); v = np.zeros(1); X = [x]
for s in range(T):
    u = S.expert_action(x, v, s, amps[i:i+1]) + (du if s == 62 else 0.0)
    x, v, _ = S.physics(x, v, u, 0.0); X.append(x)
X = np.array(X)[:, 0]
obs = np.abs(runs[1e-5][5][:, i] - Xe[:, i]).max()
print(f"  sampled impact speed {vimp:.4f}; FB_V x speed {du:.5f}; predicted max |dx| {np.abs(X - Xe[:, i]).max():.3e}; "
      f"observed {obs:.3e}")

print("== (4) shift the task by a small time offset relative to the sampling grid (margins with |m| > 3.2e-4)")
T0 = S.T0
for shift in (0.0, 2e-4, 5e-4, 1e-3):
    S.T0 = T0 + shift
    for eps in (1e-4, 1e-5):
        g, amps, Xe, Ve, Ie, Xl, Vl, Il = batch(eps)
        Dx = np.abs(Xl - Xe).max(0).reshape(len(ms), R)/eps
        fe, fl = first_imp(Ie), first_imp(Il)
        st = ((fe >= 0) & (fl >= 0) & (fe != fl)).reshape(len(ms), R)
        far = np.abs(ms) > 3.2e-4
        k = Dx[far].max(1).argmax()
        print(f"  shift {shift*1e3:4.1f} ms eps={eps:.0e}: max Dx/eps {Dx[far].max():7.2f} at m={ms[far][k]:+.1e}; "
              f"control-step straddles {int(st[far].sum()):3d}; max without them {Dx[far][~st[far]].max():5.2f}")
S.T0 = T0
