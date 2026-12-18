# Research log

Dated entries, oldest first. Times are UTC as recorded in the working notes and are approximate. Corrections are kept, not overwritten. Full working notes: [search/ledger.md](search/ledger.md).

## 2026-12-17
- Sai's rules for this research: check that no one has solved a problem before any analysis; work only on problems no one has solved (no replication); prefer high-impact, widely needed problems; the checklist guides, it does not gate every step.

## 2026-12-18
- **Search, passes 1-2 (gates 0-2).** Seven robotics-math leads from recent papers; three open at web level (3RR pentad real count, k x k sliding squares hardness for k = 2..7, TC of theta-graph configuration spaces), four killed or parked. Cards in `search/candidates.md`. Sai judged them too niche and asked for urgent, high-citation problems.
- **Search, pass 3.** Scanned imitation-learning theory, neural Lyapunov/CBF verification, diffusion-policy theory, MAPF complexity. Selected: compounding error of behavior cloning under contact dynamics (stated open in arXiv 2507.09061 and 2307.14619). Scoop risk high.
- **Sai picked contact-dynamics imitation.**
- **Clearance, pass 4.** Read 2608.02547 and 2307.14619; Semantic Scholar citer sweeps (28, 41, 48 papers); author search. Verdict CLEAN at web level. Gaps: 2603.22713 full text, Google Scholar.
- **First toy simulator (`sim/`).** Grazing breaks EISS (velocity change ~ delta^(1/2), classical, reproduced as a sanity check). Chunking still helps under contact; a hard wall makes the worst 5% of chunked rollouts 2-4x worse. Conjecture: error compounds per near-grazing contact event.
- **Sai: "Build it."** Event-accurate vectorized simulator (`sim2/`).
- **sim2 results.** Equal-time velocity metric has a timing artifact near impacts; switched metrics. Worst case ~ sqrt(eps), confined to a margin window ~eps; mean linear. **Per-event compounding conjecture rejected**: no compounding across separated contacts. Restarting chunks at impact trims mean/p90 20-25%, not the worst case.
- **Clearance, check 3 (before proof, at Sai's order).** Square-root jump (Nordmark 1991), noise-near-grazing (Simpson-Kuske-Hogan) and directional smoothness (Block-Simchowitz-Tedrake) are prior work and credited. Imitation statement CLEAN for the narrowed claim.
- **Proof drafts.** `proof/PROOF_1D.md` (Lemmas 1-2, Theorems 1-2, Prop 3, chunking) and `proof/PROOF_GENERAL.md` (n-D, frictionless contacts).
- **Bug found and fixed.** sim2 v1 checked only substep end points and missed impacts shallower than ~1e-5. Fixed in `exact_sim.py`; v1 kept as `exact_sim_v1_buggy.py` with outputs in `v1_buggy_outputs/`. All experiments rerun; conclusions unchanged, small number changes. Regression test in `tests/test_core.py`.
- **Lean blocked (1st).** Installing the Lean toolchain was refused by the workspace safety check.
- **Sai: "Continue do what's necessary."** Lean install retried and **blocked again**; not worked around. Proofs remain unchecked by machine.
- **Correction 1 (Theorem 1 scope).** The sqrt(eps) worst case needs event spacing ~log(1/eps)/(2 log(1/rho)). At a fixed spacing, adversarial margins drive the worst case to an eps-independent level after ~log2 log(1/eps) events (new Prop 1b, checked in `proof/tighten_checks.py`).
- **Correction 2 (Theorem 2 assumption).** Conditioning the margin density on the whole past was impossible (the margin is a function of the expert state). Replaced by assumption AC: density conditional on the incoming deviation. Sufficient: an unseen random offset in contact geometry. Removed an unneeded condition M >= sup D.
- **Corners and friction.** Prop 4 (corners, sequential Newton impacts): worst case O(1), average linear, by hand only. 1D Coulomb stick-slip (`sim2/friction_map.py`): no square-root effect, one case.
- **Closely spaced contacts (pass 10).** One wall, overdamped control: no chaining at any spacing (exponent 0.50 per tap); measured coupling from impact to next margin is negative (-0.23 at 0.5 s, -0.03 at 1.0 s). Two opposite walls, close spacing: exponent halves per tap (0.50, 0.28, 0.13, 0.06, 0.01), then saturates, matching Props 3 and 1b. Average case linear everywhere (exponent 1.00-1.07). New Prop 3b: chaining iff the coupling is positive. Lightly damped single wall unresolved. Dynamics-side related work (Simpson & Ghosh 2602.22797) credited.
- **Repository created** (this repo) with all of the above. All saved outputs except the close-contact runs were regenerated from a clean copy and matched byte for byte.
- **In progress at the time of this snapshot:** 2D peg-in-hole simulator.
