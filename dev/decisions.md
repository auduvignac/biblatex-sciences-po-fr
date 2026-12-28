# Décisions du mainteneur

Réponses aux points ouverts de `cartographie/12-points-ouverts.md`, recueillies le 2026-12-20.
Ces décisions font foi pour tous les agents : un test ou une modification du style qui les contredit est une erreur.

## Hiérarchie des sources (T-24, 2026-12-23)

Toute décision ci-dessous doit pouvoir se déduire de cet ordre ; les exceptions sont nommées.

1. **Le guide 2026** (`citer-sources-rediger-bibliographie-fr.pdf`, septembre 2026), pour tout ce qu'il montre : la bibliographie, et la forme de la citation complète en note, qui la reprend (T-16). Ses **exemples** l'emportent sur ses **gabarits** (la ligne générique en tête de chaque type) ; quand deux exemples se contredisent, le **gabarit** départage, puis la bibliographie de la CSL (P-36). Pour la **ponctuation**, un écart isolé d'un exemple au gabarit est une coquille (T-28).
2. **La CSL `note-french`** (mise à jour du 2025-08-26), **par son rendu** et non par la seule lecture du XML, pour ce que le guide ne montre pas : le choix de la position (citation complète, *Ibid.*, *Op. cit.*), la forme abrégée, la page citée en note et sa ponctuation selon le type, le séparateur « ; », les plages de pages (locale fr-FR). La CSL auteur-date (2022) n'est pas utilisée.
3. **La typographie française**, pour les signes que ni le guide ni la CSL ne fixent : espaces (P-44 ; espace insécable entre un nombre et son abréviation, « 100 p. »), point final de note (T-09), point d'abréviation toujours gardé, pas de point après « ? » ou « ! » en italique (T-18).
4. **Défauts manifestes de la CSL non repris** (liste close) : absence d'espace après *Ibid.* (T-15), « p. » devant toute indication après *Op. cit.* (T-20).
5. **La cohérence interne**, pour ce qu'aucune source ne couvre : sigles (T-08, T-21, T-25), *Loc. cit.* (T-17), *Idem*, citations dans le corps du texte (T-05 à T-07, T-12, P-24, T-27), options (T-10).

