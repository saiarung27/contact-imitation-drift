# Manuscript

`main.tex` and `refs.bib` are the version 1.0.1 preprint manuscript, corrected after version 1.0.0 was published on Zenodo as DOI 10.5281/zenodo.25436185 (concept DOI 10.5281/zenodo.25436184). It is written from the Lean statements in `../ContactDrift/`, `../CLAIMS.md` and the saved outputs, not from the older hand drafts in `../proof/`. `NUMBERS.md` maps every number in the text to the file it comes from. `main.pdf` is built from these sources.

Build from the repository root (TeX Live with the latex-extra packages):

```
cd paper && pdflatex main && bibtex main && pdflatex main && pdflatex main
```

Status: version 1.0.1 prepared for a new Zenodo version; not published by this repository change. Byline: Sai Arun Gunuganti, no affiliation. License: CC BY 4.0 for the manuscript (`LICENSE.md`); the code is MIT (`../LICENSE`), with the full mapping in `LICENSE.md`.
