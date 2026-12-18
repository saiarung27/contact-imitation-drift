# Prior-work clearance ledger

Rule followed: confirm no one has solved it before doing anything (Sai, 2026-12-17). All checks dated 2026-12-18 (UTC). Tools: WebSearch/WebFetch and the Semantic Scholar API. arXiv and Semantic Scholar were not reachable from the shell at some points, and WebFetch on arXiv was rate-limited at times. Original working ledger: [search/ledger.md](search/ledger.md).

Verdict scale: CLEAN (no prior solution found at the stated depth), UNCLEARED (search incomplete), KILL (solved or crowded).

## Check 1: is the problem itself open? (gate 2, before any work)

| Date | Query or source | Result |
|---|---|---|
| 12-18 | 4 web searches: BC / imitation compounding-error guarantees under non-smooth, hybrid, contact, complementarity dynamics | No paper settles it. Near misses: MPC imitation (arXiv 2306.01914, 2410.00859), value-based IL 2603.22713 (abstract only) |
| 12-18 | Read Lazzati, Stachowicz, Chen, Metelli, Wagenmaker, Levine, arXiv 2608.02547v1 | Theorems 1-2 assume deterministic 1-Lipschitz dynamics; contact not analyzed. Supports openness |
| 12-18 | Read Block et al., arXiv 2307.14619 | Smooth dynamics assumed; contact listed as open |
| 12-18 | Semantic Scholar citers of 2507.09061 (28) | No theory paper on contact. Empirical: Goyal 2610.01626 |
| 12-18 | Semantic Scholar citers of 2503.09722 (41) | Zhu & Zhang 2612.05635 empirical (failures mostly in free space; contact can damp). Seo 2604.14484 linear PD, no contact. Park & Levine 2610.07056 empirical. Xu et al. 2603.22713 value-based |
| 12-18 | Semantic Scholar citers of 2307.14619 (48) | None on BC theory for contact |
| 12-18 | Author search: Simchowitz, Pfrommer, T. Zhang, Matni + contact / hybrid / nonsmooth | Nothing new |
| 12-18 | Cao & Xie arXiv 2603.20538 | Local probabilistic EIISS, linear examples, policy-side discontinuities; dynamics stable/smooth. No overlap |

**Verdict: CLEAN at web level.** Unchecked: full text of arXiv 2603.22713; Google Scholar.

## Check 2: anti-concentration of contact margins (after first simulator)

| Date | Query or source | Result |
|---|---|---|
| 12-18 | Web search for margin / anti-concentration angle in imitation under contact | No match. Li & Chou arXiv 2602.09368 bounds smoothing error for planning, not imitation. Suh et al. 2022 smoothing, planning |
| 12-18 | Smilovich, Polani, Tiomkin arXiv 2612.17195 | Saltation-corrected gradients for model-based RL; no compounding bounds, no imitation |

**Verdict: CLEAN (quick check).**

## Check 3: grazing square-root effect turned into learning or control error bounds (before any proof)

| Date | Query or source | Result |
|---|---|---|
| 12-18 | Nordmark 1991; di Bernardo et al. 2008 | Square-root jump at grazing is classical. **Credited, not claimed** |
| 12-18 | Simpson, Kuske & Hogan arXiv 1207.2703; Simpson & Kuske arXiv 1502.02724 | Noise near grazing gives sqrt(eps) responses. Physics only. **Credited** |
| 12-18 | Block, Simchowitz & Tedrake arXiv 2301.11187 | Directional smoothness for learning piecewise-affine dynamics (prediction regret). No impacts, no imitation. Technique **credited** |
| 12-18 | Zhang et al. 2507.09061 v5 | Belief that results extend; no proof; impacts not mentioned |
| 12-18 | Xu et al. 2603.22713; Li & Chou 2602.09368 | Not a threat |

**Verdict: CLEAN for the narrowed claim** (compounding-error theorem for imitation and chunking under impact dynamics). Unchecked: Semantic Scholar citer sweep of 2301.11187 (API blocked from shell); Google Scholar; arXiv 2611.19679 (collision-time feedback regularity; fetch rate-limited).

## Check 4: sign condition for chaining of close contacts (Proposition 3b)

| Date | Query or source | Result |
|---|---|---|
| 12-18 | Two web searches on propagation of the grazing square-root term through later iterates | Simpson & Ghosh arXiv 2602.22797 (Feb 2026) and Ghosh & Simpson arXiv 2510.16218: dynamics side, resonant cases where the term vanishes. Related; **credited** |
| 12-18 | Same searches, learning side | GrOMP arXiv 2512.03347 and a BC connector study arXiv 2602.22100: empirical or standard bounds. No sign-condition result |

**Verdict: CLEAN (quick check).** Unchecked: Google Scholar.

## Standing gaps across all checks

- Google Scholar was never checked; Semantic Scholar can lag by weeks.
- Scoop risk is high because the groups that posed the problem expect the extension.
- Before any submission, repeat checks 1, 3 and 4 with Google Scholar and the citers of 2301.11187.
