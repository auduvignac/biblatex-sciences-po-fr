# biblatex-sciencespo

Style biblatex/Biber (`style=sciencespo`) conforme au guide « Citer ses sources et rédiger une bibliographie » de la bibliothèque de Sciences Po (édition de septembre 2026). Style **non officiel**, destiné à être publié sur CTAN sous le nom `biblatex-sciencespo` (licence LPPL 1.3c).

## Compiler : toujours par `make` (Docker)

La machine hôte a un vieux TeX Live 2022 (biblatex 3.17, Biber 2.17). **Ne lance jamais `xelatex`, `latexmk`, `biber` ou `l3build` directement** : les résultats seraient faux, et les fichiers de `build/` produits par deux versions de Biber sont incompatibles. Tout passe par l'image `texlive/texlive:latest` (TeX Live 2026).

| Commande | Effet |
|---|---|
| `make pdf` | compile le manuel dans `build/biblatex-sciencespo.pdf` |
| `make demo` | compile avec toute la bibliographie et met à jour `doc/biblatex-sciencespo.pdf` (versionné) |
| `make versions` | versions de XeTeX, Biber, latexmk dans l'image |
| `make check` | tests (`l3build check`, voir `testfiles/README.md`) : les écarts connus font échouer ; `make check ECARTS=tolerer` pour les régressions seules, `make check T=loc-ibid` pour un seul test |
| `make ctan` | construit le zip CTAN (`l3build ctan`, écarts connus tolérés, régressions bloquantes) |
| `make up` / `make down` | conteneur en attente, pour `docker compose exec latex bash` |
| `docker compose run --rm latex <commande>` | toute autre commande TeX (par exemple `latexmk` sur un document de test) |

`latexmkrc` compile **dans le dossier du document** (`$do_cd`) : place les `.bib` d'un document de test à côté de lui. Le manuel complet compile en ~40 s (253 `refsection`) ; pour tester un comportement, écris plutôt un **document minimal** (voir `dev/cartographie/09-observabilite-et-testabilite.md`).

Pour observer un PDF : `pdftotext`, `pdftoppm` et `pdfinfo` sont installés sur l'hôte (ils ne sont pas dans l'image). `pdftotext` perd l'italique, les petites capitales et les espaces insécables : vérifie-les sur une image (`pdftoppm -png -r 150`).

## Organisation

| Dossier | Contenu | Part sur CTAN |
|---|---|---|
| `tex/` | le style : `sciencespo.bbx`, `sciencespo.cbx`, `sciencespo.dbx` (modèle de données), `sciencespo-common.def` | oui |
| `doc/` | le manuel `biblatex-sciencespo.tex`, son PDF, les `.bib` d'exemple | oui |
| `testfiles/` | tests de non-régression (`l3build check`) : harnais, fixtures, `.lvt`/`.tlg` | non |
| `references/` | guides PDF FR et EN 2026, CSL Zotero de Sciences Po (propriété de Sciences Po) | **jamais** |
| `dev/` | `decisions.md`, cartographie, diagrammes, anciens prompts | non |
| `build/` | sorties de compilation et caches (ignoré par git) | non |

## Ce qui fait foi

1. **`dev/decisions.md`** : les choix du mainteneur. Un test ou une modification qui les contredit est une erreur. Une question non couverte se pose au mainteneur ; ne la tranche pas toi-même.
2. **`references/citer-sources-rediger-bibliographie-fr.pdf`** (guide 2026) pour la bibliographie ; en cas de contradiction interne, **les exemples l'emportent sur les gabarits**.
3. **`references/sciences-po-ecole-doctorale-note-french.csl`** pour les citations répétées en note (*Ibid.*, *Op. cit.*).
4. `dev/cartographie/` : description détaillée du code, **instantané du 2026-11-15** (biblatex 3.17). Utile, mais les numéros de ligne vieillissent dès qu'on modifie `tex/` ; `08-build-et-outillage.md` est périmé.

Le comportement actuel du style n'est **pas** une référence : il contient des écarts connus (`dev/cartographie/10-matrice-conformite.md`).

## Règles de travail

- Une issue GitHub = une branche = une PR. Ne committe pas sur `main`.
- Messages de commit : `[type] [portée] description` en anglais, par exemple `[fix] [sciencespo.cbx] print Op. cit. after another work by the same author` (types utilisés : `fix`, `feat`, `docs`, `chore`, `build`, `test`).
- Les résultats de référence des tests (`testfiles/*.tlg`) ne se modifient qu'avec une justification dans la PR et l'accord du mainteneur.
- Le style doit rester chargeable par `\usepackage[style=sciencespo]{biblatex}` sans autre fichier que ceux de `tex/`.
- Garde les fichiers de `tex/` en ASCII ou UTF-8, avec un `\ProvidesFile` daté et versionné de façon cohérente.
- Ne versionne pas de fichiers générés hors `doc/biblatex-sciencespo.pdf`.

## Agents

Les rôles sont définis dans `.claude/agents/` : `cartographe`, `testeur`, `styliste`, `conformite`, `documentaliste`. Chacun ne modifie que son périmètre. Le testeur écrit les tests, le styliste fait passer les tests : un même agent ne fait jamais les deux pour un même changement.

En parallèle, chaque agent travaille dans son propre worktree ; `make` y fonctionne sans conflit (le projet Docker Compose prend le nom du dossier).
