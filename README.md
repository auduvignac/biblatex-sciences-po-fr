# biblatex-sciencespo

A biblatex/Biber style (`style=sciencespo`) implementing the citation and bibliography rules of the Sciences Po library guide *Citer ses sources et rédiger une bibliographie* (September 2026 edition), for documents written in French: footnote citations with *Ibid.* and *Op. cit.*, and a bibliography following the guide's examples (books, chapters, journal and press articles, reports, theses, films, online videos, podcasts, web pages…).

**This is not an official Sciences Po package.** It is an independent implementation of the publicly available library guide.

> Status: in development, not yet released on CTAN.

## Usage

```latex
\usepackage[french]{babel}
\usepackage{csquotes}
\usepackage[style=sciencespo, backend=biber]{biblatex}
\addbibresource{references.bib}
```

Compile with XeLaTeX, then Biber. See the manual (`doc/biblatex-sciencespo.pdf`, in French) for options, the fields expected for each entry type, and rendered examples.

## Files

| File | Role |
|---|---|
| `sciencespo.bbx` | bibliography style |
| `sciencespo.cbx` | citation style (footnotes) |
| `sciencespo.dbx` | data model: additional fields (`monthtext`, `platform`, `duration`, `discipline`…), loaded automatically with the style |
| `sciencespo-common.def` | strings and settings shared by the two styles |

To install by hand, copy these four files into `$TEXMFHOME/tex/latex/biblatex-sciencespo/`.

## Requirements

A recent TeX distribution with `biblatex` and `biber` (developed and tested with TeX Live 2026, biblatex 3.23, Biber 2.24).

## Licence

Copyright © 2025–2026 Aurélien Duvignac-Rosa.

This work may be distributed and/or modified under the conditions of the LaTeX Project Public License, either version 1.3c of this license or (at your option) any later version. The latest version of this license is at <https://www.latex-project.org/lppl.txt>. This work has the LPPL maintenance status `maintained`; the Current Maintainer is Aurélien Duvignac-Rosa.

## Development

Source, issues and contributions: <https://github.com/auduvignac/biblatex-sciences-po-fr>. Building, testing and packaging go through the TeX Live Docker image (`make pdf`, `make demo`, `make ctan`); see `CLAUDE.md`.

---

## En bref (français)

Style biblatex **non officiel** conforme au guide de la bibliothèque de Sciences Po (édition 2026) : citations en note (*Ibid.*, *Op. cit.*) et bibliographie selon les exemples du guide. Chargement : `\usepackage[style=sciencespo, backend=biber]{biblatex}`. Le mode d'emploi complet est en français : `doc/biblatex-sciencespo.pdf`.
