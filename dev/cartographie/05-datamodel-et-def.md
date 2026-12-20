# 05 — Datamodel (`biblatex-dm.cfg`) et définitions communes (`sciencespo-common.def`)

**Résumé.**
- `biblatex-dm.cfg` déclare 13 champs : 11 littéraux et 2 dates. Il les rattache à 5 types (`report`, `online`, `article`, `thesis`, `movie`).
- Biber **transmet tous les champs déclarés quel que soit le type**. Les contraintes par type ne servent qu'à la validation, qui n'est pas activée. Exemple : `shortinstitution` et `institution` sont imprimés pour des `@article`.
- `director` n'est déclaré nulle part : Biber le **supprime silencieusement**.
- Le `.def` fournit `\scpo@titleformat`, le booléen `scpo@fullcitepostnote`, deux nouvelles chaînes (`report`, `director`) et 7 surcharges **françaises uniquement**.
- La chaîne `director` est utilisée indirectement, par la valeur `editortype = {director}`.

## 1. Champs déclarés par `biblatex-dm.cfg`

| Champ | Ligne | Type de donnée | Types déclarés | Utilisé par | Imprimé ? | Preuve |
|---|---|---|---|---|---|---|
| `shortinstitution` | 1-2 | literal | `report`, `online` | `bbx:390-392, 419, 500-502, 519` ; `cbx:166, 176-178, 198, 204-206` ; tri `bbx:21` | oui (`report`, `article`, préfixes de citation) | `[observé]` |
| `monthtext` | 5, 9 | literal | `article` | `bbx:400` | oui | `[observé]` |
| `issuetitlelabel` | 8-9 | literal | `article` | `bbx:285-287` | oui (« Dossier thématique : ») | `[observé]` |
| `discipline` | 12-13 | literal | `thesis` | **aucun** | **non** | `[code]` + `[observé]` (`Brice:2004`, `thmin`) |
| `medium` | 16, 18 | literal | `movie` | `bbx:470` | oui (« [DVD] ») | `[observé]` |
| `extent` | 17-18 | literal | `movie` | `bbx:475` | oui | `[observé]` |
| `platform` | 21, 28 | literal | `online` | `bbx:215-221` | oui | `[observé]` |
| `duration` | 22, 28 | literal | `online` | `bbx:128, 258, 268-273` | podcast toujours ; `video` seulement ; jamais pour les autres sous-types | `[observé]` (`onlstat`) |
| `pubdate` | 23, 28 | **date** | `online` | à travers `pubyear`/`pubmonth`/`pubday` (`bbx:131-143`) ; format `bbx:108` **jamais appelé** | oui | `[observé]` : `.bbl` → `\field{pubyear}{2023}`, `\field{pubmonth}{10}`, `\field{pubday}{12}`, `\field{pubdateera}{ce}` |
| `pubyear`, `pubmonth`, `pubday` | 24-26, 28 | literal | `online` | `bbx:132-139, 146, 225` | oui | `[observé]` |
| `updatedate` | 27-28 | **date** | `online` | à travers `updateyear`, `updatemonth`, `updateday` (`bbx:153-161`), qui **ne sont pas déclarés** mais sont produits par Biber ; format `bbx:109` jamais appelé | oui, sans libellé | `[observé]` `[onlupd] … 4 mars 2020, 6 mai 2021.` |
| `institution`, `journaltitle` (rattachés à `online`) | 28 | standard (`institution` : **liste**, `blx-dm.def:546-547`) | `online` | drivers `online` | oui | `[observé]` |

**Comment le datamodel atteint Biber.** `biblatex.sty:6892` charge `biblatex-dm.cfg`. Les déclarations sont sérialisées dans le `.bcf` (bloc `<bcf:datamodel>`), que Biber lit. Aucun réglage de Biber n'est nécessaire `[code]`. Ainsi, une compilation qui ne trouve pas `biblatex-dm.cfg` (chemin `TEXINPUTS` incomplet) donnerait un `.bbl` sans `monthtext`, `platform`… `[déduit]`.

