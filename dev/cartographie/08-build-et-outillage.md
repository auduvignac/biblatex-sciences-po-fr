# 08 — Compilation reproductible et outillage

> **Périmé.** Ce fichier décrit l'ancienne chaîne de compilation (`Dockerfile`, démon Docker indisponible, TeX Live 2022 de l'hôte). La chaîne actuelle (image `texlive/texlive:latest`, `make`) est décrite dans `CLAUDE.md`. Seuls les §§ 4 (durées et passes) et 6 (essais exploratoires) restent utiles, à relativiser : le manuel complet compile désormais en ~40 s (Biber : ~4 s).

**Résumé.**
- Tous les outils annoncés sont présents (TeX Live 2022/dev Debian, biblatex 3.17, Biber 2.17, latexmk 4.76, poppler 22.02, pandoc 2.9.2.1 avec `pandoc-citeproc` 0.17). Le **démon Docker** ne répond pas (le client 27.4.0 est présent).
- Une compilation hors dépôt est simple : `TEXINPUTS=<dépôt>/style//:` et `BIBINPUTS`, `HOME` et `TEXMFVAR` isolés.
- Un document minimal compile en 7 s. Une copie de `main.tex` demande ~284 s, dont 227 s de Biber (253 `refsection`).
- Stabilité : `main.tex` est stable à la 3ᵉ passe LaTeX. Toute entrée avec un `langid` non chargé par `babel` déclenche « Please rerun LaTeX » **à chaque passe**.
- `make pdf` et les scripts **écrivent dans le dépôt** (`build/`, `main.pdf`).

## 1. Versions des outils

| Outil | Commande | Résultat |
|---|---|---|
| latexmk | `latexmk -v` | 4.76 (20 November 2021) |
| XeTeX | `xelatex --version` | XeTeX 3.141592653-2.6-0.999993 (TeX Live 2022/dev/Debian) |
| pdfTeX | `pdflatex --version` | 3.141592653-2.6-1.40.22 (TeX Live 2022/dev/Debian) |
| LuaHBTeX | `lualatex --version` | 1.14.0 (TeX Live 2022/dev/Debian) |
| Biber | `biber --version` | 2.17 |
| biblatex | `biblatex.sty:15-16` | 3.17 (2022/02/02) |
| poppler | `pdftotext -v`, `pdftoppm -v`, `pdfinfo -v` | 22.02.0 |
| Python | `python3 --version` | 3.10.12 |
| pandoc | `pandoc --version` | 2.9.2.1 ; `pandoc-citeproc` 0.17.0.1 (`/usr/bin/pandoc-citeproc`) ; **pas de `citeproc` autonome** (`which citeproc` : vide) |
| Docker | `docker --version` | client 27.4.0 (build bde2b89). **`docker images` et `docker info` ne répondent pas** (interrompus après 15 s, code 143) : démon indisponible. Présence de l'image **inconnue**. |
| Paquets | `kpsewhich biblatex.sty fontspec.sty babel.sty french.ldf csquotes.sty hyperref.sty xparse.sty` | tous trouvés sous `/usr/share/texlive/texmf-dist` |
| `TEXMFHOME` | `kpsewhich -var-value TEXMFHOME` | `/home/aurelien/texmf` : ne contient **aucun** fichier du style (`kpsewhich sciencespo.bbx` : vide) |

## 2. Recette de compilation hors dépôt

Recette utilisée pour tous les essais de la cartographie `[observé]` :

```bash
R=/home/aurelien/workspace/biblatex-sciences-po-fr      # dépôt, lecture seule
T=$(mktemp -d)                                          # répertoire jetable
mkdir -p "$T/home" "$T/texmfvar"
cd "$T"
export HOME="$T/home" TEXMFVAR="$T/texmfvar"
export TEXINPUTS="$R/style//:"                          # .bbx .cbx .def ET biblatex-dm.cfg
export BIBINPUTS="$T:$R/bibliographies//:"              # .bib de test + .bib du dépôt
X="xelatex -interaction=nonstopmode -halt-on-error -no-shell-escape"
$X doc.tex && biber doc && $X doc.tex && $X doc.tex
grep -c "Please rerun" doc.log                          # 0 attendu, sauf langid (§ 5)
```

