# Where each number in main.tex comes from

Every number in the manuscript is copied from a saved output in this repository. "Clean rerun" means the output was regenerated from a clean copy of the repo on 2026-12-18 or 2026-12-19, as dated in the row, and matched exactly (README, Reproduce).
"Not rerun" means it is a saved output from the research runs that has not been reproduced from a clean copy.

| Section | Numbers | Source file | Status |
|---|---|---|---|
| 4, 8.1 | halving exponents 0.25, 0.125, 0.0625, 0.031 | `proof/recursion_check.py` (printed) | printed numbers checked |
| 8.1 | dv/sqrt(h) 0.088 (E=0), 0.132 (E=0.5) at h=1e-9, ratio 1.50; 0.083, 0.124 at h=1e-6; fitted exponent 0.475 | `sim2/lemma1_check.py` | rerun Dec 18, 2026, deterministic |
| 8.1 | margin-map peak max Dx/eps near grazing (abs(m) <= 3.2e-4): 1.27, 3.47, 10.18 (E=0); 2.18, 5.46, 15.52 (E=0.5). Second band at m = 1e-3: 1.56, 13.91, 137.04 (E=0); 2.23, 20.75, 205.40 (E=0.5); mean 3.14 (E=0, eps 1e-5). Computed from the full json; the earlier 1.3/3.3/9.7 figures in CLAIMS.md, sim2/RESULTS.md and proof/PROOF_1D.md were maxima over the printed every-other rows only (corrected Dec 18, 2026; see LOG.md) | `sim2/margin_map.json` | clean rerun |
| 3, 6, 8.1 | sampling straddles: straddling runs 104, 92, 4 of 200 at m = 1e-3; no run above 1.6 eps fails to straddle and none exceeds 1.6 eps at eps 1e-3 (maximum 1.56 eps); peak among non-straddling runs 0.68 eps at 1e-3, 0.86 eps at smaller eps; impact speed 0.0516; predicted 1.24e-3 vs observed 1.37e-3; substep velocity 0.037; after a 1 ms shift the largest Dx/eps outside the grazing window 1.54 (eps 1e-4) and 1.14 (eps 1e-5) | `sim2/diag_band.py`, `sim2/diag_band.log` | generated Dec 19 from the repo code, deterministic |
| 8.1 | mean Dx/eps 0.40-0.42, 20000 episodes, margins +-2% | `sim2/e1.json` | clean rerun |
| 8.1 | mean Dx/eps 2.00, 2.98, 3.64, 4.10; worst Dx/eps 9.8 -> 11.3, two taps already 11.3 | `sim2/e2.json` | clean rerun |
| 7 | mean Dx/eps 2.01, 4.30, 3.32; worst velocity deviation/eps 112.5, so deviation about 1.12e-3 at eps 1e-5 | `sim2/e3.json` | clean rerun |
| 8.1 | friction peak 0.028, 0.025, 0.023 | `sim2/friction_map.log` / `.json` | clean rerun |
| 8.1 | coupling -0.23, -0.03; fitted exponents per tap 0.499 to 0.540; two walls 0.50, 0.28, 0.13, 0.06, 0.01 | `sim2/close_coupling.log`, `sim2/close_contacts.log`, `sim2/two_walls.log` | clean rerun Dec 19, logs and json identical |
| 8.1 | sup 0.1133, 0.1132; sup/sqrt(eps) 2.54, 2.45; E delta/eps 37.69-39.41; E[G]/(kappa D) 0.662; parameters rho 0.8, rhobar 1.5, b = K = 1, tau 12, 60 events | `proof/tighten_checks.log`, `proof/tighten_checks.py` | clean rerun |
| 8.2 | exponent 0.507; coupling +0.215/+0.031, -0.226/-0.032, 0.000; exponents 0.50, 0.25, 0.13, 0.07, 0.04; averages 1.00-1.13; rounding 1e-16 | `sim3/peg2d_selftest.log`, `sim3/peg2d_coupling.log`, `sim3/peg2d_close.log`, `sim3/RESULTS.md` | clean rerun |
| 8.3 | 0.50, 0.25, 0.12, 0.06, 0.03; 1.0 s ranges; 0.48-0.52; averages 1.00-1.10; 24 configurations | `sim4/expA_close_{both,one}.log`, `sim4/RESULTS.md` | clean rerun |
| 8.4 | c = 0.022; at stiff contact k = 1e8, intermediate slopes 0.50-0.55 rising to about 0.71-0.74 at largest margins, not claimed at k = 1e6 or 1e4; crossover D of order tau a/sqrt(k), gain tau sqrt(k); h*/(a/k) = 0.9992 at k = 1e8; onset 2e6 (h-h*)^1.5 | `sim6/drake_graze_*.log`, `sim5/mj_threshold.log`, `sim5/mj_onset.log`, `sim5/mj_graze.log` | sim5 and sim6: clean rerun Dec 19, identical |
| 8.5 | 86.5% expert success (173 of 200), 173 demos, 15/30, 0/30, largest D/eps 560 at eps 1e-6 (mean 55.4, median 0.046), 20 seeds, 11 reached, 88 windows, slopes 1.01 / 0.52 / 0.46, 18% / 40% / 0%, 10-100 micrometres, slip 1e-5 m | `sim7/RESULTS.md`, `sim7/eval_*.log`, `sim7/drift_mlp_default_summary.txt`, `sim7/drift_mlptight_summary.txt` | **not rerun** |
| 8.6 | 5 mm clearance; flips 0.4%, 3.2%, 10%, 35%; 0.78; slope 1.1; 2% rattling, ~20 bounces, 3x per bounce, 1e8-1e11, 1e-13 | `sim8/RESULTS.md`, `sim8/drift8_mu1.0_th8.0_T80.json` | flips, 0.78 and slopes: clean rerun Dec 19 (MuJoCo 3.3.2), npz arrays identical, two fitted slopes equal to 2e-16 relative; rattling numbers not rerun |
| 9 | 104 axiom reports, 432 declarations replayed | `audit/verified.txt` | Lean audit log |
