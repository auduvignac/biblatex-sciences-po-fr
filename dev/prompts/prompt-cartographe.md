# Prompt — Agent cartographe du dépôt `biblatex-sciences-po-fr`

## 1. Rôle et objectif

Tu es le **cartographe** d'un style biblatex/Biber. Tu produis une cartographie du dépôt sous forme de fichiers Markdown. Tu n'écris **aucun test** et tu ne modifies **aucun fichier existant**.

Ta cartographie a un lecteur unique : un agent « testeur » qui viendra après toi. Il devra :

1. concevoir **lui-même** un harnais de tests de non-régression, sans modèle préexistant ;
2. écrire une suite **exhaustive** de tests du style, en particulier des locutions latines (*Ibid.*, *Idem*/*Id.*, *Eadem*/*Ead.*, *Op. cit.*, *Loc. cit.*).

Il ne relira pas tout le code. Ta cartographie doit donc être **orientée vers la testabilité** : elle lui donne les faits, les contraintes et les options pour choisir sa méthode d'observation, définir ses oracles et énumérer tous les cas. Ne lui impose **aucune** architecture de tests.

## 2. Contexte

Ces faits ont été vérifiés le 2026-11-15 sur `main`. Reconfirme chacun d'eux. Si l'un d'eux est faux, corrige-le dans ta cartographie et signale-le dans `12-points-ouverts.md`.

### 2.1 Dépôt

- Chemin : `/home/aurelien/workspace/biblatex-sciences-po-fr`, branche **`main`**.
- Décris `main` **uniquement**. D'autres branches existent (par exemple `42-emploi-idem-eadem`). Ne les lis pas, ne t'appuie pas dessus et ne change pas de branche.
- But du projet : un style biblatex/Biber qui reproduit les normes bibliographiques de Sciences Po Paris (« style Sciences Po – École de la recherche »).
- **Aucun test n'existe** sur `main` : pas de répertoire `tests/`, pas de harnais, pas de fixtures.

### 2.2 Références normatives, par ordre de priorité

1. `documentation/citer-sources-rediger-bibliographie-fr-2026.pdf` (7 pages, « Septembre 2026 »). C'est le guide officiel, et il fait foi.
   - **Attention** : ce fichier est **non suivi par git** sur `main` (il apparaît `??` dans `git status`). Signale-le.
   - Il décrit les types suivants : livres, rapports, chapitres, articles de revues, articles de presse, thèses et mémoires, statistiques, cartes, entrées de dictionnaire ou d'encyclopédie, films (DVD), vidéos en ligne, podcasts, brevets, pages web, prompts d'IA conversationnelle et citations secondaires.
   - **Il ne formule aucune règle sur *Ibid.*, *Idem*, *Op. cit.* ou *Loc. cit.*** Il dit seulement (p. 3) que le style définit « la gestion des éléments affichés lorsqu'une référence est citée plusieurs fois ». Vérifie ce constat page par page.
2. `documentation/sciences-po-ecole-doctorale-note-french.csl` (`<updated>` 2025-08-26). C'est la norme des citations en note. Dans `<citation>` (vers les lignes 389 à 430) :
   - `position="ibid-with-locator"` et `position="ibid"` produisent le terme `ibid`, en italique, avec une majuscule initiale ;
   - `position="subsequent"` produit « auteur. titre court (italique pour `book`, `report`, `thesis`, `motion_picture`, etc. ; entre guillemets sinon). *Op. cit.* p. locator », avec le terme `cited` défini à la ligne 23 comme `Op. cit.` ;
   - **il n'y a ni *Idem*, ni *Eadem*, ni *Loc. cit.***
3. `documentation/sciences-po-ecole-doctorale-author-date.csl` (`<updated>` 2022-12-26). C'est le style auteur-date, secondaire.
4. Documents secondaires, à utiliser **uniquement** pour repérer les écarts entre éditions :
   - `documentation/Citer-sources-rediger-bibliographie-fr-2024.pdf` (avec un **C** majuscule, 6 pages) ;
   - `documentation/citer-sources-rediger-bibliographie-fr.pdf` (non daté, 3 pages). C'est lui que la note de bas de page de la section 1 de `main.tex` cite comme référence, et non l'édition 2026.
   - Il n'existe **pas** de fichier `grille-criteriee-bibliographie-2024.pdf`.

**Conséquence pour les locutions** : la norme applicable est la CSL `note-french` pour *Ibid.* et *Op. cit.*. Pour *Idem*/*Id.*, *Eadem*/*Ead.* et *Loc. cit.*, **aucun document du dépôt ne fixe de norme**.

N'invente pas de règle. Écris « norme absente dans le corpus » et reporte la question dans `12-points-ouverts.md`. Si tu mentionnes un usage typographique courant, marque-le `[hors corpus]` et ne l'utilise jamais comme oracle par défaut.

### 2.3 Cœur du style (`style/`)

