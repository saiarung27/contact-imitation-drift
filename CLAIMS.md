# Claim-to-evidence map

Status labels: **CLASSICAL** (prior work, credited), **DRAFT PROOF** (hand proof in proof/, not machine-checked, not reviewed), **NUMERICAL** (simulation or numeric check only), **OPEN** (not settled). No claim here is peer reviewed or Lean-checked. Correctness, priority, reproducibility and empirical support are reported separately, as research-checklist-pipeline requires.

| # | Claim | Status | Evidence | Caveats |
|---|---|---|---|---|
| L1 | Grazing impact gives a velocity jump -(1+E) sqrt(2 a h) | CLASSICAL (Nordmark 1991) | sympy: `proof/symbolic_checks.py`, `tests/test_core.py`; simulator: `sim2/lemma1_check.py` (jump/sqrt(h) = 0.088 for E=0, 0.132 for E=0.5, ratio 1.50 = (1+E) law, h = 1e-9..1e-6) | Proved for locally constant acceleration; general smooth case via cited discontinuity mapping |
| L2 | abs(sqrt(h1+) - sqrt(h2+)) <= 2 min(sqrt D, D/sqrt abs(m)) when abs(h_i - m) <= D | DRAFT PROOF | Case proof in PROOF_1D.md; 2e5 random cases, max ratio 1.38 | Elementary |
| T1 | Worst case sup delta = O(sqrt eps) if events spaced >= ~log(1/eps)/(2 log(1/rho)) steps; tight | DRAFT PROOF + NUMERICAL | PROOF_1D.md Thm 1; `sim2/margin_map.json` peak max Dx/eps 1.3, 3.3, 9.7 (E=0) at eps 1e-3..1e-5, x3 per decade; `proof/tighten_checks.log` sup/sqrt(eps) 2.45-2.54 | Toy 1D wall; abstract recursion |
| P1b | At fixed spacing, adversarial worst case reaches an eps-independent level after ~log2 log(1/eps) events | DRAFT PROOF + NUMERICAL | `proof/tighten_checks.log`: sup 0.113 for eps 1e-6..1e-12 | Adversarial margins in the abstract recursion |
| T2 | E delta_t <= C eps at fixed spacing under assumption AC (margin density given incoming deviation) | DRAFT PROOF + NUMERICAL | PROOF_1D.md Thm 2 (integral sympy-verified; random check max E[G]/(kappa D) = 0.662); `sim2/e1.json` mean Dx/eps 0.40-0.42 over eps 1e-2..1e-5; `tighten_checks.log` max E delta/eps 37.7-39.4 | AC corrected once (see LOG); AC unchecked on real data; can fail for vision policies |
| C2 | Expected imitation gap O(T eps) for Lipschitz cost | DRAFT PROOF (corollary of T2) | PROOF_1D.md | Same as T2 |
| P3 | Separated events do not compound; sup = largest single jump | DRAFT PROOF + NUMERICAL | `sim2/e2.json`: worst 9.8 vs 11.3 (E=0) for 1 vs 4 taps; final state unchanged | Stable-between-contacts assumption |
| P3' | Close events halve the Holder exponent per event (abstract model) | DRAFT PROOF + NUMERICAL | `proof/recursion_check.py` exponents 0.25, 0.125, 0.0625, 0.031 | Attained in abstract model |
| P3b | Close events chain only if the impact-to-next-margin coupling is positive | DRAFT PROOF (one-line) + NUMERICAL | `sim2/close_coupling.log` (one wall, coupling -0.23 at 0.5 s, -0.03 at 1.0 s); `sim2/close_contacts.log` (exponent 0.50 every tap); `sim2/two_walls.log` (0.50, 0.28, 0.13, 0.06, 0.01); 2D peg-in-hole `sim3/peg2d_coupling.log` (+0.215/+0.031 alternating walls, -0.226/-0.032 same wall, at 0.5/1.0 s) and `sim3/peg2d_close.log` (alternating walls 0.50, 0.25, 0.13, 0.07, 0.04; same wall 0.50 every tap) | Lightly damped single wall unresolved; 1D close-contact runs not rerun for this snapshot; 2D model nearly 1D (weak axis coupling), later alternating-wall grazes slightly past grazing from rounding growth |
| CH | Chunks raise the event constant; restarting after impact trims mean/p90 20-25%, not the worst case | DRAFT ARGUMENT + NUMERICAL | PROOF_1D.md Sec 7; `sim2/e3.json` mean Dx/eps 2.0 (k=1), 4.3 (k=10), 3.3 (k=10 restart) | Synthetic error, not trained chunked policy |
| GN | n-D, several frictionless contacts: T1, T2 hold with K summed over constraints | DRAFT PROOF (relies on cited many-DOF grazing map) | PROOF_GENERAL.md | Fredriksson & Nordmark 1997 cited, not read |
| P4 | Corners (sequential Newton): worst case O(1), average linear under impact-time-gap density | DRAFT PROOF (hand only) | PROOF_GENERAL.md | Technique from Block et al. 2301.11187; no simulation |
| F1 | 1D Coulomb stick-slip shows no square-root effect | NUMERICAL (one case) | `sim2/friction_map.log` peak max dev/eps 0.028, 0.025, 0.023 at eps 1e-3..1e-5 | Not a proof; 2D friction untested |
| E1 | Toy BC: chunking still helps under contact; hard wall makes worst 5% 2-4x worse | NUMERICAL (exploratory) | `sim/RESULTS.md`, `sim/bc_tap.json`, `sim/run1.json` | Coarse fixed-step simulator; blurred below delta ~1e-4; hit-fraction column in bc_tap.json is a known bug |
| E2 | 2D chamfered peg-in-hole (point peg, frictionless) reproduces the 1D picture: square-root law (exponent 0.507), Prop 3b sign pattern, halving with alternating walls, linear averages (exponent 1.00-1.13) | NUMERICAL | `sim3/` (self-tests in `peg2d_selftest.log`; coupling; close contacts); see `sim3/RESULTS.md` | Confirms, does not extend: diagonal controller, 5 degree chamfer; no orientation, jamming or friction; v1 false-hit bug fixed before use |
| O | Friction in general, lift-off, Zeno chatter, ringing single wall, AC on real data, trained policies, peg orientation and jamming, non-diagonal controllers | OPEN | - | - |

## Priority

CLEAN at web level for the imitation statements (see CLEARANCE.md); the square-root physics, noise-near-grazing and directional-smoothness technique are credited. Not cleared against Google Scholar.

## Reproducibility

Regenerated on 2026-12-18 from a clean copy, byte-identical: `proof/tighten_checks.log`, all `sim/*.json` (with `contact_bc.py 3` for run1.json), `sim2/{e1,e2,e3,margin_map,friction_map}.{json,log}`, `sim2/lemma1_check.py` output matches the numbers above. 1D close-contact runs copied as produced, not rerun. `sim3/` (2D peg-in-hole) rerun from a clean copy: self-test log, coupling json and log, close-contact json byte-identical; close-contact log identical except printed run times.
