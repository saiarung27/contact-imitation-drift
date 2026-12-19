# Submission sheet: review, publish, archive

Prepared 2026-12-19 for the author's review of `main.pdf` (17 pages). Repository state: `main` at the commit that
adds this file. Nothing has been posted anywhere yet, and the repository is still private.

## 1. What to review, in order

Read `main.pdf` end to end. These parts changed since the draft Duet wrote, so they need the closest reading:

1. **Abstract and contribution 1.** The square-root worst case now carries a second condition: no impact within
   O(D) of a sampling instant of a feedback loop that reads velocity. A new sentence on sampled-data control
   follows the corner sentence.
2. **Section 4, "When (B) holds in a sampled-data loop"**, and **Section 6, "Sampling straddles"**. New. They
   explain the band in the 1D margin map: when a sampling instant falls between the two runs' impacts, the
   controller reads one run before its impact and the other after. The jump is then set by gain times
   impact speed, not by sqrt(D). It has the same form as a corner term: the worst case is O(1), and the average
   stays linear if the impact phase has a density. **This reduction is a hand argument, marked [hand].** The
   mechanism is credited to tracking-control work (Biemond et al. 2013 on "peaking", Yang and Posa 2021,
   Rijnen et al. 2017); only its effect on the imitation bounds is claimed as ours.
3. **Section 3, curved walls.** The step from the curved event bound to assumption (B) is now proved in Lean
   (`ContactDrift/CurvedB.lean`), given one extra condition: the gap g is Lipschitz on the region. The round
   obstacle satisfies it with L_g = 2Q.
4. **Section 8.1, "Sampling straddles" bullet.** Replaces the old "not diagnosed" text with the diagnosis and
   its numbers (`sim2/diag_band.py`, `sim2/diag_band.log`).
5. **Corrections** (Section 10, last paragraph), **Limitations** (new bullet) and **Related work** (new
   paragraph, "Tracking control through impacts").
6. **Reproducibility table** (Section 8). More outputs are now in the "regenerated and matched" column.
7. **Title-page note** (licenses), **byline** (Sai Arun Gunuganti, no affiliation) and the **AI-assistance**
   section at the end.

Questions worth asking yourself while reading:

- Is the sampling-straddle condition stated clearly enough in the abstract that nobody reads "worst case
  sqrt(eps)" without it?
- Each [Lean] label means Lean proves that statement under exactly the hypotheses written next to it. Do the
  physical readings around those statements claim more?
- Are you comfortable with the two unexplained effects (the robosuite micrometre jumps, the growth of
  rattling) being listed as open rather than solved?

## 2. State of the checks

| Check | Result |
|---|---|
| Lean audit (`audit/verify.sh`, clean build, warnings as errors) | 104 axiom reports, standard axioms only, no `sorry`; 432 declarations replayed in the kernel (`audit/verified.txt`) |
| `scripts/reproduce.sh quick` | passes (proof checks, sim3 self-test, 7 unit tests) |
| References | all 20 original references resolve to the papers named (Crossref, arXiv); 3 new ones have checked DOIs; no retraction or correction notices |
| Clean reruns, Dec 19 | sim2 close-contact scripts: logs and JSON identical. sim5 (MuJoCo 4.2.0): all outputs identical. sim8 drift8 (MuJoCo 3.3.2): every array identical; two fitted slopes differ at a relative 2e-16 |
| Partly rerun | sim6 (Drake 1.60): every point recomputed so far is identical, but each point takes minutes and the full sweeps were still running |
| Not rerun | sim7 (robosuite; the torch version used for training was not recorded), and the sim8 rattling and boundary checks |
| Prior-work clearance | Semantic Scholar, OpenAlex, arXiv and web rerun Dec 18 (check 10): CLEAN. **Google Scholar not rerun**: the cloud browser was stopped by a reCAPTCHA |

## 3. Steps only you can do

This session was not allowed to change repository settings or create releases, so these steps are yours.

1. **Google Scholar check (check 6), from your own browser, just before posting.** Run the four searches below
   and look at the newest results (2026). Then tell me what you find, so I can log it in `CLEARANCE.md` as
   check 11.
   - cited-by of Zhang et al., "Action chunking and exploratory data collection yield exponential improvements
     in behavior cloning for continuous control"
   - cited-by of Block, Simchowitz and Tedrake, "Smoothed online learning for prediction in piecewise affine
     systems"
   - `behavior cloning contact dynamics compounding error bound`
   - `imitation learning impact sampling instant velocity feedback` (new, for the sampling-straddle point)