| Fichier | Lignes | Faits établis |
|---|---|---|
| `sciencespo.bbx` | 538 | `\RequireBibliographyStyle{authoryear}` (l. 4) et `\input{sciencespo-common.def}` (l. 5). Il redéfinit le gabarit de tri `nyt` (l. 9-33). Il fixe `maxnames` et `minnames` à 3 dans `\AtBeginDocument` (l. 36-39). Il définit les délimiteurs de noms, `labelname`, les alias `author`, `editor` et `director`, et `name:andothers`. Il déclare de nombreux `\DeclareFieldFormat` et des commandes utilitaires `\printonline…`, `\printarticleissuetitle`, `\scpoformatduration` (expl3). Ce sont des `\newcommand`, **pas** des bibmacros. Il contient 7 drivers : `book` (l. 318), `incollection` (l. 352), `article` (l. 385), `thesis` (l. 430), `movie` (l. 462), `online` (l. 480) et `report` (l. 495). Le driver `online` se ramifie selon `journaltitle` et `entrysubtype` (`website`, `podcast`, `video`, autre). |
| `sciencespo.cbx` | 257 | `\RequireCitationStyle{verbose-trad1}` (l. 4) et `\input{sciencespo-common.def}` (l. 5) : le `.def` est donc chargé **deux fois**. `\mkibid` met les locutions en italique (l. 8). Il redéfinit par `\DeclareCiteCommand` `\fullcite`, `\footfullcite`, `\cite`, `\parencite`, `\footcite`, `\footcitetext` et `\smartcite` (l. 27-147). Il ajoute la bibmacro `scpo:postnote` et redéfinit `cite:postnote:ibidpage`, `cite:loccit`, `cite:opcit` et `cite:title`. Il ajoute les bibmacros `cite:report:{prefix,opcit,title}`, `cite:online:{prefix,opcit}` et `cite:title:nolabelname{,:report,:online}`. **Il ne redéfinit ni la bibmacro `cite`, ni `cite:ibid`, ni `cite:idem`, ni `cite:save`.** |
| `sciencespo-common.def` | 23 | `\scpo@titleformat` (guillemets pour `article` et `incollection`, italique sinon) ; le booléen `scpo@fullcitepostnote`. `\NewBibliographyString` pour `report` et `director`. `\DefineBibliographyStrings{french}` pour `ibidem` (Ibid.), `opcit` (Op. cit.), `loccit` (Loc. cit.), `report`, `director`, `bytranslator` et `url`. **Uniquement pour `french`.** |
| `biblatex-dm.cfg` | 28 | Datamodel étendu. Il ajoute `shortinstitution` (`report`, `online`), `monthtext` et `issuetitlelabel` (`article`), `discipline` (`thesis`) et `medium` et `extent` (`movie`). Pour `online`, il ajoute `institution`, `journaltitle`, `platform`, `duration`, `pubdate`, `pubyear`, `pubmonth`, `pubday` et `updatedate`. biblatex charge ce fichier **automatiquement**, quel que soit le style, dès qu'il est trouvé dans le chemin TeX. |

### 2.4 Logique héritée des locutions

Distribution installée : TeX Live 2022/dev (Debian), biblatex 3.17 (2022/02/02), Biber 2.17.

- `/usr/share/texlive/texmf-dist/tex/latex/biblatex/cbx/verbose-trad1.cbx` (294 lignes) :
  - options par défaut (l. 95-97) : `citetracker=context`, `ibidtracker=constrict`, `idemtracker=constrict`, `opcittracker=context` et `loccittracker=context` ;
  - options propres au style : `strict` (l. 23-26), `ibidpage` et `citepages` ;
  - la bibmacro `cite` (vers les lignes 103-127) teste dans cet ordre `\ifciteseen`, `shorthand`, `\ifciteibid`, `\ifciteidem` combiné au booléen `cbx:noidem`, `labelname`, `\ifopcit` et `\ifloccit` ;
  - la bibmacro `cite:idem` (l. 139) imprime `\bibstring[\mkibid]{idem\thefield{gender}}`, **puis `cite:title`**, que le `.cbx` du dépôt redéfinit.
- `/usr/share/texlive/texmf-dist/tex/latex/biblatex/lbx/french.lbx` (670 lignes), l. 442-452 :
  - `idem`, `idemsm` et `idemsn` donnent `idem` ; `idemsf` et `idempn` donnent `eadem` ; `idempm` et `idempp` donnent `eidem` ; `idempf` donne `eaedem` ;
  - formes longue et courte en **minuscules**, sans forme *Id.*/*Ead.* ;
  - `ibidem` : `{ibidem}{ibid.}`, surchargé par le `.def`.
- **Aucune entrée de `bibliographies/*.bib` ne renseigne `gender`.**
- Documentation officielle : `/usr/share/texlive/texmf-dist/doc/latex/biblatex/biblatex.pdf`. Utilise-la pour la sémantique exacte de `context`, `strict`, `constrict`, `pagetracker`, `\ifciteibid`, etc.

### 2.5 Document de démonstration et écarts déjà repérés

`main.tex` compte 1 154 lignes et se compile avec XeLaTeX (`fontspec`, `babel` français, `csquotes`, `hyperref`).

Il charge biblatex (l. 29-39) avec `style=sciencespo`, `backend=biber`, `hyperref=true`, `loccittracker=true`, `pagetracker=true`, `doi=false`, `url=true`, `urldate=long` et `autolang=other`.

Ses commandes pédagogiques sont `\footciteexample`, `\footciteexamplelocal` (`refsection` en note), `\threemodesections`, `\bibexamplecommand`, `\locutiontests`, `\onlineibidopcittests`, `\bookexample`, `\onlineexample`, `\citetests` et l'environnement `bibexample` (une `refsection` par exemple). `\locutiontests` enchaîne des `\cite` **dans le corps du texte**, après `\citereset`.

En mode démonstration, `\ifdefined\demobib` déclenche `\nocite{*}` (l. 1149).

Ces écarts sont **à établir**, pas à présumer :

1. **Idem/Eadem.** `main.tex` (l. 414-415, puis le tableau des l. 425-460) présente *Id.*/*Ead.* comme fonctionnels, « activés par défaut (`idemtracker=true`) ». Or `main` ne personnalise rien :
   - les chaînes héritées sont `idem` ou `eadem`, en minuscules et non abrégées ;
   - le tracker hérité vaut `constrict` ;
   - `gender` est absent de toutes les entrées.

   L'écart entre la norme (absente), la documentation (`main.tex`) et le comportement réel est l'**enjeu central** des futurs tests.