**Contraintes par type.** `\DeclareDatamodelEntryfields` ne filtre rien, faute de `--validate-datamodel` :
- `shortinstitution` et `institution` sur `@article` (`IHEMI:2025:LIREC75`, `artshort`, `artinst`) sont transmis et imprimés `[observé]` ;
- aucun avertissement n'apparaît dans le `.blg` `[observé]` (`main.blg` et `bib.blg` sans `WARN`).

## 2. Champs utilisés par le style mais absents du datamodel

| Champ | Utilisation | Sort | Preuve |
|---|---|---|---|
| `director` | `bbx:59` (`\DeclareNameAlias`), `bbx:465-467` (driver `movie`) ; `films.bib:2` | **supprimé par Biber**, sans avertissement. `demo.bbl` (`\nocite{*}`) : l'entrée `Jaeggi:2003` n'a que `\name{author}`. Le driver passe par la branche `author` (`bbx:466`). Une entrée qui n'a **que** `director` perd son réalisateur (`movdir` : « *Le procès de Nuremberg*. 2006. »). | `[observé]` |
| `updateyear`/`updatemonth`/`updateday` | `bbx:153-161` | produits par Biber à partir de `updatedate` | `[observé]` |
| `organization` en tant que **champ** | `bbx:514` (`\iffieldundef`), `cbx:170, 200` (`\iffieldundef`, `\printfield`) | `organization` est une **liste** (`blx-dm.def:546-555`) : `\iffieldundef{organization}` est toujours vrai, et la branche « organisation » est **inatteignable** | `[observé]` `reporg`, `onlorg`, `ai1` |
| `websitetitle` (format) | `bbx:107, 244` (`\printfield[websitetitle]{title}`) | il s'agit d'un **nom de format**, pas d'un champ | `[code]` |

## 3. `sciencespo-common.def`

| Élément | Ligne | Définition | Utilisé par | Preuve |
|---|---|---|---|---|
| `\scpo@titleformat{…}` | 4-7 | guillemets si `article` ou `incollection` (`\ifentrytype`), italique sinon | `bbx:72` (`title`) ; `cbx:12, 14, 18, 22` (`cbx:opcitlabel`, `citetitle`). Pour `article`/`incollection`, le format `title` hérité par type (`biblatex.def:580-582`) l'emporte : la branche guillemets de `\scpo@titleformat` n'agit qu'en **citation** (`citetitle`/`cbx:opcitlabel` génériques) | `[code]` |
| `scpo@fullcitepostnote` | 10 | booléen | positionné par toutes les commandes redéfinies (`cbx:30-32`…), lu par `bbx:204, 208` | `[code]` |
| `\NewBibliographyString{report}` | 13 | — | `bbx:510` | `[observé]` « Rapport nº … » |
| `\NewBibliographyString{director}` | 14 | — | **aucun appel direct** ; appel indirect par `\DeclareFieldFormat[incollection]{editortype}` (`bbx:97-100`) quand `editortype = {director}` | `[observé]` « (dir.) » ; pour `@inreference`, le format n'est pas appliqué : « (director) » |
| `ibidem = {Ibid\adddot}` | 16 | forme unique capitalisée | `vt1:159` (`cite:ibid`) | `[observé]` |
| `opcit = {Op\adddotspace cit\adddot}` | 17 | idem | `cbx:152, 159, 194, 223` | `[observé]` |
| `loccit = {Loc\adddotspace cit\adddot}` | 18 | idem | `cbx:90` | `[observé]` |
| `report = {Rapport}` | 19 | — | `bbx:510` | `[observé]` |
| `director = {dir\adddot}` | 20 | — | via `editortype` | `[observé]` |
| `bytranslator = {Traduit par}` | 21 | remplace `french.lbx:288` (« traduit … par ») | `bbx:326` | `[observé]` |
| `url = {URL}` | 22 | remplace `french.lbx:430` (« adresse ») | `bbx:201` | `[observé]` |

