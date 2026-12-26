# Écarts connus du style

*Dernière mise à jour : 2026-12-26, 61 écarts, 2 cas à décider, 1 cas hors périmètre.*

Ce document explique les écarts connus que la CI signale (job `conformite` rouge tant qu'il en reste, décision T-11). Il est **tenu à jour par le testeur** : chaque fois qu'il ajoute une marque `\ECART` ou en retire une (protocole de `testfiles/README.md`), il met ce fichier à jour dans le même commit. En cas de désaccord, la suite de tests fait foi : `make check SCPO_VERBOSE=1` et le rapport `build/l3build/test/<test>.xetex.rapport` donnent l'état exact.

## Comment lire ce document

- Un **écart connu** est un cas de test dont le rendu attendu (écrit d'après `dev/decisions.md`, le guide 2026 ou la CSL) diffère du rendu produit par le style aujourd'hui. Il est marqué `\ECART{…}` dans le test, avec **tous** les points de `decisions.md` nécessaires pour qu'il passe (par exemple `\ECART{T-05, T-07}`). Le résumé de la CI compte les écarts par point : un même cas y figure sous chacun de ses points. Le `.tlg` enregistre aussi le rendu fautif de chaque écart (lignes `actuel:`, la colonne « Obtenu » de ce document) : si ce rendu change sans devenir conforme, le test échoue (« écart modifié »), même dans le job `non-regression`.
- Les **cas** (`seq03`, `seq10`…) renvoient au tableau des séquences de `dev/cartographie/04-locutions-latines.md` § 8. Ils sont rangés dans `testfiles/loc-ibid.lvt`, `loc-opcit.lvt`, `loc-contextes.lvt`, `cit-complete.lvt` (citation complète, avec et sans page, par type) et `loc-loccit.lvt` (chargé avec `loccittracker=context`) ; les options du style ont leurs fichiers : `loc-option-loccit.lvt` (`loccit=true`), `loc-option-idem.lvt` (`idem=true`), `loc-option-ibidpage-true.lvt` et `loc-option-ibidpage-false.lvt`. Les cas ajoutés depuis portent un nom descriptif (`opcit-article`, `loccit-livre`…).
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
  | N | DURAND, Paul. *Réponse*, dont le champ `note` contient `\cite[12]{B}` (hors périmètre, T-23) |

- **Notation** : « A, B, A » veut dire trois notes successives citant A, puis B, puis A. La note examinée est la dernière. « A[45] » cite A avec la page 45. Les noms en majuscules (DUPONT) sont en petites capitales dans le PDF.

## Vue d'ensemble

| Cause | Ce qui ne va pas | Cas | Nombre |
|---|---|---|---|
| [T-05](#t-05--une-citation-dans-le-texte-compte-pour-les-notes) | une citation dans le texte n'est pas « déjà citée » pour les notes | seq15, 15b, 16 | 3 |
| [T-16](#t-16--citation-complète--la-forme-du-guide) | citation complète avec page : « 2001., p. 45 » au lieu de « 2001. p. 45 » ; page d'un rapport ou d'un chapitre | seq06fp, 06p, 23f, 23ip, 23j (avec T-30), rapport-complet-page (avec T-04, P-16), chapitre-page (avec T-28), livre-collection-page, livre-url-page, livre-repli-page, livre-chapitre, these-page, rapport-pagetotal-page, article-page et article-url-page (avec P-28, T-31), dictionnaire-page (avec P-26, T-28), dictionnaire-sans-auteur-page (avec P-26), rapport-collection-page, ibid-multicite-page-derniere, multicite-page-derniere (avec T-30) | 20 |
| [T-30](#t-30--nombre-de-pages-dun-livre) | nombre de pages d'un livre (`pagetotal`) non imprimé | seq06a, 06f, 23i, 23k (ces deux-là avec T-06), 26 (avec P-44), multicite-second, livre-collection, these-pagetotal | 8 |
| [P-28, T-28, P-26](#p-28-t-28-p-26--articles-chapitres-entrées-de-dictionnaire) | article, chapitre, entrée de dictionnaire sans page citée | article-complet (P-28, T-31, T-19), chapitre-complet (T-28, T-19), dictionnaire-complet (P-26, T-28, T-19) | 3 |
| [T-04](#t-04--op-cit-dun-rapport-ou-dune-page-web-sans-auteur) | rapport ou page web sans auteur : pas de petites capitales | seq17-opcit, seq19, opcit-rapport-court, loccit-web, fin-note-titre-exclamation | 5 |
| [T-18](#t-18--titre-qui-finit-par----ou---) | point absent après un titre entre guillemets qui finit par « ? » ou « ! » (issue #50) | opcit-titre-question, opcit-titre-exclamation (avec T-04) | 2 |
| [T-19](#t-19--plages-de-pages) | plage de pages : trait d'union simple, plage abrégée non développée | opcit-plage, opcit-plage-abregee, ibid-plage | 3 |
| [T-08, T-21, T-25](#t-08-t-21-t-25--sigles) | sigle : « 2004. (ci-après DPT) », « DPT, p. 45 » au lieu de « DPT. p. 45 », page mal placée en première citation | seq24, sigle-page, sigle-opcit, sigle-meme-page, sigle-premiere-page | 5 |
| [T-22](#t-22--ibid-selon-la-position-de-la-csl) | *Ibid.* absent en tête d'une citation multiple, présent après une citation avec page | ibid-multicite (avec T-30), ibid-apres-page, ibid-puis-sans-page, ibid-apres-chapitre, ibid-apres-footfullcite-page, ibid-multicite-page, ibid-multicite-meme-page, ibid-meme-note-sans-page | 8 |
| [P-24, T-06](#p-24-t-06--pas-de-point-final-dans-le-corps-du-texte) | citations dans le texte (`\fullcite`, `\parencite`) : point final et espace en trop | seq23b, 23c | 2 |
| [T-12](#t-12--textcite--le-nom-dans-lordre-naturel) | `\textcite` : « DUPONT, Jean¹ » au lieu de « Jean Dupont¹ » | seq23e | 1 |
| [T-06, T-07…](#seq23--citations-dans-le-corps-du-texte-t-06-t-07) | citations dans le texte : *Ibid.*, point final, nombre de pages | seq23 | 1 |

La colonne « Nombre » compte les cas de la colonne « Cas », c'est-à-dire ceux qui relèvent surtout de cette cause ; un cas n'y figure qu'une fois. Le total par point, chaque cas étant compté sous chacun de ses points, est celui du résumé de la CI (par exemple, T-30 : 8 cas listés + seq23j, seq23, ibid-multicite et multicite-page-derniere = 12).

**Attention aux dépendances** : beaucoup de cas ne passeront qu'après **plusieurs** corrections. seq15b ne passera qu'avec T-05 **et** T-07, seq23 qu'avec trois corrections. Le [tableau final](#ce-quil-faut-pour-que-chaque-cas-passe) indique, pour chaque cas, toutes les corrections nécessaires.

---

## Corrigés : P-03, P-19, P-20, P-21 (issue #52), P-35, T-13, T-14, T-15 (issue #46), T-17 ; forme de T-16

**P-03, P-20, P-21** (issue #52) : *Idem* et *Loc. cit.* sont désactivés par défaut, et *Op. cit.* s'imprime pour toute œuvre déjà citée, même après une autre œuvre du même auteur. Sont devenus conformes : seq08, seq09, seq14 (P-03), seq21 (P-20), seq11, seq25c, opcit-article et loccit-livre (P-21). Dans le style : options `idem` et `loccit` (T-10), qui règlent `idemtracker` et `loccittracker` ; bibmacro `cite` sans le test `\ifopcit` ; titre toujours imprimé dans `cite:loccit`. L'option `loccit=true` est vérifiée par `loc-option-loccit`, `idem=true` par `loc-option-idem` (forme à décider), un livre sans auteur par opcit-anonyme. Le titre d'une partie de livre (`@inbook`) ou d'une préface (`@suppbook`) est entre guillemets devant *Op. cit.* comme devant *Loc. cit.* (CSL note-french, l. 403-409 ; opcit-inbook, opcit-suppbook, option-loccit-inbook).

**P-19** (issue #52) : « *Ibid.* » seul si la page est celle de la citation précédente, « *Ibid.* p. 46. » sinon (seq03, ibid-page-suite, ibid-page-footfullcite, ibid-meme-plage). La page est répétée dès qu'une autre page a pu être lue entre-temps (ibid-apres-citetitle, ibid-apres-minipage), et une indication qui n'est pas une page ou une plage l'est toujours (T-33 : ibid-meme-chapitre, ibid-commentaire). Le style compare lui-même les pages, sans `loccittracker`. L'option `ibidpage` de `verbose-trad1` garde son sens : `ibidpage=false` répète toujours la page.

**T-16 révisée** (2026-12-23) : la citation complète en note reprend la forme de la bibliographie du guide (« Paris : Seuil. 2001. 100 p. »), et non plus la ponctuation du bloc `citation` de la CSL (« Paris : Seuil, 2001. 100 p »). Le style l'imprimait déjà : seq06, seq07, seq23d, seq23g et seq23h sont devenus conformes ; seq23b, 23c, 23e et seq24 ne relèvent plus de T-16. Il reste à T-16 la page citée (section T-16).

**T-30** (2026-12-23) : le nombre de pages d'un livre se saisit dans `pagetotal`. Les fixtures A et B sont passées de `pages = {100 p.}` à `pagetotal = {100}` ; le style n'imprime pas encore `pagetotal` pour `@book` (section T-30). Effet de bord : le « ; » qui disparaissait après « 318 p. » (seq23k, multicite-second) venait du point de la saisie brute, il réapparaît.


La forme d'*Op. cit.* et d'*Ibid.* suit la CSL : « DUPONT, Jean. *Premier livre*. *Op. cit.* p. 45. », « *Ibid.* p. 46. », avec une espace insécable dans « Op. cit. ». Sont devenus conformes : seq10, seq11b, seq12, seq13, seq22, seq25a (P-35, T-13, T-14) et seq04, seq04b, seq25b (T-15). Ces points ont aussi été retirés des marques des cas qui les cumulaient avec d'autres : leur rendu fautif restant ne relève plus que des autres points (sections suivantes).

Dans le style : le délimiteur `opcitdelim` (`\addperiod\space`) sépare les éléments des citations répétées, rapports et pages web compris ; un booléen `scpo@citelocution`, levé par *Ibid.* et *Op. cit.*, fait mettre une espace simple au lieu de `postnotedelim` devant la page (bibmacro `scpo:postnote`) ; la citation complète avec page (T-16) n'est pas touchée.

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

Par type et par élément suivant (`cit-complete.lvt`) :

| Cas | Attendu (fin de la citation) | Obtenu |
|---|---|---|
| livre-collection-page | … Seuil. 2005. p. 45. (Collection test). | … 2005. (Collection test), p. 45. |
| livre-url-page | … 2006. p. 45. URL : … [consulté le 4 mai 2023]. | … 2006. URL : … [consulté le 4 mai 2023], p. 45. |
| livre-repli-page | … 1990. p. 45. | … 1990. 250 p. P. 45. |
| livre-chapitre | … 2001. chap. 3. | … 2001., chap. 3. |
| these-page | … Rennes : Rennes 2. 2018. p. 45. | … 2018. 489 p., p. 45. |
| rapport-pagetotal-page | … 2018. p. 12. | … 2018. 134 p. p. 12. |
| rapport-collection-page | … 2019 (Séries test). p. 12. | … 2019 (Séries test). 150 p. p. 12. |
| multicite-page-derniere (avec T-30) | … 2001. 100 p. ; FITOUSSI… 1995. p. 45. | … 2001. ; FITOUSSI… 1995., p. 45. |
| ibid-multicite-page-derniere | … *Op. cit.* ; MARTIN… 2010. p. 45. | … *Op. cit.* ; MARTIN… 2010., p. 45. |
| article-page | … *Revue test*. 2015, vol. 3 nº 1. p. 3. | … *Revue test*, 2015, vol. 3, nº 1, pp. 1-5, p. 3. |
| article-url-page | … vol. 4 nº 2. p. 12. URL : … | … vol. 4, nº 2, pp. 10-15. URL : …, p. 12. |
| dictionnaire-page | … « Démocratie » in Jean LECA (dir.). … 2011, p. 25. | … *Démocratie* in Jean LECA. … 2011. p. p. 24-26, p. 25. |
| dictionnaire-sans-auteur-page | « Collection » in *Encyclopédie des arts*. … 2009, p. 31. | *Collection* in. *Encyclopédie des arts*. … 2009. p. p. 30-32, p. 31. |

La page se place donc **dans** la citation complète, à l'endroit du nombre de pages, et non à la fin : l'URL la suit, la collection d'un livre aussi (celle d'un rapport suit l'année). Elle ne vaut que pour la dernière œuvre de la commande.

Chaque commande de citation simple du style est couverte : `\footcite` (seq06, seq06a, seq06p), `\footfullcite` (seq06f, seq06fp), `\cite` (seq23, seq23f), `\fullcite` (seq23b, seq23i, seq23ip), `\parencite` (seq23c), `\autocite` (seq23d), `\textcite` (seq23e), `\smartcite` (seq23g), `\footcitetext` (seq23h). Les commandes multiples de biblatex (`\cites`, `\parencites`, `\footcites`, `\footcitetexts`, `\smartcites`, `\textcites`) enchaînent ces commandes simples avec le séparateur `\multicitedelim` : seq23j (`\footcites`, en note) et seq23k (`\cites`, dans le texte) vérifient ce séparateur.

L'omission du nombre de pages quand une page est citée est vérifiée sur les deux chemins du style : seq06p et seq23f (citations), seq06fp et seq23ip (pilotes de la bibliographie). La ponctuation devant la page selon le type l'est pour un livre (seq06p), un rapport (rapport-complet-page) et un chapitre (chapitre-page) ; l'article, l'entrée de dictionnaire et la thèse le sont dans `cit-complete.lvt` ; la presse reste à tester (lot presse).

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
| these-pagetotal | note (THP, première citation) | … Rennes : Rennes 2. 2019. 512 p. | … 2019. |
| livre-collection | note (LC, première citation) | … Seuil. 2005. 119 p. (Collection test). | … 2005. (Collection test). |
| multicite-second | note (A, puis `\footcite{B,A}`) | FITOUSSI, Jean-Paul. … Arléa. 1995. 318 p. ; DUPONT, Jean. *Premier livre*. *Op. cit.* | … 1995. ; DUPONT… |

Cumulent T-30 avec d'autres points : seq23 (lignes 1 et 4), seq23j, ibid-multicite.

**Où ça se joue** : le pilote `book` de `sciencespo.bbx` n'imprime pas `pagetotal` (seul le format `[report]` existe) ; il imprime `pages` brut.

---

## P-28, T-28, P-26 — Articles, chapitres, entrées de dictionnaire

Forme de la citation complète **sans** page citée, préalable à celle avec page (T-16).

| Cas | Attendu | Obtenu |
|---|---|---|
| article-complet | MARTIN, Claire. « Un article ». *Revue test*. 2015, vol. 3 nº 1. p. 1‑5. | … *Revue test*, 2015, vol. 3, nº 1, pp. 1-5. |
| chapitre-complet | MARTIN, Claire. « La démocratie en question » in Jean LECA (dir.). *Un livre collectif*. Paris : Seuil. 2010, p. 10‑20. | … in Jean LECA. … 2010. p. 10-20. |
| dictionnaire-complet | DURAND, Paul. « Démocratie » in Jean LECA (dir.). *Encyclopédie politique*. Paris : Seuil. 2011, p. 24‑26. | … *Démocratie* in Jean LECA. … 2011. p. p. 24-26. |

**Où ça se joue** : pilotes `article` et `incollection` de `sciencespo.bbx` ; `@inreference` n'a pas de pilote propre (repli de biblatex sur `incollection`), d'où l'italique du titre et « p. p. ».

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
| ibid-multicite | A, puis `\footcite{A,B}` | *Ibid.* ; FITOUSSI, Jean-Paul. *Le débat interdit…* Paris : Arléa. 1995. 318 p. | DUPONT, Jean. *Premier livre*. *Op. cit.* ; … 1995. (et T-30) |
| ibid-apres-page | A[45], puis A | DUPONT, Jean. *Premier livre*. *Op. cit.* | *Ibid.* |
| ibid-puis-sans-page | A, A[45], A | (3e note) DUPONT, Jean. *Premier livre*. *Op. cit.* | *Ibid.* |
| ibid-apres-chapitre | A[chap. 3], puis A | DUPONT, Jean. *Premier livre*. *Op. cit.* | *Ibid.* |
| ibid-apres-footfullcite-page | `\footfullcite[45]{A}`, puis A | DUPONT, Jean. *Premier livre*. *Op. cit.* | *Ibid.* |
| ibid-meme-note-sans-page | A, puis `\footnote{\cite[45]{A} ; \cite{A}.}` | *Ibid.* p. 45 ; DUPONT, Jean. *Premier livre*. *Op. cit.* | *Ibid.* p. 45 ; *Ibid.* |
| ibid-multicite-page | A, puis `\footcites[45]{A}{GSF1}` | *Ibid.* p. 45 ; MARTIN, Claire. … | DUPONT, Jean. *Premier livre*. *Op. cit.* p. 45 ; … |
| ibid-multicite-meme-page | A[45], puis `\footcites[45]{A}{GSF1}` | *Ibid.* ; MARTIN, Claire. … | DUPONT, Jean. *Premier livre*. *Op. cit.* p. 45 ; … |

Depuis P-19, « *Ibid.* » seul se lit « même page » : ce défaut trompe le lecteur, il est donc prioritaire. Déjà conformes, à ne pas casser : ibid-retour (A[45], A, A), ibid-multicite-sans-page (A[45], puis `\footcite{A,GSF1}`), ibid-sigle-apres-page (SH[45], puis SH), ibid-apres-multicite (`\footcite{A,GSF1}`, GSF1, GSF1).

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

Un seul cas, mais qui cumule trois points. Huit `\cite` successifs **dans le texte** : A, A, A2, B, A, A[45], B, A[45].

| # | Citation | Attendu | Obtenu | Règle en cause |
|---|---|---|---|---|
| 1 | A | DUPONT, Jean. *Premier livre*. Paris : Seuil. 2001. 100 p. | … 2001.␣ | T-30 |
| 2 | A | DUPONT, Jean. *Premier livre*. *Op. cit.* | *Ibid.* | T-07 : pas d'*Ibid.* dans le texte |
| 3 | A2 | … Paris : Seuil. 2002 | … Paris : Seuil. 2002.␣ | T-06 : pas de point final dans le texte, ni d'espace finale |
| 4 | B | … Paris : Arléa. 1995. 318 p. | … 1995.␣ | T-30 |
| 5 | A | DUPONT, Jean. *Premier livre*. *Op. cit.* | (identique) | conforme (P-20, issue #52) |
| 6 | A[45] | DUPONT, Jean. *Premier livre*. *Op. cit.* p. 45 | *Ibid.* p. 45 | T-07 |
| 7 | B | FITOUSSI, Jean-Paul. *Le débat interdit…*. *Op. cit.* | (identique) | conforme |
| 8 | A[45] | DUPONT, Jean. *Premier livre*. *Op. cit.* p. 45 | (identique) | conforme (P-21, issue #52) |

Aux lignes 1 et 4, le point de « 100 p. » et « 318 p. » est celui de l'abréviation, pas un point final ; le nombre de pages manque (T-30).

---

## Ce qu'il faut pour que chaque cas passe

| Cas | Corrections nécessaires |
|---|---|
| seq06fp, 06p, 23f, 23ip, livre-collection-page, livre-url-page, livre-repli-page, livre-chapitre, these-page, rapport-pagetotal-page, rapport-collection-page, ibid-multicite-page-derniere | T-16 |
| article-page, article-url-page | T-16 + P-28 + T-31 |
| article-complet | P-28 + T-31 + T-19 |
| chapitre-complet | T-28 + T-19 |
| dictionnaire-complet | P-26 + T-28 + T-19 |
| dictionnaire-page | T-16 + P-26 + T-28 |
| dictionnaire-sans-auteur-page | T-16 + P-26 |
| seq23j, multicite-page-derniere | T-16 + T-30 |
| seq06a, 06f, multicite-second, livre-collection, these-pagetotal | T-30 |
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
| seq17-opcit, seq19, opcit-rapport-court, loccit-web, fin-note-titre-exclamation | T-04 (avec P-16) |
| opcit-titre-question | T-18 |
| opcit-titre-exclamation | T-18 + T-04 (avec P-16) |
| opcit-plage, opcit-plage-abregee, ibid-plage | T-19 |
| ibid-multicite | T-22 + T-30 |
| ibid-apres-page, ibid-puis-sans-page, ibid-apres-chapitre, ibid-apres-footfullcite-page, ibid-meme-note-sans-page, ibid-multicite-page, ibid-multicite-meme-page | T-22 |
| seq15, 16 | T-05 |
| seq15b | T-05 + T-07 |
| seq23 | T-06 + T-07 + T-30 |

**Ordre suggéré pour le styliste** :
1. Lot 2 : T-30 (`pagetotal` des livres), T-16 (page citée selon le type), T-22 (*Ibid.* selon la position)  (issue #54) : 27 cas passent. Ensuite, la forme des articles (P-28, T-31), des chapitres (T-28) et des entrées de dictionnaire (P-26).
2. T-04, P-44, T-08, T-21, T-25, P-24, T-12, T-18 (issue #50), T-19 : des corrections ciblées.
3. T-05, T-06, T-07 : la logique texte/notes, la plus délicate (réglage des trackers).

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
