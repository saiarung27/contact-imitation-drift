# Manuscript

`main.tex` and `refs.bib` are the version 1.0.2 manuscript. Version 1.0.1 (DOI 10.5281/zenodo.25607863) said in its abstract that it was not published, because it was written before the posting decision; version 1.0.2 corrects that. Version 1.0.0 was posted on Zenodo on December 19, 2026 and withdrawn the same day; its DOI 10.5281/zenodo.25436185 resolves to a tombstone and should not be cited. It is written from the Lean statements in `../ContactDrift/`, `../CLAIMS.md` and the saved outputs, not from the older hand drafts in `../proof/`, except for the historical numbers explicitly labelled in the text as having no saved output. `NUMBERS.md` maps the numbers derived from saved outputs to the files they come from; the historical numbers labelled in the text as having no saved output, not rerun and not verified have no source file and are listed there as such. `main.pdf` is built from these sources.

Build from the repository root (TeX Live with the latex-extra packages):

```
cd paper && pdflatex main && bibtex main && pdflatex main && pdflatex main
```

Status: version 1.0.2 (December 24, 2026) is the latest version on Zenodo (DOI 10.5281/zenodo.25607862, all versions). It changes only the abstract, the scope paragraph opening Section 1 (the old abstract, word for word) and two status sentences. Version 1.0.1 is DOI 10.5281/zenodo.25607863. `main.pdf` is built from these sources.
