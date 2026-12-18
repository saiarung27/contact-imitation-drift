# Robotics/physical-AI open problems: search and clearance ledger
Started 2026-12-18 (UTC). Thread: "Find an unsolved robotics math problem to work on".
Guide: saiarung27/research-checklist-pipeline (discovery.md, candidate.md). Tools: WebSearch/WebFetch only
(arxiv.org, semanticscholar blocked for curl; WebFetch on arxiv rate-limited at times).

## Leads found (pass 1, 2026-12-18)
1. Mono-monostatic polyhedron with few faces (Schettini Gherardini, arXiv 2609.07827, Sec 6: "<=20 faces?", "<10^3 faces?").
   -> KILL (crowded): 112- and 114-face certified preprints (alphaxiv, Dec 2026), Left to Solve listing, public search repo
   github.com/batmanvane/mono-monostatic-search. Active race.
2. Knudsen, "Farber's conjecture and beyond" (arXiv 2402.03022v2, 26 Jun 2024), Sec 5 Problem 3: "Calculate TC(B_k(Theta_3)) for large k";
   Problem 1 unordered stability with non-separating trivalent vertices ("probably the most interesting open problem").
   Citation search (web) found no solution; 2302.04346 published J Appl Comput Topology 2026 (page not readable).
3. Grasegger, "Explorations on the number of realizations of minimally rigid graphs" (arXiv 2502.04736, Feb 2025):
   conjecture c_2(G) >= 2^(n-2) for all minimally rigid graphs (from Grasegger-Koutschan-Tsigaridas Exp Math 2020; Jackson-Owen DAM 2019),
   verified n<=13. Conjectures 1,3,4 PROVED by Dewar-Nixon-Smith arXiv 2602.20766 (v2 2026-09-17); Conjecture 2 (sphere) status unclear.
4. Abrahamsen et al., "Reconfiguration of unit squares and disks: PSPACE-hardness in simple settings", SoCG 2025 (LIPIcs 332, paper 1; arXiv 2412.21017):
   PSPACE-complete for 8x8 squares in simple grid polygons; "the cases k in {2,...,7} remain an interesting open problem"; unit disks in a simple polygon also open.
   Follow-ups checked: 2603.05203 (constant moves; different), 2611.37557 (tilt particles; cites only in passing). 2612.26684 UNCHECKED (arXiv fetch rate-limited 3x).
