# License mapping

Copyright (c) 2026 Sai Arun Gunuganti.

## CC BY 4.0: manuscript and written record

The following are licensed under the Creative Commons Attribution 4.0 International License (CC BY 4.0): <https://creativecommons.org/licenses/by/4.0/>. The full legal code is at <https://creativecommons.org/licenses/by/4.0/legalcode>.

- `paper/main.tex`, `paper/main.pdf`, `paper/refs.bib`, `paper/fig_graze.pdf`, `paper/fig_sims.pdf`, `paper/NUMBERS.md`, `paper/README.md` and this `paper/LICENSE.md`
- `README.md`, `CLAIMS.md`, `CLEARANCE.md`, `LOG.md`, `PROBLEM.md`, `CITATION.cff`
- the written drafts in `proof/` (`PROOF_1D.md`, `PROOF_GENERAL.md`) and every `RESULTS.md` note

You may share and adapt this material for any purpose, provided you give appropriate credit, link to the license and say if changes were made.

## MIT: code, tests, data and generated outputs

The following are under the MIT License in `../LICENSE`:

- Lean sources (`ContactDrift/`, `ContactDrift.lean`, `audit/Replay.lean`) and build files (`lakefile.toml`, `lean-toolchain`, `lake-manifest.json`)
- Python code everywhere, including `paper/make_figures.py`, `proof/*.py`, simulator code in `sim*/`, and `tests/`
- `.gitignore` and `proof/tighten_checks.log`
- scripts and CI/audit tooling (`scripts/`, `audit/verify.sh`, `.github/`)
- requirements files, saved simulation data, logs, JSON, arrays and trained weights in `sim*/`, and audit logs

Where a folder contains both kinds of file, the lists above govern file by file; in particular `proof/*.py` and `paper/make_figures.py` are MIT code even though neighbouring written drafts are CC BY 4.0. The root `LICENSE` file contains only the MIT text, which is why GitHub detects MIT; it does not relicense the CC BY 4.0 material listed here.
