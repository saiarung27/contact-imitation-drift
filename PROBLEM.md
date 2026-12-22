# Problem: compounding error of imitation learning under contact dynamics

Frozen as worked on 2026-12-18. Candidate card format follows research-checklist-pipeline `templates/candidate.md`.

This card is a frozen record of the problem as first posed. Where it differs from the manuscript
(`paper/main.tex`), the Lean statements, `README.md` or `CLAIMS.md`, those later documents govern.
Three differences are worth naming here. The sign convention for the constraints differs: this
card writes phi_i(q) >= 0, while the manuscript writes phi_i(q) <= 0. The scope exclusions below
list trained neural policies, but the later work does measure one learned chunked MLP in robosuite
(`sim7/`), with the limits stated there. The average-case assumption (AC) is described below as
one that can be checked on task distributions; the later work does not check it on real data, and
merely unseen contact geometry does not by itself imply it.

## Question

Behavior cloning (BC) learns a policy from expert demonstrations. Small per-step errors can compound over a rollout. For smooth dynamics, recent theory shows the compounding can be exponential in the horizon for simple learners, and that action chunking (Zhang et al., Theorem 1, under open-loop exponential incremental input-to-state stability, EISS, and a Lipschitz policy) or noise injection (Theorem 2, under smooth dynamics) brings the imitation gap back to linear in the per-step error.

**Open question:** what happens when the dynamics have contact: impacts (velocity resets), stick-slip friction, several constraints and corners? Does an O(eps) guarantee survive, in the worst case or on average, and what does chunking do?

## Where it is stated open

- Block, Jadbabaie, Pfrommer, Simchowitz, Tedrake. "Provable guarantees for generative behavior cloning: bridging low-level stability and high-level behavior." NeurIPS 2023, arXiv 2307.14619. Assumption 3.1 needs bounded gradients and Hessians of the dynamics. Sec. 3.4 (limitations) calls stabilizing systems with contact dynamics an outstanding challenge and names a stability approach that extends to non-smooth systems as future work. (This line used to quote their Discussion on "discontinuities (or even non-smoothness)"; that sentence could not be found in arXiv v5 on 2026-12-19, so the quote was removed.)
- Zhang, Pfrommer, Pan, Matni, Simchowitz. "Action chunking and exploratory data collection yield exponential improvements in behavior cloning for continuous control." ICLR 2026, arXiv 2507.09061 (v5 checked). Sec. 7: "we believe our results should extend to piece-wise notions (Block et al., 2023)" and "we leave a sharp characterization of the role of smoothness and control-theoretic quantities in IL as an open problem."
- Supporting context: Simchowitz, Pfrommer, Jadbabaie, "The pitfalls of imitation learning when actions are continuous" (COLT 2025, arXiv 2503.09722), Sec. 6 open question (a). Lazzati et al. (arXiv 2608.02547, Aug 2026) assume smooth, 1-Lipschitz dynamics and call contact a rare exception (Sec. 4.2, App. B.3).

## Why it matters

Contact-rich manipulation (pushing, insertion, grasping, tapping) is where BC policies fail in practice. Empirical work finds the open-loop stability assumption rarely holds on manipulation tasks (Goyal, arXiv 2610.01626) and that contact can both damp and amplify deviations (Zhu & Zhang, arXiv 2612.05635). There is no theory saying when contact breaks imitation guarantees.

## Setting used here

Hybrid system: smooth controlled dynamics between impacts, frictionless unilateral constraints phi_i(q) >= 0, Newton restitution E_i in [0, 1]. Expert closed loop exponentially incrementally stable between impacts (rate rho < 1). Learner action = expert action + e_t with |e_t| <= eps (adversarial allowed) in the theory. In the simulations Gaussian per-action error is used only in some seeded exact-event runs; other runs are deterministic overshoot/amplitude sweeps, uniform error, adversarial exact grazes with uniform margins, or a single one-step perturbation, as recorded in the manuscript's experiment scope. Deviation delta_t = ||z^_t - z_t||. Event margin m_j = how far the expert's free (wall-removed) flight would penetrate the constraint at contact event j; m = 0 is an exact graze.

## What counts as an answer

- A tight worst-case rate in eps, with the conditions (spacing of contact events) under which it holds.
- An average-case bound with an assumption that can be checked on task distributions.
- Whether errors compound across contact events, and when.
- The effect of chunk length and of restarting chunks at contact.
- A falsifier: a physical (simulated) system where the predicted rate fails.

## Scope exclusions

General Coulomb friction in 2D or more, Painleve paradoxes, tangential lift-off from persistent contact, Zeno chatter, trained neural policies, real-robot data.

## Selection note (from search, 2026-12-18)

- Scoop risk: high. The posing groups say they expect the extension.
- Smallest result worth keeping: a clean lower-bound example showing the O(eps) worst case fails at grazing, plus the mean upper bound of order eps under anti-concentration and its spacing threshold.
