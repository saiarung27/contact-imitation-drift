# sim7: a learned chunked policy in robosuite (Dec 18, 2026)

Task: robosuite 1.5.2 NutAssemblySquare, MuJoCo 3.3.2, CPU only (see `requirements-robosuite.txt`; MuJoCo 4.2.0 breaks robosuite 1.5.2). **Simulation only: no real robot was used.** Nothing in this folder was rerun for the repo snapshot: robosuite, MuJoCo and torch were not installed in the environment used to build the repo, and training takes too long to rerun.

## What was built

- `expert.py`, `collect.py`: scripted expert, 86.5% success (173 of 200); 173 demonstrations saved in `demos_1000_1100.npz` and `demos_1100_1200.npz` (simulator output of this project, not third-party data). Collection logs: `collect_*.log`.
- `policy.py`, `train.py`: two chunked policies on 16 low-dimensional state inputs, chunks of 16 actions, 8 executed. `ChunkMLP` (behavior cloning with action chunking as in ACT, but an MLP, no transformer or CVAE) and `DiffusionMLP` (small diffusion policy, MLP denoiser, deterministic DDIM sampling). Trained weights: `policy_mlp.pt` (2.4 MB), `policy_diff.pt` (7.9 MB). Training logs: `train_*.log`.
- `evalpol.py`: the chunked MLP succeeds in 15 of 30 held-out seeds (50%). **The diffusion policy succeeded in 0 of 30** (`eval_diff.log`): it nudges the nut and closes the gripper on air. So it gives no drift data, and the chunked MLP is the only learned policy measured.
- `drift.py`, `summarize.py`: one-step action perturbation of size eps (action units; 1 unit = 5 cm commanded) at steps around the first nut-peg contact; D = largest change in end-effector position, nut position and scaled nut yaw over the next 40 steps.

## Solver floor in default robosuite

With robosuite's default MuJoCo solver settings (tolerance 1e-8, 100 iterations, line-search tolerance 1e-2), the largest D/eps over 40 windows at a 1e-6 perturbation is 560. The largest D there is therefore about 5.6e-4 m. That maximum is not typical: at the same eps the mean D/eps is 55.4 and the median is 0.046. A separate floor check in one window gives D of about 5e-4 m, nearly independent of eps in that window, because the solver stops early (`floorcheck.py`). With tight settings (1e-14, 1000, 1e-10) the same window gives D/eps 0.02 to 0.45. The default-solver run is in `drift_mlp_*.json` and `drift_mlp_default_summary.txt` (8 seeds; slopes dominated by the floor). Drift studies in default robosuite at small perturbations measure solver noise. This is likely known to MuJoCo experts in general form and is not claimed as new.

## Drift with tight solver settings (`drift_mlptight_*.json`, `drift_mlptight_summary.txt`)

20 held-out seeds, 11 reached the peg, 88 windows, eps 1e-6 to 1e-2.

- Slope of D against eps: median 1.01 (linear), mean 0.52 (0.36 for eps >= 1e-4), max 0.46 (0.17 for eps >= 1e-4).
- Share of windows with D/eps > 1: 18% at eps 1e-6, rising to 40% at 3e-5, 0% at 1e-2. Jumps of about 10 to 100 micrometres appear nearly independently of eps, including in windows where the nut-peg contact does not change.
- Largest D: 2e-4 m at eps 1e-6, 5e-3 m at 1e-4.

So the typical window is linear, but the worst case is worse than square root and the mean is not linear. That fits closely spaced, chained contact events (Props 1b and 3, where the spacing assumption of Theorems 1 and 2 fails), **but the cause of the jumps is not explained.** `jumpdiag*.py`, `smalleps_check.py`, `multiccd_check.py`: one window is linear (gain 0.0185) for eps 1e-12 to 1e-9, then jumps near 1e-8 and 1e-6; the 1e-6 jump is a 1e-5 m slip of the nut in the grasp within one control step with the same contact pairs, and MuJoCo's multiccd flag did not remove it. Diffusion-policy drift attempts (`drift_difftight_*`) are kept but carry no usable data because that policy never reached the peg.

Helper and probe scripts kept as produced: `dbg.py`, `diffpeek.py`, `probe.py`, `probe2.py`.
