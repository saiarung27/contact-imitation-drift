# Manuscript draft

`main.tex` and `refs.bib` are the draft preprint, written from the Lean statements in `../ContactDrift/`,
`../CLAIMS.md` and the saved outputs, not from the older hand drafts in `../proof/`. `NUMBERS.md` maps every
number in the text to the file it comes from. `main.pdf` is built from these sources.

Build (TeX Live with the latex-extra packages):

```
pdflatex main && bibtex main && pdflatex main && pdflatex main
```

Status: draft for the author's review. Byline: Sai Arun Gunuganti, no affiliation. License: CC BY 4.0 for the manuscript (`LICENSE.md`); the code is MIT (`../LICENSE`).
