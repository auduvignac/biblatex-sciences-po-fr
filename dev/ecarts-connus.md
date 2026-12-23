# Écarts connus du style

*Dernière mise à jour : 2026-12-23, 46 écarts, 1 cas hors périmètre.*

Ce document explique les écarts connus que la CI signale (job `conformite` rouge tant qu'il en reste, décision T-11). Il est **tenu à jour par le testeur** : chaque fois qu'il ajoute une marque `\ECART` ou en retire une (protocole de `testfiles/README.md`), il met ce fichier à jour dans le même commit. En cas de désaccord, la suite de tests fait foi : `make check SCPO_VERBOSE=1` et le rapport `build/l3build/test/<test>.xetex.rapport` donnent l'état exact.

## Comment lire ce document

- Un **écart connu** est un cas de test dont le rendu attendu (écrit d'après `dev/decisions.md`, le guide 2026 ou la CSL) diffère du rendu produit par le style aujourd'hui. Il est marqué `\ECART{…}` dans le test, avec **tous** les points de `decisions.md` nécessaires pour qu'il passe (par exemple `\ECART{T-05, T-07}`). Le résumé de la CI compte les écarts par point : un même cas y figure sous chacun de ses points. Le `.tlg` enregistre aussi le rendu fautif de chaque écart (lignes `actuel:`, la colonne « Obtenu » de ce document) : si ce rendu change sans devenir conforme, le test échoue (« écart modifié »), même dans le job `non-regression`.
- Les **cas** (`seq03`, `seq10`…) renvoient au tableau des séquences de `dev/cartographie/04-locutions-latines.md` § 8. Ils sont rangés dans `testfiles/loc-ibid.lvt`, `loc-opcit.lvt`, `loc-contextes.lvt` et `loc-loccit.lvt` (chargé avec `loccittracker=context`). Les cas ajoutés depuis portent un nom descriptif (`opcit-article`, `loccit-livre`…).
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
  | N | DURAND, Paul. *Réponse*, dont le champ `note` contient `\cite[12]{B}` (hors périmètre, T-23) |

- **Notation** : « A, B, A » veut dire trois notes successives citant A, puis B, puis A. La note examinée est la dernière. « A[45] » cite A avec la page 45. Les noms en majuscules (DUPONT) sont en petites capitales dans le PDF.

## Vue d'ensemble

| Cause | Ce qui ne va pas | Cas | Nombre |
|---|---|---|---|
| [P-03](#p-03--idem-doit-être-désactivé-par-défaut) | *Idem* / *Eadem* imprimé au lieu d'*Op. cit.* | seq08, 09, 14 (seq08 et 09 avec P-20) | 3 |
| [T-05](#t-05--une-citation-dans-le-texte-compte-pour-les-notes) | une citation dans le texte n'est pas « déjà citée » pour les notes | seq15, 15b, 16 | 3 |
| [P-19](#p-19--forme-dibid) | *Ibid.* : page répétée inutilement | seq03 | 1 |
| [T-16](#t-16--citation-complète--la-forme-du-guide) | citation complète avec page : « 2001., p. 45 » au lieu de « 2001. p. 45 » ; page d'un rapport ou d'un chapitre | seq06fp, 06p, 23f, 23ip, 23j (avec T-30), rapport-complet-page (avec T-04, P-16), chapitre-page (avec T-28) | 7 |
| [T-30](#t-30--nombre-de-pages-dun-livre) | nombre de pages d'un livre (`pagetotal`) non imprimé | seq06a, 06f, 23i, 23k (ces deux-là avec T-06), 26 (avec P-44), multicite-second | 6 |
| [P-21](#p-21--loc-cit-doit-être-désactivé-par-défaut) | *Loc. cit.* imprimé au lieu d'« *Op. cit.* p. 45 » ; réactivé, sans le titre d'un livre | seq11, 25c, opcit-article, loccit-livre | 4 |
| [T-04](#t-04--op-cit-dun-rapport-ou-dune-page-web-sans-auteur) | rapport ou page web sans auteur : pas de petites capitales | seq17-opcit, seq19, opcit-rapport-court, loccit-web, fin-note-titre-exclamation | 5 |
| [T-18](#t-18--titre-qui-finit-par----ou---) | point absent après un titre entre guillemets qui finit par « ? » ou « ! » (issue #50) | opcit-titre-question, opcit-titre-exclamation (avec T-04) | 2 |
| [T-19](#t-19--plages-de-pages) | plage de pages : trait d'union simple, plage abrégée non développée | opcit-plage, opcit-plage-abregee, ibid-plage | 3 |
| [T-08, T-21, T-25](#t-08-t-21-t-25--sigles) | sigle : « 2004. (ci-après DPT) », « DPT, p. 45 » au lieu de « DPT. p. 45 », page mal placée en première citation | seq24, sigle-page, sigle-opcit, sigle-meme-page, sigle-premiere-page | 5 |
| [T-22](#t-22--ibid-selon-la-position-de-la-csl) | *Ibid.* absent en tête d'une citation multiple, présent après une citation avec page | ibid-multicite (avec T-30), ibid-apres-page | 2 |
| [P-20](#p-20--op-cit-toujours-imprimé) | *Op. cit.* omis après une autre œuvre du même auteur | seq21 | 1 |
| [P-24, T-06](#p-24-t-06--pas-de-point-final-dans-le-corps-du-texte) | citations dans le texte (`\fullcite`, `\parencite`) : point final et espace en trop | seq23b, 23c | 2 |
| [T-12](#t-12--textcite--le-nom-dans-lordre-naturel) | `\textcite` : « DUPONT, Jean¹ » au lieu de « Jean Dupont¹ » | seq23e | 1 |
| [T-06, T-07…](#seq23--citations-dans-le-corps-du-texte-t-06-t-07) | citations dans le texte : *Ibid.*, *Loc. cit.*, point final | seq23 | 1 |

La colonne « Nombre » compte les cas de la colonne « Cas », c'est-à-dire ceux qui relèvent surtout de cette cause ; un cas n'y figure qu'une fois. Le total par point, chaque cas étant compté sous chacun de ses points, est celui du résumé de la CI (par exemple, T-30 : 6 cas listés + seq23j, seq23 et ibid-multicite = 9 ; P-20 : seq21 + seq08, seq09 et seq23 = 4).

**Attention aux dépendances** : beaucoup de cas ne passeront qu'après **plusieurs** corrections. seq15b ne passera qu'avec T-05 **et** T-07, seq23 qu'avec cinq corrections. Le [tableau final](#ce-quil-faut-pour-que-chaque-cas-passe) indique, pour chaque cas, toutes les corrections nécessaires.

---

## Corrigés : P-35, T-13, T-14, T-15 (issue #46), T-17 ; forme de T-16

**T-16 révisée** (2026-12-23) : la citation complète en note reprend la forme de la bibliographie du guide (« Paris : Seuil. 2001. 100 p. »), et non plus la ponctuation du bloc `citation` de la CSL (« Paris : Seuil, 2001. 100 p »). Le style l'imprimait déjà : seq06, seq07, seq23d, seq23g et seq23h sont devenus conformes ; seq23b, 23c, 23e et seq24 ne relèvent plus de T-16. Il reste à T-16 la page citée (section T-16).

**T-30** (2026-12-23) : le nombre de pages d'un livre se saisit dans `pagetotal`. Les fixtures A et B sont passées de `pages = {100 p.}` à `pagetotal = {100}` ; le style n'imprime pas encore `pagetotal` pour `@book` (section T-30). Effet de bord : le « ; » qui disparaissait après « 318 p. » (seq23k, multicite-second) venait du point de la saisie brute, il réapparaît.


La forme d'*Op. cit.* et d'*Ibid.* suit la CSL : « DUPONT, Jean. *Premier livre*. *Op. cit.* p. 45. », « *Ibid.* p. 46. », avec une espace insécable dans « Op. cit. ». Sont devenus conformes : seq10, seq11b, seq12, seq13, seq22, seq25a (P-35, T-13, T-14) et seq04, seq04b, seq25b (T-15). Ces points ont aussi été retirés des marques des cas qui les cumulaient avec d'autres : leur rendu fautif restant ne relève plus que des autres points (sections suivantes).

Dans le style : le délimiteur `opcitdelim` (`\addperiod\space`) sépare les éléments des citations répétées, rapports et pages web compris ; un booléen `scpo@citelocution`, levé par *Ibid.* et *Op. cit.*, fait mettre une espace simple au lieu de `postnotedelim` devant la page (bibmacro `scpo:postnote`) ; la citation complète avec page (T-16) n'est pas touchée.

**T-17** (relecture de la PR #49) : *Loc. cit.*, quand il est actif, est séparé du titre par un point, comme *Op. cit.* : « LECA, Jean. « Les 50 ans de la RFSP ». *Loc. cit.* » (loccit-article conforme ; loccit-web ne demande plus que T-04).

**Réserve** : après un titre entre guillemets qui finit par « ? » ou « ! », le point disparaît encore devant *Op. cit.* (voir [T-18](#t-18--titre-qui-finit-par----ou---), issue #50).

---

## P-03 — *Idem* doit être désactivé par défaut

**Règle** (`decisions.md`, lot 2) : *Idem* est désactivé par défaut ; le rendu est celui de Zotero, *Op. cit.* Une option du style (`idem=true`, T-10) le réactivera.

**Ce que fait le style** : *Idem* est actif (hérité de `verbose-trad1`). Quand on revient à une œuvre après une autre œuvre **du même auteur**, il imprime « *Idem* » (ou « *Eadem* » si `gender = sf`) au lieu du nom.

| Cas | Séquence | Attendu | Obtenu |
|---|---|---|---|
| seq08 | A, A2, A | DUPONT, Jean. *Premier livre*. *Op. cit.* | *Idem*, *Premier livre*. |
| seq09 | GSF1, GSF2, GSF1 | MARTIN, Claire. *Premier essai*. *Op. cit.* | *Eadem*, *Premier essai*. |
| seq14 | une note citant A et B, puis B | FITOUSSI, Jean-Paul. *Le débat interdit : monnaie, Europe, pauvreté*. *Op. cit.* | *Idem*, *Le débat interdit : monnaie, Europe, pauvreté*. |

seq14 montre un défaut supplémentaire de l'*Idem* actuel : il désigne ici **la même œuvre** que la note précédente (B), ce qui n'a pas de sens. Dans seq14, le titre complet est attendu, car B n'a pas de titre court.

**Où ça se joue** : le réglage `idemtracker`, que `verbose-trad1` met à `constrict` ; il faut `false` par défaut, puis l'option `idem` (T-10).

**Pour que ces cas passent** : seq14 demande P-03 seul ; seq08 et seq09 demandent P-03 **et** P-20. Dans ces deux cas, une autre œuvre du même auteur (A2, GSF2) est citée entre-temps : une fois *Idem* désactivé, le style imprime le nom et le titre sans *Op. cit.* (simulé avec `idemtracker=false` lors de la relecture de la PR #49). La forme d'*Op. cit.* qu'ils attendent est déjà conforme (seq10).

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

## P-19 — Forme d'*Ibid.*

**Règle** (`decisions.md`, lot 2) : « *Ibid.* » seul si c'est la même page. Avec une autre page : « *Ibid.* p. 46 », sans virgule (T-15, corrigé).

| Cas | Séquence | Attendu | Obtenu | Problème |
|---|---|---|---|---|
| seq03 | A[45], A[45] | *Ibid.* | *Ibid.* p. 45. | la page est répétée alors qu'elle n'a pas changé |

**Où ça se joue** :
- seq03 : l'option `ibidpage` de `verbose-trad1` (`false` par défaut) ; elle doit valoir `true`. Le manuel la passe, mais les tests chargent le style sans option.

seq17-ibid (rapport, « *Ibid.* p. 12. ») est conforme depuis T-15 : le style y omettait déjà la virgule, par la bibmacro `scpo:postnote`, qui met une espace simple avant la page d'un rapport ayant un nombre de pages.

---

## T-16 — Citation complète : la forme du guide

**Règle** (`decisions.md`, T-16, révisée le 2026-12-23) : en note et dans le texte, une citation complète a la **forme de la bibliographie du guide** : « DUPONT, Jean. *Premier livre*. Paris : Seuil. 2001. 100 p. ». Avec une **page citée** (le guide n'en montre pas : rendu de la CSL), la page remplace le nombre de pages (livre, rapport) ou les pages de la partie (chapitre, article) ; elle est précédée de « . » pour un livre, un rapport ou un article (« 2001. p. 45 », espace fine insécable), d'une virgule pour un chapitre ou une entrée de dictionnaire (« 2010, p. 15 »). Point final seulement en fin de note (T-09), jamais dans le texte (T-06), mais le point d'abréviation de « p. » reste. Le nombre de pages lui-même relève de T-30.

| Cas | Où | Attendu | Obtenu |
|---|---|---|---|
| seq06fp | note (`\footfullcite[45]{A}`) | … Paris : Seuil. 2001. p. 45. | … 2001., p. 45. |
| seq06p | note (A[45], première citation) | … Paris : Seuil. 2001. p. 45. | … 2001., p. 45. |
| seq23f | texte (`\cite[45]{A}`) | … Paris : Seuil. 2001. p. 45 | … 2001., p. 45 |
| seq23ip | texte (`\fullcite[45]{A}`) | … Paris : Seuil. 2001. p. 45 | … 2001., p. 45 |
| seq23j | note (`\footcites[45]{A}{B}`) | … Seuil. 2001. p. 45 ; FITOUSSI, Jean-Paul. *Le débat interdit…* Paris : Arléa. 1995. 318 p. | … 2001., p. 45 ; … 1995. (et T-30) |
| rapport-complet-page | note (R2[12], rapport) | INSEE. *Démographie de la France en 2020*. Institut national de la statistique et des études économiques. 2021. p. 12. | Insee. … 2021, p. 12. (virgule ; et T-04, P-16) |
| chapitre-page | note (CH[15], chapitre) | MARTIN, Claire. « La démocratie en question » in Jean LECA (dir.). *Un livre collectif*. Paris : Seuil. 2010, p. 15. | … in Jean LECA. … 2010. p. 10-20, p. 15. (pages du chapitre gardées ; « (dir.) » absent, T-28) |

Chaque commande de citation simple du style est couverte : `\footcite` (seq06, seq06a, seq06p), `\footfullcite` (seq06f, seq06fp), `\cite` (seq23, seq23f), `\fullcite` (seq23b, seq23i, seq23ip), `\parencite` (seq23c), `\autocite` (seq23d), `\textcite` (seq23e), `\smartcite` (seq23g), `\footcitetext` (seq23h). Les commandes multiples de biblatex (`\cites`, `\parencites`, `\footcites`, `\footcitetexts`, `\smartcites`, `\textcites`) enchaînent ces commandes simples avec le séparateur `\multicitedelim` : seq23j (`\footcites`, en note) et seq23k (`\cites`, dans le texte) vérifient ce séparateur.

L'omission du nombre de pages quand une page est citée est vérifiée sur les deux chemins du style : seq06p et seq23f (citations), seq06fp et seq23ip (pilotes de la bibliographie). La ponctuation devant la page selon le type l'est pour un livre (seq06p), un rapport (rapport-complet-page) et un chapitre (chapitre-page) ; l'article, l'entrée de dictionnaire et la presse restent à tester (lot presse pour cette dernière).

**Où ça se joue** : la page citée passe par `scpo:postnote`, qui met `postnotedelim` (virgule) après le point de l'année, ne retire pas les pages d'un chapitre et ne choisit pas la ponctuation selon le type.

---

## T-30 — Nombre de pages d'un livre

**Règle** (`decisions.md`, T-30) : le nombre de pages d'un livre se saisit dans `pagetotal` et s'imprime « 100 p. », avec espace insécable ; `pages` saisi en texte reste accepté en repli et s'imprime tel quel (pages-repli, conforme).

| Cas | Où | Attendu | Obtenu |
|---|---|---|---|
| seq06a | note (`\footcite{A}`, première citation) | … Paris : Seuil. 2001. 100 p. | … Paris : Seuil. 2001. |
| seq06f | note (`\footfullcite{A}`) | … Paris : Seuil. 2001. 100 p. | … Paris : Seuil. 2001. |
| seq23i | texte (`\fullcite{A}`) | … Paris : Seuil. 2001. 100 p. | … 2001.␣ (et T-06) |
| seq23k | texte (`\cites{A}{B}`) | … Seuil. 2001. 100 p. ; FITOUSSI, Jean-Paul. … Arléa. 1995. 318 p. | … 2001. ; … 1995.␣ (et T-06) |
| seq26 | note (A ; A ; A[45]) | … Seuil. 2001. 100 p. ; *Ibid.* ; *Ibid.* p. 45. | … 2001. ; … (espace sécable avant « ; », P-44) |
| multicite-second | note (A, puis `\footcite{B,A}`) | FITOUSSI, Jean-Paul. … Arléa. 1995. 318 p. ; DUPONT, Jean. *Premier livre*. *Op. cit.* | … 1995. ; DUPONT… |

Cumulent T-30 avec d'autres points : seq23 (lignes 1 et 4), seq23j, ibid-multicite.

**Où ça se joue** : le pilote `book` de `sciencespo.bbx` n'imprime pas `pagetotal` (seul le format `[report]` existe) ; il imprime `pages` brut.
---

## P-21 — *Loc. cit.* doit être désactivé par défaut

**Règle** (`decisions.md`, lot 2) : *Loc. cit.* est désactivé par défaut ; le rendu est celui de Zotero, « *Op. cit.* » suivi de la page. Une option (`loccit=true`, T-10) le réactivera, avec le titre.

**Ce que fait le style** : *Loc. cit.* est actif. Quand on revient à une œuvre **à la même page** après une autre source, il imprime « *Loc. cit.* » à la place du titre et de la page.

| Cas | Séquence | Attendu | Obtenu |
|---|---|---|---|
| seq11 | A[45], B, A[45] | DUPONT, Jean. *Premier livre*. *Op. cit.* p. 45. | DUPONT, Jean. *Loc. cit.* |
| seq25c | ENG[5], B, ENG[5] | SMITH, John. *English book*. *Op. cit.* p. 5. | SMITH, John. *Loc. cit.* |
| opcit-article | L[7], B, L[7] (article) | LECA, Jean. « Les 50 ans de la RFSP ». *Op. cit.* p. 7. | LECA, Jean. « Les 50 ans de la RFSP ». *Loc. cit.* |

Le titre **et** la page disparaissent : le lecteur ne sait plus de quel ouvrage de Dupont il s'agit.

**Où ça se joue** : le réglage `loccittracker`, hérité à `context` de `verbose-trad1` ; il faut `false` par défaut, puis l'option `loccit` (T-10).

**Pour que ces cas passent** : P-21 seul.

**Avec l'option** (`loc-loccit.lvt`, chargé avec `loccittracker=context`, que T-10 garde utilisable) : P-21 veut *Loc. cit.* « avec le titre ». Le style l'imprime pour un article, mais pas pour un livre :

| Cas | Séquence | Attendu | Obtenu |
|---|---|---|---|
| loccit-livre | A[45], B, A[45] | DUPONT, Jean. *Premier livre*. *Loc. cit.* | DUPONT, Jean. *Loc. cit.* |

**Où ça se joue** : la bibmacro `cite:loccit` de `sciencespo.cbx` n'imprime le titre que pour `article`, `incollection`, `thesis` et `online`.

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

Il reste un défaut : l'institution n'est pas en petites capitales. Les points entre les éléments sont corrigés (P-35). Le titre est déjà bien formé (italique pour le rapport, guillemets pour la page web).

**Où ça se joue** : les bibmacros `cite:report:prefix`, `cite:report:opcit` et leurs équivalents `online` dans `sciencespo.cbx`.

---

## P-20 — *Op. cit.* toujours imprimé

**Règle** (`decisions.md`, lot 2) : *Op. cit.* est **toujours** imprimé, même si une autre œuvre du même auteur a été citée entre-temps (comme la CSL).

| Cas | Séquence | Attendu | Obtenu |
|---|---|---|---|
| seq21 | A, B, A2, B, A | DUPONT, Jean. *Premier livre*. *Op. cit.* | DUPONT, Jean. *Premier livre*. |

Le style imprime le nom et le titre, mais **pas** *Op. cit.* : biblatex ne retient, pour chaque auteur, que la **dernière** œuvre citée (ici A2), et considère donc que A n'est plus « op. cit. ».

**Où ça se joue** : la bibmacro `cite` de `verbose-trad1` (branche `\ifopcit` fausse → `cite:title`) ; le style doit imprimer *Op. cit.* dès que l'œuvre a déjà été citée.

**Pour que ce cas passe** : P-20 seul. seq08 et seq09 en dépendent aussi (section P-03).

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

## T-08, T-21, T-25 — Sigles

**Règles** (`decisions.md`) : T-08, « (ci-après DPT) » **avant** le point final de la première citation, puis « DPT » seul, y compris à la place d'*Ibid.* ; T-21, la page après un sigle est précédée de « . », comme après *Ibid.* et *Op. cit.* ; T-25, à la même page, « DPT. p. 45. » est répété, et en première citation la page s'insère dans la citation complète, avant « (ci-après DPT) ».

| Cas | Séquence | Attendu | Obtenu |
|---|---|---|---|
| seq24 | SH, SH | 1re note : DUPONT, Jean. *Dictionnaire de la politique*. Paris : Seuil. 2004 (ci-après DPT). ; 2e note : DPT. | 1re note : … Seuil. 2004. (ci-après DPT). (deux points) ; 2e note conforme |
| sigle-page | SH, SH[45] | DPT. p. 45. | DPT, p. 45. |
| sigle-opcit | SH, B, SH[45] | DPT. p. 45. | DPT, p. 45. |
| sigle-meme-page | SH[45], SH[45] | DPT. p. 45. | DPT, p. 45. (la page est déjà répétée, T-25 ; reste la virgule, T-21) |
| sigle-premiere-page | SH[45] | DUPONT, Jean. *Dictionnaire de la politique*. Paris : Seuil. 2004. p. 45 (ci-après DPT). | … Seuil. 2004. (ci-après DPT), p. 45. |

**Où ça se joue** : l'insertion de « (ci-après …) » héritée de `verbose-trad1` (bibmacro `shorthandintro`), appelée après le point final de la citation complète et avant la postnote ; la bibmacro `cite:shorthand`, qui doit mettre « . » devant la page (par exemple en levant le booléen `scpo@citelocution`, avec un point visible).

---

## T-22 — *Ibid.* selon la position de la CSL

**Règle** (`decisions.md`, T-22) : *Ibid.* en tête d'une citation multiple quand la citation précédente ne cite que cette œuvre ; pas d'*Ibid.* sans page après une citation avec page.

| Cas | Séquence | Attendu | Obtenu |
|---|---|---|---|
| ibid-multicite | A, puis `\footcite{A,B}` | *Ibid.* ; FITOUSSI, Jean-Paul. *Le débat interdit…* Paris : Arléa. 1995. 318 p. | *Idem*, *Premier livre* ; … 1995. (et T-30) |
| ibid-apres-page | A[45], puis A | DUPONT, Jean. *Premier livre*. *Op. cit.* | *Ibid.* |

A en second dans une citation multiple (multicite-second) donne déjà *Op. cit.*

**Où ça se joue** : le suivi d'*Ibid.* de biblatex (`\ifciteibid`), limité aux citations d'une seule œuvre et indifférent à la page de la citation précédente.

---

## P-24, T-06 — Pas de point final dans le corps du texte

**Règle** (`decisions.md`) : une citation dans le corps du texte n'a pas de point final, car la ponctuation appartient à la phrase. P-24 le dit pour `\fullcite`, et T-06 l'étend à toute commande.

| Cas | Commande dans le texte | Attendu | Obtenu |
|---|---|---|---|
| seq23b | `\fullcite{A2}` | DUPONT, Jean. *Second livre*. Paris : Seuil. 2002 | … Paris : Seuil. 2002.␣ |
| seq23c | `\parencite{A2}` | (DUPONT, Jean. *Second livre*. Paris : Seuil. 2002) | (DUPONT, Jean. *Second livre*. Paris : Seuil. 2002. ) |

Un défaut de plus, visible dans le PDF : la citation se termine par une **espace** après le point final (notée `␣`). Dans seq23c, elle apparaît avant la parenthèse fermante ; dans seq23b et seq23 (`\cite`), elle précède la ponctuation de la phrase (« 2002. , »).

Avec un nombre de pages (seq23i, seq23k), le point qui termine la citation est celui de l'abréviation « p. » : il reste ; ces cas sont dans la section T-30.

**Où ça se joue** : les commandes `\fullcite`, `\cite` et `\parencite` de `sciencespo.cbx` mettent toutes `\finentrypunct` à `\addperiod` quand il n'y a pas de page (`postnote`).

---

## T-12 — `\textcite` : le nom dans l'ordre naturel

**Règle** (`decisions.md`, T-12) : `\textcite` imprime le nom de l'auteur dans la phrase, dans l'ordre naturel et sans petites capitales, suivi de l'appel de note ; la note contient la citation, comme avec `\footcite`.

| Cas | Source | Attendu | Obtenu |
|---|---|---|---|
| seq23e | `x \textcite{A2}` | texte : « Jean Dupont¹ » ; note 1 : DUPONT, Jean. *Second livre*. Paris : Seuil. 2002. | texte : « DUPONT, Jean¹ » (suivi d'une espace) ; note 1 conforme |

La note est déjà conforme ; seul le nom dans la phrase est en cause.

**Où ça se joue** : `sciencespo.cbx` ne définit pas `\textcite`, hérité tel quel de `verbose-trad1`. Le nom y prend le format de la bibliographie (nom inversé, petites capitales).

---

## seq23 — Citations dans le corps du texte (T-06, T-07…)

Un seul cas, mais qui cumule cinq points. Huit `\cite` successifs **dans le texte** : A, A, A2, B, A, A[45], B, A[45].

| # | Citation | Attendu | Obtenu | Règle en cause |
|---|---|---|---|---|
| 1 | A | DUPONT, Jean. *Premier livre*. Paris : Seuil. 2001. 100 p. | … 2001.␣ | T-30 |
| 2 | A | DUPONT, Jean. *Premier livre*. *Op. cit.* | *Ibid.* | T-07 : pas d'*Ibid.* dans le texte |
| 3 | A2 | … Paris : Seuil. 2002 | … Paris : Seuil. 2002.␣ | T-06 : pas de point final dans le texte, ni d'espace finale |
| 4 | B | … Paris : Arléa. 1995. 318 p. | … 1995.␣ | T-30 |
| 5 | A | DUPONT, Jean. *Premier livre*. *Op. cit.* | DUPONT, Jean. *Premier livre* | P-20 (*Op. cit.* omis après A2) |
| 6 | A[45] | DUPONT, Jean. *Premier livre*. *Op. cit.* p. 45 | *Ibid.* p. 45 | T-07 |
| 7 | B | FITOUSSI, Jean-Paul. *Le débat interdit…*. *Op. cit.* | (identique) | conforme |
| 8 | A[45] | DUPONT, Jean. *Premier livre*. *Op. cit.* p. 45 | DUPONT, Jean. *Loc. cit.* | P-21 |

Aux lignes 1 et 4, le point de « 100 p. » et « 318 p. » est celui de l'abréviation, pas un point final ; le nombre de pages manque (T-30).

---

## Ce qu'il faut pour que chaque cas passe

| Cas | Corrections nécessaires |
|---|---|
| seq03 | P-19 (`ibidpage`) |
| seq06fp, 06p, 23f, 23ip | T-16 |
| seq23j | T-16 + T-30 |
| seq06a, 06f, multicite-second | T-30 |
| seq23i, 23k | T-30 + T-06 |
| seq26 | T-30 + P-44 |
| rapport-complet-page | T-16 + T-04 (avec P-16) |
| chapitre-page | T-16 + T-28 (« (dir.) ») |
| seq24 | T-08 |
| sigle-page, sigle-opcit, sigle-meme-page | T-21 |
| sigle-premiere-page | T-25 + T-08 |
| seq23b | P-24 |
| seq23c | T-06 |
| seq23e | T-12 |
| seq14 | P-03 |
| seq08, 09 | P-03 + P-20 |
| seq11, 25c, opcit-article, loccit-livre | P-21 |
| seq21 | P-20 |
| seq17-opcit, seq19, opcit-rapport-court, loccit-web, fin-note-titre-exclamation | T-04 (avec P-16) |
| opcit-titre-question | T-18 |
| opcit-titre-exclamation | T-18 + T-04 (avec P-16) |
| opcit-plage, opcit-plage-abregee, ibid-plage | T-19 |
| ibid-multicite | T-22 + T-30 |
| ibid-apres-page | T-22 |
| seq15, 16 | T-05 |
| seq15b | T-05 + T-07 |
| seq23 | T-06 + T-07 + P-20 + P-21 + T-30 |

**Ordre suggéré pour le styliste** :
1. P-03, P-21 : de simples changements de réglage par défaut ; ils font passer 4 cas (seq14, seq11, seq25c, opcit-article). seq08 et seq09 demandent aussi P-20, et loccit-livre le titre dans `cite:loccit`.
2. T-30 (`pagetotal` des livres) puis T-16 (page citée selon le type) : 7 cas passent (seq06a, 06f, multicite-second, seq06fp, 06p, 23f, 23ip), 13 avec leurs points associés.
3. P-19, P-20, T-04, P-44, T-08, T-21, T-25, P-24, T-12, T-18 (issue #50), T-19, T-22 : des corrections ciblées.
4. T-05, T-06, T-07 : la logique texte/notes, la plus délicate (réglage des trackers).

Les options `idem` et `loccit` (T-10) ne sont pas encore testées : leurs tests s'écriront quand elles existeront. *Loc. cit.* l'est déjà par le réglage de biblatex `loccittracker=context` (`loc-loccit.lvt`).

## Cas hors périmètre

| Cas | Point | Ce qui est vérifié |
|---|---|---|
| imbrique | T-23 | B, puis `\footcite[45]{N}`, où le champ `note` de N contient `\cite[12]{B}` : le document compile sans erreur. Rendu actuel, non garanti : « DURAND, Paul. *Réponse*. Paris : Seuil. 2003. Voir *Ibid.* p. 12., p. 45. » |

## Cas à décider

Aucun pour le moment. Un cas marqué `\ADECIDER` attend une décision du mainteneur ; il n'est ni comparé ni compté parmi les écarts. Les cinq cas venus des relectures de la PR #49 ont été tranchés le 2026-12-23 (T-19 à T-23) : opcit-plage, opcit-chapitre, sigle-page et ibid-multicite sont devenus des cas comparés ; le cas imbrique (citation placée dans un champ de l'entrée citée) est hors périmètre (T-23) et vérifie seulement que le document compile.
