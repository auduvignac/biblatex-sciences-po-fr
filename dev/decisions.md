# Décisions du mainteneur

Réponses aux points ouverts de `cartographie/12-points-ouverts.md`, recueillies le 2026-12-20.
Ces décisions font foi pour tous les agents : un test ou une modification du style qui les contredit est une erreur.

## Points sans décision nécessaire

| Point | Statut |
|---|---|
| P-08 | Tranché par le guide 2026 (p. 3) : « Quelle que soit la langue des documents cités, le style bibliographique doit correspondre aux usages de la langue de rédaction ». |
| P-34 | Le guide 2026 fait foi. `citer-sources-rediger-bibliographie-fr.pdf` est désormais l'édition de septembre 2026 ; les éditions 2024 et non datée sont retirées. |
| P-30, P-31, P-32, P-33 | Obsolètes : `Makefile`, `latexmkrc` et Docker ont été refaits (branche `build/texlive-latest-docker`). |
| P-37, P-47, P-48 | Constats sans question. |

## Lot 1 — Sources et principes

| Points | Décision |
|---|---|
| P-02, P-35 | **La CSL Zotero `note-french` fait autorité pour les citations en note** (*Ibid.*, *Op. cit.*). Ce qu'elle ne prévoit pas (*Idem*, *Loc. cit.*) devient optionnel ou disparaît (voir lot 2). |
| P-36 | **En cas de contradiction dans le guide, les exemples l'emportent sur les gabarits.** |
| P-18 | **Corriger la ponctuation orpheline** : un champ absent ne laisse aucune trace (ponctuation conditionnelle `\setunit`/`\newunit`). |
| — | **Langue** : v1 en français ; chaînes et formats organisés par langue pour ajouter l'anglais (guide EN 2026) en v2. |

## Lot 2 — Locutions latines