2. **Valeurs par défaut des trackers.** Le tableau de `main.tex` annonce `ibidtracker=true`, `opcittracker=true` et un `loccittracker` « désactivé par défaut ». Le code hérité dit `constrict`, `context` et `context`. Établis aussi ce que `constrict` implique pour des `\cite` placés dans le corps du texte, comme ceux de `\locutiontests`.
3. **`autolang=other`.** Les surcharges de bibstrings ne visent que `french`. Que deviennent les locutions pour une entrée qui porte un autre `langid` ? Aucune entrée du dépôt n'a de `langid` ; une seule a `language = {french}` (`articles.bib:72`).
4. **Champ `director`.** Le champ `director` (`films.bib:2`) n'appartient ni au datamodel par défaut (`blx-dm.def`) ni à `biblatex-dm.cfg`. Le driver `movie` et `\DeclareNameAlias{director}` le supposent pourtant. Établis s'il survit dans le `.bbl`.
5. **Bibstring `director`.** Il est déclaré dans le `.def`. Est-il utilisé quelque part ?

### 2.6 Sources bibliographiques

`bibliographies/*.bib` contient 37 enregistrements : 8 `@book`, 7 `@article`, 5 `@report`, 9 `@online`, 3 `@incollection`, 2 `@thesis`, 1 `@movie` et 2 `@xdata`.

Les entrées `@online` portent les `entrysubtype` `statistic`, `video`, `podcast` et `website`.

### 2.7 Chaîne de compilation

| Élément | Comportement |
|---|---|
| `Makefile` | Cibles `pdf`, `pdf-demo` et `clean`, avec les variables `DEMO=1` et `USE_DOCKER=1`. Il règle `TEXINPUTS=.:./style//:`, `BIBINPUTS=.:./bibliographies//:` et `BSTINPUTS=.:./style//:`. Il appelle `latexmk -r latexmkrc -pdf -xelatex`. **La cible `pdf` lance `latexmk -C`, puis copie `build/main.pdf` vers `main.pdf` : elle écrit dans le dépôt, donc ne la lance jamais.** |
| `latexmkrc` | Déclare `$pdflatex` alors que le Makefile force `-xelatex` : c'est une incohérence. Sortie dans `build/` (`$out_dir` et `$aux_dir`), avec `$force_mode = 1`. |
| `scripts/pdf-demo.sh` | Écrit `build/demo.tex` (`\def\demobib{1}\input{main.tex}`), compile, puis copie le PDF vers `main.pdf`. |
| `Dockerfile` | `FROM docker.io/texlive/texlive:latest` : la version n'est **pas figée**. |
| `docker-compose.yml` | Monte `style/*` dans `$TEXMFHOME` (`/app/texmf`) et `./main.pdf` en écriture. |

Autres éléments du dépôt :

- `build/` existe localement : c'est un artefact non versionné, dont le `main.bbl` date du 2026-10-27 et pèse environ 2,3 Mo. Ce n'est **pas** une observation valable : ne le cite jamais comme `[observé]`.
- `main.pdf` est versionné.
- `documentation/` contient des diagrammes Mermaid (`.mmd` et `.png`) sur les flux de compilation et les modèles d'entrées (`incollection`, `report`, `article`/`monthtext`, film, thèse/`discipline`).
- `prompts/`, non suivi, est **à ignorer**.

### 2.8 Outils présents sur la machine (à reconfirmer)

`latexmk` 4.76, `xelatex` (TeX Live 2022), `pdflatex`, `lualatex`, `biber` 2.17, `pdftotext`, `pdftoppm` et `pdfinfo` (poppler 22.02), `python3` 3.10.12, `pandoc` 2.9.2.1 avec `pandoc-citeproc` (pas de `citeproc` autonome) et Docker 27.4.

## 3. Livrables

Tu écris **uniquement** dans `documentation/cartographie/`, que tu crées. Les fichiers sont les suivants :

