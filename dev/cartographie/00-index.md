# 00 — Index de la cartographie du dépôt `biblatex-sciences-po-fr`

> **Instantané.** Cette cartographie décrit le commit `6e2a74f` (2026-11-15), observé avec biblatex 3.17 et Biber 2.17 (TeX Live 2022 de l'hôte). Le 2026-12-20, ses ancres de code et 8 séquences de locutions (`04` § 8) ont été revérifiées sans écart sur biblatex 3.23 (TeX Live 2026). Les réponses aux points ouverts de `12` sont dans `../decisions.md`, qui prime sur ce qui suit.
>
> Depuis, l'arborescence a changé ; les références ci-dessous utilisent les anciens chemins :
>
> | Ancien chemin | Nouveau chemin |
> |---|---|
> | `style/sciencespo.bbx`, `.cbx`, `sciencespo-common.def` | `tex/…` (contenu inchangé, mêmes numéros de ligne) |
> | `style/biblatex-dm.cfg` (`cfg:N`) | `tex/sciencespo.dbx` (contenu inchangé, mêmes numéros de ligne) |
> | `main.tex` | `doc/biblatex-sciencespo.tex` (numéros de ligne décalés) |
> | `bibliographies/*.bib` | `doc/*.bib` |
> | `documentation/citer-sources-rediger-bibliographie-fr-2026.pdf` | `references/citer-sources-rediger-bibliographie-fr.pdf` |
> | `documentation/Citer-…-2024.pdf`, `documentation/citer-…-fr.pdf` (non daté) | retirés du dépôt |
> | `documentation/*.csl` | `references/*.csl` |
> | `/usr/share/texlive/…` (hôte) | dans l'image : `kpsewhich <fichier>` |

**Résumé.**
- Cette cartographie décrit la branche `main` au 2026-11-15, à l'intention de l'agent « testeur ». Celui-ci devra concevoir **lui-même** un harnais de non-régression et une suite exhaustive de tests du style, en particulier des locutions latines.
- Elle fournit des faits traçables (`fichier:ligne`, page de PDF, élément CSL), des observations issues de compilations exploratoires jetables, des options d'observation et d'oracle, et un catalogue de cas. Elle **n'impose aucune architecture de tests**.
- Les 13 fichiers sont listés au § 2. Les checklists d'exhaustivité (§ 5) sont générées par `grep` sur `style/` et entièrement cochées.

Niveaux de preuve utilisés partout : `[code]` (lu dans le code), `[observé]` (constaté sur une compilation exploratoire décrite dans `08` § 6), `[déduit]` (raisonnement, à confirmer).

## 1. But

Donner au testeur, sans qu'il ait à relire tout le code :

1. l'architecture et l'héritage réels (biblatex 3.17, Biber 2.17) ;
2. la spécification de chaque driver et de chaque commande de citation, y compris les cas de champs manquants ;
3. la logique exacte des locutions (*Ibid.*, *Idem*/*Eadem*, *Op. cit.*, *Loc. cit.*), tranchée par des observations ;
4. la confrontation de la norme (guide 2026, CSL `note-french`), de la documentation (`main.tex`) et du code ;
5. les moyens d'observer, les sources de non-déterminisme et les oracles possibles ;
6. un espace de cas exhaustif, couvrant chaque règle et chaque branche conditionnelle.

## 2. Carte des fichiers

| Fichier | Contenu |
|---|---|
| `00-index.md` | ce fichier : but, carte, ordre de lecture, glossaire, checklists |
| `01-architecture.md` | héritage, ordre de chargement (double `\input` du `.def`), tableau hérité / redéfini / ajouté, diagramme Mermaid |
| `02-bbx-drivers.md` | 7 drivers (séquences, champs, branches, cas manquants), arbre de décision `online`, types sans driver, tri, noms |
| `03-cbx-citations.md` | commandes redéfinies et héritées, chaîne de dispatch `cite:title`, postnote, `citepages`, trackers et `\fullcite` |
| `04-locutions-latines.md` | **document critique** : aiguillage, trackers, réinitialisations, genre, forme, langue, norme ; diagramme d'états ; tableau des séquences |
| `05-datamodel-et-def.md` | champs du datamodel, champs perdus (`director`, `organization`), `.def`, chaînes réellement appelées |
| `06-main-tex.md` | structure du document de démonstration, commandes pédagogiques, 32 affirmations confrontées au code |
| `07-inventaire-bib.md` | 37 enregistrements, puis cas non représentés, avec les branches concernées |
| `08-build-et-outillage.md` | versions, recette hors dépôt, Docker, durées, incohérences, description des essais exploratoires |
| `09-observabilite-et-testabilite.md` | sources d'observation, non-déterminisme, isolation, oracles, risque de figer des sorties fautives |
| `10-matrice-conformite.md` | **document critique** : 93 règles `R-…` (16 types du guide 2026, règles générales, citations répétées, locutions sans norme), écarts entre éditions |
| `11-espace-de-tests.md` | dimensions, combinaisons, réduction, catalogue de 195 cas `T-…`, couverture des règles et de 318 issues de branches |
| `12-points-ouverts.md` | 48 points ouverts `P-…` et 8 faits du § 2 corrigés ou précisés `F-…` |

Aucun fichier supplémentaire n'a été ajouté.

## 3. Ordre de lecture conseillé pour le testeur

1. `04-locutions-latines.md` (§§ 1-3, puis § 8) : le cœur du sujet ;
2. `09-observabilite-et-testabilite.md` et `08-build-et-outillage.md` (§§ 2, 4, 5) : pour choisir la méthode d'observation et l'isolation ;
3. `10-matrice-conformite.md` : les oracles normatifs et leurs limites ;
4. `11-espace-de-tests.md` : le catalogue, à réduire selon la stratégie retenue ;
5. `12-points-ouverts.md` : les décisions qui attendent le mainteneur, avant de figer des références ;
6. au besoin : `02`, `03`, `05` (détail du code), `06`, `07` (données et documentation), `01` (vue d'ensemble).

## 4. Glossaire

| Terme | Définition (biblatex 3.17) |
|---|---|
| driver | Code de mise en forme d'un type d'entrée (`\DeclareBibliographyDriver{book}{…}`). Il sert à la bibliographie et aux citations complètes (`\usedriver`). |
| bibmacro | Macro nommée de style (`\newbibmacro{cite:opcit}{…}`), appelée par `\usebibmacro`. Elle se redéfinit avec `\renewbibmacro`. |
| bibstring | Chaîne localisée (« ibidem », « idem », « page »…), définie dans un `.lbx` ou par `\DefineBibliographyStrings`, et imprimée par `\bibstring`. Elle prend automatiquement une majuscule en début de phrase. |
| field format | Mise en forme d'un champ (`\DeclareFieldFormat[type]{champ}{…}`). La variante restreinte à un type l'emporte sur la variante générique. |
| name format | Mise en forme d'une liste de noms (`\DeclareNameFormat`) ; `\DeclareNameAlias` en associe une à un rôle (`author` → `labelname`). |
| tracker | Mémoire de citation qui alimente `\ifciteseen`, `\ifciteibid`, `\ifciteidem`, `\ifopcit` et `\ifloccit`. Modes : true, false, context, strict, constrict (`04` § 2). |
| `refsection` | Environnement qui crée une section bibliographique indépendante : données, trackers remis à zéro **à l'ouverture**. |
| `.bcf` | Fichier de contrôle XML écrit par biblatex pour Biber : options, datamodel (y compris `biblatex-dm.cfg`), tri, clés citées. |
| `.bbl` | Fichier produit par Biber : entrées résolues (champs, noms, hachages, `labelname`, `extradate`…), dans l'ordre de tri. |
| `.blg` | Journal de Biber : locale de tri, avertissements, horodatages. |
| `labelname` | Liste de noms utilisée par les citations (`author`, sinon `editor`…). Sa présence conditionne *Idem* et *Op. cit.* |
| `labeltitle` | Titre utilisé par les citations (`shorttitle`, sinon `title`). |
| `entrysubtype` | Sous-type libre d'une entrée. Le style le lit pour `online` (`website`, `video`, `podcast`, autres). |
| `postnote` | Argument optionnel final d'une commande de citation (`\footcite[45]{clé}`), en général la page. |
| `prenote` | Argument optionnel initial (`\footcite[Voir][45]{clé}`). |
| `instcount` | Compteur d'instances de citation. `cite:save` l'enregistre dans `cbx@lastcite@clé` ; il sert de cible aux liens de *Ibid.*/*Loc. cit.* |
| `cbx:noidem` | Booléen de `verbose-trad1`, posé après un `shorthand`, qui interdit *Idem* à la citation suivante. |
| constrict | Mode de tracker = context + citation isolée + (en note) notes identiques ou consécutives (`04` § 2.2). |

## 5. Checklists d'exhaustivité

### 5.1 Éléments de `style/` (138 éléments, tous traités)

Chaque commande a été exécutée depuis la racine du dépôt ; le nombre de lignes qu'elle renvoie est égal à l'effectif indiqué. La flèche indique le fichier de la cartographie qui traite l'élément.

#### DeclareBibliographyDriver (7)

Commande : `grep -rnoE '\\DeclareBibliographyDriver\{[a-z]+\}' style/`

- [x] `sciencespo.bbx:318` `\DeclareBibliographyDriver{book}` → `02` § 1
- [x] `sciencespo.bbx:352` `\DeclareBibliographyDriver{incollection}` → `02` § 2
- [x] `sciencespo.bbx:385` `\DeclareBibliographyDriver{article}` → `02` § 3
- [x] `sciencespo.bbx:430` `\DeclareBibliographyDriver{thesis}` → `02` § 4
- [x] `sciencespo.bbx:462` `\DeclareBibliographyDriver{movie}` → `02` § 5
- [x] `sciencespo.bbx:480` `\DeclareBibliographyDriver{online}` → `02` § 6
- [x] `sciencespo.bbx:495` `\DeclareBibliographyDriver{report}` → `02` § 7

#### DeclareCiteCommand (7)

Commande : `grep -rnoE '\\DeclareCiteCommand\{\\[a-z]+\}' style/`

- [x] `sciencespo.cbx:27` `\DeclareCiteCommand{\fullcite}` → `03` § 2
- [x] `sciencespo.cbx:39` `\DeclareCiteCommand{\footfullcite}` → `03` § 2
- [x] `sciencespo.cbx:94` `\DeclareCiteCommand{\cite}` → `03` § 2
- [x] `sciencespo.cbx:105` `\DeclareCiteCommand{\parencite}` → `03` § 2
- [x] `sciencespo.cbx:116` `\DeclareCiteCommand{\footcite}` → `03` § 2
- [x] `sciencespo.cbx:127` `\DeclareCiteCommand{\footcitetext}` → `03` § 2
- [x] `sciencespo.cbx:138` `\DeclareCiteCommand{\smartcite}` → `03` § 2

#### newbibmacro / renewbibmacro (14)

Commande : `grep -rnoE '\\(re)?newbibmacro\*?\{[^}]+\}' style/`

- [x] `sciencespo.bbx:62` `\renewbibmacro*{name:andothers}` → `02` § 11
- [x] `sciencespo.cbx:53` `\newbibmacro*{scpo:postnote}` → `03` §§ 4-5
- [x] `sciencespo.cbx:66` `\renewbibmacro*{cite:postnote:ibidpage}` → `04` § 4 et `03` § 4
- [x] `sciencespo.cbx:72` `\renewbibmacro*{cite:loccit}` → `04` § 4 et `03` § 4
- [x] `sciencespo.cbx:150` `\renewbibmacro*{cite:opcit}` → `04` § 4 et `03` § 4
- [x] `sciencespo.cbx:164` `\newbibmacro*{cite:report:prefix}` → `03` §§ 4-5
- [x] `sciencespo.cbx:182` `\newbibmacro*{cite:report:opcit}` → `03` §§ 4-5
- [x] `sciencespo.cbx:197` `\newbibmacro*{cite:online:prefix}` → `03` §§ 4-5
- [x] `sciencespo.cbx:210` `\newbibmacro*{cite:online:opcit}` → `03` §§ 4-5
- [x] `sciencespo.cbx:226` `\newbibmacro*{cite:report:title}` → `03` §§ 4-5
- [x] `sciencespo.cbx:231` `\newbibmacro*{cite:title:nolabelname:report}` → `03` §§ 4-5
- [x] `sciencespo.cbx:237` `\newbibmacro*{cite:title:nolabelname:online}` → `03` §§ 4-5
- [x] `sciencespo.cbx:245` `\newbibmacro*{cite:title:nolabelname}` → `03` §§ 4-5
- [x] `sciencespo.cbx:252` `\renewbibmacro*{cite:title}` → `03` §§ 4-5

#### DeclareFieldFormat (avec restriction de type) (31)

Commande : `grep -rnoE '\\DeclareFieldFormat(\[[a-z,]+\])?\{[^}]+\}' style/`

- [x] `sciencespo.bbx:72` `\DeclareFieldFormat{title}` → `02` § 1, § 4
- [x] `sciencespo.bbx:73` `\DeclareFieldFormat[thesis]{title}` → `02` § 1, § 4
- [x] `sciencespo.bbx:74` `\DeclareFieldFormat[incollection]{booktitle}` → `02` § 2
- [x] `sciencespo.bbx:75` `\DeclareFieldFormat{journaltitle}` → `02` § 3
- [x] `sciencespo.bbx:76` `\DeclareFieldFormat[article]{issuetitle}` → `02` § 3
- [x] `sciencespo.bbx:77` `\DeclareFieldFormat[article]{issuetitlelabel}` → `02` § 3
- [x] `sciencespo.bbx:78` `\DeclareFieldFormat{edition}` → `02` § 1
- [x] `sciencespo.bbx:79` `\DeclareFieldFormat[incollection]{pages}` → `02` § 2
- [x] `sciencespo.bbx:80` `\DeclareFieldFormat[article]{pages}` → `02` § 3
- [x] `sciencespo.bbx:81` `\DeclareFieldFormat[thesis]{pages}` → `02` § 4
- [x] `sciencespo.bbx:87` `\DeclareFieldFormat[report]{pagetotal}` → `02` § 7
- [x] `sciencespo.bbx:88` `\DeclareFieldFormat[report]{pages}` → `02` § 7
- [x] `sciencespo.bbx:94` `\DeclareFieldFormat[online]{volume}` → `02` § 6
- [x] `sciencespo.bbx:95` `\DeclareFieldFormat[online]{number}` → `02` § 6
- [x] `sciencespo.bbx:96` `\DeclareFieldFormat[online]{pages}` → `02` § 6
- [x] `sciencespo.bbx:97` `\DeclareFieldFormat[incollection]{editortype}` → `02` § 2
- [x] `sciencespo.bbx:101` `\DeclareFieldFormat[incollection]{url}` → `02` § 2
- [x] `sciencespo.bbx:102` `\DeclareFieldFormat[article]{url}` → `02` § 3
- [x] `sciencespo.bbx:103` `\DeclareFieldFormat[book]{url}` → `02` § 1
- [x] `sciencespo.bbx:104` `\DeclareFieldFormat[thesis]{url}` → `02` § 4
- [x] `sciencespo.bbx:105` `\DeclareFieldFormat[report]{url}` → `02` § 7
- [x] `sciencespo.bbx:106` `\DeclareFieldFormat[online]{url}` → `02` § 6
- [x] `sciencespo.bbx:107` `\DeclareFieldFormat[online]{websitetitle}` → `02` § 6
- [x] `sciencespo.bbx:108` `\DeclareFieldFormat[online]{pubdate}` → `02` § 6
- [x] `sciencespo.bbx:109` `\DeclareFieldFormat[online]{updatedate}` → `02` § 6
- [x] `sciencespo.bbx:128` `\DeclareFieldFormat[online]{duration}` → `02` § 6
- [x] `sciencespo.cbx:11` `\DeclareFieldFormat{cbx:opcitlabel}` → `03` § 4 / `04` § 4.3
- [x] `sciencespo.cbx:13` `\DeclareFieldFormat{citetitle}` → `03` § 4 / `04` § 4.3
- [x] `sciencespo.cbx:15` `\DeclareFieldFormat[online]{cbx:opcitlabel}` → `03` § 4 / `04` § 4.3
- [x] `sciencespo.cbx:19` `\DeclareFieldFormat[online]{citetitle}` → `03` § 4 / `04` § 4.3
- [x] `sciencespo.cbx:23` `\DeclareFieldFormat[thesis]{citetitle}` → `03` § 4 / `04` § 4.3

#### DeclareNameFormat, DeclareNameAlias, DeclareDelimFormat (9)

Commande : `grep -rnoE '\\Declare(NameFormat|NameAlias|DelimFormat)\{[^}]+\}(\{[^}]+\})?' style/`

- [x] `sciencespo.bbx:42` `\DeclareDelimFormat{multinamedelim}{\addcomma\space}` → `02` § 11
- [x] `sciencespo.bbx:43` `\DeclareDelimFormat{finalnamedelim}{\addspace\bibstring{and}` → `02` § 11
- [x] `sciencespo.bbx:44` `\DeclareDelimFormat{andothersdelim}{\addnbspace}` → `02` § 11
- [x] `sciencespo.bbx:48` `\DeclareNameFormat{labelname}` → `02` § 11
- [x] `sciencespo.bbx:57` `\DeclareNameAlias{author}{labelname}` → `02` § 11
- [x] `sciencespo.bbx:58` `\DeclareNameAlias{editor}{labelname}` → `02` § 11
- [x] `sciencespo.bbx:59` `\DeclareNameAlias{director}{labelname}` → `02` § 11
- [x] `sciencespo.cbx:34` `\DeclareNameAlias{sortname}{default}` → `02` § 11
- [x] `sciencespo.cbx:46` `\DeclareNameAlias{sortname}{default}` → `02` § 11

#### DeclareSortingTemplate (1)

Commande : `grep -rnoE '\\DeclareSortingTemplate\{[^}]+\}' style/`

- [x] `sciencespo.bbx:9` `\DeclareSortingTemplate{nyt}` → `02` § 10

#### \newcommand et \cs_new (21)

Commande : `grep -rnoE '\\newcommand\*?\{\\[A-Za-z]+\}|\\cs_new[_a-zA-Z:]*[ ]+\\[A-Za-z_:]+' style/`

- [x] `sciencespo.bbx:111` `\cs_new_protected:Npn \scpo_format_duration:n` → `02` § 6
- [x] `sciencespo.bbx:126` `\cs_new_eq:NN \scpoformatduration` → `02` § 6
- [x] `sciencespo.bbx:131` `\newcommand*{\printonlinepubdatevalue}` → `02` § 6
- [x] `sciencespo.bbx:145` `\newcommand*{\printonlinepubdate}` → `02` § 6
- [x] `sciencespo.bbx:152` `\newcommand*{\printonlineupdatedate}` → `02` § 6
- [x] `sciencespo.bbx:167` `\newcommand*{\printonlinepubdateinline}` → `02` § 6
- [x] `sciencespo.bbx:171` `\newcommand*{\printonlineaccessdate}` → `02` § 6
- [x] `sciencespo.bbx:187` `\newcommand*{\printonlineurldate}` → `02` § 6
- [x] `sciencespo.bbx:197` `\newcommand*{\printonlineaccess}` → `02` § 6
- [x] `sciencespo.bbx:214` `\newcommand*{\printonlineplatformorpublisher}` → `02` § 6
- [x] `sciencespo.bbx:220` `\newcommand*{\printonlineplatformonly}` → `02` § 6
- [x] `sciencespo.bbx:224` `\newcommand*{\printonlinedates}` → `02` § 6
- [x] `sciencespo.bbx:229` `\newcommand*{\printonlineplatformdatesaccess}` → `02` § 6
- [x] `sciencespo.bbx:236` `\newcommand*{\printonlinenameblock}` → `02` § 6
- [x] `sciencespo.bbx:242` `\newcommand*{\printonlinetitleblock}` → `02` § 6
- [x] `sciencespo.bbx:251` `\newcommand*{\printonlinewebsiteblock}` → `02` § 6
- [x] `sciencespo.bbx:255` `\newcommand*{\printonlinepodcastblock}` → `02` § 6
- [x] `sciencespo.bbx:264` `\newcommand*{\printonlinedefaultblock}` → `02` § 6
- [x] `sciencespo.bbx:279` `\newcommand*{\printarticleissuetitle}` → `02` § 3
- [x] `sciencespo.bbx:292` `\newcommand*{\printonlinejournalblock}` → `02` § 6
- [x] `sciencespo.bbx:309` `\newcommand*{\printonlinenonjournalblock}` → `02` § 6

#### NewBibliographyString (2)

Commande : `grep -rnoE '\\NewBibliographyString\{[^}]+\}' style/`

- [x] `sciencespo-common.def:13` `\NewBibliographyString{report}` → `05` § 3
- [x] `sciencespo-common.def:14` `\NewBibliographyString{director}` → `05` § 3

#### Clés de DefineBibliographyStrings (7)

Commande : `grep -nE '^ +[a-z]+ += ' style/sciencespo-common.def`

- [x] `sciencespo-common.def:16` `ibidem = {Ibid\adddot},` → `05` § 3
- [x] `sciencespo-common.def:17` `opcit  = {Op\adddotspace cit\adddot},` → `05` § 3
- [x] `sciencespo-common.def:18` `loccit = {Loc\adddotspace cit\adddot},` → `05` § 3
- [x] `sciencespo-common.def:19` `report = {Rapport},` → `05` § 3
- [x] `sciencespo-common.def:20` `director = {dir\adddot},` → `05` § 3
- [x] `sciencespo-common.def:21` `bytranslator = {Traduit par},` → `05` § 3
- [x] `sciencespo-common.def:22` `url = {URL},` → `05` § 3

#### \bibstring appelés (19)

Commande : `grep -rnoE '\\bibstring(\[[^]]*\])?\{[^}]*\}' style/`

- [x] `sciencespo.bbx:43` `\bibstring{and}` → `05` § 4
- [x] `sciencespo.bbx:68` `\bibstring{andothers}` → `05` § 4
- [x] `sciencespo.bbx:83` `\bibstring{page}` → `05` § 4
- [x] `sciencespo.bbx:85` `\bibstring{pages}` → `05` § 4
- [x] `sciencespo.bbx:87` `\bibstring{pages}` → `05` § 4
- [x] `sciencespo.bbx:99` `\bibstring{#1}` → `05` § 4
- [x] `sciencespo.bbx:201` `\bibstring{url}` → `05` § 4
- [x] `sciencespo.bbx:326` `\bibstring{bytranslator}` → `05` § 4
- [x] `sciencespo.bbx:359` `\bibstring{in}` → `05` § 4
- [x] `sciencespo.bbx:373` `\bibstring{pages}` → `05` § 4
- [x] `sciencespo.bbx:374` `\bibstring{page}` → `05` § 4
- [x] `sciencespo.bbx:510` `\bibstring{report}` → `05` § 4
- [x] `sciencespo.bbx:510` `\bibstring{number}` → `05` § 4
- [x] `sciencespo.bbx:512` `\bibstring{number}` → `05` § 4
- [x] `sciencespo.cbx:90` `\bibstring[\mkibid]{loccit}` → `05` § 4
- [x] `sciencespo.cbx:152` `\bibstring[\mkibid]{opcit}` → `05` § 4
- [x] `sciencespo.cbx:159` `\bibstring[\mkibid]{opcit}` → `05` § 4
- [x] `sciencespo.cbx:194` `\bibstring[\mkibid]{opcit}` → `05` § 4
- [x] `sciencespo.cbx:223` `\bibstring[\mkibid]{opcit}` → `05` § 4

#### DeclareDatamodelFields / DeclareDatamodelEntryfields (18)

Commande : `grep -rnoE '\\DeclareDatamodel(Fields|Entryfields)\[[^]]+\]\{[^}]+\}' style/`

- [x] `biblatex-dm.cfg:1` `\DeclareDatamodelFields[type=field,datatype=literal]{shortinstitution}` → `05` § 1
- [x] `biblatex-dm.cfg:2` `\DeclareDatamodelEntryfields[report,online]{shortinstitution}` → `05` § 1
- [x] `biblatex-dm.cfg:5` `\DeclareDatamodelFields[type=field,datatype=literal]{monthtext}` → `05` § 1
- [x] `biblatex-dm.cfg:8` `\DeclareDatamodelFields[type=field,datatype=literal]{issuetitlelabel}` → `05` § 1
- [x] `biblatex-dm.cfg:9` `\DeclareDatamodelEntryfields[article]{monthtext,issuetitlelabel}` → `05` § 1
- [x] `biblatex-dm.cfg:12` `\DeclareDatamodelFields[type=field,datatype=literal]{discipline}` → `05` § 1
- [x] `biblatex-dm.cfg:13` `\DeclareDatamodelEntryfields[thesis]{discipline}` → `05` § 1
- [x] `biblatex-dm.cfg:16` `\DeclareDatamodelFields[type=field,datatype=literal]{medium}` → `05` § 1
- [x] `biblatex-dm.cfg:17` `\DeclareDatamodelFields[type=field,datatype=literal]{extent}` → `05` § 1
- [x] `biblatex-dm.cfg:18` `\DeclareDatamodelEntryfields[movie]{medium,extent}` → `05` § 1
- [x] `biblatex-dm.cfg:21` `\DeclareDatamodelFields[type=field,datatype=literal]{platform}` → `05` § 1
- [x] `biblatex-dm.cfg:22` `\DeclareDatamodelFields[type=field,datatype=literal]{duration}` → `05` § 1
- [x] `biblatex-dm.cfg:23` `\DeclareDatamodelFields[type=field,datatype=date]{pubdate}` → `05` § 1
- [x] `biblatex-dm.cfg:24` `\DeclareDatamodelFields[type=field,datatype=literal]{pubyear}` → `05` § 1
- [x] `biblatex-dm.cfg:25` `\DeclareDatamodelFields[type=field,datatype=literal]{pubmonth}` → `05` § 1
- [x] `biblatex-dm.cfg:26` `\DeclareDatamodelFields[type=field,datatype=literal]{pubday}` → `05` § 1
- [x] `biblatex-dm.cfg:27` `\DeclareDatamodelFields[type=field,datatype=date]{updatedate}` → `05` § 1
- [x] `biblatex-dm.cfg:28` `\DeclareDatamodelEntryfields[online]{institution,journaltitle,platform,duration,pubdate,pubyear,pubmonth,pubday,updatedate}` → `05` § 1

#### providebool / providecommand (2)

Commande : `grep -rnoE '\\provide(bool|command\*?)\{\\?[^}]+\}' style/`

- [x] `sciencespo-common.def:4` `\providecommand*{\scpo@titleformat}` → `05` § 3
- [x] `sciencespo-common.def:10` `\providebool{scpo@fullcitepostnote}` → `05` § 3

### 5.2 Bibmacros `cite` et `cite:*` de `verbose-trad1.cbx` (27 occurrences, 18 bibmacros, toutes traitées)

Commande : `grep -noE '\\(new|provide|renew)bibmacro\*?\{cite[^}]*\}' /usr/share/texlive/texmf-dist/tex/latex/biblatex/cbx/verbose-trad1.cbx`

- [x] `vt1:35-73` `cite:citepages`, `cite:full:citepages`, `cite:postnote` (`\providebibmacro` puis 4 redéfinitions selon `citepages`) → `03` § 6, `11` T-CMD-016
- [x] `vt1:89` `cite:postnote:pages` (`citepages=separate`) → `03` § 6
- [x] `vt1:99` `cite:save` → `03` § 8, `04` § 1
- [x] `vt1:103` `cite` → `04` § 1 (aiguillage), `11` § 4.2 (B-vt1-107…118)
- [x] `vt1:127` `cite:full` → `03` § 4, `04` § 1
- [x] `vt1:135` `cite:name` → `04` § 4.3
- [x] `vt1:139` `cite:idem` → `04` § 4.2, § 5
- [x] `vt1:143` `cite:title` (redéfinie `cbx:252`) → `03` § 4.2
- [x] `vt1:147` `cite:opcit` (redéfinie `cbx:150`) → `04` § 4.3
- [x] `vt1:150` `cite:loccit` (redéfinie `cbx:72`) → `04` § 4.4
- [x] `vt1:156` `cite:ibid` → `04` § 4.1, `11` (B-vt1-160a/b)
- [x] `vt1:164` `cite:shorthand` → `04` § 4.5, § 3
- [x] `vt1:168` `cite:postnote:ibidpage` (redéfinie `cbx:66`) → `03` § 5
- [x] `vt1:208-218` `textcite`, `textcite:init`, `textcite:count` (hors motif `cite…`, traitées par prudence) → `03` § 3

## Sources consultées

- Toutes les sources des fichiers `01` à `12`.
- Commandes `grep` du § 5 (exécutées le 2026-11-15 sur `main`, résultats recomptés : 7, 7, 14, 31, 9, 1, 21, 2, 7, 19, 18, 2).