5. Wampler-Husty-Hauenstein, "Sixth-order singularities of the 3RR planar pentad mechanism" (Springer chapter 10.1007/978-3-032-10510-3_17; preprint on Hauenstein's page):
   72 complex solutions for general four-bar; "It is unknown at this time what the maximum number of real solutions can be ... an even number <= 72."
6. Wenger-Chablat cuspidal review (arXiv 2210.05204): "identification of all cuspidal robots is still an open issue"; 6R open. Too broad -> PARK.
7. Line-of-sight pursuit in simple polygons (Berry et al. 1508.07603): one pursuer known for monotone/scallop polygons; general simple polygon open in 2015, not yet cleared.

## Clearance pass 2 (2026-12-18)
- (5) 3RR pentad real count: venue = Advances in the Mathematics of Robotics (3rd IMA Conf. Mathematics of Robotics), Springer Proc. Adv. Robotics vol 39, 2026, pp 155-163
  (per Hauenstein preprint page). Searches: "Sixth-order singularities" pentad; "3RR pentad multiplicity six real"; citations of Husty 2023
  "Multiple solutions of direct kinematics of 3-RPR" (Springer 978-3-031-45705-0_58). Only related newer work: Zhao-Nawratil arXiv 2605.02434 (May 2026),
  flexion orders 1-2 of 3-RPR; does not address multiplicity-6 or real counts. Springer pages unreadable (redirect). Verdict: OPEN as of 2026-12-18 (web-level).
- (4) k x k squares: Discussion confirms "k in {2,...,7} remain an interesting open problem"; authors call 8x8 a stepping stone; unit disks in simple polygons
  "natural next question", likely needs different techniques. Pith page lists no citing works. 2603.08537 (sliding cubes) unrelated.
  2612.26684 "Parameterized Complexity of Connected Robot Reconfiguration" title only, body UNREAD (fetch limit). Verdict: OPEN (web-level), one source unchecked.
- (2) Theta_3: no later solution found in two searches. Verdict: OPEN (web-level). Poor tractability fit.
- (3) Grasegger 2^(n-2): open per 2502.04736; Dewar-Nixon-Smith 2602.20766 proves Conj 1,3,4, does not discuss 2^(n-2). PARK (route unclear, compute heavy).
- (7) line-of-sight pursuit: PARK, not cleared, proof-only problem.

## Scores (reader value / tractability / verification / fallback, 0-2)
- (5) 3RR pentad: 1/2/2/2 = 7 -> SELECT (recommended)
- (4) k x k squares: 2/1/1/2 = 6 -> second choice
- (2) Theta_3 TC: 2/0-1/1/1 -> PARK (stretch)

## Pass 3 (Dec 18, 2026): high-impact physical-AI problems (Sai: "citation magnets, burning problems")

Area scan, honest read:
- Imitation learning theory (behavior cloning, action chunking, compounding error): hottest math-for-robotics area right now. Big labs active (Simchowitz/CMU, Pfrommer, Jadbabaie/MIT, Matni/Penn, Levine/Berkeley). Crowded, but one stated gap looks unclaimed.
- Neural Lyapunov / CBF verification: active but mostly engineering scale-up (2511.06341, 2605.07757, 2410.16281). No crisp open math statement found. PARK.
- Diffusion policy theory: many method papers, no author-stated open math problem found in this pass. PARK.
- MAPF complexity (Geft 2305.16303): open questions narrow, low audience. KILL for this goal.

Candidate D (SELECT): compounding error of behavior cloning under non-smooth / contact / piecewise dynamics.
- Source: Zhang, Pfrommer, Pan, Matni, Simchowitz, arXiv 2507.09061 (ICLR 2026), Sec 7: "we believe our results should extend to piece-wise notions (Block et al., 2023)" and "we leave a sharp characterization of the role of smoothness and control-theoretic quantities in IL as an open problem". Their noise-injection result (Thm 2) needs smooth dynamics; action chunking result (Thm 1) needs open-loop EISS + Lipschitz policy.
- Related: Simchowitz, Pfrommer, Jadbabaie 2503.09722 (COLT 2025) Sec 6 open question (a); Lazzati...Levine 2608.02547 (Aug 3, 2026) explains chunking, no non-smooth treatment seen in abstract; Cao & Xie 2603.20538 uses local probabilistic EIISS, linear examples, no contact/hybrid treatment.
- Clearance (web level, Dec 18): 4 searches for BC compounding-error guarantees under non-smooth/hybrid/contact/complementarity dynamics found none. Near-misses: MPC imitation (2306.01914, 2410.00859), Dual Q-DM 2603.22713 (abstract shows no system class). UNCHECKED: full texts of 2608.02547 and 2603.22713; Google Scholar citers of 2507.09061.
- Scoop risk: HIGH. The original authors say they expect it to extend; they may already be on it.
- Why it matters: contact-rich manipulation is where BC policies fail in practice; theory currently assumes smooth or incrementally stable dynamics that contact breaks.
- Tractable start: toy piecewise-affine systems (pushing/impact in 1-2D). Simulate BC with and without chunking to see whether the exponential gain survives; then try to prove an upper bound under piecewise incremental stability, or a lower bound showing it fails. Laptop scale. Lean: poor fit (analysis/probability), proof by hand + numerics.
- Scores: reader value 2, tractability 1, verification 1, fallback 2 (a clean lower-bound example alone is publishable-ish). Total 6.

Candidate E (PARK): Pitfalls 2503.09722 open question (a) "When precisely can complex policies mitigate compounding error?" Very high value, very crowded, broad. Not a one-person first attack.

Honest note for Sai: no problem is both "burning, citation magnet" and safe from big labs. D is the best overlap found. Citations depend mostly on venue (COLT/CoRL/NeurIPS) and execution.

## Pass 4 (Dec 18, 2026, ~13:00 UTC): full clearance of Candidate D after Sai picked it

Verdict: CLEAN at web level, with two gaps (below).

Read in full or in the relevant part:
- Lazzati, Stachowicz, Chen, Metelli, Wagenmaker, Levine, arXiv 2608.02547v1 (Aug 3, 2026). Theorems 1-2 assume deterministic, 1-Lipschitz dynamics. Sec 4.2: "these results rely on the assumption that dynamics are smooth". App B.3 argues smoothness holds on Robomimic square "with rare exceptions mostly due to interaction with objects". Contact not analyzed. Does not solve D; supports that it is open.
- Block, Jadbabaie, Pfrommer, Simchowitz, Tedrake, arXiv 2307.14619 (NeurIPS 2023). Assumption 3.1 requires smooth dynamics (bounded gradients and Hessians). Discussion lists as open the case where "discontinuities (or even non-smoothness) are allowed in the dynamics; these arise for example, when considering contact dynamics". So two independent statements of openness (2023 and 2026).

Citation sweeps (Semantic Scholar API, Dec 18):
- Citers of 2507.09061: 28. None is a theory paper on contact. Relevant empirical: Goyal 2610.01626 (Oct 1, 2026) measures the open-loop stability assumption on 12 manipulation tasks: confidently stable states are rare, amplification common. Supports the need for theory beyond EISS.
- Citers of 2503.09722: 41. Checked the contact/theory ones: Zhu & Zhang 2612.05635 (Dec 4, 2026, v2 Dec 7) is EMPIRICAL: 74-95% of failures happen in free space between contacts; contact constraints can damp deviations. No theorems. Seo 2604.14484 (BC under PD control, theory) is linear/scalar PD, no contact. Park & Levine 2610.07056 (Behavioral Cloning Mystery) is an empirical benchmark. Xu et al 2603.22713 is value-based IL (Bellman constraints), abstract silent on contact.
- Citers of 2307.14619: 48. None about BC theory for contact (only 2403.03639 contact plans, 2504.01766 multi-step prediction, unrelated).
- Author search (Simchowitz, Pfrommer, T. Zhang, Matni + contact/hybrid/nonsmooth): nothing new.

Gaps: full text of 2603.22713 not read (arXiv fetch limit, alphaxiv shows abstract only); Google Scholar not checked (Semantic Scholar only, which can lag by weeks).

Sharpening from reading (my own reasoning, to be checked):
- Zhang et al Thm 1 (chunking) needs open-loop EISS + Lipschitz policy, not smoothness. For CONTINUOUS piecewise-affine dynamics (soft contact, Lipschitz flow) with a common incremental Lyapunov function, Thm 1 likely extends almost directly. So the real open core is (a) discontinuous dynamics: impacts/resets, Coulomb stick-slip, where flow sensitivity jumps (saltation) and EISS fails near grazing; (b) Thm 2 (noise injection), which uses smoothness.
- 2612.05635 finds contact can DAMP deviations. So the answer may be two-sided: contact can help (constraint contracts) or hurt (impact timing amplifies). A theory should say which.

## Pass 5 (Dec 18, 2026, ~13:40 UTC): first toy simulation done
See sim/RESULTS.md. Short: (1) grazing contact breaks the Lipschitz/EISS assumption (velocity change ~ delta^(1/2)), a classical fact reproduced as a sanity check; (2) chunking still helps under contact in the toy, but a hard wall makes the worst 5% of chunked rollouts 2-4x worse; (3) conjecture: compounding happens per near-grazing contact event, and contact-aligned chunk boundaries should help.
Extra clearance check: Smilovich, Polani, Tiomkin arXiv 2612.17195 (saltation-corrected gradients for model-based RL, Dec 2026) gives no compounding-error bounds and does not cover imitation; no overlap.

## Pass 6: exact-contact simulator (Dec 18, 2026, ~14:30 UTC)
Sai said "Build it". Built sim2/ (event-accurate wall, vectorized). Full results in sim2/RESULTS.md.
- Equal-time velocity metric is broken near impacts (timing artifact); switched to Dx and impact-masked dv.
- Worst case scales like sqrt(eps), confined to a margin window of width ~eps; mean over spread margins stays linear.
- No compounding across contact events: deviation after N grazing taps is the max of per-tap jumps; final state unaffected.
  Per-event compounding conjecture: rejected (for dynamics stable between contacts).
- Chunking hurts at grazing; restarting chunks after impact trims mean/p90 ~20-25%, not the worst case.
- Bouncy-wall outliers come from grazing second bounces.
- Quick check of the "anti-concentration of margins" angle: no prior match found (WebSearch Dec 18; Li & Chou 2602.09368 is smoothing for planning, not IL).
Next: proof sketch of (a) sqrt worst case, (b) O(eps) expectation under margin density bound, in 1D first.

## Pass 7: prior-work check for the proof (Dec 18, 2026, ~14:05 UTC)
Sai asked for a check before any proof or Lean. Question: has anyone turned the grazing square-root effect into error bounds for imitation learning, behavior cloning or learned control?
Verdict: CLEAN for the narrowed claim (see below). Not a KILL.
Already known (must be credited, not claimed):
- Square-root jump at grazing: Nordmark 1991; di Bernardo et al. 2008 (discontinuity mappings).
- Noise of size eps near grazing gives sqrt(eps)-sized invariant densities: Simpson, Kuske & Hogan, "Stochastic regular grazing bifurcations", arXiv 1207.2703 (2012); Simpson & Kuske arXiv 1502.02724 (2015). Physics only, no control/learning.
- Anti-concentration ("directional smoothness") tames discontinuities for learning PWA dynamics (prediction/simulation regret): Block, Simchowitz & Tedrake, arXiv 2301.11187 (2023). No impacts, no imitation.
- Policy-side discontinuities with positive-density assumptions in BC: Cao & Xie, arXiv 2603.20538 (2026). Dynamics assumed stable/smooth.
- Zhang et al. arXiv 2507.09061 v5 (Nov 2025 stamp): "we believe our results should extend to piece-wise notions (Block et al., 2023)"; smoothness listed as open. Belief, no proof; impacts not mentioned.
- Xu et al. arXiv 2603.22713 (Mar 2026): return-gap / Bellman constraints; no dynamics smoothness content. Not a threat.
- Li & Chou arXiv 2602.09368: smoothing error for planning, not imitation.
Open and unclaimed as far as found: compounding-error theorem for imitation/chunking under impact (hybrid reset) dynamics: tight sqrt(eps) worst case, O(eps) expectation under per-event margin anti-concentration, no compounding across well-separated events, Holder-exponent degradation for closely spaced grazes, chunking constant.
Gaps: Semantic Scholar/OpenAlex APIs blocked from shell (citer sweep of 2301.11187 not done); Google Scholar not checked; arXiv 2611.19679 (collision-time feedback regularity) not read (fetch rate limit).

## Pass 8: proof drafts (Dec 18, 2026, ~14:40 UTC)
- proof/PROOF_1D.md: Lemma 1 (sqrt jump, sympy-verified), Lemma 2, Theorem 1 (worst O(sqrt eps), tight), Theorem 2 (E delta = O(eps) under margin density), Prop 3 (no compounding if separated; Holder exponent halves per clustered graze), chunking.
- proof/PROOF_GENERAL.md: n-D, several frictionless contacts, via classical many-DOF grazing map (Fredriksson & Nordmark 1997, cited not read). Friction, corners, tangential lift-off, Zeno chatter excluded/open.
- Checks: symbolic_checks.py, recursion_check.py (adversarial sup/sqrt(eps) ~2.5 constant; mean sup/eps bounded ~48-57), sim2/lemma1_check.py (jump/sqrt(h) constant 0.088 (E=0), 0.132 (E=0.5); ratio 1.50 = (1+E) law).
- BUG FOUND AND FIXED in sim2/exact_sim.py: v1 missed impacts shallower than ~1e-5 (end-of-substep check only). v1 kept as exact_sim_v1_buggy.py, old outputs in sim2/v1_buggy_outputs/. All experiments rerun; conclusions unchanged; small number changes.
- Lean: install of the Lean toolchain (elan) was blocked by this workspace's safety check; needs Sai's approval.

## Pass 9: tightening pass, corners, friction check (Dec 18, 2026, ~15:10 UTC)
- Sai (via coordinator, 14:42 UTC): "Continue do what's necessary". Retried the Lean install (download elan-init.sh, then run it): the run was BLOCKED again by the workspace safety check. Not worked around. Lean check still not done.
- Correction to Theorem 1 scope: the sqrt(eps) worst case NEEDS event spacing of about log(1/eps)/(2 log(1/rho)) steps. At a fixed spacing, adversarial margins drive the worst case to an eps-independent level after ~log2 log(1/eps) events (new Proposition 1b; tighten_checks.py: sup 0.113 for eps 1e-6..1e-12, matching prediction). Prop 3 generalized: exponent halves per event whenever spacing is below that threshold, not only back to back.
- Correction to Theorem 2 assumption: conditioning on "everything up to t_j" was impossible (m_j is a function of the expert state). Replaced by (AC): margin density conditional on D_j; sufficient condition = independent unseen offset in contact geometry; can fail for vision policies whose error correlates with geometry. Removed the condition M >= sup D (bound E[G|D] <= kappa D holds for all D; sympy + 2e4 random checks, max ratio 0.662). Theorem 2 holds at an eps-independent spacing (checked: max_t E delta/eps 37.7-39.4 for eps 1e-4..1e-10).
- New Proposition 4 (corners, sequential Newton impacts): worst case O(1); average linear under density of the impact-time gap. Technique is Block et al.'s; by hand only.
- Friction (sim2/friction_map.py, 1D Coulomb stick-slip, exact events): peak max dev/eps 0.028, 0.025, 0.023 at eps 1e-3..1e-5, flat: no square-root effect in this case. One case only, not a proof.

## Pass 10: closely spaced contacts in simulation (Dec 18, 2026, ~15:40 UTC)
- Sai (via coordinator): go ahead without waiting. Ran sim2/close_contacts.py, close_coupling.py, two_walls.py (+ underdamped variants, coupling_crosscheck.py).
- One wall, overdamped control: no chaining at any spacing (exponent 0.50 every tap). Cause measured: an overshoot bounces the learner back, so the next margin moves to the miss side (coupling -0.23 at 0.5 s, -0.03 at 1.0 s, exactly linear).
- Two opposite walls, alternating taps, close spacing: exponent halves per tap, 0.50, 0.28, 0.13, 0.06, 0.01 (1 s) and 0.50, 0.26, 0.14, 0.09, 0.05 (0.5 s), vs predicted 2^-n, then saturates (Prop 1b). 4 s spacing: 0.5 every tap.
- Average case (margins +-2%): mean deviation linear in eps (exponent 1.00-1.07) in every setup.
- New Prop 3b: close events chain iff the impact-to-next-margin coupling is positive (aligned). Proof sketch is one line (sqrt monotone); the condition is the new content.
- Unresolved: single wall with a lightly damped (ringing) controller; one coupling measurement positive, but tuning failed and a noisy check showed no chaining. Not claimed.
- Clearance for Prop 3b (two web searches, Dec 18): dynamics side related: propagation of the sqrt term through later iterates, which vanishes at resonance (Simpson & Ghosh arXiv 2602.22797, Feb 2026; Ghosh & Simpson arXiv 2510.16218). Credited. No imitation/learning result with this sign condition found (GrOMP arXiv 2512.03347 and a BC connector study arXiv 2602.22100 are empirical/standard bounds). No Google Scholar.

## Pass 11: 2D chamfered peg-in-hole (Dec 18, 2026, ~16:30 UTC)
- Coordinator relay (14:59 UTC): build the 2D peg-in-hole simulation without waiting. Built sim3/peg2d.py (exact events, self-tested).
- Simulator bug found in v1 (false end-of-substep hit from rounding after an impact, snapping runs onto the wall; average became noise-independent). Fixed; v1 kept as peg2d_v1_buggy.py; no v1 numbers used.
- Results: Prop 3b sign pattern holds in 2D (coupling +0.215/+0.031 alternating walls, -0.226/-0.032 same wall, at 0.5/1.0 s). Exact grazes: exponent halves per tap with alternating walls, stays 0.5 with one wall or 4 s spacing. Averages linear everywhere.
- Honest limit: with a diagonal controller and 5 deg chamfer, the 2D model is nearly the 1D lateral model; it adds a check, not new physics. Point peg: no jamming/wedging, no friction.
- No new prior-work search this pass (same claim as pass 10).

## Pass 12: friction + tilt, real engines, learned policy (Dec 18, 2026, ~17:30 UTC; in progress)
- Coordinator relays: 15:12 UTC (friction and tilt now) and 15:19 UTC (Sai: "Do both": Drake + MuJoCo rerun, and a learned chunked policy on a standard insertion task, CPU only; clearance first; no real robot, say so).
- Clearance for the engine / learned-policy step (web, Dec 18): nobody found measuring how imitation-policy drift scales with error size near grazing contact in a real engine or with a learned policy. Related, to credit: Goyal arXiv 2610.01626 (per-state amplification in action chunking, 12 tasks; no contact analysis, no scaling in error size); Lazzati et al. arXiv 2608.02547 (smooth dynamics assumed); Park & Levine arXiv 2610.07056 (OCBench; contact not analyzed); Seo arXiv 2604.14484 (BC under PD control, linear; contact named as future work); Ma, Ing, Banerjee, Wiercigroch, Pavlovskaia 2008 (soft-impact normal forms: exponent 1/2 or 3/2) for the compliant mechanism. No Google Scholar.
- sim4/rigidpeg.py (rigid tilting peg, Coulomb friction, exact events, self-tested). Experiment A, 24 configs (mu 0/0.3, E 0/0.5, spacing 0.5/1/4 s, one wall / alternating walls): identical pattern to 1D/2D. Alternating walls 0.5 s: graze exponents 0.50, 0.25, 0.12, 0.06, 0.03; one wall or 4 s: ~0.49-0.52 every tap; averages exponent 1.00-1.10 everywhere. Friction and tilt change nothing measurable here. Caveat: the tuned expert never tilts (0.00 deg), so tilt is only excited by the learner's error.
- MuJoCo 4.2.0 (sim5): soft contact has an exact dead zone. Grazes shallower than about a/k give exactly zero contact force and zero deviation (a = acceleration away from the wall at the apex, k = contact stiffness per unit mass). Bisection: threshold/(a/k) = 0.9992 at k=1e8, 0.72 at 1e6, 0.62 at 1e4, 0.63 at 1e6 with damping (ratio -> 1 as k grows). Mechanism: MuJoCo's constraint force is zero whenever the free acceleration already exceeds the reference acceleration aref = -b v - k r. Above threshold: steep onset, overshoot, then sqrt law (slope 0.50-0.55) for h >> a/k with stiff contact. MuJoCo defaults: no force below ~1 mm in this tap.
- Drake 1.60 (sim6, continuous point contact, Hunt-Crossley; Drake has no exactly rigid mode): free flight agrees with MuJoCo to 9e-15; static stiffness checks exact. Grazing law: local slope 1.50 for h << a/k (D = c k h^1.5, c = 0.022), sqrt law (0.50-0.55) for h >> a/k, same overshoot near a/k. Damping d=0.5 s/m changes nothing (near-zero impact speed). Answer to "do soft contacts smooth the effect away": they cap it. Worst-case gain peaks near eps ~ a/k at about sqrt(k/a) and falls below; MuJoCo removes it entirely below threshold, Drake makes it h^1.5.
- robosuite 1.5.2 NutAssemblySquare (sim7; MuJoCo 3.3.2 in a separate venv): scripted expert 85% success; 173 demos; chunked BC MLP (chunk 16, execute 8) 50% success on 30 held-out seeds; small diffusion policy (MLP denoiser, DDIM 10 steps, fixed noise) training.
- NUMERICAL FINDING: with robosuite's default solver settings (tolerance 1e-8, 100 iterations, line-search tolerance 1e-2) the deviation after a 1e-6 action perturbation near nut-peg contact is ~5e-4 m (D/eps 560) and nearly independent of eps: a floor from the solver stopping early. Tight settings (1e-14, 1000, 1e-10) on the same window: D/eps 0.02-0.45. Far from contact the default run is mostly linear (D/eps 0.025) with occasional 10x jumps. Drift studies in default robosuite at small perturbations measure solver noise. Likely known to MuJoCo experts in general form; check before claiming anything new.
- Final (Dec 18 ~18:30 UTC). MuJoCo onset just above h* is continuous: D = ~2e6 (h-h*)^1.5 (sim5/mj_onset.py), the same constant as Drake's c k (0.022 x 1e8). MuJoCo ~ Drake shifted by a/k.
- Root cause check of the tight-solver jumps (sim7/jumpdiag*.py, smalleps_check.py, multiccd_check.py): one window is linear (gain 0.0185) for eps 1e-12..1e-9, then jumps at ~1e-8 and ~1e-6; the 1e-6 jump is a 1e-5 m slip of the nut in the grasp within one control step, with the same contact pairs; MuJoCo's multiccd flag did not remove it. Cause of each jump not isolated.
- Learned-policy drift, tight solver, chunked BC MLP, 20 held-out seeds (11 reached the peg), 88 windows, eps 1e-6..1e-2 (action units, 1 unit = 5 cm commanded): slope of median D vs eps 1.01; mean 0.52 (0.36 for eps >= 1e-4); max 0.46 (0.17 for eps >= 1e-4). Share of windows with D/eps > 1: 18% at 1e-6, 40% at 3e-5, 0% at 1e-2. Max D: 2e-4 m at eps 1e-6, 5e-3 m at 1e-4. Summary in sim7/drift_mlptight_summary.txt; default-solver run (8 seeds) in drift_mlp_default_summary.txt (max slope ~0.2, mean ~0.3, dominated by the solver floor).
- Diffusion policy (sim7/policy_diff.pt): 0/30 successes; it nudges the nut and closes on air. No drift data from it. The chunked policy (ACT-style chunking, MLP, no transformer/CVAE) is the only learned policy measured.
- Not done this pass: tight-slot wedging test; chaining in robosuite (could not isolate events); Lean (blocked). No real robot.

## Pass 13 (Dec 18, ~17:15-18:10 UTC): tight-slot wedging test (coordinator go-ahead under Sai's "Continue do what's necessary")
- Clearance for this step (web, Dec 18): arXiv 2611.37232 (tactile jamming prevention, PPO baseline, no sensitivity or scaling); arXiv 2611.17631 (visual representations for insertion, tolerance at 3 values, success rates only). Nobody found measuring drift or sensitivity scaling near jamming or wedging.
- Code and results: sim8/ (RESULTS.md is the summary). MuJoCo 3.3.2, tight solver.
- Box-box contact artifact found and fixed (1e-13 offset change moved contact points by the peg thickness).
- Jams only at mu = 1.0 with this compliance; jam is permanent over 8 s.
- 1000-start drift run: flips linear in eps with O(1) jumps (worst-case exponent 0 for eps >= 1e-4); median linear (1.1); ~2% rattling runs with gain 1e8..1e11, deviation saturates at ~1e-3; slopes mean 0.64, max 0.33.
- Band positions near the boundary not converged in dt / contact softness / noslip.
- Not done: rigid-model jamming (non-unique), other geometries, other compliance values, Lean, real robot.