Toutes ces surcharges sont **limitées à `french`** (`.def:15`). Pour une entrée d'une autre langue, la citation complète prend les chaînes de l'autre `.lbx` ; les formes abrégées restent françaises (voir `04` § 7) `[observé]`.

## 4. Chaînes de `french.lbx` réellement appelées

| Chaîne | Valeur (longue / courte) | Définition | Appel | Effet |
|---|---|---|---|---|
| `and` | et / et | `lbx:364` | `bbx:43` (`finalnamedelim`) | « … et Rokkan, Stein » |
| `andothers` | et al. | `lbx:365` | `bbx:68` | « et al. » |
| `page` | page / p. | `lbx:391` | `bbx:83, 374` ; `\mkpageprefix` (`biblatex.def:482`) | « p. 45 » |
| `pages` | pages / p. | `lbx:392` | `bbx:85, 87, 373` | « 150 p. » |
| `in` | in | `lbx:415` | `bbx:359` | « in » |
| `number` | numéro / nº | `lbx:418` | `bbx:510, 512` | « nº » |
| `editor` | éditeur / éd. | `lbx:116` | `bbx:99` (`editortype = {editor}`) | « (éd.) » |
| `idem`, `idemsm` … `idempp` | idem, eadem, eidem, eaedem | `lbx:442-449` | `vt1:140` | voir `04` § 5 |
| `ibidem`, `opcit`, `loccit` | (surchargées par le `.def`) | `lbx:450-452` | — | — |
| mois `january` … `december` | janvier / jan. … | `lbx:461-472` | `\mkbibmonth` (`bbx:137, 139, 159, 161, 179, 181`) ; abréviation par défaut | « 4 avr. 2023 » |
| `citedas` | désigné ci-après par / ci-après | `lbx:438` | `shorthandintro` (hérité, `vt1:133`) | « (ci-après DPT) » |
| `thiscite` | spécialement / spéc. | `lbx:439` | `citepages=separate` (`vt1:91`) | « Spéc. p. 45 » |
| `urlseen` | visité le | `lbx:432` | drivers hérités seulement (`@patent`…) | « (visité le 5 avr. 2023) » |
| `bytranslator`, `url` | (surchargées) | `lbx:288, 430` | — | — |

Le style n'appelle **pas** `\bibstring{director}` directement. La mention « réal. » du driver `movie` est un texte littéral (`bbx:466-467`), pas une chaîne localisée `[code]`.

## 5. Champ `gender`

| Point | Constat | Preuve |
|---|---|---|
| Déclaration | standard (`blx-dm.def:487, 654`) ; constante `sf, sm, sn, pf, pm, pn, pp` (`blx-dm.def:408`) ; contrainte de motif (`blx-dm.def:1601-1603`), vérifiée **seulement** avec `biber --validate-datamodel` | `[code]` |
| Valeur invalide | transmise telle quelle dans le `.bbl` (`\field{gender}{xx}`), sans avertissement Biber | `[observé]` |
| Présence dans le dépôt | aucune entrée | `[code]` `grep -n gender bibliographies/*.bib` |

## Sources consultées

- `style/biblatex-dm.cfg:1-28` ; `style/sciencespo-common.def:1-23` ; `style/sciencespo.bbx:59, 97-109, 131-221, 465-467, 510-514` ; `style/sciencespo.cbx:164-207`.
- `/usr/share/texlive/texmf-dist/tex/latex/biblatex/blx-dm.def`, l. 408, 487, 546-560, 654, 1595-1603 ; `/usr/share/texlive/texmf-dist/tex/latex/biblatex/lbx/french.lbx`, l. 116, 288, 364-472 ; `/usr/share/texlive/texmf-dist/tex/latex/biblatex/biblatex.sty:6892` ; `biblatex.def:482, 580-582`.
- `.bbl` des essais `loc`, `bib` et `demo` (copie de `main.tex` avec `\demobib`) ; `grep -i "warn" *.blg`.