Points de vigilance :
- Le `:` final de `TEXINPUTS`/`BIBINPUTS` conserve les chemins système.
- Avec `TEXINPUTS=$R/style//`, `biblatex-dm.cfg` est trouvé, ce que confirme le `.log` (« (…/style/biblatex-dm.cfg) »). Sans lui, le datamodel personnalisé disparaît en silence (`05` § 1) `[déduit]`.
- Biber trouve les `.bib` par `kpsewhich` (`BIBINPUTS`). Pour une copie de `main.tex`, il faut `BIBINPUTS="$R:"`, car les ressources sont nommées `bibliographies/<f>.bib` `[observé]`.
- `-no-shell-escape` suffit : aucun paquet chargé n'en a besoin.
- **Le `latexmkrc` du dépôt est déconseillé hors dépôt.** Son `$out_dir = 'build'` est relatif au dossier courant, son `$pdflatex` est inutile avec `-xelatex`, et `$force_mode = 1` masque les erreurs. Utiliser `latexmk -xelatex -outdir=. doc.tex` sans `-r latexmkrc`, ou appeler les moteurs directement comme ci-dessus. latexmk lit aussi automatiquement un fichier `latexmkrc` présent **dans le dossier courant**, d'où l'intérêt de travailler hors du dépôt `[code]`.
- Le `.bcf` transmet à Biber les options (`maxcitenames`…), le gabarit de tri `nyt` et le datamodel de `biblatex-dm.cfg` (bloc `<bcf:datamodel>`).

## 3. Docker

| Élément | Constat | Preuve |
|---|---|---|
| `Dockerfile:4` | `FROM docker.io/texlive/texlive:latest` : **version non figée** ; il faut le réseau pour la construire ; la version de biblatex/Biber peut différer de 3.17/2.17 | `[code]` |
| `Dockerfile:11` | `CMD ["latexmk","-pdf","-xelatex","main.tex"]`, remplacé par `command` dans `docker-compose.yml` | `[code]` |
| `docker-compose.yml:12-13` | `TEXMFHOME=/app/texmf` | `[code]` |
| `docker-compose.yml:16-22` | `latexmk -pdf -xelatex main.tex` (sans `-r` : `latexmkrc` lu automatiquement, car il est monté dans `/app`), puis `cp /app/build/main.pdf /app/main.pdf`, puis `chown` | `[code]` |
| `docker-compose.yml:27-30` | `main.tex`, `latexmkrc`, `bibliographies/`, `scripts/` montés en lecture seule | `[code]` |
| `docker-compose.yml:33, 44-45` | `build/` dans un volume nommé `build-cache`, **persistant** entre deux exécutions (cache `.aux`/`.bbl`) | `[code]` |
| `docker-compose.yml:36` | `./main.pdf:/app/main.pdf` en **écriture** : `make USE_DOCKER=1 pdf` réécrit `main.pdf` dans le dépôt ; `Makefile:20-27` le supprime et le recrée (`touch`) avant | `[code]` |
| `docker-compose.yml:39-42` | les 4 fichiers de `style/` montés en lecture seule dans `$TEXMFHOME/tex/latex/biblatex/{cbx,bbx,}` | `[code]` |

Recette jetable proposée, **non exécutée** (démon indisponible, et aucune image ne doit être téléchargée) :

```bash
T=$(mktemp -d); cp doc.tex test.bib "$T"/
docker run --rm --network none \
  -v "$R/style:/style:ro" -v "$T:/work" -w /work \
  -e TEXINPUTS=/style//: -e BIBINPUTS=/work: -e HOME=/tmp \
  <image_locale_figée_par_digest> \
  sh -c 'xelatex -interaction=nonstopmode -halt-on-error doc && biber doc && xelatex doc && xelatex doc'
```

