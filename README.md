# contact-imitation-drift

How far does an imitation-learned robot policy drift from its expert when the task involves contact (impacts with walls and objects)? This repository holds the problem statement, the prior-work clearance, proof drafts, the simulators (own exact-event models, MuJoCo, Drake, and a learned policy in robosuite) and every result produced so far, with the corrections made along the way.

**Status (2026-12-18): working research record, not a paper.** The proofs are hand-written drafts. They are not machine-checked and not peer reviewed. The simulations are mostly toy models with a scripted expert and synthetic action error; one learned policy was tested in robosuite. Everything is simulation: no real robot was used. Prior-work clearance was done by web search and Semantic Scholar only (no Google Scholar). Read [CLAIMS.md](CLAIMS.md) before quoting any result.

## The problem

Recent theory explains why behavior cloning compounds error and why action chunking or noise injection fixes it, but only for smooth or incrementally stable dynamics. Contact breaks those assumptions, and contact-rich manipulation is where imitation policies fail in practice. Two groups state the contact case as open:

- Block, Jadbabaie, Pfrommer, Simchowitz, Tedrake, NeurIPS 2023 ([arXiv 2307.14619](https://arxiv.org/abs/2307.14619)), Discussion: the case where "discontinuities (or even non-smoothness) are allowed in the dynamics", for example contact dynamics.
- Zhang, Pfrommer, Pan, Matni, Simchowitz, ICLR 2026 ([arXiv 2507.09061](https://arxiv.org/abs/2507.09061)), Sec. 7: they believe their results extend to piecewise notions and leave a sharp characterization of the role of smoothness as open.

Full statement, setting and what counts as an answer: [PROBLEM.md](PROBLEM.md).

## What we found so far (all drafts, see CLAIMS.md for evidence and caveats)

For a robot whose closed loop is exponentially stable between impacts, with per-step action error of size eps:

1. **Worst case is order sqrt(eps), and that is tight**, when contact events are spaced at least about log(1/eps)/(2 log(1/rho)) steps apart. A single grazing touch forces it, for any chunk size.
2. **At a fixed spacing the worst case over geometries does not shrink at all** after about log2 log(1/eps) events (Proposition 1b).
3. **The average stays order eps** at a fixed, eps-independent spacing, if each contact's margin has a bounded density given the incoming deviation (assumption AC; holds when part of the contact geometry is unseen by the policy, can fail for vision policies whose error correlates with geometry). So the smooth-case imitation-gap rate survives impacts on average.
4. **Separated contacts do not compound**: the sup over the horizon is the largest single jump.
5. **Close contacts chain only if the impact pushes the learner toward the next contact** (Proposition 3b, sign condition). Simulated: one wall with overdamped control never chains (exponent 0.50 at every tap); two opposite walls with close spacing halve the exponent per tap (0.50, 0.28, 0.13, 0.06, 0.01 vs predicted 0.5, 0.25, 0.125, 0.0625, 0.031). The 2D peg-in-hole check (`sim3/`) gives the same pattern: coupling +0.215 (alternating walls) and -0.226 (same wall) at 0.5 s; exponent per tap 0.50, 0.25, 0.13, 0.07, 0.04 with alternating walls, 0.50 on every tap with one wall; averages linear in every setup.
6. **Chunks hurt at a graze**; restarting the chunk right after impact trims the mean and p90 by 20-25% but not the worst case.
7. **Several frictionless contacts in n dimensions**: same statements, using the classical many-degree-of-freedom grazing map (cited, not re-derived). **Corners** (sequential Newton impacts): worst case O(1), average linear (by hand only). **Friction**: one 1D stick-slip simulation shows no square-root effect; no theorem.
8. **A rigid tilting peg with Coulomb friction** (`sim4/`, 24 configurations) shows the same pattern as 1D and 2D: friction (mu 0.3) and tilt changed nothing measurable.
9. **Soft contact in real engines caps the effect rather than removing it.** Drake (`sim6/`): deviation ~ h^1.5 for grazes shallower than a/k, square-root law above (a = acceleration away from the wall, k = contact stiffness per unit mass). MuJoCo (`sim5/`): exactly zero force below a depth close to a/k, then the same h^1.5 onset and square-root law. So the worst-case gain peaks near eps ~ a/k at about sqrt(k/a).
10. **A learned chunked policy in robosuite NutAssemblySquare** (`sim7/`, simulation only): with tight solver settings the typical window is linear (slope of the median 1.01), but 18% to 40% of windows show jumps of about 10 to 100 micrometres for eps between 1e-6 and 1e-4, so the worst case is worse than square root (slope of the max 0.46) and the mean is not linear (0.52). This fits chained, closely spaced contacts, but **the cause of the jumps is not explained**. Robosuite's default solver settings add a numerical floor that dominates small perturbations. **The diffusion policy trained here failed all 30 evaluation runs**, so only the chunked MLP was measured.
11. **A tight slot that jams** (`sim8/`, MuJoCo, 5 mm clearance, friction 1.0, the only tested value that jams): jam-or-insert flips are absent for eps up to 1e-6, then appear in 0.4%, 3.2%, 10% and 35% of 1000 starts at eps 1e-5 to 1e-2. Each flip moves the peg by about 0.78, so the worst case does not shrink with eps (exponent 0), while the flip rate grows about linearly. The median stays linear. About 2% of runs rattle between the walls about 20 times, with the sensitivity growing about 3x per bounce (to 1e8 to 1e11), so for those runs the deviation reaches the clearance scale for any eps above about 1e-13. The interleaved jam and insert bands near the boundary move with the time step and contact softness, so their positions are not converged.

### What is credited to prior work, not claimed

- The square-root jump at a grazing impact: Nordmark (1991); di Bernardo, Budd, Champneys & Kowalczyk (2008), discontinuity mappings. Many-DOF version: Fredriksson & Nordmark (1997).
- sqrt(eps)-sized responses to noise near grazing: Simpson, Kuske & Hogan ([arXiv 1207.2703](https://arxiv.org/abs/1207.2703)); Simpson & Kuske ([arXiv 1502.02724](https://arxiv.org/abs/1502.02724)).
- Propagation of the square-root term through later impact iterates: Simpson & Ghosh ([arXiv 2602.22797](https://arxiv.org/abs/2602.22797)); Ghosh & Simpson ([arXiv 2510.16218](https://arxiv.org/abs/2510.16218)).
- Anti-concentration ("directional smoothness") to tame discontinuities in learning, and the corner technique: Block, Simchowitz & Tedrake ([arXiv 2301.11187](https://arxiv.org/abs/2301.11187)).

The new part, as far as the clearance found, is the imitation-learning statement: the tight worst case and its spacing condition, the linear average under per-event anti-concentration, no compounding across separated events, the sign condition for chaining, and the chunking constant. Details and queries: [CLEARANCE.md](CLEARANCE.md).

### Open gaps, stated plainly

- **Not machine-checked.** Installing Lean was blocked twice by the workspace safety check; no workaround was tried. Key algebra is checked with sympy and by simulating the abstract recursion.
- **No real robot.** Every result is simulation. The one learned policy is a small chunked MLP (no transformer or CVAE) trained on 173 scripted demonstrations, 50% success; the diffusion policy never succeeded.
- **The robosuite jumps are unexplained.** One examined jump is a 1e-5 m slip of the nut in the grasp within one control step; MuJoCo's multiccd flag did not remove it. Which contact event causes each jump was not isolated.
- **Toy models.** 1D wall, 2D point peg and a rigid tilting peg in a chamfered hole, scripted expert, Gaussian action error. The 2D model is close to the 1D one (diagonal controller, 5 degree chamfer couples the axes weakly), so it confirms the 1D results rather than adding new physics; a point peg cannot jam or wedge. In the rigid-peg runs the expert never tilts, so tilt comes only from the learner's error.
- **Clearance is web-level.** No Google Scholar; Semantic Scholar citer sweep of arXiv 2301.11187 not done; arXiv 2611.19679 not read. Scoop risk is high: the posing groups say they expect the extension.
- **Rattling has no bound.** No bound on the number of bounces or the growth per bounce is claimed, and the jam-or-insert band positions in `sim8/` are not converged.
- **Not covered:** jamming in a rigid Coulomb model (non-unique), other slot geometries and compliances, a non-diagonal controller, chaining isolated in robosuite, lift-off from persistent contact, Zeno chatter, single wall under a lightly damped (ringing) controller (sign unresolved), checking assumption AC on real manipulation data.

## Repository layout

| Path | What it is |
|---|---|
| [PROBLEM.md](PROBLEM.md) | Problem statement, sources, setting |
| [CLEARANCE.md](CLEARANCE.md) | Prior-work ledger: dates, queries, sources, verdicts, unchecked items |
| [CLAIMS.md](CLAIMS.md) | Claim-to-evidence map with status of each result |
| [LOG.md](LOG.md) | Dated research log, including corrections |
| [proof/PROOF_1D.md](proof/PROOF_1D.md) | 1D theorems and proofs (Lemmas 1-2, Theorems 1-2, Props 1b, 3, 3b, chunking) |
| [proof/PROOF_GENERAL.md](proof/PROOF_GENERAL.md) | n-D, several contacts, corners (Prop 4), friction check |
| `proof/*.py`, `*.log` | Symbolic and recursion checks |
| [sim/](sim/RESULTS.md) | First toy simulator (fixed-step contact, BC with a random-feature learner) |
| [sim2/](sim2/RESULTS.md) | Event-accurate vectorized simulator and all experiments, including closely spaced contacts |
| `sim2/exact_sim_v1_buggy.py`, `sim2/v1_buggy_outputs/` | Kept on purpose: the version that missed shallow impacts, and its outputs |
| [sim3/](sim3/RESULTS.md) | 2D chamfered peg-in-hole simulator: self-tests, impact-to-next-contact coupling, closely spaced contacts. `peg2d_v1_buggy.py` is the version with a false-hit bug, kept on purpose |
| [sim4/](sim4/RESULTS.md) | Rigid tilting peg with Coulomb friction in the same hole (24 configurations) |
| [sim5/](sim5/RESULTS.md) | Grazing in MuJoCo 4.2.0: zero-force dead zone, onset, square-root law |
| [sim6/](sim6/RESULTS.md) | Grazing in Drake 1.60 (compliant point contact) |
| [sim7/](sim7/RESULTS.md) | Learned chunked policy in robosuite NutAssemblySquare: demos, trained weights (2.4 MB and 7.9 MB), drift runs, diagnostics |
| [sim8/](sim8/RESULTS.md) | Tight slot with jamming in MuJoCo 3.3.2: outcome map, drift over 1000 starts, rattling. `boundary.py`, `divergence.py`, `jumpstep.py`, `slivers.py` ran on a buggy first contact model and are kept only as a record |
| `search/` | Original working notes: robotics open-problem search ledger and candidate cards |
| `tests/` | Fast pytest checks |
| `scripts/reproduce.sh` | Reruns checks and experiments |

## Reproduce

Tested on Python 3.13 with numpy 2.5 and sympy 1.14.

The core checks need only `requirements.txt`. `sim5/` and `sim6/` need `requirements-engines.txt`; `sim7/` and `sim8/` need `requirements-robosuite.txt` in its own virtual environment (MuJoCo 3.3.2, because 4.2.0 breaks robosuite 1.5.2). The torch version used for training was not recorded.

```
python3 -m pip install -r requirements.txt
python3 -m pytest -q            # about 5 s
scripts/reproduce.sh quick      # proof checks, sim3 self-tests and tests, under 15 s
scripts/reproduce.sh full       # every simulator run, writes outputs into a scratch copy and diffs them
```

On 2026-12-18 these saved outputs were regenerated from a clean copy and matched exactly (all runs are seeded): `proof/tighten_checks.log`, every `sim/*.json`, and `sim2/{e1,e2,e3,margin_map,friction_map}.json`. The printed numbers of `symbolic_checks.py`, `recursion_check.py` and `sim2/lemma1_check.py` match those quoted in the proofs. `sim/run1.json` was produced with `python3 contact_bc.py 3` (3 seeds), not the default 5. The 1D closely spaced contact runs (`sim2/close_*`, `two_walls`, `coupling_crosscheck`) were copied as produced and not rerun for this snapshot. The 2D peg-in-hole outputs (`sim3/peg2d_selftest.log`, `peg2d_coupling.json` and `.log`, `peg2d_close.json`) were rerun from a clean copy and matched exactly; `peg2d_close.log` matched except the run times it prints. The rigid-peg runs (`sim4/expA_close_{both,one}.json`) were rerun from a clean copy and matched exactly (logs differ only in run times). `sim5/` to `sim8/` were not rerun: MuJoCo, Drake, robosuite and torch were not installed in the environment used to build the repo, and policy training takes too long.

## Process

Research workflow follows [research-checklist-pipeline](https://github.com/saiarung27/research-checklist-pipeline) (gates: search, shortlist, clear, freeze, solve, verify). Search and findings entries for this problem are also logged there on branch `claude/project-thread-hkaot2`.

Disclosure: the literature search, simulations and proof drafts were produced with an AI assistant (Claude) under the author's direction. Every result here should be independently checked before it is cited or submitted.

Author: Sai Arun Gunuganti. No license has been chosen yet; all rights reserved until one is added.
