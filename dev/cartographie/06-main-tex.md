# 06 — Le document de démonstration `main.tex`

**Résumé.**
- `main.tex` (1 154 l.) est un mode d'emploi compilé avec XeLaTeX. Il présente 32 fiches d'exemples (25 `\bookexample`, 7 `\onlineexample`) construites par des commandes pédagogiques.
- Il crée **253 `refsection`** et une section globale (0). C'est ce qui rend Biber lent : 227 s observées.
- Plusieurs affirmations du texte sont contredites par le code ou par l'observation :
  - les valeurs par défaut des trackers ;
  - le rôle de `pagetracker` ;
  - *Id.*/*Ead.* ;
  - l'affichage de `discipline` ;
  - les instructions d'installation, qui oublient `sciencespo-common.def` ;
  - « `make pdf` lance docker ».
- Le texte cite le guide **non daté** (l. 260), pas l'édition 2026.

## 1. Préambule et options

| Lignes | Contenu | Preuve |
|---|---|---|
| 1-18 | `article` ; `babel[french]`, `csquotes`, `fontspec` (XeLaTeX obligatoire), `geometry`, `amsmath`, `booktabs`, `xparse`, `hyperref` | `[code]` |
| 29-39 | `biblatex` : `style=sciencespo`, `backend=biber`, `hyperref=true`, **`loccittracker=true`** (commentaire « désactivé par défaut en pratique »), **`pagetracker=true`** (« Active ibid./op. cit. »), `doi=false`, `url=true`, `urldate=long`, `autolang=other` (« Maintient les locutions latines ») | `[code]` |
| 42-47 | `\addbibresource{bibliographies/<fichier>.bib}` ×6 (chemins relatifs au dossier courant) | `[code]` |
| 249-252 | titre, auteur, `tocdepth=3` | `[code]` |

## 2. Commandes pédagogiques

| Commande | Lignes | Mécanisme | Utilisations | Effet sur les trackers |
|---|---|---|---|---|
| `\footciteexample[pré][post]{clé}` | 55-59 | `\footnote{\fullcite…}` | **0** (définie, jamais utilisée) | — |
| `\footciteexamplelocal[pré][post]{clé}` | 63-69 | `refsection` → `\footnote{\fullcite…}` | 3 par `\citetests`, 2 par `\onlineexample` | met à jour les trackers de la section locale. **Après** la `refsection`, la mémoire *Ibid.* globale reste celle de la section locale (`04` § 3, `[observé]` S30) |
| `\threemodesections{a}{b}{c}` | 72-79 | trois `\subparagraph` | `\citetests`, `\locutiontests` | — |
| `\bibexamplecommand{code}{rendu}` | 82-87 | environnement `bibexample` | `\citetests` | — |
| `bibexample` | 242-244 | `refsection` + `\small` | partout | isole les citations |
| `\locutiontests{A}{B}` | 90-151 | `\cite` **dans le corps du texte**, section globale, `\citereset` avant chaque scénario (l. 105, 111, 119, 123, 128, 136, 140, 145) | 25 (via `\bookexample`) | `context`/`constrict` dans le texte : *Ibid.*, *Op. cit.* et *Loc. cit.* apparaissent `[observé]` |
| `\onlineibidopcittests{A}{B}` | 154-167 | idem, sans *Loc. cit.* | 7 | idem |
| `\bookexample{structure}|verbatim|{A}{B}` | 170-179 | structure + source affichée (`\scantokens`) + `\citetests{A}` + `\locutiontests{A}{B}` | 25 | — |
| `\onlineexample{…}` | 182-208 | `\fullcite` ×2 (`bibexample`) + `\footciteexamplelocal` ×2 + `\onlineibidopcittests` | 7 | — |
| `\citetests{A}` | 211-238 | `\fullcite` ×3, `\cite` ×3 (chacun dans un `bibexample`), `\footciteexamplelocal` ×3 | 25 | — |

Les postnotes de démonstration sont écrites `p.45`, sans espace et avec le préfixe. Elles sont imprimées telles quelles : « 168 p. p.45 », « *Ibid.*, p.45 » `[observé]` (copie compilée). Elles ne passent pas par `\mkpageprefix`, car « p.45 » n'est pas numérique.

## 3. Structure et clés citées

| § | Lignes | Titre | Contenu / clés |
|---|---|---|---|
| 1 | 258-266 | Pourquoi un style sciencespo ? | affirmations A1-A4 (§ 5) ; note l. 260 → guide non daté |
| 2 | 268-277 | Règles générales | rappel du mémo |
| 3 | 279-308 | Installer et charger | A5-A9 |
| 4.1 | 312-319 | Commandes principales | liste (verbatim) |
| 4.2 | 321-322 | Gestion automatique des répétitions | A10 |
| 4.3 | 324-333 | Exemple complet de notes | **seuls `\footcite` réels de la section 0** : `Fitoussi:1995` [15] ×2, [150], `Leca:2001` [5], `Fitoussi:1995` [300], `Vernant:2000` [Voir aussi][65] ; libellé l. 326-327 `\footcite[][15]` alors que le code est `\footcite[15]` |
| 5 | 335-355 | Champs spécifiques (tableau) | A11-A17 |
| 6.1 | 360-461 | Principes, typologie, locutions | A18-A24 ; tableau des locutions l. 423-461 |
| 6.2 | 465-628 | Livres | `Boursin:1991`, `Castanet:2023`, `Fitoussi:1995`, `Benjamin:2018`, `Lazar:1991`, `Hermet:2000`, `Pilkington:1998`, `Vernant:2000` (2ᵉ clé : `Fitoussi:1995` ou `Boursin:1991`) |
| 6.3 | 631-753 | Rapports | `Insee:2020`, `UNEP:2024:AdaptationGap`, `EC:2022:AAR`, `Claeys:2005:PolicyMix`, `Legacy:Report:Example` |
| 6.4 | 755-835 | Chapitres | `Hassenteufel:1993`, `Blancheton:2017:Crises`, `Blancheton:2017:Crises:Online` |
| 6.5 | 837-947 | Articles | `Leca:2001`, `Simeant:1993`, `Rinde:Rokkan:1959`, `Rinde:Rokkan:1959:Online`, `Sibony2015:RDN`, `IHEMI:2025:LIREC75` |
| 6.6 | 949-963 | Presse | `Lechner:2014:Eotone` |
| 6.7 | 965-1008 | Thèses | `Brice:2004`, `Delanoue:2018` |
| 6.8 | 1010-1040 | Pages web | `Mondon:2023:IA`, `PresidenceRepublique:2018:BoutiqueElysee` |
| 6.9 | 1042-1075 | Vidéos | `Has:2016:Zotero`, `SciencesPo:2017` |
| 6.10 | 1077-1113 | Podcasts | `Levy:2023:IAPodcast`, `FranceCulture:2023:Holodomor` |
| 6.11 | 1115-1131 | Statistiques | `GlobalWebIndex:2020` |
| 7 | 1133-1146 | Compilation | A25-A27 |
| — | 1148-1152 | `\newpage` ; `\ifdefined\demobib \nocite{*}\fi` (1149-1151) ; `\printbibliography[heading=bibintoc, title=Bibliographie]` | |

Entrées **jamais citées** hors mode démo : `RindeRokkan:1959` (`online.bib:56`), `MemoireDesHommes:2013` (`online.bib:68`), `Jaeggi:2003` (`films.bib:1`) `[observé]` (`grep -c Jaeggi main.bbl` = 0).

**Mode `\demobib`.** `scripts/pdf-demo.sh:36` écrit `\def\demobib{1}\input{main.tex}`. La seule différence est `\nocite{*}` dans la section globale : la bibliographie finale contient alors les 35 entrées citables (les deux `@xdata` ne sont pas imprimées) `[déduit]`. Durée et nombre de passes : `08` § 4.

Les blocs `verbatim` de `\bookexample` (l. 499-509, etc.) reproduisent les entrées des `.bib` **à la main**. Toute divergence entre cette copie et le `.bib` n'est pas détectée. Exemple : `Blancheton:2017:Crises` est présentée en entrée autonome (l. 802-813), alors que le `.bib` utilise `xdata` (`livres.bib:106-121`).

## 4. Nombre de sections

Il y a 25 × 9 `refsection` (`\citetests`) + 7 × 4 (`\onlineexample`) = **253** `refsection`. Le `.bbl` en compte 254 (508 lignes `refsection`, section 0 comprise) `[observé]`. Biber a mis 227 s sur la copie de `main.tex` (horodatage `[227436]` du `.blg`) `[observé]`.

## 5. Affirmations du texte confrontées à l'implémentation

| ID | Affirmation (l.) | Code (fichier:l.) | Verdict | Preuve |
|---|---|---|---|---|
| A1 | « `sciencespo.cbx` : gestion des citations en notes (ibid./op. cit., ajout du `shorttitle`) » (262) | `cbx:150-161` (titre court avant *Op. cit.*) ; aiguillage hérité `vt1:103-125` | conforme sur le fond ; ibid. est hérité | `[code]` |
| A2 | « `sciencespo.bbx` : … (noms en majuscules, …) » (263) | aucune mise en majuscules dans `style/` ; petites capitales de `french.lbx:62-63` | **faux** (petites capitales héritées, pas de majuscules) | `[observé]` rendu image |
| A3 | « `biblatex-dm.cfg` : … mois textuel, plateforme vidéo, discipline » (264) | `cfg:5, 12, 21` | déclarés ; `discipline` jamais imprimé | `[observé]` |
| A4 | « couvrent tous les exemples du mémo : livres, rapports, … sites web » (266) | 7 drivers | vrai pour le mémo **non daté** ; faux pour le guide 2026 (cartes, dictionnaires, brevets, IA, citations secondaires, voir `10`) | `[code]` |
| A5 | Installation : copier `cbx`, `bbx`, `biblatex-dm.cfg` dans `$TEXMFHOME` (283-285) | `bbx:5`, `cbx:5` : `\input{sciencespo-common.def}` | **incomplet** : le `.def` manque, d'où une erreur « File not found » à la compilation. `docker-compose.yml:41` le monte, lui. | `[déduit]` |
| A6 | Options de chargement recommandées (291-300) | `main.tex:29-39` | divergence : l'exemple n'a pas `loccittracker=true`, que `main.tex` utilise | `[code]` |
| A7 | « `pagetracker` active ibid./op. cit. en bas de page » (304) ; commentaire l. 34 | `verbose-trad1` n'utilise pas le page tracker | **faux** | `[code]` + `[observé]` S07 |
| A8 | « `autolang=other` conserve les locutions latines » (305) ; commentaire l. 38 | `autolang` n'agit que sur les entrées avec `langid` ; les formes abrégées restent françaises de toute façon | **sans fondement** | `[observé]` S22, `loc2` E |
| A9 | « `doi=false` et `url=true` reflètent le mémo (URLs seulement pour les ressources en ligne) » (306) | les drivers du style testent `\iffieldundef{url}` sans le toggle `bbx:url` (`standard.bbx:5, 13`) | `url=true` n'est pas « seulement en ligne » : les URL de `book`, `article`, `report`… sont imprimées. Effet de `url=false` sur les drivers du style **inconnu** (probablement nul) | `[observé]` (URL de livres) ; `[déduit]` |
| A10 | « répétition immédiate → ibid. ; non immédiate → op. cit. ; numéros de pages mis à jour automatiquement » (322) | `vt1:103-125` | **incomplet** : *Idem* et *Loc. cit.* existent ; *Op. cit.* est supprimé après une autre œuvre du même auteur | `[observé]` S18, `loc2` G |
| A11 | `shorttitle` « Affiché avant op. cit. » (343) | `cbx:150-161` | conforme ; sans `shorttitle`, c'est `labeltitle` (titre complet) qui est affiché | `[observé]` |
| A12 | `shortinstitution` « Acronyme prioritaire lorsque l'auteur est absent » (344) | `bbx:500-502` (`report`), `bbx:390-392` (`article`) | conforme | `[observé]` |
| A13 | `editortype` → « dir. » (347) | `bbx:97-100` | conforme pour `incollection` seulement | `[observé]` |
| A14 | « Discipline affichée après le type de thèse » (348) | aucun `\printfield{discipline}` | **faux** | `[observé]` `Brice:2004` |
| A15 | `medium`, `extent` (349) | `bbx:470, 475` | conforme | `[observé]` |
| A16 | Dates « affichées entre crochets » (351) | `bbx:187-195` | seule la consultation est entre crochets | `[observé]` |
| A17 | Description des `entrysubtype` (352) | `bbx:236-315` | conforme | `[observé]` |
| A18 | Encapsulation en `refsection` → « rendu stable … indépendamment du contexte » (364-369) | `biblatex.sty:1086-1089` (reset au début seulement) | **partiellement faux** : *Ibid.* traverse la fin d'une `refsection` | `[observé]` S30 |
| A19 | *Ibid.* : « deux citations consécutives renvoient à la même œuvre » (411-413) | `vt1:109` + constrict | conforme (nuance : citation isolée, notes consécutives) | `[observé]` |
| A20 | *Id.*/*Ead.* : « désignent le même auteur que la référence précédente, lorsqu'il s'agit d'une œuvre différente » (414-415) | `vt1:111` + `lbx:442-449` | **faux** dans la forme (*Idem* en toutes lettres) et dans la condition (seulement au retour sur une œuvre déjà citée) | `[observé]` `04` § 4.2 |
| A21 | Tableau : *Ibid.* « Activée par défaut (`ibidtracker=true`) » (432-436) | `vt1:95` : `constrict` | **valeur fausse** | `[observé]` `\meaning` |
| A22 | Tableau : *Id.*/*Ead.* « Activée par défaut (`idemtracker=true`) » (439-443) | `vt1:96` : `constrict` | **valeur fausse** | `[observé]` |
| A23 | Tableau : *Op. cit.* « (`opcittracker=true`) » (446-450) | `vt1:96` : `context` | **valeur fausse** | `[observé]` |
| A24 | Tableau : *Loc. cit.* « Désactivée par défaut. Nécessite `loccittracker=true` » (453-458) ; commentaire l. 33 | `vt1:96` : `context` | **faux** : actif par défaut | `[observé]` `opt_default` |
| A25 | « `latexmk -pdf -xelatex main.tex` … nettoie automatiquement et produit `build/main.pdf` » (1137-1139) | `latexmkrc:14-15` (lu automatiquement) ; aucun `TEXINPUTS` | sans `TEXINPUTS` ni installation, `sciencespo.bbx` est introuvable ; pas de nettoyage automatique | `[déduit]` |
| A26 | « `make pdf` % lance docker compose run latex » (1143) | `Makefile:29-41` | **faux** : local par défaut ; Docker seulement avec `USE_DOCKER=1` | `[code]` |
| A27 | « `make clean` % nettoie via `latexmk -C` » (1144) | `Makefile:52-59` | conforme, mais supprime aussi `main.pdf` (versionné) | `[code]` |
| A28 | Rapports : « si `type` est absent et `number` est renseigné, … « Rapport nº … » » (659) | `bbx:507-510` | conforme | `[observé]` |
| A29 | Rapports : `pagetotal` pour le total, `pages` pour une plage (660) | `bbx:87-93, 531-533` | conforme | `[observé]` |
| A30 | Rapport sans sigle : `shortinstitution` = `institution` (690) | `bbx:500-502, 514-524` | conforme au code, mais l'institution est **répétée** dans l'entrée | `[observé]` UNEP |
| A31 | `\footciteexample` « utile pour tester ibid./op. cit. » (53-54) | `\fullcite` imprime toujours la forme complète | trompeur (et commande inutilisée) | `[code]` |
| A32 | Référence normative : note l. 260 → `documentation/citer-sources-rediger-bibliographie-fr.pdf` | — | édition non datée (2020), pas 2026 | `[code]` |

## Sources consultées

- `main.tex:1-1154` (lecture intégrale) ; `grep -n "\\section\|\\subsection\|\\subsubsection"`, `grep -n "^|{"`, `grep -c "\\footciteexample"`.
- Copie compilée de `main.tex` (et de `demo.tex`) dans le répertoire temporaire : `main.p4.txt` (`pdftotext -layout`), `main.bbl`, `main.blg`.
- `style/*` ; `/usr/share/texlive/texmf-dist/tex/latex/biblatex/cbx/verbose-trad1.cbx:95-125` ; `Makefile`, `latexmkrc`, `docker-compose.yml`.