Avec `--network none`, l'image doit déjà être présente localement. Le testeur doit noter la version de biblatex et de Biber de l'image (`biber --version`, `\listfiles`) : l'image `latest` peut différer de la machine.

## 4. Durées mesurées et passes

| Document | Contenu | Commande | Durée | Passes nécessaires | Preuve |
|---|---|---|---|---|---|
| `min1.tex` | 1 `\footcite` | `/usr/bin/time ./run.sh min1` (3 × xelatex + biber) | **7,0 s** | stable ; aucun « rerun » après la 3ᵉ passe | `[observé]` |
| `min20.tex` | 20 `\footcite` avec postnote, 7 `.bib` | idem | **9,5 s** | idem | `[observé]` |
| `min20` (pdfLaTeX, `fontenc` T1) | idem | pdflatex/biber/pdflatex ×2 | **6,9 s** | texte `pdftotext` **identique** à XeLaTeX | `[observé]` |
| `min20` (LuaLaTeX) | idem | lualatex/biber/lualatex ×2 | **37,3 s** | seule différence : espacement des URL | `[observé]` |
| `loc.tex` | ~140 notes, 40 pages | `run.sh` | **13,5 s** | « Please rerun LaTeX » à **chaque** passe (5 passes testées), sortie identique dès la 3ᵉ ; cause : entrées `langid` | `[observé]` |
| copie de `main.tex` | mode normal | xelatex, biber, xelatex ×3 | **283,6 s** (Biber : 227 s, horodatage du `.blg`) | p. 2 : « rerun » et références indéfinies ; p. 3 : stable ; différences p. 2 → 3 dans les numéros de page de la table des matières | `[observé]` |
| copie de `main.tex` | `\demobib` (`demo.tex`) | idem | **293,9 s** | idem | `[observé]` |
| `seq.md` | 15 citations | `pandoc --filter pandoc-citeproc --csl=…note-french.csl` | **0,57 s** | — | `[observé]` |

**Cache Biber.** Biber 2.17 écrit un cache dans `$TEXMFVAR`/`$HOME` (`~/.cache/biber`…). L'isolation de `HOME` et de `TEXMFVAR` évite toute contamination entre essais `[déduit]`.

## 5. Incohérences de la chaîne

| ID | Constat | Preuve | Impact |
|---|---|---|---|
| I1 | `latexmkrc:4` déclare `$pdflatex`, alors que le Makefile (`Makefile:13`) et Docker forcent `-xelatex` : la ligne est morte, et `-interaction=nonstopmode` n'est pas appliqué à xelatex | `[code]` | une erreur peut bloquer un terminal interactif |
| I2 | `$force_mode = 1` (`latexmkrc:18`) : latexmk continue malgré les erreurs | `[code]` | un PDF partiel peut paraître valide |
| I3 | `make pdf` (sans Docker) lance `latexmk -C` (`Makefile:37`), puis compile dans `build/`, puis `cp build/main.pdf main.pdf` (`Makefile:40`) : **écrit dans le dépôt** | `[code]` | ne pas utiliser pour les tests |
| I4 | `make clean` supprime `main.pdf`, qui est versionné (`Makefile:58`) | `[code]` | — |
| I5 | Local : `TEXINPUTS=.:./style//` (`Makefile:15`). Docker : `TEXMFHOME` + montages fichier par fichier (`docker-compose.yml:39-42`). Un 5ᵉ fichier ajouté à `style/` serait vu en local, mais pas dans Docker. | `[code]` | divergence possible |
| I6 | `Dockerfile` : `latest` non figé ; `build-cache` persistant | `[code]` | non-reproductibilité |
| I7 | `scripts/pdf-demo.sh:36-38` écrit `build/demo.tex` et copie le PDF vers `main.pdf` | `[code]` | écrit dans le dépôt |
| I8 | `main.tex:1137-1139` annonce que `latexmk -pdf -xelatex main.tex` suffit : faux sans `TEXINPUTS` | `[déduit]` | — |
| I9 | Relance permanente avec `langid` (biblatex 3.17, `biblatex.sty:8948`) | `[observé]` `min1e.tex` | latexmk bouclerait jusqu'à `max_repeat` (5 par défaut) |
| I10 | `build/` local : `main.bbl` de 2 372 873 octets (27 oct.), alors qu'une compilation fraîche de la même copie donne 390 798 octets | `[observé]` `ls -la build/` | artefact périmé : ne pas l'utiliser comme référence |