**Exceptions explicites** à l'ordre : P-27 (années croissantes, contre la CSL), T-26 (champ `note` imprimé, que la CSL n'imprime pas), T-27 (citations dans le corps du texte de forme note, alors que le guide y demande « (Auteur, année) »), T-31 (« vol. 3 » avec espace, contre le guide et la CSL), T-33 (« *Ibid.* chap. 3 » répété, contre la CSL), T-37 (« consultée le » pour une vidéo, contre l'exemple du guide), T-36 (« 1<sup>re</sup> éd. », contre la CSL).

**Espace devant le numéro de page** (rang 2, 2026-12-23 ; corrigé le 2026-12-26) : celle de la CSL. Pour une page **citée** dans une citation complète, espace **fine** insécable (« 2001. p. 45 », CSL l. 228 et 251, macro `yearpage`). Pour les pages **de la partie** (chapitre, article, entrée de dictionnaire), en citation complète comme en bibliographie, espace insécable **normale** (« 2010, p. 10‑20 ») : la CSL (l. 256-259, 272-275) et le guide (p. 4 et 6) y mettent une espace ordinaire, rendue insécable (typographie). De même après *Ibid.*, *Op. cit.* et un sigle (« *Ibid.* p. 45 », CSL l. 394, 412). La version du 23 étendait à tort la fine aux pages de la partie.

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
| P-02, P-35 | **La CSL Zotero `note-french` fait autorité pour ce qui est propre aux notes** (choix et forme d'*Ibid.* et d'*Op. cit.*, page citée), au rang 2 de la hiérarchie (T-24) ; le guide 2026 l'emporte pour ce qu'il montre. Ce qu'elle ne prévoit pas (*Idem*, *Loc. cit.*) devient optionnel ou disparaît (voir lot 2). |
| P-36 | **En cas de contradiction dans le guide, les exemples l'emportent sur les gabarits** pour le contenu, et pour la ponctuation quand deux exemples concordent (T-28) ; quand deux exemples se contredisent, le gabarit départage, puis la bibliographie de la CSL (T-24, 2026-12-23). Exemple, les rapports de la p. 4 : les deux exemples écrivent « Rapport n°(2022)5064306 », « Rapport 1406 », sans les deux-points du gabarit (« Rapport : N° du rapport ») : les exemples l'emportent, « Rapport » puis le numéro tel que saisi ; ils divergent sur la ponctuation après le titre (virgule, point) et avant l'année (point, virgule) : le gabarit départage, des points. |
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
| P-06 | Conséquence de la CSL (rang 2 de T-24 : elle ignore la mise en page) : *Ibid.* reste autorisé sur une nouvelle page. |
| P-04 | `gender` ne sert qu'à l'option *Idem* : non obligatoire ; valeur invalide à signaler dans le manuel. |

## Lot 3 — Noms

| Points | Décision |
|---|---|
| P-16 | **Petites capitales par défaut**, institutions comprises (« EUROPEAN COMMISSION »), comme le guide imprimé (vérifié sur image : `pdftotext` rend les petites capitales en majuscules) ; une option passe en MAJUSCULES, hors guide. |
| P-16 | **Seul le premier nom est inversé** : « RINDE, Erik et Stein ROKKAN ». |
| P-15 | **3 noms puis *et al.*** (comme la CSL) ; corriger le réglage inopérant (`\ExecuteBibliographyOptions{maxnames=3,minnames=3}`), qui reste modifiable par l'utilisateur. |
| P-14 | Ouvrage sans auteur avec directeurs : **« BONIN, Hubert et Bertrand BLANCHETON (dir.). Titre… »**. |

## Lot 4 — Périmètre et champs

| Points | Décision |
|---|---|
| P-26 | **v1 : tous les types du guide 2026** — presse (gabarit propre), dictionnaires/encyclopédies (`@inreference`), prompts d'IA, cartes, brevets. Citations secondaires : non retenues pour la v1 (le guide, p. 7, exclut la source originale de la bibliographie et prescrit une forme « cité dans » pour le texte et les notes, non implémentée). |
| P-25, P-10 | **Types biblatex hors guide** (`@misc`, `@inproceedings`, `@collection`, `@unpublished`, `@inbook`…) : rattachés à la forme Sciences Po la plus proche, avec les mêmes formats de champ. |
| P-09 | **Films** : déclarer `director` dans le modèle de données (nom en tête) ; `author` accepté en repli. Distributeur optionnel (T-29). |
| P-12 | **Thèses** : `discipline` imprimé s'il est présent (« Thèse de doctorat : Science politique ») ; corriger le manuel. |

## Lot 5 — Bibliographie et typographie

| Points | Décision |
|---|---|
| P-27 | Œuvres d'un même auteur : **années croissantes** (exception explicite à la CSL, qui trie par années décroissantes, l. 440 ; confirmé par le mainteneur le 2026-12-23). |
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
| P-28 | Articles : « p. 7 » (et non « pp. ») ; ponctuation après la revue selon le guide (« vol. 3 », T-31 ; « nº 1 », espace insécable), en bibliographie **et** en citation complète en note (T-16) : « « Titre ». *Revue*. » (et non la virgule de la CSL, l. 150-154). |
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
| T-01 (seq13) | **Une note sans citation interrompt *Ibid.*** : A, note libre, A donne « DUPONT, Jean. *Premier livre*. *Op. cit.* » (*Ibid.* renvoie à la note précédente ; confirmé par le mainteneur le 2026-12-23). C'est aussi le rendu de la CSL par citeproc-js, le moteur de Zotero (essai avec la version 2.4.63, 2026-12-26) : la rédaction précédente y voyait à tort une exception à la CSL. |
| T-02 (seq26) | ***Ibid.* avec majuscule partout**, y compris au milieu d'une note après « ; » (CSL : `capitalize-first` sans condition) : « … 100 p. ; *Ibid.* ; *Ibid.* p. 45. » (formes de T-15 et T-16) |
| T-03 (seq27) | **Sans objet** : `refsection` sert à mutualiser le code du manuel et ne relève pas du gabarit bibliographique ; l'isolement des exemples est réglé par P-22. Cas retiré des tests. |
| T-04 (seq17, seq19) | ***Op. cit.* d'un rapport ou d'une page web sans auteur personne** : comme pour un auteur, l'élément de tête de la citation complète, puis le titre court et *Op. cit.* (petites capitales P-16, points P-35) : « INSEE. *Démographie*. *Op. cit.* » (sigle `shortinstitution` s'il existe) ; « PRÉSIDENCE DE LA RÉPUBLIQUE. « Entrez dans la boutique ». *Op. cit.* » |
| T-05 (seq15, seq16) | **« Déjà cité » commun au texte et aux notes, mais *Ibid.* ne renvoie qu'à la note précédente** : une œuvre citée en entier dans le texte (`\cite`, `\fullcite`) ne l'est pas de nouveau en note, et inversement. `\cite{A}` dans le texte puis `\footcite{A}` donne « DUPONT, Jean. *Premier livre*. *Op. cit.* » en note ; `\footcite{A}` puis `\cite{A}` donne la même chose dans le texte (T-07). Une citation du texte entre deux notes citant A n'interrompt pas *Ibid.* |
| T-06 (seq23) | **Pas de point final pour une citation dans le corps du texte**, quelle que soit la commande (extension de P-24 à `\cite`) : la ponctuation appartient à la phrase. |
| T-07 (seq23) | **Pas d'*Ibid.* dans le corps du texte** : deux `\cite{A}` successifs dans le texte donnent « DUPONT, Jean. *Premier livre*. *Op. cit.* » ; *Ibid.* est réservé aux notes. |
| T-08 (seq24) | **Sigle (`shorthand`) conservé** : première citation complète suivie de « (ci-après DPT) », **avant** le point final (« … Paris : Seuil. 2004 (ci-après DPT). », forme du guide, T-16) ; ensuite « DPT » seul, y compris à la place d'*Ibid.* ; avec une page, voir T-21 et T-25. |
| T-09 | **Toute note se termine par un point**, y compris après une locution suivie d'une page : « *Ibid.* p. 46. », « DUPONT, Jean. *Premier livre*. *Op. cit.* p. 45. » (formes de T-14 et T-15 ; comme `\footfullcite`, P-24 ; la CSL n'a pas de suffixe de note). |
| T-10 | **Options du style `idem` et `loccit`** (booléens, `false` par défaut) pour réactiver *Idem* (P-03) et *Loc. cit.* (P-21) : `\usepackage[style=sciencespo,idem=true]{biblatex}`. Elles règlent les trackers en interne ; `idemtracker` et `loccittracker` de biblatex restent utilisables. |
| T-11 | **Les écarts connus font échouer la CI** tant qu'il en reste (job `conformite` rouge) : on les réduit au fur et à mesure. La fusion reste possible (`main` sans statut obligatoire) et l'archive CTAN se construit (`make ctan` tolère les écarts connus, jamais les régressions ni les erreurs ; job `non-regression`). |
| T-12 | **`\textcite` est pris en charge** : le nom de l'auteur s'imprime dans la phrase **dans l'ordre naturel, sans petites capitales** (« Jean Dupont¹ montre que… »), suivi de l'appel de note ; la note contient la citation, comme avec `\footcite`. |
| T-13 | **Espace insécable dans « *Op. cit.* »**, comme la CSL (`Op.&#160;cit.`) : la locution ne se coupe jamais en fin de ligne. *(T-13 maintenait aussi la virgule devant la page ; elle est supprimée par T-14 : « *Op. cit.* p. 45 ».)* |
| T-14 | **Les notes suivent la CSL `note-french` pour ce qui leur est propre, par son rendu** ; la bibliographie et la forme de la citation complète suivent le guide 2026 (hiérarchie T-24). Conséquence pour *Op. cit.* avec page : **pas de virgule** (CSL l. 401 et 412), « DUPONT, Jean. *Premier livre*. *Op. cit.* p. 45. ». Écarts au rendu de la CSL : ceux des rangs 3 et 4 de T-24 (T-09, T-15, T-18, T-20, P-44 : insécable avant « : », fine insécable avant « ; », alors que la CSL met une espace sécable avant « : » et une insécable avant « ; »), les exceptions P-27 et T-26, et ce que la CSL ne connaît pas (T-08, T-17, T-21, T-25). |
| T-15 | ***Ibid.* avec page : « *Ibid.* p. 46 »**, sans virgule, comme la CSL (l. 393-395 : terme, puis « p. » et la page). La CSL n'a aucun séparateur entre « Ibid. » et « p. » (« Ibid.p. 46 ») : oubli corrigé par une espace simple. Vaut aussi pour les rapports. |
| T-16 | **Citation complète en note et dans le texte : forme de la bibliographie du guide** (T-24, rang 1 ; décision du 2026-12-23, qui remplace la ponctuation du bloc `citation` de la CSL) : « DUPONT, Jean. *Premier livre*. Paris : Seuil. 2001. 100 p. », espace insécable entre le nombre et « p. » (typographie) ; titre d'article suivi d'un point (P-28), titre de page web entre guillemets (guide p. 7). **Page citée** (le guide n'en montre pas : rendu de la CSL) : elle remplace le nombre de pages (livre, rapport) ou les pages de la partie (chapitre, article, entrée de dictionnaire ; CSL l. 249-259, 266-276) ; « . » devant la page pour un livre, un rapport ou un article (« 2001. p. 45 », espace fine insécable entre « p. » et le numéro ; macro `yearpage` pour le livre et le rapport, suffixe de la macro `edition`, l. 422, pour l'article), virgule pour un chapitre ou une entrée de dictionnaire (« 2010, p. 15 », CSL l. 239-242, comme le guide « Droz. 2017, p. 103‑110 ») ; presse : à décider avec le lot presse. **Place** (2026-12-26) : celle du nombre de pages ou des pages de la partie, sans déplacer le reste : avant l'URL, et avant la collection d'un livre (« 2005. p. 45. (Collection). ») ; pour un rapport, dont la collection suit l'année, « 2020 (Séries chronologiques). p. 12. ». La CSL la place aussi avant l'URL, mais n'imprime pas la collection en note. Avec plusieurs œuvres (`\footcite[45]{A,B}`), la page ne vaut que pour la dernière. Dans le texte, pas de point final ajouté (T-06), mais le point d'abréviation reste (« 100 p. »). |
| T-17 | ***Loc. cit.* séparé par un point**, comme *Op. cit.* (P-35) : « LECA, Jean. « Les 50 ans de la RFSP ». *Loc. cit.* ». La CSL ne connaît pas *Loc. cit.* (désactivé par défaut, P-21, réactivé par l'option `loccit`, T-10) ; la cohérence avec *Op. cit.* l'emporte (décision du mainteneur, 2026-12-23, relecture de la PR #49). L'espace de « Loc. cit. » n'est pas décidée. |
| T-18 | **Titre qui finit par « ? » ou « ! »** (issue #50) : entre guillemets, le point qui sépare les zones **suit le guillemet fermant**, comme dans le guide (p. 7 : « … boutique de l'Élysée ! ». 2018. »), en note comme en bibliographie, et aussi en fin de note (T-09 : « … guerre ? ». ») ; en italique, **pas de point**, le signe en tient lieu (typographie française ; rendu de pandoc-citeproc, Zotero non vérifié), y compris en fin de note, exception explicite à T-09 (2026-12-23) : « LÉNINE, Vladimir. *Que faire ?* Paris : Seuil. 1966. », « … *Que faire ? Op. cit.* p. 12. ». |
| T-19 | **Plage de pages : trait d'union insécable** (U+2011), en note et en bibliographie, comme les plages du guide (p. 4 : « p. 103‑110 », « p. 1‑5 » ; p. 6 : « p. 24‑26 ») et le délimiteur de la locale CSL fr-FR : « *Op. cit.* p. 45‑47 ». Les plages abrégées sont **développées**, comme la CSL (`page-range-format="expanded"`, l. 2) : « 45-7 » donne « 45‑47 » (2026-12-23 ; si biblatex ne le permet pas proprement, la limite est documentée). |
| T-20 | **Indication qui n'est pas une page** (« chap. 3 », « note 2 ») : imprimée telle que saisie, avec la ponctuation d'une page (T-21, T-09) : « … *Op. cit.* chap. 3. » ; « p. » n'est ajouté que devant un nombre ou une plage. La CSL (l. 412) met « p. » devant toute indication après *Op. cit.* et perd le libellé (« *Op. cit.* p. 3 ») : défaut non repris (elle imprime le bon libellé après *Ibid.*, l. 394, et dans la citation complète, l. 229). |
| T-21 | **Page après une locution ou un sigle** : la page est précédée de « . », qui se confond avec le point d'une abréviation : « *Ibid.* p. 46 » (T-15), « *Op. cit.* p. 45 » (CSL l. 401, 411-412), donc, après un sigle (T-08, analogie), « DPT. p. 45. ». Dans une citation complète, la ponctuation devant la page dépend du type (T-16). *(Rédaction du 2026-12-23, qui limite la « règle générale » du premier jet.)* |
| T-22 | ***Ibid.* selon la position de la CSL** : *Ibid.* en tête d'une citation multiple quand la citation précédente ne cite que cette œuvre (A, puis `\footcite{A,B}` donne « *Ibid.* ; FITOUSSI, Jean-Paul. … ») ; à l'inverse, après une note citant A et B, B seul donne *Op. cit.* (seq14). **La note précédente doit citer cette œuvre et aucune autre**, quelle que soit la commande (2026-12-26) : même résultat après `\footcite{A,B}`, `\footnote{\cite{A} ; \cite{B}}` ou `\footnote{\cite{B} ; voir \citetitle{A}}`, comme citeproc-js, le moteur de Zotero, pour les deux premiers (2.4.63) ; à l'intérieur d'une note, la citation se compare à celle qui la précède. `\citetitle` et `\citeauthor` comptent comme des citations, avec ou sans page, et `\mancite` comme une autre œuvre. La « note précédente » est celle qui précède réellement dans le document, même si la numérotation repart à 1 : *Ibid.* est donc possible de la dernière note d'un chapitre à la première du suivant (la CSL ignore les chapitres, comme les pages, P-06), mais une note libre entre les deux donne *Op. cit.* (T-01 ; 2026-12-26, issue #56). Les notes de fin (`\pagenote`, `endnotes`) suivent les mêmes règles, dans une série distincte des notes de bas de page. Deux précisions (2026-12-26) : après `\footnote{\cite{A} ; \cite{A}}`, A donne *Ibid.*, alors que citeproc-js donne *Op. cit.* (la note ne cite que A : aucune ambiguïté) ; après `\footnote{Voir \citetitle{B}}`, B déjà cité garde *Op. cit.*, plus prudent, si la citation d'avant était celle d'une autre œuvre. **Pas d'*Ibid.* sans page après une citation avec page** : A[45], puis A, donne « DUPONT, Jean. *Premier livre*. *Op. cit.* » (2026-12-23). |
| T-23 | **Citation placée dans un champ de l'entrée citée** (`note = {Voir \cite{B}}`…) : **hors périmètre**, aucun rendu garanti (un renvoi dans un champ n'est prévu ni par la CSL, qui n'imprime pas `note`, ni par le guide ; le style imprime `note`, T-26, mais n'y garantit pas le rendu d'une citation). Le manuel le signale dans ses limites connues ; le document compile sans erreur, ce que vérifie un cas « hors périmètre » des tests. |
| T-24 | **Hiérarchie des sources** (2026-12-23) : guide 2026, puis rendu de la CSL `note-french` pour ce que le guide ne montre pas, puis typographie française pour les signes, puis défauts de la CSL non repris (liste close), puis cohérence interne ; voir l'encadré en tête de ce fichier. |
| T-25 | **Sigle et page** (2026-12-23) : à la même page dans deux notes successives, « DPT. p. 45. » (et non « DPT. » seul : le sigle remplace l'auteur et le titre, pas le sens d'*Ibid.*) ; première citation avec page : « … Seuil. 2004. p. 45 (ci-après DPT). », la page dans la citation complète, « (ci-après …) » devant le point final (T-08). |
| T-26 | **Champ `note` imprimé** en bibliographie et dans les citations complètes (habitude des utilisateurs de biblatex), exception explicite à la CSL qui ne l'imprime pas (2026-12-23). **Place** : zone à part, séparée par « . », à la fin de la référence, après les pages et la collection et avant « URL : … [consulté le …] », pour ne pas déranger l'ordre du guide. |
| T-27 | **Citations dans le corps du texte** : la forme actuelle (citation de forme note, sans point final : T-05 à T-07, P-24) reste par défaut et se documente comme hors guide ; la forme auteur-date que le guide propose en alternative (p. 7 : « (Galvan, 1996, cité dans Müller, 1997, p. 234) ») est reportée à une option ultérieure (2026-12-23). |
| T-28 | **Exemples du guide : contenu et ponctuation** (2026-12-23, complète P-36). Le guide 2026 est plus complet dans ses exemples que dans ses gabarits. **Contenu** (éléments imprimés et leurs libellés) : les exemples l'emportent toujours sur le gabarit ; ainsi traducteur (« Traduit par Olivier MANNONI »), date d'origine (« [1927] 2018 »), plateforme (« ProQuest Ebook Central, 265 p. »), URL et date de consultation pour tous les types, « (dir.) » après les directeurs d'un ouvrage collectif ou d'une encyclopédie, « Rapport » suivi du numéro tel que saisi, sans deux-points (« Rapport 1406 »), lieu devant l'institution d'une carte (« Québec : Ministère… »), « Brevet » devant le numéro ; date de consultation en toutes lettres, même là où un exemple la donne en chiffres (prompt d'IA ; P-17). **Élément du gabarit absent des exemples** (format d'une vidéo, institution d'un brevet, distributeur d'un film…) : optionnel, imprimé s'il est renseigné, sans ponctuation orpheline (P-18) ; T-29 en est un cas. **Ponctuation** : un exemple l'emporte sur le gabarit quand il est confirmé par un second exemple **du même type** ou par la bibliographie de la CSL (2026-12-23) (chapitres et entrées de dictionnaire : « 2017, p. 103‑110 », virgule devant les pages, en bibliographie comme en note) ; un écart isolé est une coquille et le gabarit s'applique : virgule après le titre (PILKINGTON « …Russia, London », DELANOUE « …controverse, Thèse de doctorat », LECHNER « … », Libération »), guillemets non appariés (LECHNER), absence de point final (prompt d'IA). |
| T-29 | **Films : distributeur optionnel** (2026-12-23) : imprimé s'il est renseigné, à sa place dans le gabarit (« Titre. Distributeur. Année. Format. Durée. »), omis sinon, comme dans les deux exemples du guide (« CAPRA, Frank. *Mr. Smith goes to Washington*. 1939. DVD. 2 h 05 min. ») ; aucune ponctuation orpheline (P-18). |
| T-30 | **Nombre de pages d'un livre** (2026-12-23) : champ `pagetotal`, comme pour les rapports (convention de biblatex, export de Zotero), imprimé « 100 p. » avec espace insécable (« p. », ou l'unité de `bookpagination`, s'ajoute si la valeur se termine par un nombre, arabe ou romain, crochets compris : « VIII-204 p. », « env. 100 p. », « 204 [8] p. » ; toute autre valeur s'imprime telle quelle : « 204 p. », « 312 f. », « non paginé » ; 2026-12-26) ; `pages` saisi en texte (« 100 p. ») reste accepté en repli et s'imprime tel quel. `pages` sert aux plages (chapitres, articles). **Thèses** (2026-12-26) : de même, `pagetotal`, avec `pages` en repli (« 489 » ou « 489 p. »). |
| T-31 | **Volume : « vol. 3 »**, avec espace insécable (typographie française), **exception explicite** à T-24 : le guide (p. 4, « vol.3 nº 1 ») et la CSL (macro `volume`, l. 356-360) collent le numéro (2026-12-23). |
| T-32 | **Premier jour du mois : « 1 septembre »**, sans ordinal, comme le guide (p. 5, « [consulté le 1 septembre 2020] ») et la CSL (jour en chiffres, l. 138), contre l'usage de biblatex et de la typographie française (« 1er ») : application de T-24 (2026-12-23). |
| T-33 | **Même indication après *Ibid.*** (2026-12-26, précise P-19) : seule une **page ou une plage** identique à celle de la citation précédente est omise (« *Ibid.* »). Toute autre indication est répétée telle que saisie (T-20) : « *Ibid.* chap. 3. », « *Ibid.* p. 45, je souligne. ». Le style ne distingue pas un chapitre d'un commentaire de l'auteur, qui ne doit jamais disparaître. **Exception explicite** à la CSL, qui donne « *Ibid.* » seul pour « chap. 3 » cité deux fois. |
| T-34 | **Dates : champ habituel `date`** (2026-12-26, issue #58). **Page web : l'année seule**, comme le guide (p. 7 : « 2018 » pour une page datée du 24 septembre 2018) et la CSL (l. 316-318), y compris pour `pubdate`. **Article, revue ou presse : la date telle que saisie** (« 1959 », « septembre 2016 », « 16 septembre 2014 »), comme la CSL (l. 279-285 et 338-347) : le style ne distingue pas presse et revue. `pubdate` et `monthtext`, propres au style, l'emportent sur `date`. |
| T-35 | **`@online` sans `entrysubtype` : page web**, titre entre guillemets (2026-12-26, issue #58). Vidéos, podcasts et statistiques gardent le titre en italique, avec leur `entrysubtype` ; `@online` avec `journaltitle` ne change pas. |
| T-36 | **Édition en chiffres** : « 2<sup>e</sup> éd. », comme la CSL (macro `edition`, l. 323-334) ; la première s'écrit « 1<sup>re</sup> éd. », forme française, **exception explicite** à la CSL (« 1ère », l. 20) (décision du mainteneur, 2026-12-27) ; une édition en texte s'imprime telle quelle (guide p. 3) (2026-12-26, issue #58). |
| T-37 | **Vidéo : « [consultée le …] »**, accordé avec « vidéo » (décision du mainteneur, 2026-12-26, issue #58). **Exception explicite** au guide, dont l'exemple écrit « [consulté le 5 avril 2023] » (p. 6). Les autres types gardent « consulté le ». |
| T-38 | **Livre ou chapitre sans lieu ou sans éditeur** : « [s. l.] » et « [s. n.] », comme la CSL (macros `pub-place` et `publisher`, l. 186-213) : « *Titre*. [s. l.] : Éditeur. 2013. », « *Titre*. Paris : [s. n.]. 2013. » ; le guide ne montre pas ce cas (décision du mainteneur, 2026-12-27, issue #58). |
| T-39 | **Langue d'une référence : celle du document** : mentions, dates, guillemets et ponctuation suivent la langue de rédaction, comme le demande le guide (p. 3 : « Quelle que soit la langue des documents cités… »), même avec `autolang=other` et un `langid` étranger ; la langue de la source ne sert qu'à couper les mots en fin de ligne et à ponctuer **l'intérieur des titres** (P-38, P-44 : « *Policy Mix: Evidence from Rules* », « *Main Title: A Subtitle* » ; les guillemets autour du titre restent ceux du document) (précision du mainteneur, 2026-12-28). « SMITH, John et Ann DOE (dir.). *Edited book*. London : Cass. 2006. » Petites capitales dans toutes les langues (P-16). La traduction des mentions pour un document rédigé en anglais n'est pas couverte (décision du mainteneur, 2026-12-27, PR #60). |
| T-40 | **Ordre des noms** : le premier nom n'est inversé (« NOM, Prénom ») qu'**en tête de référence**, où il sert au classement ; partout ailleurs (traducteurs, éditeurs scientifiques, directeurs après le titre ou après « in »), tous les noms s'écrivent « Prénom NOM », qu'il y en ait un ou plusieurs : « Traduit par Olivier MANNONI et Claire MARTIN. » (guide p. 3 et 4 ; CSL, macros `author`, `editor` et `translator`, l. 48-74) (décision du mainteneur, 2026-12-28). Suivi : issue #64 (le style écrit encore « Traduit par MANNONI, Olivier »). |
| T-41 | **Articles : date, volume et numéro forment un seul bloc**, séparé de la revue et des pages par des points (guide p. 4 ; décision du mainteneur, 2026-12-28, issue #66 ; complète P-28 et T-31). **Virgule après la date**, avec ou sans volume : « *Revue*. 2015, vol. 3 nº 1. p. 1‑5. », « *Revue*. 2015, nº 241. p. 1‑5. » **Sans date** : « *Revue*. Vol. 3 nº 1. p. 1‑5. » **« nº » devant un nombre** : valeur qui commence par un chiffre (« 241 », « 62-63 », « 12 bis ») ou nombre romain ; toute autre valeur s'imprime telle que saisie (« 2015, S1. », « 2015, hors-série nº 2. »), avec une virgule après un volume (« 2015, vol. 3, hors-série. ») et une majuscule en tête de bloc, sans date ni volume (« *Revue*. Hors-série. »). **« p. » pour une ou plusieurs pages**, jamais « pp. » (P-28 confirmée : le guide écrit « p. 1‑5 », « p. 103‑110 », « p. 24‑26 »). |
