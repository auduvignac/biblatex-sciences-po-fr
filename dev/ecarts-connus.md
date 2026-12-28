# Écarts connus du style

*Dernière mise à jour : 2026-12-28, 32 écarts, 3 cas à décider, 1 cas hors périmètre.*

Ce document explique les écarts connus que la CI signale (job `conformite` rouge tant qu'il en reste, décision T-11). Il est **tenu à jour par le testeur** : chaque fois qu'il ajoute une marque `\ECART` ou en retire une (protocole de `testfiles/README.md`), il met ce fichier à jour dans le même commit. En cas de désaccord, la suite de tests fait foi : `make check SCPO_VERBOSE=1` et le rapport `build/l3build/test/<test>.xetex.rapport` donnent l'état exact.

## Comment lire ce document

- Un **écart connu** est un cas de test dont le rendu attendu (écrit d'après `dev/decisions.md`, le guide 2026 ou la CSL) diffère du rendu produit par le style aujourd'hui. Il est marqué `\ECART{…}` dans le test, avec **tous** les points de `decisions.md` nécessaires pour qu'il passe (par exemple `\ECART{T-05, T-07}`). Le résumé de la CI compte les écarts par point : un même cas y figure sous chacun de ses points. Le `.tlg` enregistre aussi le rendu fautif de chaque écart (lignes `actuel:`, la colonne « Obtenu » de ce document) : si ce rendu change sans devenir conforme, le test échoue (« écart modifié »), même dans le job `non-regression`.
- Les **cas** (`seq03`, `seq10`…) renvoient au tableau des séquences de `dev/cartographie/04-locutions-latines.md` § 8. Ils sont rangés dans `testfiles/loc-ibid.lvt`, `loc-opcit.lvt`, `loc-contextes.lvt`, `loc-notes-chapitres.lvt`, `loc-notes-perpage.lvt`, `loc-notes-equation.lvt`, `loc-notes-numero.lvt` (`\footnotetext[n]`, `tabularx`), `cit-champs.lvt` (champs habituels : `date`, `editor`, `edition`), `cit-complete.lvt` (citation complète, avec et sans page, par type) et `loc-loccit.lvt` (chargé avec `loccittracker=context`) ; les options du style ont leurs fichiers : `loc-option-loccit.lvt` (`loccit=true`), `loc-option-idem.lvt` (`idem=true`), `loc-option-ibidpage-true.lvt`, `loc-option-ibidpage-false.lvt`, `loc-option-citepages-separate.lvt` et `loc-option-ibidtracker-context.lvt`. Les cas ajoutés depuis portent un nom descriptif (`opcit-article`, `loccit-livre`…).
- Un cas **hors périmètre** (`\HORSPERIMETRE{T-xx}`) décrit un usage que `decisions.md` exclut (point T-xx) : son rendu n'est pas comparé ni compté, mais toute erreur TeX le fait échouer (le document doit compiler).
- **Œuvres de test** (`testfiles/support/fixtures.bib`), décrites dans la forme de la bibliographie, qui est aussi celle de la citation complète en note (T-16) :

  | Clé | Œuvre |
  |---|---|
  | A | DUPONT, Jean. *Premier livre*. Paris : Seuil. 2001. 100 p. (`pagetotal = {100}`, T-30 ; de même B, `pagetotal = {318}`) |
  | A2 | DUPONT, Jean. *Second livre* (même auteur que A) |
  | AST | DUPONT, Jean. *Troisième livre au titre long*, titre court « *Troisième* » |
  | B | FITOUSSI, Jean-Paul. *Le débat interdit : monnaie, Europe, pauvreté* |
  | GSF1, GSF2 | MARTIN, Claire (`gender = sf`). *Premier essai*, *Second essai* |
  | ENG | SMITH, John. *English book* (`langid = english`) |
  | L | LECA, Jean. « Les 50 ans de la RFSP » (article) |
  | Q | SIBONY, Laura. « Les réseaux sociaux transforment-ils la guerre ? » (article) |
  | R | rapport de l'Insee sans auteur personne : *Démographie* |
  | R2 | rapport de l'Insee sans auteur personne ni nombre de pages : *Démographie de la France en 2020*, titre court *Démographie 2020* |
  | W | page web de la Présidence de la République : « Entrez dans la boutique » |
  | WX | page web de la Présidence de la République : « Entrez dans la (toute nouvelle) boutique de l'Élysée ! » |
  | SH | DUPONT, Jean. *Dictionnaire de la politique*. Paris : Seuil. 2004, sigle `shorthand = DPT` |
  | LEN | LÉNINE, Vladimir. *Que faire ?* Paris : Seuil. 1966. (titre en italique qui finit par « ? ») |
  | CH | MARTIN, Claire. « La démocratie en question » in Jean LECA (dir.). *Un livre collectif*. Paris : Seuil. 2010, p. 10‑20. (chapitre ; virgule devant les pages, T-28) |
  | WN | page web de la Présidence de la République, sans date : « Vive la boutique ! » |
  | AP | BERNARD, Anne. *Livre ancien*. Paris : Seuil. 1990. 250 p. (`pages = {250 p.}`, repli de T-30) |
  | ANO | *Livre anonyme*. Paris : Seuil. 1999. (livre sans auteur) |
  | CHI | BERNARD, Anne. « La partie du livre » in *Livre entier*. Paris : Seuil. 2012, p. 10‑20 (`@inbook`) |
  | SUP | BERNARD, Anne. « Une préface » in *Livre entier*. Paris : Seuil. 2012, p. 5‑9 (`@suppbook`) |
  | LC, LU | BERNARD, Anne. *Livre en collection* (2005, 119 p., collection) ; *Livre en ligne* (2006, 265 p., URL) |
  | ART, ARU | MARTIN, Claire. « Un article » ; « Un article en ligne » (avec URL). *Revue test* |
  | DIC, DICSA | entrées de dictionnaire (`@inreference`) : DURAND, Paul. « Démocratie » in Jean LECA (dir.) ; « Collection », sans auteur ni directeur |
  | TH | MOREAU, Lise. *Une controverse*. Thèse de doctorat, 489 p. |
  | THP | MOREAU, Lise. *Une autre controverse*. Thèse de doctorat, 512 p. (`pagetotal`, T-30 ; TH : `pages`) |
  | RA, RS | DURAND, Paul. *Rapport test*. Institut test. 2018. 134 p. ; *Rapport en collection* (2019, collection, 150 p.) |
  | LR, LP | BERNARD, Anne. *Livre à préface* (2008, `pagetotal = {VIII-204}`) ; *Livre au total saisi* (2009, `pagetotal = {204 p.}`) |
  | THR | MOREAU, Lise. *Une thèse à préface* (`pagetotal = {XII-300}`) |
  | CHN | MARTIN, Claire. « Un chapitre sans date » (chapitre sans année) |
  | ENS | ensemble (`@set`) de ENSA, *Tome premier* (2013, 210 p.), et ENSB, *Tome second* (2014, 220 p.) |
  | REL | BERNARD, Anne. « Une partie liée » (`@inbook`, `related = {A}`) |
  | RENV | DURAND, Paul. *Rapport approximatif* (2017, `pagetotal = {env. 100}`) |
  | LCR | BERNARD, Anne. *Livre à crochets* (2010, `pagetotal = {[8]-204}`) |
  | ENSI | ensemble de deux `@inbook` de BERNARD, Anne : « Partie un » (2015) et « Partie deux » (2016) |
  | RELS | BERNARD, Anne. « Une partie liée à un ensemble » (`@inbook`, 2018, `related = {ENS}`) |
  | THF | MOREAU, Lise. *Une thèse en feuillets* (2021, `pagetotal = {312~f.}`) |
  | LNP, LCF, LCO | BERNARD, Anne. *Livre sans pagination* (`non paginé`) ; *Livre à cahier final* (`204 [viii]`) ; *Livre en colonnes* (`env. 100`, `bookpagination = {column}`) |
  | WD à VD, PRD à ART2, DI1, DI2, DIA, AU2 à AU4, ED1, ED2, EDT, COL, STB à STW, SL à SLC, STP, OJP, WPL, LAL à LAM, LFR, LDI, LTL à LTF, LTQ, LENL, MVI à MMJ, exemples russes et italiens du mainteneur | champs habituels de biblatex (`cit-champs`, `cit-langue` et variantes, issues #58 et #61) : pages web, presse, livres dirigés, plusieurs auteurs, éditions, sous-titres, sans lieu ou sans éditeur |
  | RVN à RDO, RBI à RHV, RLI | MARTIN, Claire. Articles avec ou sans volume, numéro, date et pages (`cit-articles`, T-41, issue #66) ; RLI est un `@online` avec `journaltitle` |
  | TOM à TOE, TOC, TLI, TLC ; DOU, DOS, DOR, DOP, DOA, DAC, DPX, DRV, TCD, TCS, TCU, ENV | DUPUIS, Marc. Livres en plusieurs tomes (`cit-tomes`, T-42) ; livres et article avec DOI (`cit-doi`, `cit-doi-option`, `cit-doi-false`, T-43), issue #62 |
  | N | DURAND, Paul. *Réponse*, dont le champ `note` contient `\cite[12]{B}` (hors périmètre, T-23) |

- **Notation** : « A, B, A » veut dire trois notes successives citant A, puis B, puis A. La note examinée est la dernière. « A[45] » cite A avec la page 45. Les noms en majuscules (DUPONT) sont en petites capitales dans le PDF.

## Vue d'ensemble

| Cause | Ce qui ne va pas | Cas | Nombre |
|---|---|---|---|
| [T-05](#t-05--une-citation-dans-le-texte-compte-pour-les-notes) | une citation dans le texte n'est pas « déjà citée » pour les notes | seq15, 15b, 16 | 3 |
| [P-28, T-28, P-26](#p-28-t-28-p-26--articles-chapitres-entrées-de-dictionnaire) | forme d'un article, d'un chapitre, d'une entrée de dictionnaire | article-complet (T-19), chapitre-complet (T-28, T-19), chapitre-page et chapitre-sans-annee-page (T-28), dictionnaire-complet (P-26, T-28, T-19), dictionnaire-page (P-26, T-28), dictionnaire-sans-auteur-page (P-26) | 7 |
| [P-25](#p-25--types-hors-guide-inbook) | `@inbook` : forme standard de biblatex au lieu de celle d'un chapitre | ensemble-meme-auteur (P-25), liee-page et liee-ensemble-page (P-25, T-16), italien-inbook (P-25, T-28) | 4 |
| [T-06](#t-06--point-final-après-une-url-dans-le-texte) | point final après une URL dans le corps du texte | livre-url-texte | 1 |
| [T-04](#t-04--op-cit-dun-rapport-ou-dune-page-web-sans-auteur) | rapport ou page web sans auteur : pas de petites capitales | seq17-opcit, seq19, opcit-rapport-court, loccit-web, fin-note-titre-exclamation, rapport-complet-page | 6 |
| [T-18](#t-18--titre-qui-finit-par----ou---) | point absent après un titre entre guillemets qui finit par « ? » ou « ! » (issue #50) | opcit-titre-question, opcit-titre-exclamation (avec T-04) | 2 |
| [T-19](#t-19--plages-de-pages) | plage de pages : trait d'union simple, plage abrégée non développée | opcit-plage, opcit-plage-abregee, ibid-plage | 3 |
| [T-21](#t-21--page-après-un-sigle) | « DPT, p. 45 » au lieu de « DPT. p. 45 » | sigle-page, sigle-opcit, sigle-meme-page | 3 |
| [T-12](#t-12--textcite--le-nom-dans-lordre-naturel) | `\textcite` : « DUPONT, Jean¹ » au lieu de « Jean Dupont¹ » | seq23e | 1 |
| [T-01](#t-01--contenu-composé-plusieurs-fois) | *Ibid.* après une note libre, dans un contenu composé plusieurs fois (`beamer`, `amsmath`) | equation-note-libre | 1 |
| [T-07](#seq23--citations-dans-le-corps-du-texte-t-07) | *Ibid.* dans le corps du texte | seq23 | 1 |

La colonne « Nombre » compte les cas de la colonne « Cas », c'est-à-dire ceux qui relèvent surtout de cette cause ; un cas n'y figure qu'une fois. Le total par point, chaque cas étant compté sous chacun de ses points, est celui du résumé de la CI (par exemple, T-19 : 3 cas listés + article-complet, chapitre-complet et dictionnaire-complet = 6).

**Attention aux dépendances** : beaucoup de cas ne passeront qu'après **plusieurs** corrections. seq15b ne passera qu'avec T-05 **et** T-07, dictionnaire-complet qu'avec trois corrections. Le [tableau final](#ce-quil-faut-pour-que-chaque-cas-passe) indique, pour chaque cas, toutes les corrections nécessaires.

---

## Corrigés : T-16, T-22, T-30, T-06, T-08 (issue #54), P-03, P-19, P-20, P-21 (issue #52), P-35, T-13, T-14, T-15 (issue #46), T-17 

**Lot 2** (issue #54), 34 cas devenus conformes :
- **T-30** : `pagetotal` imprimé pour les livres et les thèses, `pages` brut en repli.
- **T-16** : les pilotes `book`, `report`, `thesis`, `article` et `incollection` impriment la page citée à la place du nombre de pages ou des pages de la partie (bibmacro `scpo:pages`) ; elle ne vaut que pour la dernière œuvre de la commande et n'apparaît jamais en bibliographie. Pour les autres types, `scpo:postnote` l'imprime toujours à la fin.
- **T-22** : en note, le style calcule la position d'*Ibid.* (`\scpo@checkibid`) au lieu de `\ifciteibid`.
- **Par contrecoup**, la ponctuation orpheline à la fin des pilotes a disparu : T-06 (sauf après une URL, voir [T-06](#t-06--point-final-après-une-url-dans-le-texte)) et P-24 (seq23b, 23c, 23i, 23k), P-44 (seq26), T-08 et T-25 (seq24, sigle-premiere-page).

**Après relecture de la PR #55** : *Ibid.* ne s'imprime que si la note précédente cite cette œuvre et aucune autre, `\citetitle` et `\citeauthor` compris (T-22 : ibid-apres-deux-cite, ibid-autre-citetitle…) ; page citée imprimée une seule fois avec un ensemble (ensemble-page) et avec `citepages=separate`, et laissée à l'œuvre citée quand l'entrée a une œuvre liée (liee-page) ; « Seuil. p. 45 » sans année (P-18, chapitre-sans-annee-page) ; « VIII-204 p. » (T-30, livre-pagetotal-romain, these-pagetotal-romain, rapport-pagetotal-env, these-pagetotal-feuillets). Puis : notes distinguées même avec un numéro explicite (`tabularx` avec `hyperref`, `\footnotetext[n]` : loc-notes-numero) ; page de `\citetitle[46]{A}` prise en compte (ibid-citetitle-avec-page, ibid-citetitle-sans-page) ; `\mancite` compte comme une autre œuvre (ibid-mancite-tete, ibid-mancite-milieu).

**P-03, P-20, P-21** (issue #52) : *Idem* et *Loc. cit.* sont désactivés par défaut, et *Op. cit.* s'imprime pour toute œuvre déjà citée, même après une autre œuvre du même auteur. Sont devenus conformes : seq08, seq09, seq14 (P-03), seq21 (P-20), seq11, seq25c, opcit-article et loccit-livre (P-21). Dans le style : options `idem` et `loccit` (T-10), qui règlent `idemtracker` et `loccittracker` ; bibmacro `cite` sans le test `\ifopcit` ; titre toujours imprimé dans `cite:loccit`. L'option `loccit=true` est vérifiée par `loc-option-loccit`, `idem=true` par `loc-option-idem` (forme à décider), un livre sans auteur par opcit-anonyme. Le titre d'une partie de livre (`@inbook`) ou d'une préface (`@suppbook`) est entre guillemets devant *Op. cit.* comme devant *Loc. cit.* (CSL note-french, l. 403-409 ; opcit-inbook, opcit-suppbook, option-loccit-inbook).

**P-19** (issue #52) : « *Ibid.* » seul si la page est celle de la citation précédente, « *Ibid.* p. 46. » sinon (seq03, ibid-page-suite, ibid-page-footfullcite, ibid-meme-plage). La page est répétée dès qu'une autre page a pu être lue entre-temps (ibid-apres-citetitle, ibid-apres-minipage), et une indication qui n'est pas une page ou une plage l'est toujours (T-33 : ibid-meme-chapitre, ibid-commentaire). Le style compare lui-même les pages, sans `loccittracker`. L'option `ibidpage` de `verbose-trad1` garde son sens : `ibidpage=false` répète toujours la page.

**T-16 révisée** (2026-12-23) : la citation complète en note reprend la forme de la bibliographie du guide (« Paris : Seuil. 2001. 100 p. »), et non la ponctuation du bloc `citation` de la CSL.


La forme d'*Op. cit.* et d'*Ibid.* suit la CSL : « DUPONT, Jean. *Premier livre*. *Op. cit.* p. 45. », « *Ibid.* p. 46. », avec une espace insécable dans « Op. cit. ». Sont devenus conformes : seq10, seq11b, seq12, seq13, seq22, seq25a (P-35, T-13, T-14) et seq04, seq04b, seq25b (T-15). Ces points ont aussi été retirés des marques des cas qui les cumulaient avec d'autres : leur rendu fautif restant ne relève plus que des autres points (sections suivantes).

Dans le style : le délimiteur `opcitdelim` (`\addperiod\space`) sépare les éléments des citations répétées, rapports et pages web compris ; un booléen `scpo@citelocution`, levé par *Ibid.* et *Op. cit.*, fait mettre une espace simple au lieu de `postnotedelim` devant la page (bibmacro `scpo:postnote`) .

**T-17** (relecture de la PR #49) : *Loc. cit.*, quand il est actif, est séparé du titre par un point, comme *Op. cit.* : « LECA, Jean. « Les 50 ans de la RFSP ». *Loc. cit.* » (loccit-article conforme ; loccit-web ne demande plus que T-04).

**Réserve** : après un titre entre guillemets qui finit par « ? » ou « ! », le point disparaît encore devant *Op. cit.* (voir [T-18](#t-18--titre-qui-finit-par----ou---), issue #50).

---

## T-05 — Une citation dans le texte compte pour les notes

**Règle** (`decisions.md`, lot 7) : « déjà cité » est commun au corps du texte et aux notes : une œuvre citée en entier dans le texte n'est pas répétée en entier dans la note qui suit, et inversement. Mais *Ibid.* ne renvoie qu'à la note précédente : on obtient donc *Op. cit.*

**Ce que fait le style** : le texte et les notes ont des mémoires **séparées** (réglage `context` des trackers). La note qui suit une citation dans le texte répète la citation complète.

| Cas | Séquence | Attendu | Obtenu |
|---|---|---|---|
| seq15 | `\cite{A}` dans le texte, puis `\footcite{A}` | (note) DUPONT, Jean. *Premier livre*. *Op. cit.* | (note) citation complète de A |
| seq15b | `\footcite{A}`, puis `\cite{A}` dans le texte | (texte) DUPONT, Jean. *Premier livre*. *Op. cit.* | (texte) citation complète de A |
| seq16 | `\fullcite{A}` dans le texte, puis `\footcite{A}` | (note) DUPONT, Jean. *Premier livre*. *Op. cit.* | (note) citation complète de A |

Le cas voisin **seq15c** (A en note, B dans le texte, A en note → « *Ibid.* ») est déjà conforme : il garantit que la correction ne cassera pas *Ibid.* entre deux notes.

**Où ça se joue** : les trackers. Il faut une mémoire « déjà cité » globale (`citetracker`, `opcittracker`) et un *Ibid.* limité aux notes.

**Pour que ces cas passent** : T-05 ; seq15b demande aussi T-07 (pas d'*Ibid.* dans le texte).

---

## P-28, T-28, P-26 — Articles, chapitres, entrées de dictionnaire

Forme de la citation complète, sans et avec page citée ; la page citée elle-même est bien placée (T-16).

| Cas | Attendu | Obtenu |
|---|---|---|
| chapitre-page | … in Jean LECA (dir.). … 2010, p. 15. | … in Jean LECA. … 2010, p. 15. |
| chapitre-sans-annee-page | … in Jean LECA (dir.). *Un livre collectif*. Paris : Seuil. p. 45. | … in Jean LECA. … Seuil. p. 45. |
| dictionnaire-page | … « Démocratie » in Jean LECA (dir.). … 2011, p. 25. | … *Démocratie* in Jean LECA. … 2011, p. 25. |
| dictionnaire-sans-auteur-page | « Collection » in *Encyclopédie des arts*. … | *Collection* in. *Encyclopédie des arts*. … |
| article-complet | MARTIN, Claire. « Un article ». *Revue test*. 2015, vol. 3 nº 1. p. 1‑5. | … *Revue test*. 2015, vol. 3 nº 1. p. 1-5. (trait d'union sécable) |
| chapitre-complet | MARTIN, Claire. « La démocratie en question » in Jean LECA (dir.). *Un livre collectif*. Paris : Seuil. 2010, p. 10‑20. | … in Jean LECA. … 2010. p. 10-20. |
| dictionnaire-complet | DURAND, Paul. « Démocratie » in Jean LECA (dir.). *Encyclopédie politique*. Paris : Seuil. 2011, p. 24‑26. | … *Démocratie* in Jean LECA. … 2011. p. 24-26. |

**Où ça se joue** : pilotes `article` et `incollection` de `sciencespo.bbx` ; `@inreference` n'a pas de pilote propre (repli de biblatex sur `incollection`), d'où l'italique du titre.

---

## P-25 — Types hors guide : `@inbook`

**Règle** (`decisions.md`, P-25) : un type que le guide ne montre pas prend la forme Sciences Po la plus proche, ici celle du chapitre.

| Cas | Attendu | Obtenu |
|---|---|---|
| liee-page | BERNARD, Anne. « Une partie liée » in *Livre entier*. Paris : Seuil. 2012, p. 45. DUPONT, Jean. … | BERNARD, Anne (2012). « Une partie liée ». In : *Livre entier*. Paris : Seuil, p. 40-50, p. 45. DUPONT, Jean. … (`@inbook` : forme standard de biblatex) |
| liee-ensemble-page | BERNARD, Anne. « Une partie liée à un ensemble » in *Livre entier*. Paris : Seuil. 2018, p. 45. BERNARD, Anne. *Tome premier*. … 210 p. ; … 220 p. | BERNARD, Anne (2018). « … ». In : *Livre entier*. Paris : Seuil, p. 40-50, p. 45. … (membres conformes) |
| ensemble-meme-auteur | BERNARD, Anne. « Partie un » in *Livre entier*. Paris : Seuil. 2015 ; BERNARD, Anne. « Partie deux » … 2016. | BERNARD, Anne (2015). « Partie un ». In : … ; BERNARD, Anne (2016). « Partie deux ». In : … |
| italien-inbook | ALIGHIERI, Dante. « Inferno » in Anna Maria CHIAVACCI LEONARDI (dir.). *La Divina Commedia*. Milano : Mondadori. 1991. | ALIGHIERI, Dante (1991). « Inferno ». In : *La Divina Commedia*. Sous la dir. d’Anna Maria CHIAVACCI LEONARDI. Milano : Mondadori. |

Ces cas gardent aussi une autre règle, déjà conforme : la page citée reste sur l'œuvre citée, et le nom d'un auteur répété dans un ensemble n'est jamais remplacé par un tiret.

---

## T-01 — Contenu composé plusieurs fois

**Règle** (`decisions.md`, T-01) : une note sans citation interrompt *Ibid.*

| Cas | Séquence | Attendu | Obtenu |
|---|---|---|---|
| equation-note-libre | A, puis dans un `align` : note libre, A | DUPONT, Jean. *Premier livre*. *Op. cit.* | *Ibid.* |

**Où cela se voit** : dans `beamer`, à partir de la deuxième étape d'une diapositive (`\pause`) ; la première étape est juste. LaTeX n'imprime pas le texte des notes placées dans un `align` : le test ne le lit que dans le `.log`, mais il reproduit la même cause.

**Où ça se joue** : LaTeX rétablit ses compteurs, donc le rang des notes, entre deux compositions, mais pas la mémoire des citations du style : le second passage se compare au premier.

---

## T-06 — Point final après une URL dans le texte

**Règle** (`decisions.md`, lot 7) : une citation dans le corps du texte n'a pas de point final ; la ponctuation appartient à la phrase.

| Cas | Citation | Attendu | Obtenu |
|---|---|---|---|
| livre-url-texte | `\cite{LU}` dans le texte | … 265 p. URL : https://example.org/livre [consulté le 4 mai 2023] | … [consulté le 4 mai 2023]. |

**Où ça se joue** : `\printonlineaccess` (`tex/sciencespo.bbx`) imprime lui-même le point après l'URL ou la date de consultation, au lieu de le laisser à la fin de l'entrée.

---

## T-04 — *Op. cit.* d'un rapport ou d'une page web sans auteur

**Règle** (`decisions.md`, lot 7) : comme pour un auteur, on reprend l'élément qui ouvre la citation complète (le sigle `shortinstitution` s'il existe), en petites capitales (P-16), puis le titre court et *Op. cit.*, séparés par des points (P-35).

| Cas | Séquence | Attendu | Obtenu |
|---|---|---|---|
| seq17-opcit | R, B, R (rapport) | INSEE. *Démographie*. *Op. cit.* | Insee. *Démographie*. *Op. cit.* |
| loccit-web | W[3], B, W[3] (page web, `loccittracker=context`) | PRÉSIDENCE DE LA RÉPUBLIQUE. « Entrez dans la boutique ». *Loc. cit.* | Présidence de la République. « Entrez dans la boutique ». *Loc. cit.* |
| opcit-rapport-court | R2, B, R2[12] (rapport, titre court, sans nombre de pages) | INSEE. *Démographie 2020*. *Op. cit.* p. 12. | Insee. *Démographie 2020*. *Op. cit.* p. 12. |
| seq19 | W, B, W (page web) | PRÉSIDENCE DE LA RÉPUBLIQUE. « Entrez dans la boutique ». *Op. cit.* | Présidence de la République. « Entrez dans la boutique ». *Op. cit.* |
| fin-note-titre-exclamation | WN (page web sans date : la note finit sur un titre terminé par « ! ») | PRÉSIDENCE DE LA RÉPUBLIQUE. « Vive la boutique ! ». | Présidence de la République. « Vive la boutique ! ». (le point final de T-18 est déjà là) |

La première citation complète d'un rapport a le même défaut (rapport-complet-page : « Insee. *Démographie de la France en 2020*. … 2021. p. 12. »).

Il reste un défaut : l'institution n'est pas en petites capitales. Les points entre les éléments sont corrigés (P-35). Le titre est déjà bien formé (italique pour le rapport, guillemets pour la page web).

**Où ça se joue** : les bibmacros `cite:report:prefix`, `cite:report:opcit` et leurs équivalents `online` dans `sciencespo.cbx`.

---

## T-18 — Titre qui finit par « ? » ou « ! »

**Règle** (`decisions.md`, T-18, issue #50) : après un titre **entre guillemets** qui finit par « ? » ou « ! », le point qui sépare les zones suit le guillemet fermant, comme dans le guide (p. 7 : « … boutique de l'Élysée ! ». 2018. »), en note, en bibliographie et en fin de note. Après un titre **en italique**, pas de point, même en fin de note : le signe en tient lieu (opcit-titre-italique, déjà conforme : « LÉNINE, Vladimir. *Que faire ? Op. cit.* p. 12. »).

| Cas | Séquence | Attendu | Obtenu |
|---|---|---|---|
| opcit-titre-question | Q, B, Q[50] (article) | SIBONY, Laura. « Les réseaux sociaux transforment-ils la guerre ? ». *Op. cit.* p. 50. | … guerre ? » *Op. cit.* p. 50. |
| opcit-titre-exclamation | WX, B, WX (page web sans auteur) | PRÉSIDENCE DE LA RÉPUBLIQUE. « Entrez dans la (toute nouvelle) boutique de l'Élysée ! ». *Op. cit.* | … l'Élysée ! » *Op. cit.* (et T-04) |

En fin de note, le point après le guillemet fermant est déjà imprimé (fin-note-titre-exclamation, rangé sous T-04 pour les petites capitales). Le défaut touche aussi *Loc. cit.*, la citation complète d'un article et la bibliographie d'un article (issue #50) ; ces cas ne sont pas encore testés.

**Où ça se joue** : le suivi de la ponctuation de biblatex supprime `\addperiod` de `opcitdelim` après « ? » ou « ! », même derrière le guillemet fermant (pistes dans l'issue #50) ; la fin d'entrée en bibliographie n'est pas testée.

---

## T-19 — Plages de pages

**Règle** (`decisions.md`, T-19) : trait d'union insécable (U+2011), comme les plages du guide (« p. 103‑110 ») et la locale CSL fr-FR ; plage abrégée développée, comme la CSL (`page-range-format="expanded"`).

| Cas | Séquence | Attendu | Obtenu |
|---|---|---|---|
| opcit-plage | A, B, A[45--47] | DUPONT, Jean. *Premier livre*. *Op. cit.* p. 45‑47. | … p. 45-47. (trait d'union simple) |
| opcit-plage-abregee | A, B, A[45-7] | DUPONT, Jean. *Premier livre*. *Op. cit.* p. 45‑47. | … p. 45-7. |
| ibid-plage | A, A[45-47] | *Ibid.* p. 45‑47. | *Ibid.* p. 45-47. |

**Où ça se joue** : `\bibrangedash` (`-` dans `french.lbx`) et la normalisation des plages de la postnote et du champ `pages` ; le développement des plages abrégées n'existe pas dans biblatex (à écrire, ou limite à documenter, T-19).

La forme d'une indication qui n'est pas une page (T-20 : « *Op. cit.* chap. 3. », « *Ibid.* chap. 3. ») est déjà conforme (opcit-chapitre, ibid-chapitre).

---

## T-21 — Page après un sigle

**Règle** (`decisions.md`, T-21) : la page après un sigle est précédée de « . », comme après *Ibid.* et *Op. cit.* À la même page, « DPT. p. 45. » est répété (T-25).

| Cas | Séquence | Attendu | Obtenu |
|---|---|---|---|
| sigle-page | SH, SH[45] | DPT. p. 45. | DPT, p. 45. |
| sigle-opcit | SH, B, SH[45] | DPT. p. 45. | DPT, p. 45. |
| sigle-meme-page | SH[45], SH[45] | DPT. p. 45. | DPT, p. 45. |

**Où ça se joue** : la bibmacro `cite:shorthand`, qui doit mettre « . » devant la page (par exemple en levant le booléen `scpo@citelocution`, avec un point visible).

---

## T-12 — `\textcite` : le nom dans l'ordre naturel

**Règle** (`decisions.md`, T-12) : `\textcite` imprime le nom de l'auteur dans la phrase, dans l'ordre naturel et sans petites capitales, suivi de l'appel de note ; la note contient la citation, comme avec `\footcite`.

| Cas | Source | Attendu | Obtenu |
|---|---|---|---|
| seq23e | `x \textcite{A2}` | texte : « Jean Dupont¹ » ; note 1 : DUPONT, Jean. *Second livre*. Paris : Seuil. 2002. | texte : « DUPONT, Jean¹ » (suivi d'une espace) ; note 1 conforme |

La note est déjà conforme ; seul le nom dans la phrase est en cause.

**Où ça se joue** : `sciencespo.cbx` ne définit pas `\textcite`, hérité tel quel de `verbose-trad1`. Le nom y prend le format de la bibliographie (nom inversé, petites capitales).

---

## seq23 — Citations dans le corps du texte (T-07)

Huit `\cite` successifs **dans le texte** : A, A, A2, B, A, A[45], B, A[45]. Seules les citations 2 et 6 restent fautives : *Ibid.* ne doit pas s'imprimer dans le texte (T-07).

| # | Citation | Attendu | Obtenu |
|---|---|---|---|
| 2 | A | DUPONT, Jean. *Premier livre*. *Op. cit.* | *Ibid.* |
| 6 | A[45] | DUPONT, Jean. *Premier livre*. *Op. cit.* p. 45 | *Ibid.* p. 45 |

---

## Ce qu'il faut pour que chaque cas passe

| Cas | Corrections nécessaires |
|---|---|
| article-complet | T-19 |
| chapitre-page, chapitre-sans-annee-page | T-28 (« (dir.) ») |
| ensemble-meme-auteur | P-25 |
| italien-inbook | P-25 + T-28 |
| liee-page, liee-ensemble-page | P-25 + T-16 |
| livre-url-texte | T-06 |
| equation-note-libre | T-01 |
| chapitre-complet | T-28 + T-19 |
| dictionnaire-page | P-26 + T-28 |
| dictionnaire-complet | P-26 + T-28 + T-19 |
| dictionnaire-sans-auteur-page | P-26 |
| sigle-page, sigle-opcit, sigle-meme-page | T-21 |
| seq23e | T-12 |
| seq17-opcit, seq19, opcit-rapport-court, loccit-web, fin-note-titre-exclamation, rapport-complet-page | T-04 (avec P-16) |
| opcit-titre-question | T-18 |
| opcit-titre-exclamation | T-18 + T-04 (avec P-16) |
| opcit-plage, opcit-plage-abregee, ibid-plage | T-19 |
| seq15, 16 | T-05 |
| seq15b | T-05 + T-07 |
| seq23 | T-07 |

**Ordre suggéré pour le styliste** :
1. La forme des chapitres (T-28) et des entrées de dictionnaire (P-26), avec les plages (T-19, y compris article-complet) : 10 cas passent ; `@inbook` (P-25, avec T-16) : 3 cas de plus.
2. T-04, T-21, T-12, T-18 (issue #50) : des corrections ciblées, 12 cas ; T-06 après une URL, 1 cas.
3. T-05, T-07 : la logique texte/notes, la plus délicate (réglage des trackers), 4 cas.

L'option `loccit` (T-10) est testée par `loc-option-loccit`, et le réglage natif `loccittracker=context` par `loc-loccit`.

## Cas hors périmètre

| Cas | Point | Ce qui est vérifié |
|---|---|---|
| imbrique | T-23 | B, puis `\footcite[45]{N}`, où le champ `note` de N contient `\cite[12]{B}` : le document compile sans erreur. Rendu actuel, non garanti : « DURAND, Paul. *Réponse*. Paris : Seuil. 2003. Voir *Ibid.* p. 12., p. 45. » |

## Cas à décider

| Cas | Question | Rendu actuel |
|---|---|---|
| option-idem | avec `idem=true`, « *Idem*, *Premier livre*. » ou « *Idem*. *Premier livre*. *Op. cit.* » ? | *Idem*, *Premier livre*. |
| option-idem-feminin | même question | *Eadem*, *Premier essai*. |

Un cas marqué `\ADECIDER` attend une décision du mainteneur ; il n'est ni comparé ni compté parmi les écarts. Les cinq cas venus des relectures de la PR #49 ont été tranchés le 2026-12-23 (T-19 à T-23) : opcit-plage, opcit-chapitre, sigle-page et ibid-multicite sont devenus des cas comparés ; le cas imbrique (citation placée dans un champ de l'entrée citée) est hors périmètre (T-23) et vérifie seulement que le document compile.