| Points | Décision |
|---|---|
| P-03, P-40, P-41 | ***Idem* désactivé par défaut** (rendu Zotero : *Op. cit.*). Une option du style le réactive (*Idem*/*Eadem*…). |
| P-20 | ***Op. cit.* toujours imprimé**, même si une autre œuvre du même auteur a été citée entre-temps (comme la CSL). |
| P-21, P-07 | ***Loc. cit.* désactivé par défaut** (rendu Zotero : *Op. cit.* + page). Une option le réactive, avec le titre. |
| P-35, P-19 | ***Ibid.*** seul si même page ; « *Ibid.* p. 46 » si autre page, **sans virgule** (T-15), rapports compris. *(Décision initiale : « *Ibid.*, p. 46 », virgule partout ; remplacée par T-15.)* |
| P-20, P-35 | **Forme d'*Op. cit.*** (CSL) : « DUPONT, Jean. *Premier livre*. *Op. cit.* », points entre les éléments ; titre court (`shorttitle`) s'il existe, rapports compris. Avec page : « *Op. cit.* p. 45 », **sans virgule** (T-14). *(Décision initiale : « *Op. cit.*, p. 45 », virgule ; remplacée par T-14.)* |
| P-06 | Conséquence de la CSL (qui ignore la mise en page) : *Ibid.* reste autorisé sur une nouvelle page. |
| P-04 | `gender` ne sert qu'à l'option *Idem* : non obligatoire ; valeur invalide à signaler dans le manuel. |

## Lot 3 — Noms

| Points | Décision |
|---|---|
| P-16 | **Petites capitales par défaut**, institutions comprises (« EUROPEAN COMMISSION ») ; une option passe en MAJUSCULES comme le guide imprimé. |
| P-16 | **Seul le premier nom est inversé** : « RINDE, Erik et Stein ROKKAN ». |
| P-15 | **3 noms puis *et al.*** (comme la CSL) ; corriger le réglage inopérant (`\ExecuteBibliographyOptions{maxnames=3,minnames=3}`), qui reste modifiable par l'utilisateur. |
| P-14 | Ouvrage sans auteur avec directeurs : **« BONIN, Hubert et Bertrand BLANCHETON (dir.). Titre… »**. |

## Lot 4 — Périmètre et champs

| Points | Décision |
|---|---|
| P-26 | **v1 : tous les types du guide 2026** — presse (gabarit propre), dictionnaires/encyclopédies (`@inreference`), prompts d'IA, cartes, brevets. Citations secondaires : non retenues pour la v1 (le guide les exclut de la bibliographie). |
| P-25, P-10 | **Types biblatex hors guide** (`@misc`, `@inproceedings`, `@collection`, `@unpublished`, `@inbook`…) : rattachés à la forme Sciences Po la plus proche, avec les mêmes formats de champ. |
| P-09 | **Films** : déclarer `director` dans le modèle de données (nom en tête) ; `author` accepté en repli. |
| P-12 | **Thèses** : `discipline` imprimé s'il est présent (« Thèse de doctorat : Science politique ») ; corriger le manuel. |

## Lot 5 — Bibliographie et typographie

| Points | Décision |
|---|---|
| P-27 | Œuvres d'un même auteur : **années croissantes**. |
| P-27 | Entrées sans auteur : **classées sur l'élément imprimé en tête** (institution, sinon titre), jamais sur un champ non imprimé. |
| P-38, P-44 | **Titres étrangers** : ponctuation d'origine dans le titre quand `langid` est renseigné (« *Policy Mix…: Evidence…* ») ; typographie et chaînes françaises pour tout le reste (« London : … », « consulté le »). Aucune boucle « Please rerun LaTeX » tolérée. |
| P-24 | `\fullcite` dans le texte : **pas de point final** (la ponctuation appartient à la phrase) ; `\footfullcite` : point final. À documenter. |

## Lot 6 — Projet et publication

| Points | Décision |
|---|---|
| — | **Nom CTAN : `biblatex-sciencespo`** ; option de chargement inchangée (`style=sciencespo`). Licence LPPL 1.3c. |
| — | **Style non officiel**, dit clairement dans le README et le manuel (« conforme au guide de la bibliothèque de Sciences Po, éd. 2026 ») ; pas de démarche préalable auprès de Sciences Po. |
| P-01 | **Guides PDF (FR et EN 2026) versionnés** dans le dépôt, **exclus du paquet CTAN**. |
| P-32 | Image `texlive/texlive:latest` ; une CI hebdomadaire détecte les régressions dues à TeX Live. |

## Correctifs techniques validés d'office

| Points | Correctif |
|---|---|
| P-11 | `organization` est une liste : `\iflistundef`/`\printlist` ; l'organisation est imprimée. |
| P-23 | `\fullcite`/`\footfullcite` enregistrent l'ancre (`cite:save`) : plus de lien *Ibid.* cassé. |
| P-22 | Exemples du manuel (`doc/biblatex-sciencespo.tex`, ex-`main.tex`) isolés (`\citereset` après chaque `refsection`). |
| P-28 | Articles : « p. 7 » (et non « pp. ») ; ponctuation après la revue et entre « vol. » et « nº » selon le guide. |
| P-46 | `online` + `journaltitle` : majuscule au mois après un point ; `monthtext` ne masque plus l'année. |
| P-45 | Suppression du code mort ou inatteignable. |
| P-43 | Dates et versions harmonisées dans les trois fichiers du style. Schéma retenu : `v0.2.0` daté du 2026/12/23 dans les trois `\ProvidesFile` (accord du mainteneur, 2026-12-23, PR #49). |
| P-39 | Coquille `acces--distant` corrigée dans `online.bib`. |
| P-05, P-29 | Manuel corrigé : valeurs réelles des trackers, procédure d'installation complète. |
| P-42 | `\supercite` documenté comme non fourni. |

## Conséquences du lot 1 (règle « les exemples l'emportent »)

| Points | Décision |
|---|---|
| P-17 | Dates en toutes lettres : « [consulté le 4 avril 2023] » (exemples du guide). |
| P-13 | `subtitle` imprimé : « Titre : sous-titre » (exemple « *Le surréalisme : et autres textes* »). |

## Lot 7 — Questions du harnais de tests

Questions soulevées par les cas « à décider » des tests de locutions (PR #45), recueillies à partir du 2026-12-21. Les identifiants `seqNN` renvoient à `cartographie/04-locutions-latines.md` § 8 et aux tests de `testfiles/`.

| Point | Décision |
|---|---|
| T-01 (seq13) | **Une note sans citation interrompt *Ibid.*** : A, note libre, A donne « DUPONT, Jean. *Premier livre*. *Op. cit.* » (*Ibid.* renvoie à la note précédente). |
| T-02 (seq26) | ***Ibid.* avec majuscule partout**, y compris au milieu d'une note après « ; » (CSL : `capitalize-first` sans condition) : « … 100 p ; *Ibid.* ; *Ibid.* p. 45. » (formes de T-15 et T-16) |
| T-03 (seq27) | **Sans objet** : `refsection` sert à mutualiser le code du manuel et ne relève pas du gabarit bibliographique ; l'isolement des exemples est réglé par P-22. Cas retiré des tests. |
| T-04 (seq17, seq19) | ***Op. cit.* d'un rapport ou d'une page web sans auteur personne** : comme pour un auteur, l'élément de tête de la citation complète, puis le titre court et *Op. cit.* (petites capitales P-16, points P-35) : « INSEE. *Démographie*. *Op. cit.* » (sigle `shortinstitution` s'il existe) ; « PRÉSIDENCE DE LA RÉPUBLIQUE. « Entrez dans la boutique ». *Op. cit.* » |
| T-05 (seq15, seq16) | **« Déjà cité » commun au texte et aux notes, mais *Ibid.* ne renvoie qu'à la note précédente** : une œuvre citée en entier dans le texte (`\cite`, `\fullcite`) ne l'est pas de nouveau en note, et inversement. `\cite{A}` dans le texte puis `\footcite{A}` donne « DUPONT, Jean. *Premier livre*. *Op. cit.* » en note ; `\footcite{A}` puis `\cite{A}` donne la même chose dans le texte (T-07). Une citation du texte entre deux notes citant A n'interrompt pas *Ibid.* |
| T-06 (seq23) | **Pas de point final pour une citation dans le corps du texte**, quelle que soit la commande (extension de P-24 à `\cite`) : la ponctuation appartient à la phrase. |
| T-07 (seq23) | **Pas d'*Ibid.* dans le corps du texte** : deux `\cite{A}` successifs dans le texte donnent « DUPONT, Jean. *Premier livre*. *Op. cit.* » ; *Ibid.* est réservé aux notes. |
| T-08 (seq24) | **Sigle (`shorthand`) conservé** : première citation complète suivie de « (ci-après DPT) », **avant** le point final (« … Paris : Seuil, 2004 (ci-après DPT). », ponctuation de T-16) ; ensuite « DPT » seul, y compris à la place d'*Ibid.* |
| T-09 | **Toute note se termine par un point**, y compris après une locution suivie d'une page : « *Ibid.* p. 46. », « DUPONT, Jean. *Premier livre*. *Op. cit.* p. 45. » (formes de T-14 et T-15 ; comme `\footfullcite`, P-24 ; la CSL n'a pas de suffixe de note). |
| T-10 | **Options du style `idem` et `loccit`** (booléens, `false` par défaut) pour réactiver *Idem* (P-03) et *Loc. cit.* (P-21) : `\usepackage[style=sciencespo,idem=true]{biblatex}`. Elles règlent les trackers en interne ; `idemtracker` et `loccittracker` de biblatex restent utilisables. |
| T-11 | **Les écarts connus font échouer la CI** tant qu'il en reste (job `conformite` rouge) : on les réduit au fur et à mesure. La fusion reste possible (`main` sans statut obligatoire) et l'archive CTAN se construit (`make ctan` tolère les écarts connus, jamais les régressions ni les erreurs ; job `non-regression`). |
| T-12 | **`\textcite` est pris en charge** : le nom de l'auteur s'imprime dans la phrase **dans l'ordre naturel, sans petites capitales** (« Jean Dupont¹ montre que… »), suivi de l'appel de note ; la note contient la citation, comme avec `\footcite`. |
| T-13 | **Espace insécable dans « *Op. cit.* »**, comme la CSL (`Op.&#160;cit.`) : la locution ne se coupe jamais en fin de ligne. *(T-13 maintenait aussi la virgule devant la page ; elle est supprimée par T-14 : « *Op. cit.* p. 45 ».)* |
| T-14 | **Les notes suivent la CSL `note-french` à la lettre**, et la bibliographie le guide 2026 (dont la CSL reprend la ponctuation : points entre les zones). Conséquence pour *Op. cit.* avec page : **pas de virgule** (CSL l. 401 et 412), « DUPONT, Jean. *Premier livre*. *Op. cit.* p. 45. ». Écarts à la CSL maintenus : point final de toute note (T-09), espace après *Ibid.* (T-15), typographie française des espaces avant « : » et « ; » (P-44 : insécable avant « : », fine insécable avant « ; » ; confirmé par le mainteneur), alors que la CSL met une espace sécable avant « : » et une insécable avant « ; ». |
| T-15 | ***Ibid.* avec page : « *Ibid.* p. 46 »**, sans virgule, comme la CSL (l. 393-395 : terme, puis « p. » et la page). La CSL n'a aucun séparateur entre « Ibid. » et « p. » (« Ibid.p. 46 ») : oubli corrigé par une espace simple. Vaut aussi pour les rapports. |
| T-16 | **Citation complète en note et dans le texte : ponctuation de la CSL** (bloc `citation`, l. 416-433), différente de la bibliographie : **virgule entre l'éditeur et l'année**, « Paris : Seuil, 2001 » ; point avant la page, « 2001. p. 45 » (espace fine insécable entre « p. » et le numéro, macro `yearpage`), sans le nombre de pages quand une page est citée ; nombre de pages avec espace insécable, « 100 p ». Exemple : « DUPONT, Jean. *Premier livre*. Paris : Seuil, 2001. 100 p. ». La bibliographie garde « Paris : Seuil. 2001. » (guide, CSL l. 442-460). |
| T-17 | ***Loc. cit.* séparé par un point**, comme *Op. cit.* (P-35) : « LECA, Jean. « Les 50 ans de la RFSP ». *Loc. cit.* ». La CSL ne connaît pas *Loc. cit.* (désactivé par défaut, P-21, réactivé par l'option `loccit`, T-10) ; la cohérence avec *Op. cit.* l'emporte (décision du mainteneur, 2026-12-23, relecture de la PR #49). L'espace de « Loc. cit. » n'est pas décidée. |
| T-18 | **Titre qui finit par « ? » ou « ! »** (issue #50) : entre guillemets, le point qui sépare les zones **suit le guillemet fermant**, comme dans le guide (p. 7 : « … boutique de l'Élysée ! ». 2018. »), en note comme en bibliographie, et aussi en fin de note (T-09 : « … guerre ? ». ») ; en italique, **pas de point ajouté**, le signe en tient lieu (typographie française, rendu des processeurs CSL) : « LÉNINE, Vladimir. *Que faire ?* Paris : Seuil. 1966. », « … *Que faire ? Op. cit.* p. 12. ». |
| T-19 | **Plage de pages : trait d'union insécable** (U+2011), en note et en bibliographie, comme les plages du guide (p. 4 et 6 : « p. 103‑110 ») : « *Op. cit.* p. 45‑47 ». |
| T-20 | **Indication qui n'est pas une page** (« chap. 3 », « note 2 ») : imprimée telle que saisie, avec la ponctuation d'une page (T-21, T-09) : « … *Op. cit.* chap. 3. » ; « p. » n'est ajouté que devant un nombre ou une plage. La CSL (l. 412) met « p. » devant toute indication après *Op. cit.* : défaut non repris (elle-même imprime le bon libellé après *Ibid.*, l. 229). |
| T-21 | **Règle générale de la page en note** : la page est précédée de « . », séparateur de zones de la CSL, qui se confond avec le point d'une abréviation : « *Ibid.* p. 46 », « *Op. cit.* p. 45 », « 2001. p. 45 » (T-16) ; donc, après un sigle (T-08), « DPT. p. 45. ». |
| T-22 | ***Ibid.* en tête d'une citation multiple**, comme la CSL (position `ibid` du premier élément quand la note précédente ne cite que cette œuvre) : A, puis `\footcite{A,B}` donne « *Ibid.* ; FITOUSSI, Jean-Paul. … » ; à l'inverse, après une note citant A et B, B seul donne *Op. cit.* (seq14). |
| T-23 | **Citation placée dans un champ de l'entrée citée** (`note = {Voir \cite{B}}`…) : **hors périmètre**, aucun rendu garanti (la CSL n'imprime pas `note` ; citations secondaires exclues de la v1, P-26). Le manuel le signale dans ses limites connues ; le document compile sans erreur. |
