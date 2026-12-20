# 09 — Observabilité et testabilité

**Résumé.**
- Aucun test n'existe sur `main` : ni répertoire `tests/`, ni harnais, ni fixtures (`git ls-files` le confirme).
- Ce document recense les **moyens d'observer** le rendu du style, avec leurs limites et leur coût mesuré. Il recense aussi les sources de non-déterminisme et les oracles possibles. Il **n'impose aucune architecture**.
- Faits saillants :
  - `pdftotext` perd l'italique, les petites capitales et les espaces insécables ;
  - le `.bbl` ne dit rien du rendu ;
  - l'instrumentation TeX permet d'isoler chaque citation ;
  - `pandoc-citeproc` fonctionne, mais la CSL de référence contient elle-même un défaut (« *Ibid.*p. 45 ») ;
  - un oracle « rendu actuel » figerait des écarts réels (*Idem*, ponctuation orpheline).

## 1. Sources d'observation

### 1.1 Texte du PDF (`pdftotext`)

| Aspect | Constat | Exemple observé |
|---|---|---|
| Ce qu'elle vérifie | ordre des éléments, ponctuation visible, choix de la locution, présence ou absence des champs, tri de la bibliographie | `pdftotext -layout -f 11 -l 11 loc.pdf -` → « 20. Dupont, Jean, Premier livre, Op. cit. » |
| Modes | par défaut : texte puis notes dans l'ordre de lecture ; `-raw` : un appel de note par ligne ; `-layout` : colonnes et indentation conservées, avec des **espaces parasites** dans les URL justifiées sous XeLaTeX (« https : / / www . theses . fr / ») | `[observé]` `bib.tex` `[Delanoue:2018+45]` ; absentes sous LuaLaTeX (`min20_lualatex`) |
| Italique, petites capitales | **perdus** : « Dupont » pour DUPONT en petites capitales ; « url : » pour URL en `\mkbibacro` | `[observé]` (à comparer avec `img_s10`) |
| Espaces insécables | U+00A0 et U+202F **absents** de la sortie : on n'y trouve que « « » (U+00AB), « » » (U+00BB) et « ’ » (U+2019) | `[observé]` comptage Python sur `min20_xelatex.txt` |
| Espaces fines de `babel` français | rendues comme des espaces ordinaires : « Paris : Seuil », « Conflicts : Introduction » (espace ajoutée par babel devant « : », y compris dans un titre anglais) | `[observé]` |
| Exposant « nº » | rendu « no » (le `o` en exposant est aplati) | `[observé]` |
| Coupures et césure | coupures de fin de ligne avec trait d'union (« Rus-/sia », « fran-/çaises ») ; un mot coupé ne se distingue pas d'un tiret réel | `[observé]` `bib.tex` |
| Ligatures | « ﬀ » (U+FB00) dans « aﬀichage » | `[observé]` copie de `main.tex` |
| Notes | regroupées en bas de page, numérotées « N. » ; numéro de page en dernière ligne | `[observé]` |
| Coût | ~10 ms par page | `[observé]` |
| Limite | dépend de la mise en page : une note longue est coupée sur deux lignes, voire deux pages | — |

### 1.2 `.bbl` de Biber

| Aspect | Constat | Exemple |
|---|---|---|
| Vérifie | champs transmis (`\field`, `\list`, `\name`), champs supprimés (`director`), `labelnamesource`, `labeltitlesource`, `labeldatesource`, `extradate`, `sortinit`, ordre des entrées (= tri), parties de date (`pubyear`…), `gender`, `langid` | `[observé]` `Jaeggi:2003` : `\name{author}` seul, pas de `director` ; `Mondon` : `\field{labeldatesource}{url}` |
| Ne dit rien | du rendu, des locutions, de la ponctuation | — |
| Coût | gratuit après Biber ; volumineux pour `main.tex` (390 Ko, 254 sections) | `[observé]` |
| Stabilité | hachages MD5 (`namehash`…) déterministes ; ordre déterministe | `[déduit]` |

### 1.3 `.log` et `.blg`

| Aspect | Constat | Exemple |
|---|---|---|
| `.log` | « Bibliography string 'idemxx' undefined at entry 'gxx1' » ; « Please rerun LaTeX » ; « There were undefined references » ; avertissements `hyperref` ; sortie de l'instrumentation (`\typeout`) | `[observé]` `loc2.log:852` |
| `.blg` | locale de tri (« Sorting list 'nyt/global//global/global' … locale 'fr-FR' ») ; durée (horodatage en ms) ; **aucun avertissement** pour un champ hors datamodel (`director`) ni pour un `gender` invalide | `[observé]` `main.blg`, `loc.blg` |
| Limite | Biber reste silencieux sur les champs supprimés : il faut comparer le `.bib` au `.bbl` | — |

### 1.4 Rendu image (`pdftoppm`)