## 6. Essais exploratoires (jetables, non livrés)

Les essais ont été faits dans `mktemp -d -p <scratchpad>`, avec la recette du § 2 et `run.sh` (xelatex, biber, xelatex, xelatex). Le préambule commun `preamble.tex` reprend les options de `main.tex:29-39` à l'identique, et la classe `article` + `babel[french]` + `csquotes` + `fontspec` + `geometry` + `hyperref`. Il ajoute :

```latex
\AtBeginDocument{\typeout{PROBE ibid=\meaning\blx@ibidtracker} … }
\AtEveryCitekey{\typeout{PROBE citekey=\thefield{entrykey} maxnames=\the\c@maxnames …}}
\newcommand{\seq}[1]{\clearpage\citereset\noindent\textbf{SEQ #1}\par}
```

Chaque séquence occupe une page : `pdftotext -layout` restitue le texte, puis les notes de la page.

| Fichier | Contenu | Résultat principal |
|---|---|---|
| `probe.bib`, `probe2.bib` | ~70 entrées synthétiques : 7 genres + invalide, `langid`, `shorthand`, `shorttitle`, 4 auteurs, `editor` seul, cas manquants par driver, types sans driver | — |
| `loc.tex` | 33 séquences de locutions S01-S32 | `04` § 8 |
| `loc2.tex` | motif A, B, A pour chaque genre ; anglais ; `shorthand` ; texte ; `\pno` ; `\textcite` ; `\mancite` | `04` § 5 |
| `opt_<variante>.tex` (12) | mêmes 8 séquences avec : défaut seul, `ibidpage`, `strict=true/false`, `citepages=suppress/omit/separate`, `maxnames=5/1`, trackers `false`, trackers `true` | `04` § 2.3, `03` § 6, `02` § 11 |
| `bib.tex` | `\fullcite` de chaque cas + `\nocite{*}` + `\printbibliography` | `02` |
| `min1`, `min20`, `min1e`, `lnk`, `noc` | durées ; relance `langid` ; cible des liens ; `\nocite` | §§ 4-5 ; `03` § 8 |
| copie de `main.tex` / `demo.tex` | compilation complète | `06` |

Extrait type (S10, `pdftotext -layout loc.pdf`) :

```
SEQ S10 A,B,A
 18. Dupont, Jean. Premier livre. Paris : Seuil. 2001. 100 p.
 19. Fitoussi, Jean-Paul. Le débat interdit : monnaie, Europe, pauvreté. Paris : Arléa. 1995. 318 p.
 20. Dupont, Jean, Premier livre, Op. cit.
```

Rendus image : `pdftoppm -png -r 150 -f 11 -l 11 -y 1300 -H 450 -x 100 -W 1100 loc.pdf img_s10` (de même pour les pages 28 et 39) ; `pdftoppm -png -r 110 -f 1 -l 1 bib.pdf img_bib1`. Ils montrent les petites capitales, l'italique de *Ibid.*/*Idem*/*Op. cit.* et les cadres de liens `hyperref`.

Le répertoire temporaire est supprimé à la fin du travail (voir `12`, dernière ligne).

## Sources consultées

- `Makefile:1-59`, `latexmkrc:1-26`, `scripts/pdf-demo.sh:1-41`, `Dockerfile:1-14`, `docker-compose.yml:1-45`, `.gitignore:1-22` ; `ls -la build/`.
- `/usr/share/texlive/texmf-dist/tex/latex/biblatex/biblatex.sty:6892, 8935-8955`.
- Commandes : celles du § 1 ; `/usr/bin/time` ; `date +%s.%N` ; `timeout 15 docker images` ; `pdftotext -layout` ; `pdftoppm` ; `pandoc … --filter pandoc-citeproc`.
