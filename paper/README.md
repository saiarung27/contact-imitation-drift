# Manuscript

`main.tex` and `refs.bib` are the corrected version 1.0.1 manuscript. Version 1.0.0 was posted on Zenodo on December 19, 2026 and withdrawn the same day. Its DOI 10.5281/zenodo.25436185 (concept DOI 10.5281/zenodo.25436184) now resolves to a tombstone and should not be cited. It is written from the Lean statements in `../ContactDrift/`, `../CLAIMS.md` and the saved outputs, not from the older hand drafts in `../proof/`, except for the historical numbers explicitly labelled in the text as having no saved output. `NUMBERS.md` maps the numbers derived from saved outputs to the files they come from; the historical numbers labelled in the text as having no saved output, not rerun and not verified have no source file and are listed there as such. `main.pdf` is built from these sources.

Build from the repository root (TeX Live with the latex-extra packages):

```
cd paper && pdflatex main && bibtex main && pdflatex main && pdflatex main
```

Status: version 1.0.1 is corrected and not published. Do not publish it without a fresh decision after review. Byline: Sai Arun Gunuganti, no affiliation. License: CC BY 4.0 for the manuscript (`LICENSE.md`); the code is MIT (`../LICENSE`), with the full mapping in `LICENSE.md`.