| Aspect | Constat | Exemple |
|---|---|---|
| Vérifie | italique (*Ibid.*, *Idem*, titres), petites capitales (DUPONT), exposant de « nº », guillemets, cadres de liens `hyperref` | `pdftoppm -png -r 150 -f 39 -l 39 -y 1350 -H 400 -x 100 -W 1100 loc.pdf img_s32` → « 133. *Ibid.* » encadré, « 134. *Idem*, *Premier livre* » (*Idem* non lié) |
| Coût | ~0,3 s par page à 150 dpi ; comparaison pixel fragile | `[observé]` |
| Fragilité | police (Latin Modern par défaut), résolution, version de poppler, anticrénelage ; pdfLaTeX et XeLaTeX ne produisent pas les mêmes pixels | `[déduit]` |

### 1.5 Instrumentation TeX (dans le document de test uniquement)

| Technique | Ce qu'elle donne | Exemple observé |
|---|---|---|
| `\AtBeginDocument{\typeout{\meaning\blx@ibidtracker}}` | mode effectif de chaque tracker | « PROBE ibid=macro:->\blx@ifcitesingle {\blx@mpfnsave \blx@ibidtracker@context} » |
| `\AtEveryCitekey{\typeout{…\thefield{entrykey}… \the\c@maxnames}}` | valeurs par clé : `maxnames`, `gender`, `langid`, etc. | « PROBE citekey=four maxnames=3 minnames=1 » |
| Redéfinir localement `\mkibid` (par exemple `\renewcommand*{\mkibid}[1]{[LOC:#1]}`) **après** le chargement | marquage textuel des locutions, lisible par `pdftotext` (l'italique n'est plus nécessaire) | non exécuté `[déduit]` ; attention : cela modifie le rendu testé |
| `\immediate\write` vers un fichier auxiliaire, dans un hook de bibmacro (`\pretobibmacro{cite:ibid}{…}`) | trace de l'aiguillage (quelle bibmacro a été appelée) sans dépendre du rendu | non exécuté `[déduit]` |
| Une séquence par page (`\clearpage` + `\citereset`) ; une citation par note | isolement des cas ; `pdftotext` page par page | méthode de tous les essais |
| `\citereset` vs `refsection` | `\citereset` ne remet pas à zéro l'ancre `cbx@lastcite@clé` ; une `refsection` remet les trackers à zéro **à son ouverture seulement** | `04` § 3 |

### 1.6 Autres

| Source | Constat | Exemple |
|---|---|---|
| Liens `hyperref` | extraction des `/D (…)` du PDF (Python, `zlib`) : noms d'ancres `cite.0:citeN` et `cite.0:cite` (vide) | `[observé]` `lnk.tex` |
| `pdfinfo` | nombre de pages, producteur (`xdvipdfmx (20210609)`) | `[observé]` |
| `\fullcite` dans le corps du texte | évite les notes ; pas de point final (`\finentry` de `\usedriver`, voir `02` § 0) | `[observé]` |
| `\cite` dans le corps | mêmes trackers que les notes, sauf la contrainte de notes consécutives ; *Idem* en minuscules | `[observé]` S19 |

## 2. Sources de non-déterminisme

| Source | Effet | Preuve / mesure |
|---|---|---|
| Date de compilation | aucune sortie du style n'utilise `\today` ; `urldate` vient des données | `[code]` |
| `urldate` | figée dans le `.bib` | `[code]` |
| Polices | Latin Modern (fontspec par défaut) ; l'italique et les petites capitales dépendent de la police disponible | `[déduit]` |
| Pagination | **aucun effet** sur les locutions (`pagetracker` non utilisé par `verbose-trad1`) ; effet sur les coupures de ligne de `pdftotext` | `[observé]` S07, S12 |
| Numéros de note | effet direct sur `constrict` : une note intercalée, même sans citation, casse *Ibid.* et *Idem* | `[observé]` S20 |
| Versions biblatex/Biber | machine : 3.17/2.17 ; Docker `latest` : inconnu | `08` § 3 |
| Nombre de passes | 3 passes LaTeX après Biber pour `main.tex` ; relance infinie avec `langid` | `[observé]` |
| Cache Biber / `HOME` | isoler `HOME` et `TEXMFVAR` | `08` § 4 |
| `build-cache` Docker | volume persistant | `08` § 3 |
| Moteur | pdfLaTeX et XeLaTeX donnent un texte identique (`min20`) ; LuaLaTeX ne diffère que dans les URL | `[observé]` |

## 3. Conditions d'isolation

| Condition | Moyen |
|---|---|
| Ne pas toucher au dépôt | travailler dans `mktemp -d` ; `TEXINPUTS`/`BIBINPUTS` en chemins absolus (`08` § 2) |
| `HOME` isolé | `HOME=$T/home TEXMFVAR=$T/texmfvar` |
| Pas de `shell-escape` | `-no-shell-escape` |
| Pas de réseau | aucun accès réseau nécessaire en local ; Docker : `--network none` |
| Document minimal | XeLaTeX : `\documentclass{article}`, `babel[french]`, `csquotes`, `fontspec`, `hyperref`, `biblatex[…]`. `csquotes` est nécessaire pour `\mkbibquote` (sinon avertissement et guillemets de repli `[déduit]`). `hyperref` est facultatif, mais change les liens. `babel[french]` est **indispensable** (petites capitales, chaînes, espaces fines). |
| pdfLaTeX | possible : remplacer `fontspec` par `fontenc[T1]`. Le texte observé est identique ; le rendu image change (police). `\NoAutoSpacing` (format `duration`) relève de babel-french, disponible avec les deux moteurs. |

