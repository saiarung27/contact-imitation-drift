"""Why don't close grazes compound in close_contacts.py? Measure the coupling directly.
Perturb ONLY tap 1 (amplitude * (1 + d), no noise), run with the wall through the end of tap 1, then remove the
wall and record tap 2's free apex height h2 relative to the expert's (which grazes, h2 = 0). If h2 scales like
the tap-1 deviation Dx1 ~ sqrt(h1), the next margin moves by a square-root-sized amount in this
setup; if h2 is much smaller, the post-impact deviation barely moves the next margin. Neither
reading by itself proves or disproves compounding in general.
"""
import numpy as np, sys
import exact_sim as S
from close_contacts import grazing_amps

def free_apex_step(x, v, u, peak):
    """Advance one control step with no wall, tracking the exact parabola vertex (as S.free_peaks does)."""
    h = S.DT/S.SUB
    for _ in range(S.SUB):
        acc = S.KP*(u - x) - S.KD*v
        with np.errstate(divide='ignore', invalid='ignore'):
            sv = np.where(acc < 0, -v/acc, -1.0)
        inside = (sv > 0) & (sv < h)
        xv = np.where(inside, x + v*sv + 0.5*acc*sv*sv, -np.inf)
        x = x + v*h + 0.5*acc*h*h; v = v + acc*h
        peak = np.maximum(peak, np.maximum(xv, x))
    return x, v, peak

def apex2(amps, E, tap_d):
    S.TAP_D = tap_d
    n = amps.shape[0]; x = np.zeros(n); v = np.zeros(n)
    t_end1 = S.T0 + tap_d
    peak = np.full(n, -np.inf); X = []; imp1 = np.zeros(n, bool)
    for step in range(S.horizon(2)):
        t = step*S.DT
        u = S.expert_action(x, v, step, amps)
        if t < t_end1:
            x, v, imp = S.physics(x, v, u, E, wall=True); imp1 |= imp
        else:
            x, v, peak = free_apex_step(x, v, u, peak)
        X.append(x.copy())
    return peak, np.array(X), imp1

def main(Es=(0.0, 0.5), spacings=(0.5, 1.0)):
  for E in Es:
    for tap_d in spacings:
        S.TAP_D = tap_d
        g = grazing_amps(2)
        ds = np.array([0.0, 1e-10, 1e-9, 1e-8, 1e-7, 1e-6, 1e-5, 1e-4])
        amps = np.repeat(g[None, :], len(ds), 0); amps[:, 0] *= (1 + ds)
        peak, X, imp1 = apex2(amps, E, tap_d)
        h2 = peak - peak[0]
        a = int(S.T0/S.DT); b = int((S.T0 + tap_d)/S.DT) + 1
        dx1 = np.abs(X[a:b] - X[a:b, :1]).max(0)
        print(f"E={E} spacing {tap_d}s: expert tap-1 impact {imp1[0]}, learner tap-1 impacts {imp1[1:].tolist()}, expert tap-2 free apex - W = {peak[0]-S.W:+.2e}")
        for i in range(1, len(ds)):
            print(f"   tap-1 amp offset {ds[i]:.0e}: tap-1 dev {dx1[i]:.3e}   tap-2 margin shift h2 {h2[i]:+.3e}   h2/dev1 {h2[i]/dx1[i]:+.3e}")
        sys.stdout.flush()

if __name__ == '__main__':
    main()