| Fichier | Contenu attendu |
|---|---|
| `00-index.md` | But de la cartographie, carte des fichiers, ordre de lecture conseillé pour le testeur, glossaire et checklist d'exhaustivité (§ 5.6). Le glossaire couvre au minimum : driver, bibmacro, bibstring, field format, name format, tracker, `refsection`, `.bcf`, `.bbl`, `.blg`, `labelname`, `labeltitle`, `entrysubtype`, `postnote`, `prenote`, `instcount`. |
| `01-architecture.md` | Héritage (`standard.bbx` → `authoryear.bbx` ; `verbose-trad1.cbx` ; `french.lbx` ; `biblatex-dm.cfg`) et ordre de chargement réel des fichiers `style/*`, y compris le double `\input` du `.def`. Pour chaque comportement : hérité, redéfini ou ajouté, avec fichier:ligne des deux côtés. Inclure un diagramme Mermaid des dépendances. |
| `02-bbx-drivers.md` | Spécification détaillée par driver (§ 4.1). |
| `03-cbx-citations.md` | Spécification par commande de citation (§ 4.2). |
| `04-locutions-latines.md` | **Document critique** (§ 4.3). |
| `05-datamodel-et-def.md` | Champs ajoutés et types concernés ; champs utilisés par le style mais absents du datamodel (`director`) ; booléens, commandes et bibstrings du `.def` ; bibstrings hérités de `french.lbx` réellement appelés par le style ou par l'héritage (fichier:ligne de l'appel et de la définition). |
| `06-main-tex.md` | Structure du document (sections, sous-sections, commandes pédagogiques, `refsection`, `\citereset`), mode `\demobib`, options de chargement et clés citées par section. Tableau des **affirmations** du texte comparées à l'**implémentation** : affirmation (l.) → code (fichier:l.) → verdict. |
| `07-inventaire-bib.md` | Pour chaque entrée : fichier:ligne, clé, type, `entrysubtype`, champs présents, cas particulier illustré et sections de `main.tex` qui la citent. Puis les types, sous-types et combinaisons de champs **non représentés**, avec renvoi aux branches du code concernées. |
| `08-build-et-outillage.md` | Compilation reproductible (§ 4.4). |
| `09-observabilite-et-testabilite.md` | Il remplace l'analyse de tests existants, puisqu'il n'y en a pas (§ 4.5). |
| `10-matrice-conformite.md` | **Document critique** (§ 4.6). |
| `11-espace-de-tests.md` | Catalogue exhaustif des cas, **sans implémentation** (§ 4.7). |
| `12-points-ouverts.md` | Incohérences, risques, questions pour le mainteneur, écarts entre éditions du guide, faits du § 2 que tu as corrigés. Une ligne par point : identifiant, constat, preuve, impact sur les tests, question posée. |

Tu peux ajouter un fichier, en le justifiant dans `00-index.md`. Tu ne peux pas en retirer.

## 4. Exigences par fichier

### 4.1 `02-bbx-drivers.md`

Pour **chacun des 7 drivers**, fournis :

- la séquence ordonnée des instructions (`\printnames`, `\printfield`, `\printlist`, `\newunit`, `\setunit`, ponctuation littérale `\adddot`/`\addcomma`/`\addcolon`, appels aux commandes `\printonline…`), avec fichier:ligne ;
- un tableau des champs lus. Pour chaque champ : obligatoire selon le guide, optionnel ou ignoré ; format appliqué (`\DeclareFieldFormat`, avec ou sans restriction de type) ; comportement **quand le champ manque**. Signale notamment la ponctuation orpheline qui reste quand un champ est absent : par exemple `\addcolon\space` sans condition dans `book` et `incollection` quand `location` ou `publisher` manquent, ou `\addcomma\space` sans condition dans `article` ;
- les branches conditionnelles (`\iffieldundef`, `\iflistundef`, `\ifnameundef`, `\ifentrytype`, `\iffieldequalstr`, `\ifboolexpr`, `\iffieldpages`, `\ifnumeral(s)`) avec fichier:ligne, et la sortie de chaque branche ;
- l'effet de `scpo@fullcitepostnote` et de `\finentrypunct` quand le driver est appelé par `\fullcite` ou `\footfullcite` avec postnote ;
- pour `online`, un arbre de décision complet : `journaltitle` présent ou absent × `entrysubtype` (`website`, `podcast`, `video`, `statistic`, absent ou autre) × `author` / `institution` / `publisher` × dates (`pubyear`/`pubmonth`/`pubday`, `updatedate`, `urldate`) ;
- le comportement des types **sans driver propre** (`@misc`, `@inbook`, `@collection`, `@proceedings`, `@inproceedings`, `@manual`, `@patent`, `@reference`, `@inreference`, `@unpublished`, etc.) : quel driver hérité s'applique (fichier:ligne dans `standard.bbx`) et lesquels des formats du style s'appliquent ou non.

Ajoute une section **Tri** : le gabarit `nyt` redéfini, l'effet de `presort`, `sortkey`, `sortname` et de la cascade `author` → … → `publisher` ; les entrées sans auteur ; la locale (`fr-FR` dans le `.blg`) ; les ex aequo et `extradate`.