## 4. Oracles possibles

| Oracle | Forces | Faiblesses |
|---|---|---|
| Règles du guide 2026 et de la CSL `note-french` (`10-matrice-conformite.md`) | normatif ; traçable | le guide ne dit rien des locutions ; la CSL est incomplète (pas d'*idem*, pas de *loc. cit.*) et contient un défaut (`ibid-with-locator` sans délimiteur, `csl:392-396`) ; guide et CSL divergent entre eux (petites capitales ou majuscules, ponctuation des dates) |
| *Golden files* du rendu actuel | exhaustif ; détecte toute régression | **fige les écarts actuels**, voir § 5 |
| Comparaison avec `pandoc-citeproc` + CSL `note-french` | essai fait : `pandoc seq.md --filter pandoc-citeproc --csl=documentation/sciences-po-ecole-doctorale-note-french.csl --bibliography=cites.bib -t plain` (0,57 s) → « [3] Ibid.p. 45 », « [7] DUPONT, Jean. Premier livre. Op. cit. », « [10] DUPONT, Jean. Premier livre. Op. cit. », « [13] FITOUSSI, Jean-Paul. Le débat interdit. Op. cit. » (titre court déduit du « : »), « [15] AAA, Un, Deux BBB, Trois CCC, et al. » | `pandoc-citeproc` 0.17 est ancien et diffère de citeproc-js (Zotero) : inversion des noms après le premier, artefacts « . . » ; conversion `.bib` → CSL-JSON approximative ; la CSL n'a aucune notion de *idem* ni de *loc. cit.* |
| Propriétés invariantes | indépendantes de la mise en forme exacte | à formuler ; exemples ci-dessous |

Exemples d'invariants vérifiables sur la sortie texte :
- pas de double ponctuation (« ., », « . ; », « : 2012 ») ;
- pas de virgule finale (« 2013, » en fin d'entrée) ;
- jamais de locution à la première citation d'une entrée dans un contexte ;
- *Ibid.* jamais après une note sans citation (constrict) ;
- chaque entrée imprimée commence par l'élément qui a servi au tri ;
- le nombre d'entrées de la bibliographie est égal au nombre de clés citées ;
- « *Idem* » n'apparaît jamais à la première citation d'une œuvre.

Plusieurs de ces invariants sont **violés aujourd'hui** `[observé]` : « Sans lieu ni éditeur : 2012. », « Revue X, 2013, », « 2001., p. 45 » (`citepages=suppress`), « 2002. ; idem », « *ChatGPT 3* » classé à O.

## 5. Risque de figer des sorties fautives

Un fichier de référence produit à partir du rendu actuel tiendrait pour correctes, entre autres :

| Sortie actuelle | Problème | Référence |
|---|---|---|
| « *Idem*, *Premier livre*. » sur A, A2, A | norme absente ; la documentation annonce *Id.* ; la CSL donnerait *Op. cit.* | `04` § 4.2 |
| « idemxx*Inval un*. » (gender invalide) | chaîne brute | `04` § 5 |
| « Dupont, Jean, *Premier livre*. » sans *Op. cit.* (S18) | non conforme à la CSL | `04` § 8 n° 21 |
| « Sans lieu ni éditeur : 2012. », « Revue X, 2013, », « in. », « p. » orphelin | ponctuation orpheline | `02` §§ 1-3 |
| « *Ibid.* p. 12 » (rapport) contre « *Ibid.*, p. 45 » (autres types) | incohérence interne | `03` § 5 |
| « [consulté le 4 avr. 2023] » | guide : « 4 avril 2023 » ; `urldate=long` ignoré | `02` § 6.3 |
| « pp. 7 » pour une page unique (article) | — | `02` § 3 |
| Perte de `organization`, `discipline`, `director`, `subtitle`, `editor` (livre) | données silencieusement perdues | `05` § 2 |
| « Aaa, Un et al. » | CSL : 3 noms puis *et al.* | `02` § 11 |

Pour chaque cas, le testeur doit décider s'il fige le comportement en tant que **régression** (référence = actuel, étiquetée « à valider ») ou en tant que **conformité** (référence = norme, test attendu en échec). Le statut présumé de chaque cas figure dans `11` § 3.

## Sources consultées

- `git ls-files` (aucun `tests/`) ; essais `loc`, `loc2`, `bib`, `min1`, `min20`, `min20_pdflatex`, `min20_lualatex`, `lnk` (`08` § 6).
- `pdftotext` (défaut, `-raw`, `-layout`) sur la page 11 de `loc.pdf` ; `pdftoppm` (pages 11, 28, 39) ; `pdfinfo loc.pdf` ; comptage des caractères non ASCII (Python) ; `pandoc-citeproc`.
- `documentation/sciences-po-ecole-doctorale-note-french.csl:389-436` ; `/usr/share/texlive/texmf-dist/doc/latex/biblatex/biblatex.pdf` (§ 3.1.2.3, § 4.6.2).
