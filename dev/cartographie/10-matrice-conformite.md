# 10 — Matrice de conformité

**Résumé.**
- La matrice compte une ligne par règle normative. Les sources sont le guide 2026 (page physique du PDF), la CSL `note-french` (élément et ligne), et à titre secondaire le guide 2024 et le guide non daté.
- Elle couvre les 16 types du guide 2026, y compris les 6 que le style ne gère pas (cartes, dictionnaires, brevets, prompts d'IA, citations secondaires ; presse sans type dédié). Elle couvre aussi les règles générales, les citations répétées de la CSL et les locutions sans norme.
- Bilan : 93 règles, dont 39 conformes, 31 écarts, 9 non implémentées et 14 à vérifier (§ 4).

Colonnes :
- **ID** : identifiant stable `R-<type>-<nn>`.
- **Règle** : citation courte de la source.
- **Source** : `G26 p.N` (guide 2026), `G24 p.N`, `GND p.N` (non daté), `CSL l.N` (`documentation/sciences-po-ecole-doctorale-note-french.csl`).
- **Implémentation** : `fichier:ligne`, ou « aucune ».
- **Exemple** : `main.tex:l.` ou `fichier.bib:l.`, ou « aucun ».
- **Statut** : `conforme`, `écart`, `non implémenté` ou `à vérifier`.
- **Preuve** : `[code]`, `[observé]` (essais de `08` § 6) ou `[déduit]`.

Le guide imprime les noms en MAJUSCULES et les titres en italique. Les comparaisons ci-dessous portent sur l'ordre, la ponctuation, la typographie et les mentions.

## 1. Règles générales

| ID | Règle | Source | Implémentation | Exemple | Statut | Preuve |
|---|---|---|---|---|---|---|
| R-GEN-01 | « La bibliographie est présentée dans l'ordre alphabétique des noms d'auteurs » | G26 p.2 | `bbx:9-33` | `main.tex:1152` | écart : les entrées sans nom de tri viennent en tête ; tri sur des champs non imprimés (`organization`, `publisher`, `editor`) | [observé] |
| R-GEN-02 | « elle peut être structurée en rubriques… Au sein de chaque rubrique, … classement alphabétique » | G26 p.2 | aucune propre (filtres natifs de `\printbibliography`) | aucun | à vérifier | [déduit] |
| R-GEN-03 | Tri : clé `author`, puis `issued` **décroissant** | CSL l.438-441 | `bbx:25-27` (année croissante) | aucun | écart | [code] |
| R-GEN-04 | « NOM, Prénom » (nom en capitales) | G26 p.3 | `french.lbx:62-63` (petites capitales) | `livres.bib:24` | à vérifier : petites capitales, conformes à la CSL l.51 (`font-variant="small-caps"`), pas aux majuscules du guide | [observé] |
| R-GEN-05 | Auteurs multiples : « RINDE, Erik et Stein ROKKAN » (seul le premier est inversé) | G26 p.4 ; CSL l.50 (`name-as-sort-order="first"`) | `bbx:48-56` (tous inversés) | `articles.bib:25` | écart | [observé] |
| R-GEN-06 | *et al.* : 4 noms ou plus → les 3 premiers puis *et al.* | CSL l.389, 437 | `bbx:36-39` (inopérant) ; `minnames=1` effectif | aucun (4 noms réels) | écart | [observé] |
| R-GEN-07 | `and others` explicite : « HERMET, Guy, BADIE, Bertrand, BIRNBAUM, Pierre et al. » | GND p.2 | `bbx:62-69` | `livres.bib:58` | conforme | [observé] |
| R-GEN-08 | Auteur inconnu : « l'auteur (quand il est connu) » ; la référence commence alors par le titre (« Entrée sans auteur ») | G26 p.2, p.5 | drivers : `\printnames{author}` vide | `online.bib:68` | conforme (ponctuation initiale correcte) | [observé] |
| R-GEN-09 | Note : « l'auteur, le titre du document et la date de publication en note de bas de page » | G26 p.2 | première citation = citation complète (`vt1:124`) | `main.tex:326` | conforme ; les formes abrégées omettent la date, comme la CSL | [observé] |
| R-GEN-10 | Accès : « URL : … » | G26 p.3-7 | `bbx:201` (`\bibstring{url}` = « URL », `def:22`) | `livres.bib:76` | conforme | [observé] |
| R-GEN-11 | Date de consultation : « [consulté le 4 avril 2023] » (exemples) ; « [consulté le jj:mm/aa] » (gabarits) | G26 p.3-7 | `bbx:171-195` (`\mkbibmonth` → mois abrégé) ; l'option `urldate=long` n'est pas lue | `livres.bib:77` | écart : « 4 avr. 2023 » | [observé] |
| R-GEN-12 | Date de consultation au masculin pour tous les supports : « [consulté le 5 avril 2023] » (vidéo Has) | G26 p.6 | `bbx:191-193` (« consultée » si `video`) | `online.bib:21` | écart | [observé] |
| R-GEN-13 | Style aux usages de la langue de rédaction (« si l'on rédige en anglais, … style anglophone ») | G26 p.3 | `french.lbx` + surcharges françaises ; `autolang=other` | aucun `langid` | à vérifier (§ 7 de `04`) | [observé] |
| R-GEN-14 | Le style définit « la gestion des éléments affichés lorsqu'une référence est citée plusieurs fois » | G26 p.3 ; G24 p.2 | `vt1:103-125` | `main.tex:90-151` | à vérifier : aucune règle précise dans le guide ; voir R-CIT et R-LOC | [code] |

## 2. Règles par type du guide 2026

### 2.1 Livres — gabarit G26 p.3 : « NOM, Prénom. Titre de l'ouvrage. Edition. Ville de publication : Éditeur. Année de publication. Nombre de pages. (Collection). »

| ID | Règle | Source | Implémentation | Exemple | Statut | Preuve |
|---|---|---|---|---|---|---|
| R-LIV-01 | Ordre : auteur. titre. édition. ville : éditeur. année. pages. (collection). | G26 p.3 | `bbx:318-349` | `livres.bib:2-90` | conforme | [observé] |
| R-LIV-02 | Titre en italique | G26 p.3 ; CSL l.147-148 | `bbx:72` + `def:4-7` | `livres.bib:26` | conforme | [observé] |
| R-LIV-03 | « Traduit par Olivier MANNONI. » (Prénom NOM) | G26 p.3 | `bbx:325-329` ; alias `translator` → `sortname` (`authoryear.bbx:154`) | `livres.bib:37` | écart en bibliographie (« Traduit par Mannoni, Olivier ») ; conforme en citation complète | [observé] |
| R-LIV-04 | Mention d'édition : « Édition augmentée de 10 chapitres inédits. » | G26 p.3 | `bbx:78, 331` | `livres.bib:16` | conforme (contenu brut) | [observé] |
| R-LIV-05 | Édition numérique abrégée en ordinal (« 3e éd. ») | CSL l.323-331 | `bbx:78` (`#1\adddot`) | aucun | écart (« 3. ») | [observé] |
| R-LIV-06 | « Ville de publication : Éditeur. » | G26 p.3 | `bbx:333-335` | `livres.bib:6-7` | conforme si les deux champs sont présents ; « : » orphelin sinon | [observé] |
| R-LIV-07 | Année originale : « [1927] 2018. » | G26 p.3 ; CSL l.122-124 | `bbx:336-338` | `livres.bib:41` | conforme | [observé] |
| R-LIV-08 | « 119 p. » | G26 p.3 | `bbx:342` (`pages` brut, « p. » saisi dans la donnée) | `livres.bib:42` | conforme, par convention de saisie | [observé] |
| R-LIV-09 | Collection : « (Petite bibliothèque Payot, classiques). » | G26 p.3 | `bbx:343-346` | `livres.bib:43-44` | conforme | [observé] |
| R-LIV-10 | Collection numérotée : « (Points. Essais ; 430) » (GND) ; « (collection ; n˚ 430) » (CSL) | GND p.2 ; CSL l.378-386 | `bbx:346` (« , ») | `livres.bib:88-89` | écart (virgule), conforme au modèle G26 | [observé] |
| R-LIV-11 | E-book : « …Russia, London : Taylor & Francis. 1998. ProQuest Ebook Central, 265 p. URL : … [consulté le 4 avril 2023]. » | G26 p.3 | `bbx:339, 347` | `livres.bib:68-78` | écart (« Russia. London », « Central. 265 p. », date abrégée) | [observé] |
| R-LIV-12 | Ouvrage dirigé sans auteur : le directeur doit apparaître (règle générale : auteur connu) | G26 p.2 | aucune (`editor` non imprimé par `book`) | aucun | non implémenté | [observé] |

### 2.2 Rapports — gabarit G26 p.4 : « NOM, Prénom. Titre du rapport. Rapport : N° du rapport. Institution. Année de publication. Nombre de pages. »

| ID | Règle | Source | Implémentation | Exemple | Statut | Preuve |
|---|---|---|---|---|---|---|
| R-RAP-01 | Auteur institutionnel en tête : « EUROPEAN COMMISSION. » | G26 p.4 | `bbx:499-503` | `rapports.bib:13` | conforme (casse : texte normal, ni majuscules ni petites capitales) | [observé] |
| R-RAP-02 | Titre en italique | G26 p.4 ; CSL l.147 | `bbx:505` | `rapports.bib:4` | conforme | [observé] |
| R-RAP-03 | Mention du numéro : « Rapport : N° » (gabarit), « Rapport n°(2022)5064306 », « Rapport 1406 » (exemples), « Rapport 1406 » (CSL l.110-112) | G26 p.4 ; CSL l.105-114 | `bbx:507-512` (« Rapport nº … ») | `rapports.bib:5, 17, 26` | à vérifier (guide incohérent ; écart avec la CSL) | [observé] |
| R-RAP-04 | « Institution. Année. » | G26 p.4 | `bbx:513-526` | `rapports.bib:16` | conforme ; Claeys : guide « CESifo Group Munich, 2005 », style « Munich. 2005 » → écart mineur | [observé] |
| R-RAP-05 | « 134 p. » | G26 p.4 | `bbx:87, 531-533` | `rapports.bib:19` | conforme | [observé] |
| R-RAP-06 | Titre suivi d'une virgule : « 2021 Annual Activity Report, Rapport n°… » | G26 p.4 | `bbx:504-506` (« . ») | `rapports.bib:15` | écart (le gabarit du même guide met un point) | [observé] |
| R-RAP-07 | Série : « 2020 (Séries chronologiques) » | GND p.2 | `bbx:527` | `rapports.bib:8` | conforme | [observé] |
| R-RAP-08 | Organisme éditeur (`organization`) | G26 p.4 (« Institution ») | `bbx:514` (test de champ sur une liste) | aucun | non implémenté (jamais imprimé) | [observé] |

### 2.3 Chapitres — gabarit G26 p.4 : « NOM, Prénom. « Titre du chapitre » in Prénom NOM. Titre de l'ouvrage collectif. Lieu de publication : Éditeur. Année. Pages. (Collection) »

| ID | Règle | Source | Implémentation | Exemple | Statut | Preuve |
|---|---|---|---|---|---|---|
| R-CHA-01 | Titre du chapitre entre guillemets, sans point avant « in » | G26 p.4 ; CSL l.174-179 | `biblatex.def:580-582` ; `bbx:358` | `livres.bib:95` | conforme | [observé] |
| R-CHA-02 | « in Hubert BONIN et Bertrand BLANCHETON (dir.). » | G26 p.4 ; CSL l.25-28 | `bbx:359-362`, `bbx:97-100` | `livres.bib:110` | conforme | [observé] |
| R-CHA-03 | Titre de l'ouvrage en italique | G26 p.4 | `bbx:74` | `livres.bib:111` | conforme | [observé] |
| R-CHA-04 | « Genève : Droz. 2017, p. 103‑110. » | G26 p.4 | `bbx:365-375` (« 2017. p. ») | `livres.bib:112-115` | écart (point au lieu de virgule) | [observé] |
| R-CHA-05 | « (Publications d'histoire économique et sociale internationale). » | G26 p.4 | `bbx:376-379` | `livres.bib:120` | conforme | [observé] |
| R-CHA-06 | URL + consultation | G26 p.4 | `bbx:380` | `livres.bib:126-127` | conforme, hors format de date (R-GEN-11) | [observé] |
| R-CHA-07 | Directeur absent : pas de « in » orphelin | G26 p.4 (implicite) | `bbx:359` (inconditionnel) | aucun | écart (« in. ») | [observé] |

### 2.4 Articles de revues — gabarit G26 p.4 : « NOM, Prénom. « Titre de l'article ». Titre de la revue. Date de publication, volume numéro. Pages. »

| ID | Règle | Source | Implémentation | Exemple | Statut | Preuve |
|---|---|---|---|---|---|---|
| R-ART-01 | Titre entre guillemets, suivi d'un point | G26 p.4 | `biblatex.def:580-582` ; `bbx:395-396` | `articles.bib:27` | conforme | [observé] |
| R-ART-02 | Revue en italique suivie d'un **point** : « … Resolution. 1959, » | G26 p.4 | `bbx:397-399` (« , ») | `articles.bib:28` | écart | [observé] |
| R-ART-03 | « 1959, vol.3 no 1. » (volume et numéro sans virgule, point final) | G26 p.4 | `bbx:400-403` (« vol. 3, nº 1, ») | `articles.bib:29-31` | écart | [observé] |
| R-ART-04 | Pages : « p. 1‑5. » | G26 p.4 ; GND p.2 | `bbx:404-411` (« pp. » si `\iffieldpages`) | `articles.bib:32` | écart (« pp. 1-5 », y compris pour une seule page) | [observé] |
| R-ART-05 | Mois textuel : « fév.-avr. 2001 » | GND p.2 | `bbx:400` (`monthtext`) | `articles.bib:6` | conforme | [observé] |
| R-ART-06 | Ni virgule ni point orphelins quand volume, numéro ou pages manquent | G26 p.4 (implicite) | `bbx:399, 401` (inconditionnels) | aucun | écart (« Revue X, 2013, ») | [observé] |
| R-ART-07 | Titre anglais sans espace avant « : » (« Conflicts: Introduction ») | G26 p.4 | `babel` français (espace fine automatique) ; pas de `langid` | `articles.bib:27` | écart | [observé] |
| R-ART-08 | Revue institutionnelle avec dossier (règle propre à `main.tex`, absente du guide) | `main.tex:912, 929` | `bbx:279-290, 414-424` | `articles.bib:59-73` | conforme à `main.tex` ; `subtitle` perdu | [observé] |

### 2.5 Articles de presse — gabarit G26 p.5 : « NOM, Prénom. « Titre de l'article ». Titre de presse. Date de publication. Pages. »

| ID | Règle | Source | Implémentation | Exemple | Statut | Preuve |
|---|---|---|---|---|---|---|
| R-PRE-01 | Représentation d'un article de presse | G26 p.5 | `@article` + `monthtext` (pas de type ni de sous-type dédiés) | `articles.bib:48-56` | à vérifier | [code] |
| R-PRE-02 | « Libération. 16 septembre 2014. URL : … » (gabarit) ; l'exemple écrit « », Libération. » | G26 p.5 | `bbx:397-401, 425` (« Libération, 16 septembre 2014, URL ») | `articles.bib:51-52` | écart | [observé] |
| R-PRE-03 | Pages de presse | G26 p.5 | `bbx:404-411` | aucun | à vérifier (« pp. ») | [déduit] |

### 2.6 Thèses et mémoires — gabarit G26 p.5 : « NOM, Prénom. Titre du document. Niveau. Ville : Etablissement de soutenance. Année. Nombre de pages. »

| ID | Règle | Source | Implémentation | Exemple | Statut | Preuve |
|---|---|---|---|---|---|---|
| R-THE-01 | Titre en italique | G26 p.5 | `bbx:73` | `theses.bib:14` | conforme | [observé] |
| R-THE-02 | Niveau après le titre : « . Niveau. » (gabarit) ; « controverse, Thèse de doctorat. » (exemple) | G26 p.5 ; CSL l.162-166 (« , ») | `bbx:436-438` (« . ») | `theses.bib:15` | à vérifier (gabarit conforme ; exemple et CSL en écart) | [observé] |
| R-THE-03 | « Rennes : Rennes 2. 2018. » | G26 p.5 | `bbx:439-451` | `theses.bib:16-18` | conforme | [observé] |
| R-THE-04 | « 489 p. » | G26 p.5 | `bbx:81-86, 452-454` | `theses.bib:19` | conforme | [observé] |
| R-THE-05 | Discipline : « Thèse d'Etat : Histoire : Paris » | GND p.3 | aucune (`discipline` déclaré, jamais imprimé) | `theses.bib:5` | non implémenté | [observé] |

### 2.7 Statistiques — gabarit G26 p.5 : « NOM, Prénom. Titre. Base de données. Année. URL : [consulté le jj:mm/aa]. »

| ID | Règle | Source | Implémentation | Exemple | Statut | Preuve |
|---|---|---|---|---|---|---|
| R-STA-01 | « GLOBALWEBINDEX. COVID-19… Statista. 2020. URL : … » | G26 p.5 | `bbx:264-277` (branche par défaut) | `online.bib:1-9` | conforme (ordre, ponctuation) | [observé] |
| R-STA-02 | Responsable institutionnel en capitales | G26 p.5 | `\printlist{institution}` (texte normal) | `online.bib:3` | écart (casse) | [observé] |
| R-STA-03 | Titre en italique | G26 p.5 | `bbx:245` | `online.bib:4` | conforme | [observé] |

### 2.8 Cartes — gabarit G26 p.5 : « NOM, Prénom. Titre. Echelle. Institution. Année. »

| ID | Règle | Source | Implémentation | Exemple | Statut | Preuve |
|---|---|---|---|---|---|---|
| R-CAR-01 | Gabarit complet, échelle comprise (« Echelle 1 : 1 500 000 ») | G26 p.5 ; CSL l.91-97 | aucune (pas de type `map` ; `@misc` hérité : « Avramtchev, Luben (1986). *Carte…*. Echelle… ») | aucun | non implémenté | [observé] |

### 2.9 Entrées de dictionnaire ou d'encyclopédie — G26 p.5-6

| ID | Règle | Source | Implémentation | Exemple | Statut | Preuve |
|---|---|---|---|---|---|---|
| R-DIC-01 | Sans auteur : « « Titre de l'entrée » in Titre de l'encyclopédie. Ville : Éditeur. Année. Pages. » | G26 p.5 | `@inreference` → alias du driver `incollection` (`standard.bbx:748`), sans les formats `[incollection]` | aucun | non implémenté (« *Art collection* in. … 2009. p. URL : url : … ») | [observé] |
| R-DIC-02 | Avec auteur : « SUWAJ, Patrycja J. « Administration Theory » in Bertrand BADIE… (dir.). … SAGE. 2011, p. 24‑26. » | G26 p.6 | idem | aucun | non implémenté (« (director) », « p. p. 24-26 », titre en italique) | [observé] |

### 2.10 Films (DVD) — gabarit G26 p.6 : « NOM, Prénom. Titre du film. Distributeur. Année. Format. Durée. »

| ID | Règle | Source | Implémentation | Exemple | Statut | Preuve |
|---|---|---|---|---|---|---|
| R-FIL-01 | « CAPRA, Frank. Mr. Smith goes to Washington. 1939. DVD. 2 h 05 min. » | G26 p.6 | `bbx:462-477` | `films.bib:1-9` | écart (« , réal. » ajouté ; « [DVD] » après le titre au lieu de « DVD. » après l'année) | [observé] |
| R-FIL-02 | Réalisateur en position d'auteur | G26 p.6 | `bbx:465-467` (`director` absent du datamodel) | `films.bib:2` | écart : un réalisateur saisi seulement dans `director` est perdu | [observé] |
| R-FIL-03 | Distributeur, puis « . Année » | G26 p.6 | `bbx:472` (« Alcome, 2003 ») | `films.bib:6-7` | écart (virgule, conforme à GND p.3) | [observé] |

### 2.11 Vidéos en ligne — gabarit G26 p.6 : « NOM, Prénom. Titre de la vidéo. Année. Format. Durée. URL : [consulté le jj:mm/aa]. »

| ID | Règle | Source | Implémentation | Exemple | Statut | Preuve |
|---|---|---|---|---|---|---|
| R-VID-01 | « HAS, Chandra. Zotero… 2016. 7:09. URL : … » (sans plateforme) | G26 p.6 | `bbx:264-277` (plateforme insérée : « YouTube. 2016. 7:09. ») | `online.bib:21-30` | écart (plateforme ; conforme à GND p.3 « YouTube, 12 juin 2017 ») | [observé] |
| R-VID-02 | Titre en italique | G26 p.6 | `bbx:245` | `online.bib:24` | conforme | [observé] |
| R-VID-03 | Durée « 7:09 » | G26 p.6 | `bbx:111-128` (`\NoAutoSpacing`) | `online.bib:27` | conforme | [observé] |

### 2.12 Podcasts — gabarit G26 p.6 : « NOM, Prénom. Titre du podcast. Durée. (Titre de la collection ou de la série). URL : [consulté le jj:mm/aa]. »

| ID | Règle | Source | Implémentation | Exemple | Statut | Preuve |
|---|---|---|---|---|---|---|
| R-POD-01 | « FRANCE CULTURE. La France reconnaît… 15 min. (Guerre en Ukraine, le podcast). URL : … » | G26 p.6 | `bbx:255-262` (« Radio France. 1 fév. 2023. » ajoutés) | `online.bib:32-42` | écart | [observé] |
| R-POD-02 | Responsable = éditeur (« FRANCE CULTURE ») | G26 p.6 | `bbx:237-238` (`publisher`) | `online.bib:34` | conforme | [observé] |

### 2.13 Brevets — gabarit G26 p.7 : « NOM, Prénom. Titre du brevet. Institution. N° de brevet. N° de priorité. Date. »

| ID | Règle | Source | Implémentation | Exemple | Statut | Preuve |
|---|---|---|---|---|---|---|
| R-BRE-01 | Gabarit complet (« Brevet FR3127052A1. FR2109702A·2021-09-15. ») | G26 p.7 ; CSL l.107-109 | aucune (`@patent` hérité, `standard.bbx:502` : « Parienti, Raoul (15 sept. 2021). « Système… ». Brev. franç. FR3127052A1. url : … (visité le …) ») | aucun | non implémenté | [observé] |

### 2.14 Pages web — gabarit G26 p.7 : « NOM, Prénom. « Titre de la page web ». Date de publication. URL : [consulté le jj:mm/aa]. »

| ID | Règle | Source | Implémentation | Exemple | Statut | Preuve |
|---|---|---|---|---|---|---|
| R-WEB-01 | « PRÉSIDENCE DE LA RÉPUBLIQUE. « Entrez dans… ! ». 2018. URL : … » | G26 p.7 | `bbx:236-253` | `online.bib:77-84` | conforme (hors casse et date de consultation) | [observé] |
| R-WEB-02 | Titre entre guillemets, suivi d'un point | G26 p.7 | `bbx:244` | `online.bib:80` | conforme | [observé] |
| R-WEB-03 | Date de publication complète | G26 p.7 | `bbx:131-143` (mois abrégé) | `online.bib:90` | écart (« 12 oct. 2023 ») | [observé] |

### 2.15 Prompts d'IA conversationnelle — gabarit G26 p.7 : « Société. Nom de l'application, Version. Réponses aux questions de l'auteur. URL : [consulté le jj:mm/aa]. »

| ID | Règle | Source | Implémentation | Exemple | Statut | Preuve |
|---|---|---|---|---|---|---|
| R-IA-01 | « OPENAI. CHATGPT 3. Réponses aux questions de l'auteur. URL : https://chat.openai.com/ [consulté le 18/01/2024] » | G26 p.7 | aucune (`@online` + `organization` + `note` → « *ChatGPT 3*. URL : … » : société et mention perdues) | aucun | non implémenté | [observé] |

### 2.16 Citations secondaires — G26 p.7

| ID | Règle | Source | Implémentation | Exemple | Statut | Preuve |
|---|---|---|---|---|---|---|
| R-SEC-01 | « (Auteur, année, cité dans Auteur, année, page) » dans le texte, ou en note « suivant le style choisi » | G26 p.7 | aucune (prénote libre possible) | aucun | non implémenté | [code] |
| R-SEC-02 | Seule la source consultée figure dans la bibliographie | G26 p.7 | dépend de l'usage (`\nocite`, citations) | aucun | à vérifier | [déduit] |

## 3. Citations répétées et locutions

### 3.1 Normées par la CSL `note-french` (`<citation>`, l.389-436)

| ID | Règle | Source | Implémentation | Exemple | Statut | Preuve |
|---|---|---|---|---|---|---|
| R-CIT-01 | Première citation : forme complète (`<else>`) | CSL l.415-433 | `vt1:124` (`cite:full` → driver) | `main.tex:326` | conforme quant au principe | [observé] |
| R-CIT-02 | Première citation : ponctuation CSL (« Paris : Seuil, 2001. 100 p. ») | CSL l.423-428 | drivers (« Seuil. 2001. ») | `livres.bib:24-31` | écart (conforme au guide) | [observé] |
| R-CIT-03 | Position `ibid` : « *Ibid.* » (italique, capitale initiale) | CSL l.397-399 | `vt1:156-162` ; `def:16` ; `cbx:8` | `main.tex:327` | conforme | [observé] |
| R-CIT-04 | Position `ibid-with-locator` : *Ibid.* + « p. » + locator | CSL l.392-396 | `cbx:53-69` (« *Ibid.*, p. 46 ») | `main.tex:328` | à vérifier : la CSL n'a pas de délimiteur (« *Ibid.*p. 46 » avec `pandoc-citeproc`) | [observé] |
| R-CIT-05 | Même locator répété → `ibid` sans page | CSL (sémantique des positions) | `vt1:160-161` + option `ibidpage` | `main.tex:327` | écart par défaut (« *Ibid.*, p. 15 ») ; conforme avec `ibidpage=true` | [observé] |
| R-CIT-06 | `subsequent` : « AUTEUR. Titre court. *Op. cit.* p. locator » (délimiteur « . ») | CSL l.400-414 | `vt1:116-120` ; `cbx:150-161` | `main.tex:330` | écart (« Dupont, Jean, *Premier livre*, *Op. cit.*, p. 45 ») | [observé] |
| R-CIT-07 | Titre court en italique pour `book`/`report`/`thesis`/`motion_picture`…, entre guillemets sinon | CSL l.403-410 | `cbx:11-24` (`cbx:opcitlabel`) | `livres.bib:24` | conforme | [observé] |
| R-CIT-08 | `subsequent` dès qu'il ne s'agit pas d'un *ibid*, même après une autre œuvre du même auteur | CSL l.400 | `bsty:2994-3028` (`\ifopcit` par auteur) | aucun | écart (« Dupont, Jean, *Premier livre*. » sans *Op. cit.*) | [observé] |
| R-CIT-09 | Terme `cited` = « Op. cit. » en italique | CSL l.23, 411 | `def:17` ; `cbx:152, 159` | `main.tex:330` | conforme | [observé] |
| R-CIT-10 | Délimiteur entre citations « ; » | CSL l.390 | `biblatex.def:97` | aucun | conforme ; mais le « ; » disparaît après un champ qui se termine par un point (« 100 p. Fitoussi ») | [observé] |
| R-CIT-11 | *et al.* en citation : 4 → 3 + *et al.* | CSL l.389 | `minnames=1` | aucun | écart | [observé] |

### 3.2 Locutions sans norme dans le corpus

| ID | Règle | Source | Implémentation | Exemple | Statut | Preuve |
|---|---|---|---|---|---|---|
| R-LOC-01 | *Idem*/*Id.* : norme absente dans le corpus (`12` P-03) | aucune (CSL, G26, G24, GND silencieux) | `vt1:111-113, 139-141` ; `lbx:442-449` | `main.tex:414-415` (documentation) | à vérifier | [observé] |
| R-LOC-02 | *Eadem*/*Ead.* et genre : norme absente (`12` P-04) | aucune | `vt1:140` (`gender`) | aucun | à vérifier | [observé] |
| R-LOC-03 | *Loc. cit.* : norme absente (`12` P-21) | aucune | `cbx:72-91` ; `vt1:118-119` | `main.tex:419-420` | à vérifier | [observé] |
| R-LOC-04 | Locutions dans le corps du texte (citations entre parenthèses ou dans le texte) : norme absente | aucune (G26 p.2 : « l'auteur et la date… dans le corps du texte, entre parenthèses ») | `vt1` + trackers `context` | `main.tex:90-151` | à vérifier | [observé] |

## 4. Bilan par statut

Décompte produit par un script de lecture de la colonne « Statut » (premier mot) :

| Statut | Nombre | Identifiants |
|---|---|---|
| conforme | 39 | GEN-07, 08, 09, 10 ; LIV-01, 02, 04, 06, 07, 08, 09 ; RAP-01, 02, 04, 05, 07 ; CHA-01, 02, 03, 05, 06 ; ART-01, 05, 08 ; THE-01, 03, 04 ; STA-01, 03 ; VID-02, 03 ; POD-02 ; WEB-01, 02 ; CIT-01, 03, 07, 09, 10 |
| écart | 31 | GEN-01, 03, 05, 06, 11, 12 ; LIV-03, 05, 10, 11 ; RAP-06 ; CHA-04, 07 ; ART-02, 03, 04, 06, 07 ; PRE-02 ; STA-02 ; FIL-01, 02, 03 ; VID-01 ; POD-01 ; WEB-03 ; CIT-02, 05, 06, 08, 11 |
| non implémenté | 9 | LIV-12, RAP-08, THE-05, CAR-01, DIC-01, DIC-02, BRE-01, IA-01, SEC-01 |
| à vérifier | 14 | GEN-02, 04, 13, 14 ; RAP-03 ; PRE-01, 03 ; THE-02 ; SEC-02 ; CIT-04 ; LOC-01, 02, 03, 04 |
| **Total** | **93** | |

Plusieurs règles « conformes » portent une réserve dans leur colonne Statut : R-LIV-06 (orphelin si un champ manque), R-RAP-04 (Claeys), R-WEB-01 (casse, date) et R-CIT-10 (« ; » perdu après un point). Leur défaut est porté par une autre règle ou par `12`.

## 5. Écarts entre les éditions du guide qui touchent une règle

Comparaison du texte extrait (`pdftotext -layout`) des trois éditions, page à page :

| Règle | Non daté (2020, 3 p.) | 2024 (6 p.) | 2026 (7 p.) | Incidence |
|---|---|---|---|---|
| Couverture des types | livres, rapport (Insee), chapitres, articles, thèses, films, vidéo, documents électroniques, sites | + statistiques, cartes, dictionnaires, brevets, pages web, IA, citations secondaires, presse | identique à 2024 (+ table des matières p.1) | les 7 drivers suivent le non daté (`main.tex:260` le cite) |
| Livre : séparateur avant l'année | « Paris : A. Colin, 1991. » | Pilkington « Francis, 1998. » | « Francis. 1998. » ; Benjamin « Payot. [1927] 2018. » | le style suit 2026 (« . ») |
| Chapitre : avant l'année | « l'Harmattan, 1993. p. 93-120 » | « Droz, 2017, p. » | « Droz. 2017, p. » | R-CHA-04 |
| Collection | « (Points. Essais ; 430) » | « (…, classiques) » sans point final | « (…, classiques). » | R-LIV-09/10 |
| Thèse | « Thèse d'Etat : Histoire : Paris : … : 2004. 3 vol. » ; gabarit « Niveau de la thèse. : Discipline : … » | « Niveau de la thèse » ; « Rennes 2, 2018. » | « Niveau » ; « Rennes 2. 2018. » | R-THE-02/05 |
| Statistiques | « Global WebIndex. … Statista, 2020 [vue le le 1 septembre 2020] URL » | « Statista, 2020. » | « Statista. 2020. » | R-STA-01 |
| Vidéo | « Sciences Po. … [vidéo en ligne]. YouTube, 12 juin 2017 [vue le 14 juin 2017] » | sans plateforme | sans plateforme | R-VID-01 |
| Article de revue | « LECA, Jean. Les 50 ans… Revue…, fév.-avr. 2001, vol. LI, n° 1-2, p. 5-17. » (titre sans guillemets) | « « … ». The Journal…. 1959, vol.3 no 1. p. 1‑5. » | identique à 2024 | R-ART-01..04 |
| Article en ligne | « RINDE, Erik, ROKKAN, Stein. … [en ligne]. March 1959, … [consulté le 12 avril 2005], p.1-5. Disponible sur : » | — | — | `online.bib:56` et `bbx:292-307` (« [en ligne] ») suivent le non daté |
| Carte | — | « …minérale, 1986. » | « …minérale. 1986. » | R-CAR-01 |
| Dictionnaire avec auteur | — | « SAGE, 2011, » | « SAGE. 2011, » | R-DIC-02 |
| IA | — | « SOCIÉTÉ. Nom de l'application » | « Société. Nom de l'application » | R-IA-01 |
| Rapport Insee | « Rapport 001641607. Institut…, 2020 (Séries chronologiques) » | absent | absent | R-RAP-03/07 |
| Locutions | absentes | « gestion des éléments affichés lorsqu'une référence est citée plusieurs fois » (p.2) | même phrase (p.3) | R-GEN-14, R-LOC-* |

## Sources consultées

- `documentation/citer-sources-rediger-bibliographie-fr-2026.pdf`, p. 1-7 (`pdftotext -layout -f N -l N`) ; `documentation/Citer-sources-rediger-bibliographie-fr-2024.pdf`, p. 1-6 ; `documentation/citer-sources-rediger-bibliographie-fr.pdf`, p. 1-3.
- `documentation/sciences-po-ecole-doctorale-note-french.csl:1-463` ; `documentation/sciences-po-ecole-doctorale-author-date.csl:395-426`.
- `style/*` ; `/usr/share/texlive/texmf-dist/tex/latex/biblatex/bbx/standard.bbx:502, 748` ; `lbx/french.lbx:62-63`.
- Essais : `bib.tex`, `loc.tex`, `loc2.tex`, `opt_*.tex`, `pandoc-citeproc` (`08` § 6).