Ajoute une section **Noms** : `maxnames`/`minnames` = 3 et le fait qu'ils sont fixés dans `\AtBeginDocument`, donc qu'ils écrasent les options passées au chargement (à vérifier) ; *et al.* ; les délimiteurs ; `labelname` ; l'auteur institutionnel (`institution`, `shortinstitution`, `organization`) ; `editor` et `editortype` ; `translator` ; le réalisateur (`director`, `author`) ; la casse (le guide demande « NOM, Prénom » : vérifie si le style produit des petites capitales ou des majuscules).

### 4.2 `03-cbx-citations.md`

Pour chaque commande redéfinie (`\cite`, `\parencite`, `\footcite`, `\footcitetext`, `\smartcite`, `\fullcite`, `\footfullcite`) **et** pour chaque commande héritée sans redéfinition et utilisable par un auteur (`\textcite`, `\autocite`, `\supercite`, `\citeauthor`, `\citetitle`, `\citeyear`, `\footcites`/`\cites` multicite, etc.), donne :

- le wrapper (`\mkbibfootnote`, `\mkbibparens`, etc.) et le contexte, note ou texte ;
- les quatre blocs de `\DeclareCiteCommand` : précode, boucle, délimiteur, postcode ;
- les bibmacros appelées, avec fichier:ligne ;
- le comportement en première citation et dans les suivantes (renvoi à `04-locutions-latines.md`) ;
- la gestion de la prénote et de la postnote : `scpo:postnote`, le cas `report` avec `pagetotal` (espace au lieu de `postnotedelim`), `cite:postnote` hérité, `cite:postnote:ibidpage`, `citepages` ;
- le fait que la commande mette à jour ou non les trackers. `\fullcite` passe par `\usedriver` sans `cite:save` : établis l'effet réel sur `citeseen`, `ibid` et `opcit`.

Explique la chaîne de dispatch `cite:title` → `cite:title:nolabelname` → `:report` / `:online` et les cas où elle intervient, y compris après `cite:idem`.

### 4.3 `04-locutions-latines.md` (document critique)

