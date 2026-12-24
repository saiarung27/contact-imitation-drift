# Manuscript

`main.tex` and `refs.bib` are the version 1.0.1 manuscript, published on Zenodo on December 24, 2026 as [DOI 10.5281/zenodo.25607863](https://doi.org/10.5281/zenodo.25607863); `main.pdf` is the published PDF. Version 1.0.0 was posted on Zenodo on December 19, 2026 and withdrawn the same day; its DOI 10.5281/zenodo.25436185 resolves to a tombstone and should not be cited. The published 1.0.1 text still says in its abstract and in the corrections section that it is not published, because it was written before the posting decision; that sentence is out of date, not a second withdrawal. It is written from the Lean statements in `../ContactDrift/`, `../CLAIMS.md` and the saved outputs, not from the older hand drafts in `../proof/`, except for the historical numbers explicitly labelled in the text as having no saved output. `NUMBERS.md` maps the numbers derived from saved outputs to the files they come from; the historical numbers labelled in the text as having no saved output, not rerun and not verified have no source file and are listed there as such. `main.pdf` is built from these sources.

Build from the repository root (TeX Live with the latex-extra packages):

```
cd paper && pdflatex main && bibtex main && pdflatex main && pdflatex main
```

Status on this branch: `main.tex` is a version 1.0.2 draft (short abstract, the old abstract kept as the scope paragraph at the start of Section 1, updated status lines). It is not published; `main.pdf` here is built from the draft. Version 1.0.1 (DOI 10.5281/zenodo.25607863) remains the published text. Byline: Sai Arun Gunuganti, no affiliation. License: CC BY 4.0 for the manuscript (`LICENSE.md`); the code is MIT (`../LICENSE`), with the full mapping in `LICENSE.md`.
