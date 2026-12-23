# Écarts connus du style

*Dernière mise à jour : 2026-12-23, 41 écarts.*

Ce document explique les écarts connus que la CI signale (job `conformite` rouge tant qu'il en reste, décision T-11). Il est **tenu à jour par le testeur** : chaque fois qu'il ajoute une marque `\ECART` ou en retire une (protocole de `testfiles/README.md`), il met ce fichier à jour dans le même commit. En cas de désaccord, la suite de tests fait foi : `make check SCPO_VERBOSE=1` et le rapport `build/l3build/test/<test>.xetex.rapport` donnent l'état exact.

## Comment lire ce document

- Un **écart connu** est un cas de test dont le rendu attendu (écrit d'après `dev/decisions.md`, le guide 2026 ou la CSL) diffère du rendu produit par le style aujourd'hui. Il est marqué `\ECART{…}` dans le test, avec **tous** les points de `decisions.md` nécessaires pour qu'il passe (par exemple `\ECART{P-03, P-35}`). Le résumé de la CI compte les écarts par point : un même cas y figure sous chacun de ses points. Le `.tlg` enregistre aussi le rendu fautif de chaque écart (lignes `actuel:`, la colonne « Obtenu » de ce document) : si ce rendu change sans devenir conforme, le test échoue (« écart modifié »), même dans le job `non-regression`.
- Les **cas** (`seq03`, `seq10`…) renvoient au tableau des séquences de `dev/cartographie/04-locutions-latines.md` § 8. Ils sont rangés dans `testfiles/loc-ibid.lvt`, `loc-opcit.lvt` et `loc-contextes.lvt`.
- **Œuvres de test** (`testfiles/support/fixtures.bib`), décrites dans la forme de la bibliographie (en note, la citation complète suit T-16 : « Paris : Seuil, 2001. 100 p. ») :

  | Clé | Œuvre |
  |---|---|
  | A | DUPONT, Jean. *Premier livre*. Paris : Seuil. 2001. 100 p. |
  | A2 | DUPONT, Jean. *Second livre* (même auteur que A) |
  | AST | DUPONT, Jean. *Troisième livre au titre long*, titre court « *Troisième* » |
  | B | FITOUSSI, Jean-Paul. *Le débat interdit : monnaie, Europe, pauvreté* |
  | GSF1, GSF2 | MARTIN, Claire (`gender = sf`). *Premier essai*, *Second essai* |
  | ENG | SMITH, John. *English book* (`langid = english`) |
  | R | rapport de l'Insee sans auteur personne : *Démographie* |
  | W | page web de la Présidence de la République : « Entrez dans la boutique » |
  | SH | DUPONT, Jean. *Dictionnaire de la politique*, sigle `shorthand = DPT` |

- **Notation** : « A, B, A » veut dire trois notes successives citant A, puis B, puis A. La note examinée est la dernière. « A[45] » cite A avec la page 45. Les noms en majuscules (DUPONT) sont en petites capitales dans le PDF.

## Vue d'ensemble

| Cause | Ce qui ne va pas | Cas | Nombre |
|---|---|---|---|
| [P-35, T-13, T-14](#p-35--forme-dop-cit--des-points-pas-des-virgules) | *Op. cit.* : virgules entre les éléments au lieu de points, espace sécable dans la locution, virgule devant la page | seq10, 11b, 12, 13, 22, 25a | 6 |
| [P-03](#p-03--idem-doit-être-désactivé-par-défaut) | *Idem* / *Eadem* imprimé au lieu d'*Op. cit.* | seq08, 09, 14 | 3 |
| [T-05](#t-05--une-citation-dans-le-texte-compte-pour-les-notes) | une citation dans le texte n'est pas « déjà citée » pour les notes | seq15, 15b, 16 | 3 |
| [P-19](#p-19--forme-dibid) | *Ibid.* : page répétée inutilement | seq03 | 1 |
| [T-15](#t-15--ibid-avec-page--pas-de-virgule) | « *Ibid.*, p. 46 » au lieu d'« *Ibid.* p. 46 » | seq04, 04b, 25b, 26 | 4 |
| [T-16](#t-16--citation-complète--la-ponctuation-de-la-csl) | citation complète : « Seuil. 2002 » au lieu de « Seuil, 2002 », « 100 p. » au lieu de « 100 p » | seq06, 06a, 06f, 06fp, 06p, 07, 23d, 23f, 23g, 23h, 23ip, 23j (et 8 cas qui cumulent d'autres points) | 12 |
| [P-21](#p-21--loc-cit-doit-être-désactivé-par-défaut) | *Loc. cit.* imprimé au lieu d'« *Op. cit.* p. 45 » | seq11, 25c | 2 |
| [T-04](#t-04--op-cit-dun-rapport-ou-dune-page-web-sans-auteur) | rapport ou page web sans auteur : ni petites capitales ni points | seq17-opcit, seq19 | 2 |
| [P-20](#p-20--op-cit-toujours-imprimé) | *Op. cit.* omis après une autre œuvre du même auteur | seq21 | 1 |
| [T-08](#t-08--sigle--la-parenthèse-avant-le-point) | sigle : « 2004. (ci-après DPT) » au lieu de « 2004 (ci-après DPT) » | seq24 | 1 |
| [P-24, T-06](#p-24-t-06--pas-de-point-final-dans-le-corps-du-texte) | citations dans le texte (`\fullcite`, `\parencite`, `\cites`) : point final en trop | seq23b, 23c, 23i, 23k (tous avec T-16) | 4 |
| [T-12](#t-12--textcite--le-nom-dans-lordre-naturel) | `\textcite` : « DUPONT, Jean¹ » au lieu de « Jean Dupont¹ » | seq23e | 1 |
| [T-06, T-07…](#seq23--citations-dans-le-corps-du-texte-t-06-t-07) | citations dans le texte : *Ibid.*, *Loc. cit.*, point final | seq23 | 1 |

La colonne « Nombre » compte les cas de la colonne « Cas », c'est-à-dire ceux qui relèvent surtout de cette cause ; un cas n'y figure qu'une fois. Le total par point, chaque cas étant compté sous chacun de ses points, est celui du résumé de la CI (par exemple, T-16 : 12 cas listés + 8 cas cumulés = 20).

**Attention aux dépendances** : beaucoup de cas ne passeront qu'après **plusieurs** corrections. Désactiver *Idem* (P-03) ne suffit pas pour seq08 : on obtiendra alors *Op. cit.*, mais encore avec des virgules, tant que P-35 n'est pas corrigé. Le [tableau final](#ce-quil-faut-pour-que-chaque-cas-passe) indique, pour chaque cas, toutes les corrections nécessaires.

---

## P-35 — Forme d'*Op. cit.* : des points, pas des virgules

**Règle** (`decisions.md`, lot 2, d'après la CSL Zotero) : « DUPONT, Jean. *Premier livre*. *Op. cit.* », avec un **point** entre l'auteur, le titre court et *Op. cit.* ; avec une page, « *Op. cit.* p. 45. », sans virgule (T-14).

**T-14** : avec une page, **pas de virgule**, comme la CSL : « *Op. cit.* p. 45. » (cas seq11b ici ; seq11, seq25c et seq23 cumulent d'autres points).

**T-13** : l'espace de « *Op. cit.* » est **insécable**, comme dans la CSL (`Op.&#160;cit.`). Dans la notation du harnais, l'attendu s'écrit `<i>Op.~cit.</i>`. T-13 concerne les 18 cas dont l'attendu contient *Op. cit.*, tous déjà marqués pour P-35 : ces points se corrigent ensemble (issue #46).

**Ce que fait le style** : il sépare les éléments par des **virgules**, et l'espace de « Op. cit. » est sécable (`Op\adddotspace cit\adddot`, `tex/sciencespo-common.def`). Les tableaux de ce document ne montrent pas cette espace : elle ne se voit que dans les `.tlg` et le rapport.

| Cas | Séquence | Attendu | Obtenu |
|---|---|---|---|
| seq10 | A, B, A | DUPONT, Jean. *Premier livre*. *Op. cit.* | DUPONT, Jean, *Premier livre*, *Op. cit.* |
| seq11b | A, B, A[45] | DUPONT, Jean. *Premier livre*. *Op. cit.* p. 45. | DUPONT, Jean, *Premier livre*, *Op. cit.*, p. 45. |
| seq12 | A, B, nouvelle page, A | DUPONT, Jean. *Premier livre*. *Op. cit.* | DUPONT, Jean, *Premier livre*, *Op. cit.* |
| seq13 | A, note sans citation, A (T-01) | DUPONT, Jean. *Premier livre*. *Op. cit.* | DUPONT, Jean, *Premier livre*, *Op. cit.* |
| seq22 | AST, B, AST (titre court) | DUPONT, Jean. *Troisième*. *Op. cit.* | DUPONT, Jean, *Troisième*, *Op. cit.* |
| seq25a | ENG, B, ENG (ouvrage anglais) | SMITH, John. *English book*. *Op. cit.* | SMITH, John, *English book*, *Op. cit.* |

Les cinq cas sans page ne demandent que P-35 et T-13 ; **seq11b demande aussi T-14** (pas de virgule devant la page). Le **choix** de la locution est bon partout (c'est bien *Op. cit.*, et le titre court est utilisé quand il existe) : seule la ponctuation est en cause. Pour seq13, le comportement voulu par T-01 (une note libre interrompt *Ibid.*) est déjà le bon.

**Où ça se joue** : la bibmacro `cite:opcit` de `tex/sciencespo.cbx` (`\setunit{\addcomma\space}` entre le titre et *Op. cit.*) et le séparateur entre le nom et le titre hérité de `verbose-trad1`.

**Pourquoi c'est la correction prioritaire** : elle fait passer ces 6 cas à elle seule, et 12 autres cas en ont aussi besoin (toutes les formes d'*Op. cit.* attendues ailleurs ont des points).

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

**Pour que ces cas passent** : P-03 **et** P-35.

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

**Pour que ces cas passent** : T-05 **et** P-35 ; seq15b demande aussi T-07 (pas d'*Ibid.* dans le texte).

---

## P-19 — Forme d'*Ibid.*

**Règle** (`decisions.md`, lot 2) : « *Ibid.* » seul si c'est la même page. Avec une autre page : « *Ibid.* p. 46 », sans virgule (T-15, section suivante).

| Cas | Séquence | Attendu | Obtenu | Problème |
|---|---|---|---|---|
| seq03 | A[45], A[45] | *Ibid.* | *Ibid.*, p. 45. | la page est répétée alors qu'elle n'a pas changé |

**Où ça se joue** :
- seq03 : l'option `ibidpage` de `verbose-trad1` (`false` par défaut) ; elle doit valoir `true`. Le manuel la passe, mais les tests chargent le style sans option.

seq17-ibid (rapport, « *Ibid.* p. 12. ») est conforme depuis T-15 : le style y omettait déjà la virgule, par la bibmacro `scpo:postnote`, qui met une espace simple avant la page d'un rapport ayant un nombre de pages.

---

## T-15 — *Ibid.* avec page : pas de virgule

**Règle** (`decisions.md`, T-15, d'après la CSL l. 393-395) : « *Ibid.* p. 46. », sans virgule ; la CSL n'a pas d'espace entre « Ibid. » et « p. », oubli corrigé par une espace simple.

| Cas | Séquence | Attendu | Obtenu |
|---|---|---|---|
| seq04 | A[45], A[46] | *Ibid.* p. 46. | *Ibid.*, p. 46. |
| seq04b | A, A[46] | *Ibid.* p. 46. | *Ibid.*, p. 46. |
| seq25b | ENG, ENG[5] | *Ibid.* p. 5. | *Ibid.*, p. 5. |
| seq26 | A ; A ; A[45] dans une note | … ; *Ibid.* ; *Ibid.* p. 45. | … ; *Ibid.* ; *Ibid.*, p. 45. (et T-16) |

**Où ça se joue** : `postnotedelim` (virgule et espace par défaut), utilisé par la bibmacro `scpo:postnote` de `sciencespo.cbx` ; le cas des rapports (espace simple) donne déjà la forme voulue.

---

## T-16 — Citation complète : la ponctuation de la CSL

**Règle** (`decisions.md`, T-16, d'après le bloc `citation` de la CSL) : en note et dans le texte, une citation complète ne se ponctue pas comme la bibliographie. **Virgule entre l'éditeur et l'année**, « Paris : Seuil, 2002 » ; nombre de pages avec espace insécable et **sans point** : « 2001. 100 p » ; avec une page citée, point avant la page, espace fine insécable entre « p. » et le numéro, et pas de nombre de pages : « 2001. p. 45 » ; point final seulement en fin de note (T-09), jamais dans le texte (T-06). La bibliographie garde « Paris : Seuil. 2002. 100 p. » (guide).

| Cas | Où | Attendu | Obtenu |
|---|---|---|---|
| seq06 | note (A, A2) | DUPONT, Jean. *Second livre*. Paris : Seuil, 2002. | … Paris : Seuil. 2002. |
| seq06a | note (`\footcite{A}`, première citation) | DUPONT, Jean. *Premier livre*. Paris : Seuil, 2001. 100 p. | … Seuil. 2001. 100 p. |
| seq06f | note (`\footfullcite{A}`) | DUPONT, Jean. *Premier livre*. Paris : Seuil, 2001. 100 p. | … Paris : Seuil. 2001. 100 p. |
| seq06fp | note (`\footfullcite[45]{A}`) | DUPONT, Jean. *Premier livre*. Paris : Seuil, 2001. p. 45. | … Seuil. 2001. 100 p. P. 45. |
| seq06p | note (A[45], première citation) | DUPONT, Jean. *Premier livre*. Paris : Seuil, 2001. p. 45. | … Paris : Seuil. 2001. 100 p. P. 45. |
| seq07 | note (GSF1, GSF2) | MARTIN, Claire. *Second essai*. Paris : Seuil, 2011. | … Paris : Seuil. 2011. |
| seq23d | note (`\autocite`) | DUPONT, Jean. *Second livre*. Paris : Seuil, 2002. | … Paris : Seuil. 2002. |
| seq23g | note (`\smartcite`) | DUPONT, Jean. *Second livre*. Paris : Seuil, 2002. | … Paris : Seuil. 2002. |
| seq23h | note (`\footnotemark` + `\footcitetext`) | DUPONT, Jean. *Second livre*. Paris : Seuil, 2002. | … Paris : Seuil. 2002. |
| seq23j | note (`\footcites[45]{A}{B}`) | DUPONT, Jean. *Premier livre*. Paris : Seuil, 2001. p. 45 ; FITOUSSI, Jean-Paul. *Le débat interdit…* Paris : Arléa, 1995. 318 p. | … Seuil. 2001. 100 p. P. 45 ; … Arléa. 1995. 318 p. |
| seq23k | texte (`\cites{A}{B}`) | DUPONT, Jean. *Premier livre*. Paris : Seuil, 2001. 100 p ; FITOUSSI, Jean-Paul. *Le débat interdit…* Paris : Arléa, 1995. 318 p | … Seuil. 2001. 100 p. FITOUSSI… : **le « ; » disparaît** entre les deux citations |
| seq23ip | texte (`\fullcite[45]{A}`) | DUPONT, Jean. *Premier livre*. Paris : Seuil, 2001. p. 45 | … Seuil. 2001. 100 p. P. 45 |
| seq23f | texte (`\cite[45]{A}`) | DUPONT, Jean. *Premier livre*. Paris : Seuil, 2001. p. 45 | … Paris : Seuil. 2001. 100 p. P. 45 |
| seq26 | note (A ; A ; A[45]) | DUPONT, Jean. *Premier livre*. Paris : Seuil, 2001. 100 p ; *Ibid.* ; *Ibid.* p. 45. | … Paris : Seuil. 2001. 100 p. ; … |

Chaque commande de citation simple du style est couverte : `\footcite` (seq06, seq06a, seq06p), `\footfullcite` (seq06f, seq06fp), `\cite` (seq23, seq23f), `\fullcite` (seq23b, seq23i, seq23ip), `\parencite` (seq23c), `\autocite` (seq23d), `\textcite` (seq23e), `\smartcite` (seq23g), `\footcitetext` (seq23h). Les commandes multiples de biblatex (`\cites`, `\parencites`, `\footcites`, `\footcitetexts`, `\smartcites`, `\textcites`) enchaînent ces commandes simples avec le séparateur `\multicitedelim` : seq23j (`\footcites`, en note) et seq23k (`\cites`, dans le texte) vérifient ce séparateur.

Le nombre de pages (« 100 p ») est vérifié sur les deux chemins du style : citations (`\cite` : seq23 ; `\footcite` : seq06a) et pilotes de la bibliographie (`\fullcite`, `\footfullcite` : seq23i, seq06f). L'omission du nombre de pages quand une page est citée l'est aussi sur les deux chemins : seq06p et seq23f (citations), seq06fp et seq23ip (pilotes).

Cumulent T-16 avec d'autres points : seq23 (lignes 1, 3 et 4), seq23b, seq23i, seq23k (T-06 : sans page, le style ajoutera un point final dans le texte une fois « 318 p » corrigé ; avec une page, comme seq23f, il n'en ajoute pas), seq23c, seq23e (la note), seq24.

**Où ça se joue** : la citation complète réutilise les pilotes de la bibliographie (`sciencespo.bbx`), par `\usedriver` pour `\fullcite` et `\footfullcite` ; il faut une ponctuation propre aux citations (par exemple selon `\ifcitation`) entre l'éditeur et l'année, et pour le nombre de pages (`pagetotal`).

---

## P-21 — *Loc. cit.* doit être désactivé par défaut

**Règle** (`decisions.md`, lot 2) : *Loc. cit.* est désactivé par défaut ; le rendu est celui de Zotero, « *Op. cit.* » suivi de la page. Une option (`loccit=true`, T-10) le réactivera, avec le titre.

**Ce que fait le style** : *Loc. cit.* est actif. Quand on revient à une œuvre **à la même page** après une autre source, il imprime « *Loc. cit.* » à la place du titre et de la page.

| Cas | Séquence | Attendu | Obtenu |
|---|---|---|---|
| seq11 | A[45], B, A[45] | DUPONT, Jean. *Premier livre*. *Op. cit.* p. 45. | DUPONT, Jean, *Loc. cit.* |
| seq25c | ENG[5], B, ENG[5] | SMITH, John. *English book*. *Op. cit.* p. 5. | SMITH, John, *Loc. cit.* |

Le titre **et** la page disparaissent : le lecteur ne sait plus de quel ouvrage de Dupont il s'agit.

**Où ça se joue** : le réglage `loccittracker`, hérité à `context` de `verbose-trad1` ; il faut `false` par défaut, puis l'option `loccit` (T-10).

**Pour que ces cas passent** : P-21 **et** P-35.

---

## T-04 — *Op. cit.* d'un rapport ou d'une page web sans auteur

**Règle** (`decisions.md`, lot 7) : comme pour un auteur, on reprend l'élément qui ouvre la citation complète (le sigle `shortinstitution` s'il existe), en petites capitales (P-16), puis le titre court et *Op. cit.*, séparés par des points (P-35).

| Cas | Séquence | Attendu | Obtenu |
|---|---|---|---|
| seq17-opcit | R, B, R (rapport) | INSEE. *Démographie*. *Op. cit.* | Insee, *Démographie*, *Op. cit.* |
| seq19 | W, B, W (page web) | PRÉSIDENCE DE LA RÉPUBLIQUE. « Entrez dans la boutique ». *Op. cit.* | Présidence de la République, « Entrez dans la boutique », *Op. cit.* |

Deux défauts : l'institution n'est pas en petites capitales, et les éléments sont séparés par des virgules. Le titre est déjà bien formé (italique pour le rapport, guillemets pour la page web).

**Où ça se joue** : les bibmacros `cite:report:prefix`, `cite:report:opcit` et leurs équivalents `online` dans `sciencespo.cbx`.

---

## P-20 — *Op. cit.* toujours imprimé

**Règle** (`decisions.md`, lot 2) : *Op. cit.* est **toujours** imprimé, même si une autre œuvre du même auteur a été citée entre-temps (comme la CSL).

| Cas | Séquence | Attendu | Obtenu |
|---|---|---|---|
| seq21 | A, B, A2, B, A | DUPONT, Jean. *Premier livre*. *Op. cit.* | DUPONT, Jean, *Premier livre*. |

Le style imprime le nom et le titre, mais **pas** *Op. cit.* : biblatex ne retient, pour chaque auteur, que la **dernière** œuvre citée (ici A2), et considère donc que A n'est plus « op. cit. ».

**Où ça se joue** : la bibmacro `cite` de `verbose-trad1` (branche `\ifopcit` fausse → `cite:title`) ; le style doit imprimer *Op. cit.* dès que l'œuvre a déjà été citée.

**Pour que ce cas passe** : P-20 **et** P-35.

---

## T-08 — Sigle : la parenthèse avant le point

**Règle** (`decisions.md`, lot 7) : on garde le sigle ; « (ci-après DPT) » se place **avant** le point final ; ensuite « DPT » seul, y compris à la place d'*Ibid.*

| Cas | Séquence | Attendu | Obtenu |
|---|---|---|---|
| seq24 | SH, SH | 1re note : DUPONT, Jean. *Dictionnaire de la politique*. Paris : Seuil, 2004 (ci-après DPT). ; 2e note : DPT. | 1re note : … Seuil. 2004. (ci-après DPT). ; 2e note : DPT. |

Seule la première note est fautive : il y a deux points, un avant et un après la parenthèse. La seconde note est déjà bonne.

**Où ça se joue** : l'insertion de « (ci-après …) » héritée de `verbose-trad1` (bibmacro `shorthandintro`), appelée après le point final de la citation complète.

---

## P-24, T-06 — Pas de point final dans le corps du texte

**Règle** (`decisions.md`) : une citation dans le corps du texte n'a pas de point final, car la ponctuation appartient à la phrase. P-24 le dit pour `\fullcite`, et T-06 l'étend à toute commande.

| Cas | Commande dans le texte | Attendu | Obtenu |
|---|---|---|---|
| seq23b | `\fullcite{A2}` | DUPONT, Jean. *Second livre*. Paris : Seuil, 2002 | … Paris : Seuil. 2002.␣ |
| seq23c | `\parencite{A2}` | (DUPONT, Jean. *Second livre*. Paris : Seuil, 2002) | (DUPONT, Jean. *Second livre*. Paris : Seuil. 2002. ) |

Un défaut de plus, visible dans le PDF : la citation se termine par une **espace** après le point final (notée `␣`). Dans seq23c, elle apparaît avant la parenthèse fermante ; dans seq23b et seq23 (`\cite`), elle précède la ponctuation de la phrase (« 2002. , »).

seq23i (`\fullcite{A}`) et seq23k (`\cites{A}{B}`) relèvent aussi de ce point ; leurs tableaux sont dans la section T-16, qu'ils cumulent.

**Où ça se joue** : les commandes `\fullcite`, `\cite` et `\parencite` de `sciencespo.cbx` mettent toutes `\finentrypunct` à `\addperiod` quand il n'y a pas de page (`postnote`).

---

## T-12 — `\textcite` : le nom dans l'ordre naturel

**Règle** (`decisions.md`, T-12) : `\textcite` imprime le nom de l'auteur dans la phrase, dans l'ordre naturel et sans petites capitales, suivi de l'appel de note ; la note contient la citation, comme avec `\footcite`.

| Cas | Source | Attendu | Obtenu |
|---|---|---|---|
| seq23e | `x \textcite{A2}` | texte : « Jean Dupont¹ » ; note 1 : DUPONT, Jean. *Second livre*. Paris : Seuil, 2002. | texte : « DUPONT, Jean¹ » ; note 1 : … Seuil. 2002. (T-16) |

La note est déjà conforme ; seul le nom dans la phrase est en cause.

**Où ça se joue** : `sciencespo.cbx` ne définit pas `\textcite`, hérité tel quel de `verbose-trad1`. Le nom y prend le format de la bibliographie (nom inversé, petites capitales).

---

## seq23 — Citations dans le corps du texte (T-06, T-07…)

Un seul cas, mais qui cumule huit points. Huit `\cite` successifs **dans le texte** : A, A, A2, B, A, A[45], B, A[45].

| # | Citation | Attendu | Obtenu | Règle en cause |
|---|---|---|---|---|
| 1 | A | DUPONT, Jean. *Premier livre*. Paris : Seuil, 2001. 100 p | … Paris : Seuil. 2001. 100 p. | T-16 |
| 2 | A | DUPONT, Jean. *Premier livre*. *Op. cit.* | *Ibid.* | T-07 : pas d'*Ibid.* dans le texte |
| 3 | A2 | … Paris : Seuil, 2002 | … Paris : Seuil. 2002.␣ | T-06 : pas de point final dans le texte, ni d'espace finale |
| 4 | B | … Paris : Arléa, 1995. 318 p | … Paris : Arléa. 1995. 318 p. | T-16 |
| 5 | A | DUPONT, Jean. *Premier livre*. *Op. cit.* | DUPONT, Jean, *Premier livre* | P-20 (*Op. cit.* omis après A2) et P-35 |
| 6 | A[45] | DUPONT, Jean. *Premier livre*. *Op. cit.* p. 45 | *Ibid.*, p. 45 | T-07, T-14 |
| 7 | B | FITOUSSI, Jean-Paul. *Le débat interdit…*. *Op. cit.* | FITOUSSI, Jean-Paul, *Le débat interdit…*, *Op. cit.* | P-35 |
| 8 | A[45] | DUPONT, Jean. *Premier livre*. *Op. cit.* p. 45 | DUPONT, Jean, *Loc. cit.* | P-21, P-35 et T-14 |

Aux lignes 1 et 4, la CSL écrit « 100 p » et « 318 p », sans point (T-16) ; le point qu'imprime le style aujourd'hui est celui de l'abréviation, pas un point final.

---

## Ce qu'il faut pour que chaque cas passe

| Cas | Corrections nécessaires |
|---|---|
| seq03 | P-19 (`ibidpage`) |
| seq04, 04b, 25b | T-15 |
| seq26 | T-15 + T-16 |
| seq06, 06a, 06f, 06fp, 06p, 07, 23d, 23f, 23g, 23h, 23ip, 23j | T-16 |
| seq23k | T-06 + T-16 |
| seq24 | T-08 + T-16 |
| seq23b, 23i | P-24 + T-16 |
| seq23c | T-06 + T-16 |
| seq23e | T-12 + T-16 |
| seq10, 12, 13, 22, 25a | P-35 + T-13 |
| seq11b | P-35 + T-13 + T-14 |
| seq08, 09, 14 | P-03 + P-35 + T-13 |
| seq11, 25c | P-21 + P-35 + T-13 + T-14 |
| seq21 | P-20 + P-35 + T-13 |
| seq17-opcit, seq19 | T-04 (avec P-16, P-35 et T-13) |
| seq15, 16 | T-05 + P-35 + T-13 |
| seq15b | T-05 + T-07 + P-35 + T-13 |
| seq23 | T-06 + T-07 + P-20 + P-21 + P-35 + T-13 + T-14 + T-16 |

**Ordre suggéré pour le styliste** :
1. P-35, T-13, T-14 et T-15 (forme d'*Op. cit.* et d'*Ibid.*, issue #46) : 9 cas passent, et 12 autres cas en dépendent. T-15 en fait partie parce que la ponctuation devant la page vient du même code (`postnotedelim` dans `scpo:postnote`).
2. P-03, P-21 : de simples changements de réglage par défaut. Avec la forme d'*Op. cit.*, ils font passer 5 cas de plus.
3. T-16 (ponctuation des citations complètes) : 12 cas passent, et seq26 avec T-15.
4. P-19, P-20, T-04, T-08, P-24, T-12 : des corrections ciblées.
5. T-05, T-06, T-07 : la logique texte/notes, la plus délicate (réglage des trackers).

Les options `idem` et `loccit` (T-10) ne sont pas encore testées : leurs tests s'écriront quand elles existeront.

## Cas à décider

Aucun pour le moment. Un cas marqué `\ADECIDER` attend une décision du mainteneur ; il n'est ni comparé ni compté parmi les écarts.