Reconstitue la logique à partir du code de `main` **et** du code hérité : `verbose-trad1.cbx`, `french.lbx`, et `biblatex.sty`/`biblatex.def` pour les trackers. Cite le chemin absolu et la version de chaque fichier hérité. Pour **chaque locution** (*Ibid.*, *Idem*/*Eadem*/*Eidem*/*Eaedem*, *Op. cit.*, *Loc. cit.*), fournis :

| Rubrique | Exigence |
|---|---|
| Déclenchement | Condition exacte, avec l'ordre d'évaluation dans la bibmacro `cite` héritée. Les tests en jeu : `\ifciteseen`, `\ifciteibid`, `\ifciteidem`, `cbx:noidem`, `\ifopcit`, `\ifloccit`, `labelname`, `shorthand`, `\ifentrytype`. Options en jeu, avec fichier:ligne. |
| Trackers | Pour `citetracker`, `ibidtracker`, `idemtracker`, `opcittracker`, `loccittracker` et `pagetracker` : valeurs possibles, valeur par défaut héritée (fichier:ligne), valeur fixée par `main.tex`, effet de chaque valeur. Comportement de `strict`, `constrict` et `context` dans le texte et en note. Effet de l'option `strict` de `verbose-trad1`. |
| Réinitialisations | Changement de page (avec `pagetracker`, ou `spread`), autre source citée entre-temps, citation multiple (`\cite{A,B}`, `\cites`), citation dans le texte ou en note, `\fullcite`, `\citereset`, `refsection`, `refsegment`, `shorthand` (`cbx:noidem`), commande hors note pour un tracker `constrict`. |
| Genre | Rôle de `gender` (`sm`, `sf`, `sn`, `pm`, `pf`, `pn`, `pp`), chaîne produite pour chaque valeur, comportement si le champ est absent (`idem` + chaîne vide) et si la valeur est invalide. |
| Forme | Casse (*idem* ou *Idem* en début de note : rôle de la capitalisation automatique des bibstrings après une ponctuation de fin de phrase), abréviation (*Id.* ou *Idem*), italique (`\mkibid`), ponctuation entre la locution et la suite, lien hypertexte (cible `cite<instcount>`), position et séparateur de la postnote (`cite:postnote:ibidpage`, toggle `cbx:loccit`, `ibidpage`). |
| Langue | Effet de `autolang=other` et de `langid` sur la chaîne produite, puisque les surcharges ne visent que `french`. |
| Cas particuliers | Variantes `report` et `online` (`cite:report:opcit`, `cite:online:opcit`, préfixe institutionnel, titre court avant *Op. cit.*). Redéfinition de `cite:opcit` avec `shorttitle` ou `labeltitle`. Liste des types inclus dans `cite:loccit` redéfini. |
| Norme | Règle correspondante : CSL `note-french`, avec élément XML et ligne ; guide 2026 avec la page, ou « silencieux » ; éditions 2024 et non datée. Compare **séparément** la norme, la documentation de `main.tex` (lignes) et le code. |

Exige aussi :

- un **diagramme d'états Mermaid** (`stateDiagram-v2`) dont les états sont les sorties possibles (complète, *Ibid.*, *Ibid.* + page, *idem* + titre, nom + *Op. cit.*, nom + titre court + *Op. cit.*, *Loc. cit.*, titre court seul) et dont les transitions sont étiquetées par les conditions ;
- un **tableau de séquences types**, avec au minimum :
  - A ;
  - A, A (même page, même postnote) ;
  - A, A (même page, postnote différente) ;
  - A, A (sur deux pages) ;
  - A, B (même auteur, autre œuvre), avec et sans `gender` ;
  - A, B, A ;
  - A[p. 45], B, A[p. 45] ;
  - A, B, A sur une nouvelle page ;
  - `\footcite{A,B}` puis `\footcite{B}` ;
  - A en texte puis A en note ;
  - `\fullcite{A}` puis `\footcite{A}` ;
  - rapport sans auteur, cité deux fois puis après interruption ;
  - online sans auteur ;
  - deux œuvres du même auteur sans `shorttitle`.

  Colonnes : séquence, commandes exactes, sortie **attendue selon la norme** (ou « norme absente »), sortie **produite**, niveau de preuve (`[observé]` si tu as compilé, sinon `[déduit]`), écart.

### 4.4 `08-build-et-outillage.md`

- Versions exactes des outils, avec la commande utilisée, et absences.
- Recette de compilation **hors dépôt** : `mktemp -d`, `TEXINPUTS=/chemin/absolu/style//:` et `BIBINPUTS`, `HOME` et `TEXMFVAR` isolés, `-interaction=nonstopmode -halt-on-error`, pas de `-shell-escape`, et la question de l'usage du `latexmkrc` du dépôt (son `$out_dir` relatif). Indique comment le `.bcf` transmet à Biber le datamodel de `biblatex-dm.cfg`.
- Avec Docker : ce que font `Dockerfile` et `docker-compose.yml`, pourquoi `make USE_DOCKER=1` écrit dans le dépôt, comment monter `style/` en lecture seule dans un conteneur jetable, le fait que l'image `latest` exige le réseau et n'est pas figée, et l'écart de versions possible avec la machine. **Ne télécharge aucune image.** Si l'image est absente localement, décris la recette sans l'exécuter.
- Durées mesurées (`time`) : document minimal d'une citation, document minimal de 20 citations, copie de `main.tex` en mode normal et en mode `\demobib` dans un répertoire temporaire. Nombre de passes nécessaires et stabilité.
- Incohérences : `pdflatex` contre `-xelatex`, `force_mode`, `latexmk -C` dans `make pdf`, `TEXMFHOME` dans Docker contre `TEXINPUTS` en local.

### 4.5 `09-observabilite-et-testabilite.md`

Donne au testeur les éléments de choix, **sans en imposer aucun**. Pour chaque source d'observation, remplis le tableau suivant : ce qu'elle permet de vérifier, ses limites, son coût, et un exemple observé sur un document minimal (commande et extrait).

| Source | À couvrir au minimum |
|---|---|
| Texte du PDF (`pdftotext`, avec ou sans `-layout`, `-raw`) | Perte de l'italique, coupures de ligne et césure, espaces insécables (U+00A0, U+202F) et espaces fines de `babel` français, ligatures, notes regroupées en bas de page, ordre de lecture. |
| `.bbl` de Biber | Champs effectivement transmis, champs supprimés, `labelname`, `extradate`, tri. Il ne dit rien du rendu final. |
| `.log`, `.blg` | Avertissements biblatex/Biber, références non résolues, champs hors datamodel, « Please rerun ». |
| Rendu image (`pdftoppm`) | Italique, petites capitales, exposant de « nº ». Coût et fragilité selon la police et la résolution. |
| Instrumentation TeX | Écrire des marqueurs ou des valeurs de champs dans un fichier auxiliaire (`\immediate\write`, `\AtEveryCitekey`, `\AtEveryBibitem`, redéfinition locale de `\mkibid` ou `\bibstring` dans le document de test uniquement), une note par page ou une citation par note pour isoler. |
| Autres | Couches de liens `hyperref` (`pdfinfo`, annotations), `\fullcite` dans le corps du texte pour éviter les notes. |

Sources de non-déterminisme : dates de compilation, `urldate`, polices présentes, pagination qui influe sur `pagetracker` et donc sur *Ibid.*, versions de biblatex et de Biber (machine contre Docker `latest`), nombre de passes, cache Biber.

Conditions d'isolation : document de test minimal qui charge `style/` sans toucher au dépôt, `HOME` isolé, pas de `shell-escape`, pas de réseau. Précise aussi la classe et les paquets minimaux nécessaires (XeLaTeX avec `fontspec`, ou pdfLaTeX ?) et la sensibilité du rendu à ce choix.

Oracles possibles, avec leurs forces et faiblesses :

- règles tirées du guide 2026 et de la CSL ;
- fichiers de référence (*golden files*) issus du rendu actuel ;
- comparaison avec un rendu CSL via `pandoc-citeproc` et la CSL `note-french`, si c'est faisable (essaie-le une fois et documente le résultat) ;
- propriétés invariantes (par exemple : jamais de double ponctuation, jamais de locution en première citation).

**Signale explicitement le risque de figer des sorties fautives** dans des fichiers de référence, en particulier pour *Idem*/*Eadem* et pour la ponctuation orpheline.

### 4.6 `10-matrice-conformite.md` (document critique)

Une ligne par règle, avec les colonnes suivantes : identifiant stable (`R-<type>-<nn>`), règle (citation courte), source (document, page ou élément CSL et ligne), implémentation (fichier:ligne ou « aucune »), exemple dans `main.tex` ou `*.bib` (fichier:ligne ou « aucun »), statut (`conforme`, `écart`, `non implémenté`, `à vérifier`), preuve (`[code]`, `[observé]`, `[déduit]`).

Couvre **tous** les types du guide 2026, y compris ceux que le style ne gère pas : cartes, entrées de dictionnaire, brevets, prompts d'IA, citations secondaires, articles de presse (comment sont-ils représentés ?), statistiques.

Pour chaque type, couvre chaque élément du gabarit du guide : ordre, ponctuation, italique ou guillemets, casse des noms, mentions « Traduit par », « [en ligne] », « URL : … [consulté le …] », pagination (« 119 p. », « p. 12-34 »), collection.

Couvre aussi les règles générales : tri alphabétique, rubriques, *et al.*, auteur inconnu. Couvre enfin les règles de citation répétée de la CSL `note-french` (*Ibid.*, *Ibid.* avec locator, `subsequent`/*Op. cit.*), et les locutions sans norme (*Idem*, *Loc. cit.*) avec le statut `à vérifier` et un renvoi à `12-points-ouverts.md`.

Ajoute une sous-section sur les **écarts entre les éditions** du guide (non daté, 2024 et 2026) qui touchent une règle.

### 4.7 `11-espace-de-tests.md`

L'objectif est l'**exhaustivité**. Décris l'espace des cas comme un **produit de dimensions**, puis réduis-le de façon argumentée.

1. **Dimensions**, chacune avec ses valeurs énumérées :
   - type d'entrée et `entrysubtype` ;
   - présence ou absence de chaque champ lu par le driver ;
   - nature du responsable (une personne, 2, 3, 4 et plus pour *et al.*, institution, institution avec sigle, `organization`, éditeur scientifique avec ou sans `editortype`, réalisateur, aucun) ;
   - `gender` (7 valeurs, absent, invalide) ;
   - `langid` (absent, `french`, autre) ;
   - commande de citation ;
   - contexte (texte, note, `\footcitetext`) ;
   - position (première, consécutive, après interruption, nouvelle page, après `\citereset`, autre `refsection`) ;
   - prénote et postnote (absente, page, plage, texte libre, `\pno`/`\ppno`, valeur identique ou différente de la précédente) ;
   - `shorttitle` et `shorthand` ;
   - options (chaque tracker × ses valeurs, `strict`, `ibidpage`, `citepages`, `maxnames`) ;
   - bibliographie finale (tri, ex aequo, entrées sans auteur, `\printbibliography` avec filtres).
2. **Combinaisons** : un tableau qui classe les produits en *pertinent*, *interdit* (par exemple `gender` sur un type sans auteur), *redondant* (avec la branche de code qui justifie l'équivalence) ou *hors périmètre*. Propose une stratégie de réduction (par paires, ou par branches de code) et justifie-la, sans l'imposer.
3. **Catalogue** : une liste numérotée. Chaque cas contient :
   - un identifiant stable (`T-<domaine>-<nnn>`) ;
   - les dimensions et valeurs ;
   - l'entrée `.bib` minimale (en bloc de code) ;
   - la séquence exacte des commandes ;
   - la sortie attendue, avec sa source normative ou « norme absente : référence = comportement actuel, à valider » ;
   - le statut présumé (`conforme`, `écart`, `inconnu`) et le niveau de preuve.
4. **Couverture** : deux tableaux qui montrent que chaque règle de `10-matrice-conformite.md` **et** chaque branche conditionnelle du code de `style/` (les deux issues de chaque `\iffield…`, `\iflist…`, `\ifname…`, `\ifentrytype`, `\ifboolexpr`, `\ifbool`, `\iftoggle`, `\ifloccit`, `\ifopcit`, `\ifciteseen`, avec fichier:ligne) sont couvertes par au moins un cas. Les branches héritées qui sont pertinentes pour les locutions (bibmacro `cite` de `verbose-trad1.cbx`) sont couvertes elles aussi.

**Aucune implémentation** : pas de script, pas de harnais, pas de fichier `.tex` de test livré.

## 5. Méthode et contraintes

1. **Lecture seule partout, sauf dans `documentation/cartographie/`.**
   - Ne modifie pas `style/`, `main.tex`, `main.pdf`, `bibliographies/`, `build/`, `Makefile`, `latexmkrc`, `scripts/`, `Dockerfile` ni `docker-compose.yml`.
   - Ne lance ni `make`, ni `latexmk` dans le dépôt, ni `scripts/pdf-demo.sh`, ni `docker compose`.
   - Pas de commit, pas de push, pas de changement de branche, pas de `git stash`.
   - Avant de terminer, vérifie avec `git status --porcelain` que seuls des fichiers sous `documentation/cartographie/` sont apparus.
2. **Traçabilité.** Chaque affirmation sur le code cite `chemin:ligne`, y compris pour les fichiers biblatex hérités (chemin absolu). Chaque règle normative cite le document et la page du PDF, ou l'élément XML de la CSL avec sa ligne.
3. **Niveau de preuve.** Marque chaque affirmation `[code]` (lu dans le code), `[observé]` (constaté après compilation, avec renvoi à la commande) ou `[déduit]`. N'invente rien : écris « inconnu » quand c'est le cas, et ce qu'il faudrait faire pour le savoir.
4. **PDF.** Lis les PDF avec `pdftotext -layout`, et utilise `pdftoppm -png -r 150` quand la mise en forme compte : italique, petites capitales, guillemets, exposants. Cite la page physique du PDF.
5. **Compilation exploratoire autorisée**, pour passer de `[déduit]` à `[observé]`, aux conditions suivantes :
   - uniquement dans un répertoire créé par `mktemp -d`, hors du dépôt, avec des documents minimaux écrits pour l'occasion ou des copies ;
   - le dépôt n'est atteint qu'en lecture, via `TEXINPUTS`/`BIBINPUTS` en chemins absolus ;
   - ces essais sont jetables : ce **ne sont pas des tests** et ils ne sont pas livrés. Dans la cartographie, décris-les seulement (commande, extrait du document, résultat) ;
   - si un outil manque, note-le et continue ;
   - supprime le répertoire temporaire à la fin.
6. **Exhaustivité vérifiable.** `00-index.md` contient une checklist générée par `grep -n` sur `style/`. Donne les commandes exactes. Chaque élément y est coché, avec le fichier de la cartographie qui le traite. Les éléments à couvrir sont :
   - `DeclareBibliographyDriver` ;
   - `DeclareCiteCommand` ;
   - `newbibmacro` et `renewbibmacro` ;
   - `DeclareFieldFormat` (avec restriction de type) ;
   - `DeclareNameFormat`, `DeclareNameAlias` et `DeclareDelimFormat` ;
   - `DeclareSortingTemplate` ;
   - les `\newcommand` et `\cs_new` ;
   - `NewBibliographyString` et chaque clé de `DefineBibliographyStrings` ;
   - chaque `\bibstring{…}` appelé ;
   - `DeclareDatamodelFields` et `DeclareDatamodelEntryfields` ;
   - `providebool` et `providecommand`.

   Ajoute une seconde checklist, plus courte, pour la bibmacro `cite` et les bibmacros `cite:*` de `verbose-trad1.cbx`.
7. **Style.** Français, factuel ; des tableaux plutôt que de la prose. Chaque fichier commence par un résumé de 3 à 5 lignes et se termine par une section « Sources consultées » (fichiers avec plages de lignes, pages de PDF, commandes lancées). Les diagrammes sont en Mermaid dans des blocs ` ```mermaid `.
8. **Destinataire final.** Le testeur doit pouvoir concevoir son harnais et écrire des tests exhaustifs **sans relire tout le code**. Donne-lui les faits, les contraintes et les options, jamais une architecture imposée.

## 6. Critères d'acceptation

- [ ] Les 13 fichiers existent sous `documentation/cartographie/`, et rien d'autre n'a changé dans le dépôt (`git status --porcelain`).
- [ ] Chaque affirmation sur le code porte un `chemin:ligne` et un niveau de preuve.
- [ ] Les checklists de `00-index.md` sont complètes et entièrement cochées.
- [ ] `04-locutions-latines.md` contient, pour chaque locution, toutes les rubriques du § 4.3, un diagramme d'états et le tableau de séquences, avec au moins les séquences *Ibid.*, *Op. cit.* et *Idem* en `[observé]`.
- [ ] La question *Idem*/*Eadem* est tranchée **en faits** (ce que le code produit réellement, et dans quelles conditions), et l'écart entre norme absente, documentation et comportement est exposé en trois colonnes distinctes.
- [ ] `10-matrice-conformite.md` couvre tous les types du guide 2026, y compris ceux qui ne sont pas implémentés.
- [ ] `11-espace-de-tests.md` couvre chaque règle de la matrice et chaque branche conditionnelle de `style/`.
- [ ] Aucun test, harnais ou script n'est livré.
- [ ] `12-points-ouverts.md` liste chaque fait du § 2 que tu as corrigé.

## 7. Rapport final

Quand tu as terminé, réponds avec :

1. la liste des fichiers créés, avec le nombre de lignes de chacun ;
2. la couverture obtenue : éléments de la checklist traités sur le total, branches couvertes sur le total, règles de la matrice par statut, nombre de cas du catalogue ;
3. les 5 à 10 écarts majeurs entre la norme, la documentation et le code, chacun avec sa preuve ;
4. les faits du § 2 que tu as infirmés ;
5. les commandes lancées : compilations exploratoires, `pdftotext`, `pdftoppm`, `pandoc-citeproc`, avec leur durée et leur résultat ;
6. la sortie de `git status --porcelain`.