2. **Make the repository public.** On GitHub, open saiarung27/contact-imitation-drift, then Settings, General,
   Danger Zone, "Change repository visibility", Public.
3. **Link it to Zenodo.** Log in to zenodo.org (with GitHub), open the GitHub page in your account menu, and
   switch on `saiarung27/contact-imitation-drift`. Do this **before** step 4: Zenodo archives only releases
   published after the switch is on.
4. **Publish the release.** On GitHub, Releases, "Draft a new release": tag `v1.0.0` on `main`, title
   `v1.0.0: preprint`, with the text in section 5 below. Publishing it makes Zenodo archive the repository and
   mint a DOI.
5. **Tell me the DOI.** I will add it to `CITATION.cff`, `README.md` and the paper's title note, then rebuild
   the PDF.

If you would rather upload the PDF to Zenodo by hand, as for your earlier notes: use "New upload" with the
metadata in section 4, attach `main.pdf`, and add the GitHub repository as a related identifier.

## 4. Zenodo metadata (copy and paste)

- **Resource type:** Publication, Preprint
- **Title:** Behavior cloning under impacts: square-root worst case, linear average, and when contacts chain
- **Creator:** Gunuganti, Sai Arun (no affiliation)
- **Publication date:** the day you publish
- **Version:** 1.0.0
- **License:** Creative Commons Attribution 4.0 International (the code in the repository is MIT)
- **Keywords:** imitation learning; behavior cloning; compounding error; contact dynamics; grazing impact;
  hybrid systems; sampled-data control; Lean 4; formal verification
- **Related identifier:** https://github.com/saiarung27/contact-imitation-drift (is supplemented by)
- **Description:**

> Recent theory explains why behavior cloning compounds error and why action chunking or noise injection
> controls it, but only for smooth or incrementally stable dynamics. Contact breaks those assumptions. We study
> a learner whose per-step action error is at most eps, controlling a system that is exponentially stable
> between impacts with rigid unilateral constraints. The classical square-root law at a grazing impact turns an
> incoming deviation D into an outgoing deviation of order sqrt(D). We show that this gives a worst-case
> deviation of order sqrt(eps), which is tight, provided contact events are spaced about
> log(1/eps)/(2 log(1/rho)) steps apart and no impact falls within O(D) of a sampling instant of a feedback loop
> that reads velocity; that at a fixed spacing the worst case over adversarial geometries does not vanish with
> eps; and that the mean deviation stays of order eps at a fixed spacing when each contact's margin has a bounded
> density given the incoming deviation. A sign condition governs when close contacts chain. We extend the
> statements to several frictionless contacts, corners, sampling straddles and curved walls with
> state-dependent forces and mass matrices. The theorems on the abstract deviation recursion, the flat- and
> curved-wall event maps and the corner results are checked in Lean 4 with mathlib (432 declarations replayed in
> the kernel, standard axioms only). Simulations in exact-event toy models, MuJoCo, Drake, robosuite and a tight
> slot agree with the theory where it applies and expose two effects it does not bound. Simulation only; no real
> robot. Not peer reviewed.

- **Additional notes:** The literature search, simulations, Lean formalization and drafts were produced with an
  AI assistant (Claude, by Anthropic) working under the author's direction. The author is responsible for the
  content. Statements marked [Lean] are checked by the Lean kernel; everything else should be checked
  independently.

## 5. Release text for GitHub (v1.0.0)

> Preprint release of the contact-imitation-drift research record.
>
> **Paper:** `paper/main.pdf` (source `paper/main.tex`, `paper/refs.bib`), "Behavior cloning under impacts:
> square-root worst case, linear average, and when contacts chain", Sai Arun Gunuganti. Draft preprint, not
> peer reviewed.
>
> **Machine-checked:** Lean 4.19.0 with mathlib v4.19.0. `audit/verify.sh` compiles every module with warnings
> as errors, checks 104 axiom reports (standard axioms only, no `sorry`) and replays 432 declarations in the
> kernel (`audit/verified.txt`).
>
> **Reproduce:** `scripts/reproduce.sh quick` (seconds) or `scripts/reproduce.sh full`. The paper's
> reproducibility table says which saved outputs were regenerated from a clean copy.
>
> **Simulation only:** no real robot was used. Produced with an AI assistant under the author's direction; see
> the paper's AI-assistance section.
>
> License: code MIT (`LICENSE`); manuscript and written record CC BY 4.0 (`paper/LICENSE.md`).
