"""Behavior cloning on the 'tap' task (move to the wall and back) under the
hard-wall impact model, at three amplitudes: clear miss, grazing, clear hit.
Smooth learner (random Fourier features + ridge), 20 demos, chunk length k.
Reports mean over 200 test starts of max_t |x_learner - x_expert|, divided by
the learner's training RMSE (amplification), averaged over seeds."""
import numpy as np, json, sys
import contact_bc as C, grazing_tap as GT   # GT sets C.ref to the tap reference

def run(amp, system, k, seeds):
    C.AMP = amp; rows = []
    for sd in range(seeds):
        rng = np.random.default_rng(2000 + sd)
        pol, tr = C.fit(system, k, 20, rng)
        x0 = rng.normal(0, 0.1, 200); v0 = rng.normal(0, 0.1, 200)
        xe = C.expert_rollout(system, x0, v0); xl = C.rollout(pol, system, k, x0, v0)
        err = np.abs(xl - xe).max(0)
        hit_frac = float((xe.max(0) >= C.W - 1e-9).mean())
        rows.append((tr, err.mean(), np.percentile(err, 95), hit_frac))
    a = np.array(rows).mean(0)
    return dict(train_rmse=a[0], mean_max_dev=a[1], p95=a[2], expert_hit_frac=a[3], amp_ratio=a[1]/a[0])

if __name__ == "__main__":
    seeds = int(sys.argv[1]) if len(sys.argv) > 1 else 5
    g = json.load(open('grazing_tap_e0.5.json'))['graze_amp']
    out = {}
    for label, amp in (("miss", 0.9*g), ("graze", g), ("hit", 1.1*g)):
        for system, sname in ((0, "nowall"), (2, "hardwall")):
            for k in (1, 2, 5, 10, 20):
                out[f"{label}_{sname}_k{k}"] = run(amp, system, k, seeds)
    print(json.dumps(out, indent=1))
