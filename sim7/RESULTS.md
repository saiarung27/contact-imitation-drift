# sim7: a learned chunked policy in robosuite (Dec 18, 2026)

Task: robosuite 1.5.2 NutAssemblySquare, MuJoCo 3.3.2, CPU only (see `requirements-robosuite.txt`; MuJoCo 4.2.0 breaks robosuite 1.5.2). **Simulation only: no real robot was used.** Nothing in this folder was rerun for the repo snapshot: robosuite, MuJoCo and torch were not installed in the environment used to build the repo, and training takes too long to rerun.

## What was built

- `expert.py`, `collect.py`: scripted expert, 86.5% success (173 of 200); 173 demonstrations saved in `demos_1000_1100.npz` and `demos_1100_1200.npz` (simulator output of this project, not third-party data). Collection logs: `collect_*.log`.
- `policy.py`, `train.py`: two chunked policies on 16 low-dimensional state inputs, chunks of 16 actions, 8 executed. `ChunkMLP` (behavior cloning with action chunking as in ACT, but an MLP, no transformer or CVAE) and `DiffusionMLP` (small diffusion policy, MLP denoiser, deterministic DDIM sampling). Trained weights: `policy_mlp.pt` (about 2.4 MB in decimal megabytes, about 2.3 MiB), `policy_diff.pt` (about 7.9 MB, about 7.6 MiB). Training logs: `train_*.log`.
- `evalpol.py`: a historical evaluation run with no saved output in this repository, not rerun, reported the chunked MLP succeeding in 15 of 30 held-out seeds (50%); that count is not verified here. **This trained diffusion policy succeeded in 0 of 30** in the saved log (`eval_diff.log`). That is a result for this policy in that log, not for diffusion policies in general. So it gives no drift data, and the chunked MLP is the only learned policy measured for drift.
- `drift.py`, `summarize.py`: one-step action perturbation of size eps (action units; 1 unit = 5 cm commanded) at steps around the first nut-peg contact; D = largest change over the next 40 steps among end-effector position, nut position and scaled nut yaw. D therefore mixes position components with a scaled yaw component and is not a pure length; calling every D value metres is imprecise, and the metre readings below refer to the position components where stated.

## Solver floor in default robosuite

With robosuite's default MuJoCo solver settings (tolerance 1e-8, 100 iterations, line-search tolerance 1e-2), in the saved subset `drift_mlp_2000.json` (40 windows) the largest D/eps at a 1e-6 perturbation is 560. The largest D there is therefore about 5.6e-4 m. That maximum is not typical: at the same eps the mean D/eps over those 40 windows is 55.4 and the median is 0.046. The summary `drift_mlp_default_summary.txt` is over exactly that 40-window subset, not over every `drift_mlp_*.json` file; including `drift_mlp_2010.json` gives 48 windows and a mean of 67.0 at eps 1e-6. A separate historical floor check with no saved output in this repository, not rerun, reported D of about 5e-4 m nearly independent of eps in one window, and tight settings (1e-14, 1000, 1e-10) giving D/eps 0.02 to 0.45 in the same window; those numbers are not verified here. Drift studies in default robosuite at small perturbations measure solver noise. This is likely known to MuJoCo experts in general form and is not claimed as new.

## Drift with tight solver settings (`drift_mlptight_*.json`, `drift_mlptight_summary.txt`)

20 held-out seeds, 11 reached the peg, 88 windows, eps 1e-6 to 1e-2.

- Fitted slope of D against eps over eps 1e-6 to 1e-2 in 88 windows: median 1.01, close to 1, mean 0.52 (0.36 for eps >= 1e-4), max 0.46 (0.17 for eps >= 1e-4). Those are fitted slopes over those windows, not exact rates.
- Share of windows with D/eps > 1: 18% at eps 1e-6, rising to 40% at 3e-5, 0% at 1e-2. A historical diagnostic run with no saved output, not rerun, described jumps of about 10 to 100 micrometres appearing nearly independently of eps, including in windows where the nut-peg contact does not change; that size range is not verified here.
- Largest D: 2e-4 m at eps 1e-6, 5e-3 m at 1e-4.

So over the measured range the fitted median slope is close to 1, while the fitted maximum slope is below 0.5 and the fitted mean slope is not close to 1. That fits closely spaced contact events where the spacing assumptions of Theorems 1 and 2 fail, **but the cause of the jumps is not explained.** Historical diagnostic runs (`jumpdiag*.py`, `smalleps_check.py`, `multiccd_check.py`) with no saved output in this repository, not rerun, reported one window with fitted gain 0.0185 for eps 1e-12 to 1e-9 and then jumping near 1e-8 and 1e-6, with the 1e-6 jump described as a 1e-5 m slip of the nut in the grasp within one control step with the same contact pairs, not removed by MuJoCo's multiccd flag; none of those diagnostic numbers is verified here. Diffusion-policy drift attempts (`drift_difftight_*`) are kept but carry no usable data because that policy never reached the peg.

Helper and probe scripts kept as produced: `dbg.py`, `diffpeek.py`, `probe.py`, `probe2.py`.
