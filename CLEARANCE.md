# Prior-work clearance ledger

Rule followed: confirm no one has solved it before doing anything (the author's rule, 2026-12-17). Checks 1-10 are dated 2026-12-18 (UTC); Check 11 is the 2026-12-19 rerun of Google Scholar, arXiv and the web. Semantic Scholar and OpenAlex were checked on 2026-12-18 and were not rerun on 2026-12-19. Tools: web search, page fetches and the Semantic Scholar API. arXiv and Semantic Scholar were not reachable by script at some points, and arXiv pages were rate-limited at times. The original working search notes were removed from the public repository during version 1.0.1 preparation because they contained unrelated candidate rankings; removal does not retract copies already posted or cloned. Version 1.0.0 was posted on December 19, 2026 and withdrawn the same day. Its DOI now resolves to a tombstone and should not be cited. The corrected manuscript is not published.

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
| 12-18 | Simpson, Hogan & Kuske arXiv 1207.2703; Simpson & Kuske arXiv 1502.02724 | Noise near grazing gives sqrt(eps) responses. Physics only. **Credited** |
| 12-18 | Block, Simchowitz & Tedrake arXiv 2301.11187 | Directional smoothness for learning piecewise-affine dynamics (prediction regret). No impacts, no imitation. Technique **credited** |
| 12-18 | Zhang et al. 2507.09061 v5 | Belief that results extend; no proof; impacts not mentioned |
| 12-18 | Xu et al. 2603.22713; Li & Chou 2602.09368 | Not a threat |

**Verdict: CLEAN for the narrowed claim** (compounding-error theorem for imitation and chunking under impact dynamics). Unchecked: Semantic Scholar citer sweep of 2301.11187 (API blocked from shell); Google Scholar; arXiv 2611.19679 (collision-time feedback regularity; fetch rate-limited).

## Check 4: one-step sign statement for close contacts (Proposition 3b)

| Date | Query or source | Result |
|---|---|---|
| 12-18 | Two web searches on propagation of the grazing square-root term through later iterates | Simpson & Ghosh arXiv 2602.22797 (Feb 2026) and Ghosh & Simpson arXiv 2510.16218: dynamics side, resonant cases where the term vanishes. Related; **credited** |
| 12-18 | Same searches, learning side | GrOMP arXiv 2512.03347 and a BC connector study arXiv 2602.22100: empirical or standard bounds. No sign-condition result |

**Verdict: CLEAN (quick check).** Unchecked: Google Scholar.

## Check 5: finishing the standing gaps (2026-12-18, second pass)

Tools: Semantic Scholar web (device browser), arXiv API + full-text keyword check,
web search, OpenAlex/OpenCitations attempts, Google Scholar attempts (blocked, below).
Raw arXiv outputs were in the removed working notes (see the note at the top).

| Date | Query or source | Result |
|---|---|---|
| 12-18 | Semantic Scholar citers of 2507.09061, web | 28 citations shown; all 28/28 citing titles scanned. None contains contact, impact, grazing, nonsmooth, hybrid dynamics, friction, or error bounds. Chunking follow-ups only: Lazzati et al. 2026 (arXiv 2608.02547, already in Check 1; deterministic 1-Lipschitz dynamics), Goyal 2026 (empirical stability measurement), rest empirical VLA/robot-policy |
| 12-18 | Semantic Scholar citers of 2301.11187, web | 14 citations shown; all 14/14 citing titles scanned. Only flag: Block et al. 2024, "Butterfly Effects of SGD Noise" (behavior cloning, smooth setting, no contact). No title contains contact, imitation, or error bounds. One citer TLDR mentions contact forces (Levy et al. 2024, model-based walking); not an imitation error-bound proof |
| 12-18 | Semantic Scholar search "Nordmark grazing imitation learning" | 3 results, all animal-behavior imitation. Nothing on Nordmark maps, grazing, or robot imitation |
| 12-18 | Semantic Scholar search "behavior cloning contact dynamics compounding error bound" | 78 results, top 10 inspected. Contact papers empirical (Seo et al. 2026 contact-rich manipulation; Cao et al. 2023/2025); bound papers generic/smooth (Stable-BC, linearized error dynamics; Xu et al. 2025, no contact stated). None proves imitation bounds under contact/impact/grazing |
| 12-18 | arXiv 2611.19679, abstract + full text | Matin, Yeo & Delle Monache, "A discontinuous time to collision feedback..." (2026-11-15). Collision-time map regularity at grazing, Filippov solutions, Hamilton-Jacobi residual estimates. Full-text keyword check: no imitation, behavior cloning, chunking, anti-concentration, or compounding. Learned-feedback safety stated open. Not a threat; dynamics-side regularity, credited territory |
| 12-18 | arXiv API keyword searches | `grazing AND "behavior cloning"` 0; `grazing AND "imitation learning"` 0; `"behavior cloning" AND contact AND theorem` 0; `"imitation learning" AND "contact dynamics" AND bound` 0; `"anti-concentration" AND contact AND imitation` 0; `Nordmark AND (learning OR control OR imitation)` 3, all irrelevant (author-name matches). `"compounding error" AND contact` 10, all empirical/world-model; near misses read: 2604.23000 (data curation), 2405.19307 (corrective labels, empirical) |
| 12-18 | Web searches: Nordmark/grazing bounds in learning or control; chunking + contact theory; anti-concentration + contact margin; Simchowitz/Pfrommer 2026 + contact | No imitation bound under contact. Dynamics-side control near grazing only (Dankowicz & Jerrelind 2005; degeneration-stabilization literature), square-root singularity classical. Credited, not claimed |
| 12-18 | Semantic Scholar API; OpenAlex citers endpoint | Both returned HTTP 429 (rate limit) from this network; stopped, not retried. OpenAlex counts only: 2507.09061 cited_by 32, 2301.11187 cited_by 22, 2307.14619 cited_by 57 (higher than Semantic Scholar's 28/14; the difference is uninspected). OpenCitations: empty for both arXiv DOIs |
| 12-18 | Google Scholar, 5 queries (cited-by 2507.09061, cited-by 2301.11187, 3 keyword) | **Blocked, no results obtained.** Hosted browsers: reCAPTCHA, then a non-interactive "automated queries" block; a solved reCAPTCHA did not clear Scholar search, and a manual attempt saw the same block. Retry planned from the author's browser (Windows Chrome, home network) |

**Verdict: UNCLEARED.** CLEAN at Semantic Scholar + arXiv + web level for the
narrowed imitation claim; no prior work found proving worst-case sqrt(eps),
mean O(eps) as an upper bound under anti-concentration, spacing conditions, or chunking effects
under contact/impact/grazing. Not CLEAN overall until (a) Google Scholar
cited-by/keyword queries run from a non-blocked network, and (b) the
OpenAlex-vs-Semantic-Scholar citer-count gap (32 vs 28; 22 vs 14) is inspected.
Semantic Scholar can also lag by weeks.

## Check 6: Google Scholar from a non-blocked network (2026-12-18)

Run in the author's browser (Windows Chrome, home network); no CAPTCHA or block.
Title/snippet-level, plus one full-text follow-up below.

| Date | Query or source | Result |
|---|---|---|
| 12-18 | Scholar cited-by 2507.09061 | Cited by 25; all 25/25 citing titles scanned. None flagged for contact, impact, grazing, nonsmooth, hybrid dynamics, friction, or error bounds. Chunking/diffusion/VLA follow-ups, mostly empirical |
| 12-18 | Scholar cited-by 2301.11187 | Cited by 20; all 20/20 citing titles scanned. Only flag: Block et al. 2024 SGD-noise behavior cloning (no contact). No title mentions contact or imitation |
| 12-18 | Scholar keyword "behavior cloning contact dynamics compounding error bound" | About 17,000 results, top 10 inspected. Contact papers empirical; theory papers smooth/PD/general. Closest: Seo 2026, arXiv 2604.14484 (see below) |
| 12-18 | Scholar keyword "Nordmark grazing imitation learning" | About 33 results. Grazing-dynamics papers and imitation papers, none combining them |
| 12-18 | Scholar keyword "grazing impact square root error bound control learning" | About 25,500 results, top 10 inspected. Nearest: Tan et al. 2023, deep-RL control of a near-grazing impact oscillator (numerical control, no imitation bound); rest dynamics/feedback/fuzzy control or ecology noise |
| 12-18 | Seo arXiv 2604.14484, full text | "Behavior Cloning Under PD Control..." Finite-horizon gain-dependent error amplification, linear PD. Contact appears 6 times: an empirical contact-rich check and "extend the analysis to nonlinear contact dynamics" as future work. No contact/impact/grazing theorem, no sqrt(eps). Not a threat |

**Verdict: CLEAN at Google Scholar + Semantic Scholar + arXiv + web level**
(2026-12-18) for the narrowed imitation claim: no prior work found proving
worst-case sqrt(eps), mean O(eps) as an upper bound under anti-concentration, spacing
conditions, or chunking effects under contact/impact/grazing. This supersedes
the UNCLEARED verdict in Check 5. Remaining caveats: OpenAlex citer counts
(32 for 2507.09061, 22 for 2301.11187) exceed Semantic Scholar (28/14) and
Scholar (25/20) and its citer lists were not inspected (API 429); indexes lag
by weeks; title/snippet-level scans can miss a result buried in a body.
Scoop risk stays high.

## Check 7: OpenAlex citer lists via web UI (2026-12-18)

The API route was rate-limited (429, Check 5); the web UI in the author's
Windows Chrome was not. Title-level scan, abstracts for flagged items.

| Date | Query or source | Result |
|---|---|---|
| 12-18 | OpenAlex citers of W4414690251 (2507.09061) | "Cited by: 32", all 32/32 citing titles scanned. One contact flag: Suh, Pang, Zhao & Tedrake, "Dexterous contact-rich manipulation via the contact trust region" (arXiv 2505.02291): contact-model trust region + MPC planning, empirical; no imitation error bound. No impact/grazing/nonsmooth/hybrid/friction/error-bounds titles |
| 12-18 | OpenAlex citers of W7133201848 (2301.11187) | Panel says "Cited by: 22" but the list exposes 18 works; all 18/18 exposed titles scanned (a duplicate record with 4 citations also exists, likely the discrepancy). Only flag: Block et al. 2024 SGD-noise behavior cloning, already known. No contact/imitation/error-bounds titles |

This closes the OpenAlex gap from Checks 5-6 except the 4-citation duplicate
record discrepancy above. **Verdict stands: CLEAN** at Google Scholar +
Semantic Scholar + OpenAlex + arXiv + web level (2026-12-18).

## Check 8: drift scaling with error size near contact in simulation engines and with a learned policy (before sim5 to sim7)

| Date | Query or source | Result |
|---|---|---|
| 12-18 | Web searches on imitation-policy drift near contact in simulators and with learned policies | Nobody found measuring how drift scales with error size near grazing contact in a simulation engine or with a learned policy |
| 12-18 | Goyal arXiv 2610.01626 | Per-state amplification in action chunking over 12 tasks; no contact analysis, no scaling in error size. Related; **credited** |
| 12-18 | Lazzati et al. arXiv 2608.02547; Seo arXiv 2604.14484; Park & Levine arXiv 2610.07056 | Smooth dynamics assumed; BC under PD control, linear, contact named as future work; OCBench, contact not analyzed. Related |
| 12-18 | Ma, Ing, Banerjee, Wiercigroch & Pavlovskaia (2008), soft-impact normal forms | Exponents 1/2 and 3/2 for soft impacts: the mechanism behind the Drake and MuJoCo results. **Credited** |

**Verdict: CLEAN (web level).** The solver-floor observation in default robosuite is likely known to MuJoCo experts in general form; not claimed as new. Unchecked: Google Scholar.

## Check 9: sensitivity near jamming or wedging (before sim8)

| Date | Query or source | Result |
|---|---|---|
| 12-18 | Web searches on drift or sensitivity scaling near jamming in peg insertion | Nobody found measuring it |
| 12-18 | arXiv 2611.37232; arXiv 2611.17631 | Tactile jamming prevention with a PPO baseline, no sensitivity or scaling; visual representations for insertion, tolerance at three values, success rates only. Related |

**Verdict: CLEAN (web level).** Unchecked: Google Scholar.

## Check 10: pre-posting rerun of checks 1, 3, 4, 6 and 7 (2026-12-18, about 18:10 to 18:30 UTC) [superseded as the latest check by Check 11 on 2026-12-19; kept as a record]

Run before the manuscript, as the standing gaps below require. Tools: web search
(extended), Semantic Scholar web and OpenAlex web in a hosted browser (Semantic
Scholar showed a human check, which the author cleared by hand), arXiv
abstract page and arXiv search. Google Scholar was not reachable: hosted
browsers are blocked there (Check 5) and the author's own browser was not
available at the time.

| Date | Check | Query or source | Result |
|---|---|---|---|
| 12-18 | 1, 3, 4 | 9 web searches: BC/imitation compounding error under contact, hybrid or non-smooth dynamics (2026); grazing square root with action chunking; December 2026 arXiv on imitation in piecewise-smooth dynamics; propagation of the grazing square-root term through later impacts; Simchowitz/Pfrommer 2026 contact papers; anti-concentration of contact margins; chunking theory for contact-rich manipulation; Nordmark map with learned policies | Only known papers (2507.09061, 2503.09722, 2307.14619, 2603.20538, 2604.23000, 2602.09368, 2610.01626) plus empirical chunking/contact work (2607.29285, 2609.31225, 2607.14578, 2605.24931, 2610.39451) and value-based IL 2607.29617. One new dynamics-side item: Goodman & Simpson, arXiv 2607.25229 (28 Jul 2026), grazing bifurcations of linear impact oscillators in the zero-damping limit; numerical bifurcation study, no learning, control, noise or chaining. Credited territory, not a threat |
| 12-18 | 1, 3 | arXiv search (all fields, newest first): "imitation learning contact impact bound"; "behavior cloning contact dynamics compounding error" | 0 results each |
| 12-18 | 3 | Semantic Scholar citers of 2301.11187 | Still 14 (same as Check 5). Newest 10 rescanned (Voitovych, Block, Rakhlin & Shetty 2026 on smoothed online learning; Levy et al. 2024 walking; Block et al. 2024 ERM, DP and SGD-noise BC papers; others on bandits, trade, games, neurology). None on contact or imitation bounds |
| 12-18 | 1 | Semantic Scholar citers of 2507.09061, arXiv record | Still 28 (same as Check 5, all 28 scanned then), so no new citer to scan |
| 12-18 | 1 | Semantic Scholar citers of 2507.09061, separate ICLR 2026 record (corpus 295645241, not covered before) | 10 citers, all 10 scanned: chunking sparsity, ROAT, StairVLA, Park & Levine OCBench, PARS, VLA-Corrector, closed-form diffusion policies, "Drift is a sampling error", symplectic Hamiltonian reachability, EvalSpec. None on contact, impact or grazing bounds |
| 12-18 | 1 | Semantic Scholar citers of 2307.14619 | Still 48 (same as Check 1). Newest 8 rescanned (inner-product regularization for IL; coverage and reliability in policy pretraining; re-timing demonstrations; Flex-pi; B-spline policy; Flow as Flow; TMRL; Seo 2604.14484, already read in Check 6). None on contact theory |
| 12-18 | 3 | arXiv 2611.19679 abstract page | Still v1 only (15 Nov 2026); abstract unchanged, says learned-feedback safety is open. Not a threat |
| 12-18 | 7 | OpenAlex web: W4414690251 (2507.09061) and W7133201848 (2301.11187) | Cited-by counts 32 and 22, the same as Check 7, so no new OpenAlex citers since this morning |
| 12-18 | 6 | Google Scholar cited-by and keyword queries | **Not rerun.** Needs the author's own browser (Check 6 setup) |

**Verdict: CLEAN** at Semantic Scholar + OpenAlex + arXiv + web level, rerun on
2026-12-18. No paper found that proves or measures the main claims (worst-case
sqrt(eps), mean O(eps) as an upper bound under anti-concentration, spacing conditions, the
close-event sign condition, corner and curved-wall results, or the simulator
scaling). At that stage Check 6 (Google Scholar) had not been repeated; it was later rerun in Check 11 on 2026-12-19, together with a last look at
new arXiv listings, because indexes lag by weeks and scoop risk stays high.

## Standing gaps across all checks

- All indexes lag by weeks; title/snippet scans can miss a buried body result.
- Scoop risk is high because the groups that posed the problem expect the extension.
- Before any new submission, repeat checks 1, 3, 4, 6 and 7. Check 11 was the rerun before version 1.0.0 was posted on 2026-12-19 and withdrawn the same day.

## Check 11: Google Scholar, arXiv and web rerun (2026-12-19)

Run at the author's order before version 1.0.0 was posted, covering the claims added
since Check 10 (sampling straddles, curved walls, corners). Semantic Scholar
and OpenAlex were not rerun this day. Their last checks were on 2026-12-18.

| Date | Query or source | Result |
|---|---|---|
| 12-19 | Google Scholar cited-by 2507.09061 (author's iPhone browser, no block) | Cited by 25, all 25/25 titles scanned. No contact/impact/grazing/nonsmooth/hybrid/friction/error-bounds titles. 2026 citers are chunking theory (smooth) and empirical VLA/robot work |
| 12-19 | Google Scholar cited-by 2301.11187 | Cited by 20, all 20/20 scanned. Only flag: Block et al. SGD-noise behavior cloning, no contact. No contact/imitation titles |
| 12-19 | Scholar keyword: behavior cloning contact dynamics compounding error bound | Top 10 inspected. Closest: Seo, "Behavior Cloning Under PD Control" (arXiv 2604.14484v3, full text rechecked 12-19: contact appears only as a caveat, no contact/impact/grazing theorem). Rest smooth theory or empirical contact work |
| 12-19 | Scholar keyword: imitation learning impact sampling instant velocity feedback | Top 10 inspected. Nothing on sampling straddles or sampled-data impact timing in imitation |
| 12-19 | Scholar keyword: grazing impact behavior cloning square root error | Top 10 inspected. Nothing combining grazing square-root dynamics with imitation bounds |
| 12-19 | arXiv API: BC+contact+bound; imitation+grazing; anti-concentration+contact+imitation; chunking+contact+theorem | 0 results each. BC+impact+error: 4, none relevant. Compounding error+contact: 10, empirical/world-model |
| 12-19 | Web: BC compounding under contact 2026; sampled-data impact timing in imitation; Simchowitz/Pfrommer contact work | Only known smooth-dynamics theory (2507.09061, 2503.09722), credited tracking-control mechanism (Biemond/Yang/Rijnen), empirical contact work. No imitation bound under contact, no sampling-straddle imitation result |

**Verdict: CLEAN** at index level, including the sampling-straddle, corner
and curved-wall claims. Google Scholar, arXiv and the web were rerun on
2026-12-19. Semantic Scholar and OpenAlex were last checked on 2026-12-18.
Caveats unchanged: indexes lag by weeks, title/snippet scans can miss a
buried body result, and scoop risk is high.
