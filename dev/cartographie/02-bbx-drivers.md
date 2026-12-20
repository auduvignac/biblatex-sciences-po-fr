# 02 — Drivers bibliographiques (`style/sciencespo.bbx`)

**Résumé.**
- Le style compte 7 drivers propres : `book`, `incollection`, `article`, `thesis`, `movie`, `online` et `report`. Chacun enchaîne des `\print…` et de la **ponctuation littérale non conditionnelle**.
- Il en résulte de la ponctuation orpheline quand un champ manque. Elle est observée : « Sans lieu ni éditeur : 2012. », « Revue X, 2013, », « in. », « p. ».
- Les autres types passent par les drivers auteur-année hérités, dont le rendu est hétérogène.
- Deux mécanismes de la citation complète (`\fullcite`, première citation) modifient la fin d'entrée : le booléen `scpo@fullcitepostnote` et `\finentry`.
- Le tri (`nyt` redéfini) et les noms (petites capitales héritées de `french.lbx`, `maxnames` effectif = biblatex) sont traités aux §§ 10 et 11.

Notation : `bbx:N` = `style/sciencespo.bbx` ligne N. « Observé » renvoie aux essais décrits dans `08-build-et-outillage.md` § 6 (fichiers `bib.tex`, `loc.tex`, `opt_*.tex`). Les sorties sont citées telles que `pdftotext -layout` les rend ; les petites capitales y apparaissent en casse normale (voir `09`).

## 0. Mécanismes transverses

| Mécanisme | Code | Effet | Preuve |
|---|---|---|---|
| `\usebibmacro{bibindex}` et `\usebibmacro{begentry}` en tête de chaque driver | `bbx:319-320, 353-354, 386-387, 431-432, 463-464, 481-482, 496-497` | Hérités, sans effet visible (pas d'index). | `[code]` |
| `\usebibmacro{finentry}` en fin de chaque driver | `bbx:348, 381, 426, 458, 476, 491, 535` | En bibliographie : `\finentrypunct` = `\addperiod` (`biblatex.def:175`). Dans `\usedriver` (citation complète) : `\finentry` vaut `\blx@finentry@usedrv` = `\blx@setunit\relax` (`biblatex.sty:3998, 4108-4109`), **sans ponctuation finale**. | `[code]` ; `[observé]` `bib.tex` : `[inbook1] … p. 10-20` sans point ; `[Leca:2001] … pp. 5-17` sans point |
| `\renewcommand*{\finentrypunct}{…}` dans les boucles de `\fullcite`, `\cite`, etc. | `sciencespo.cbx:31-32, 43-44, 98-99, …` | **Inopérant** dans `\usedriver`, qui ne lit pas `\finentrypunct`. Le point final d'une note vient de `\bibfootnotewrapper` (`\addperiod`). | `[code]` + `[observé]` |
| Booléen `scpo@fullcitepostnote` | `sciencespo-common.def:10` ; positionné par `sciencespo.cbx:30-32` (etc.) ; lu par `bbx:204, 208` | Vrai quand la commande de citation porte une postnote. **Seul effet** : `\printonlineaccess` n'ajoute pas de point après l'URL ou la date de consultation. | `[code]` ; `[observé]` `bib.tex` `[Mondon+45]` : « …[consulté le 15 jan. 2024], p. 45 » |
| `\newunit\newblock` | partout | `\newblock` est neutralisé dans `\usedriver` (`biblatex.sty:3999`) ; `\newunit` insère `\newunitpunct` (« . ») si l'unité précédente a imprimé quelque chose. | `[code]` |
| Points littéraux en fin de champ | données (`pages = {168 p.}`) | Le tracker de ponctuation de biblatex traite un point final de champ comme une fin de phrase : la virgule suivante est supprimée et la chaîne suivante prend une majuscule (« 100 p. P. 45 »). | `[observé]` `loc` S03 |

## 1. Driver `book` (`bbx:318-349`)

### 1.1 Séquence

| # | Ligne | Instruction |
|---|---|---|
| 1 | 321 | `\printnames{author}` |
| 2 | 322 | `\newunit\newblock` |
| 3 | 323 | `\printfield{title}` |
| 4 | 324 | `\newunit\newblock` |
| 5 | 325-329 | si `translator` : `\printtext{\bibstring{bytranslator}\space}` `\printnames{translator}` `\adddot` |
| 6 | 330 | `\newunit\newblock` |
| 7 | 331 | `\printfield{edition}` (format `#1\adddot`, `bbx:78`) |
| 8 | 332 | `\newunit\newblock` |
| 9 | 333 | `\printlist{location}` |
| 10 | 334 | `\addcolon\space` **inconditionnel** |
| 11 | 335 | `\printlist{publisher}` |
| 12 | 336-338 | `\adddot\space` puis, si `origyear`, `[origyear]\space` ; puis `\printfield{year}` |
| 13 | 339 | si `note` : `\adddot\space\printfield{note}` |
| 14 | 340-341 | `\adddot` `\addspace` **inconditionnels** |
| 15 | 342 | `\printfield{pages}` (format générique `\mkpageprefix[bookpagination]`, `biblatex.def:570`) |
| 16 | 343-346 | si `series` : `\addspace(` `series` [`, number`] `)` |
| 17 | 347 | si `url` : `\newunit\newblock\printonlineaccess` |
| 18 | 348 | `finentry` |

### 1.2 Champs

| Champ | Guide 2026 (p. 3) | Format | Si absent | Preuve |
|---|---|---|---|---|
| `author` | obligatoire | alias `labelname` (`bbx:57`) : Nom, Prénom ; nom en petites capitales (`french.lbx:62-63`) | rien ; l'entrée commence par le titre ; **`editor` n'est jamais imprimé** | `[observé]` `[edonly] Ouvrage dirigé. Paris : P. 2011.` |
| `title` | obligatoire | `\scpo@titleformat` → italique (`sciencespo-common.def:4-7`) ; `subtitle` **ignoré** | « . » orphelin possible | `[code]` |
| `translator` | si traduit | « Traduit par » (`.def:21`) puis noms. En **citation complète**, Prénom NOM ; en **bibliographie**, alias `sortname` hérité (`authoryear.bbx:154`) → « Mannoni, Olivier » | bloc sauté (`bbx:325`) | `[observé]` bibliographie `bib.tex` : « Traduit par Mannoni, Olivier » ; citation : « Traduit par Olivier Mannoni » |
| `edition` | si ≠ 1ʳᵉ | `#1\adddot` ; pas d'ordinal : `edition={3}` donne « 3. » | rien | `[observé]` `[trans2] … 3. Paris` |
| `location` | obligatoire | liste | **« : » orphelin** | `[observé]` `[nolocpub] Sans, Lieu. Sans lieu ni éditeur : 2012.` |
| `publisher` | obligatoire | liste | « : » orphelin (cas précédent) | idem |
| `origyear` | optionnel | `[origyear] year` | rien | `[observé]` « [1927] 2018 » |
| `year` | obligatoire | brut | `\adddot\space` puis rien | `[déduit]` |
| `note` | — (guide : « ProQuest Ebook Central ») | brut | rien | `[observé]` Pilkington |
| `pages` | obligatoire (« Nombre de pages ») | générique ; la convention du dépôt est d'écrire `pages = {168 p.}` littéralement | « . » final seul | `[observé]` |
| `pagetotal` | — | **ignoré** par ce driver | — | `[code]` |
| `series`, `number` | collection | `(series, number)` | rien ; `number` sans `series` est ignoré | `[observé]` « (Coll, 12) » |
| `url`, `urldate` | e-books | `\printonlineaccess` : « URL : … [consulté le j mois-abrégé aaaa]. » | rien | `[observé]` |
| `editor`, `shorttitle`, `subtitle`, `isbn`, `doi` | — | ignorés dans le rendu ; `shorttitle` sert aux citations (`03`) | — | `[code]` |

### 1.3 Branches

| ID | Ligne | Test | Vrai | Faux |
|---|---|---|---|---|
| B-bbx-325 | 325 | `\ifnameundef{translator}` | rien | « Traduit par … . » |
| B-bbx-336 | 336 | `\iffieldundef{origyear}` | `. year` | `. [origyear] year` |
| B-bbx-339 | 339 | `\iffieldundef{note}` | rien | `. note` |
| B-bbx-343 | 343 | `\iffieldundef{series}` | rien | ` (series…)` |
| B-bbx-346 | 346 | `\iffieldundef{number}` (dans `series`) | `(series)` | `(series, number)` |
| B-bbx-347 | 347 | `\iffieldundef{url}` | rien | `. URL : …` |

## 2. Driver `incollection` (`bbx:352-382`)

### 2.1 Séquence

`\printnames{author}` (355) → `\newunit` (356) → `\printfield{title}` (357, guillemets via `biblatex.def:580-582`, car le format `[incollection]` hérité l'emporte sur `bbx:72`) → `{\renewcommand*{\newunitpunct}{\addspace}\newunit}` (358) → `\bibstring{in}\space` (359, **inconditionnel**) → `\printnames[given-family]{editor}` (360) → si `editortype` : ` (editortype)` (361 ; format `bbx:97-100` : `director` → `\bibstring{director}` = « dir. ») → `\setunit{\addperiod\space}` (362) → `\printfield{booktitle}` (363, italique `bbx:74`) → `\newunit` (364) → `location` (365) → `\addcolon\space` (366, inconditionnel) → `publisher` (367) → `\adddot\space` (368) → `year` (369) → `\adddot\addspace` (370-371) → libellé « p. » (372-374 ; `\iffieldpages` choisit `pages`/`page`, deux chaînes qui valent toutes deux « p. » en français, `french.lbx:391-392`) → `\printfield{pages}` (375, format brut `bbx:79`) → si `series` : `. (series[, number])` (376-379) → si `url` : `. URL : …` (380) → `finentry`.

### 2.2 Champs et cas manquants

| Champ | Guide 2026 (p. 4) | Si absent | Preuve |
|---|---|---|---|
| `author` | obligatoire | rien | `[code]` |
| `title` | « Titre du chapitre » entre guillemets | — | `[observé]` |
| `editor` | « in Prénom NOM (dir.) » | **« in. »** orphelin | `[observé]` `[incmin] Chap, Itre. « Chapitre minimal » in. Livre hôte : 2015. p.` |
| `editortype` | « (dir.) » | pas de parenthèse ; une valeur non chaîne (« editor ») est traduite par `\bibstring{editor}` → « éd. » | `[observé]` `[incdir2] … in Un Dir. Livre hôte` ; `[incnum] … (éd.)` |
| `booktitle` | italique | « . » orphelin | `[déduit]` |
| `location`, `publisher` | obligatoires | « : » orphelin | `[observé]` `[incmin] Livre hôte : 2015.` |
| `pages` | « p. 103-110 » | **« p. » orphelin** | `[observé]` `[incmin] … 2015. p.` |
| `series`, `number` | « (Collection) » | rien | `[observé]` |
| `url`, `urldate` | — | rien | `[observé]` |

Écart de ponctuation : le guide 2026 (p. 4) écrit « Droz. 2017, p. 103‑110. ». Le style produit « Droz. 2017. p. 103-110. » `[observé]`.

### 2.3 Branches

| ID | Ligne | Test | Vrai | Faux |
|---|---|---|---|---|
| B-bbx-361 | 361 | `\iffieldundef{editortype}` | rien | ` (dir.)` |
| B-bbx-98 | 98 | `\ifbibstring{#1}` (format `editortype`) | chaîne localisée | valeur brute |
| B-bbx-372 | 372 | `\iffieldpages{pages}` | `\bibstring{pages}` | `\bibstring{page}` |
| B-bbx-376 | 376 | `\iffieldundef{series}` | rien | `. (series…)` |
| B-bbx-379 | 379 | `\iffieldundef{number}` | `(series)` | `(series, number)` |
| B-bbx-380 | 380 | `\iffieldundef{url}` | rien | `. URL…` |

## 3. Driver `article` (`bbx:385-427`)

### 3.1 Séquence

| # | Ligne | Instruction |
|---|---|---|
| 1 | 389-393 | si `author` : `\printnames{author}` ; sinon `shortinstitution`, sinon `institution` |
| 2 | 394-395 | `\newunit` `\printfield{title}` (guillemets hérités) — `subtitle` **ignoré** |
| 3 | 396-397 | `\setunit{\adddot\space}` `\printfield{journaltitle}` (italique) |
| 4 | 398 | `\printarticleissuetitle` (`bbx:279-290`) : si `issuetitle`, `, [issuetitlelabel : ]« issuetitle »` |
| 5 | 399 | `\addcomma\space` **inconditionnel** |
| 6 | 400 | `monthtext` si présent ; sinon `month` + espace + `year` |
| 7 | 401 | `\addcomma\space` **inconditionnel** |
| 8 | 402 | si `volume` : `vol.~volume, ` |
| 9 | 403 | si `number` : `nº~number` (exposant via `\textsuperscript{o}`) |
| 10 | 404-411 | si `pages` : `, ` + (`\iffieldpages` ? « pp. » : « p. ») + `pages` |
| 11 | 414-424 | si ni `author` ni `editor`, avec `shortinstitution` et `institution` : `. institution` |
| 12 | 425 | si `url` : `. URL : …` |

### 3.2 Champs et cas manquants

| Champ | Guide 2026 (p. 4-5) | Si absent / particularité | Preuve |
|---|---|---|---|
| `author` | obligatoire | repli `shortinstitution` puis `institution`. Ces deux champs **ne sont pas déclarés** pour `article` dans `biblatex-dm.cfg:2`, mais Biber les transmet | `[observé]` `[artinst] Institut Sans Sigle.` ; `[artshort] ISS.` |
| `title` | guillemets | IHEMI n'a qu'un `subtitle`, qui n'est jamais imprimé | `[observé]` `[IHEMI…] IHEMI. LIREC – …` |
| `journaltitle` | italique | — | `[observé]` |
| `monthtext` | « fév.-avr. 2001 » | à défaut, `month year` ; `month` est rendu en mois long (« mars 2010 ») | `[observé]` `[artfull] Revue, mars 2010` |
| `year` | — | quand `monthtext` est présent, `year` n'est **pas** imprimé (il sert au tri) | `[code]` 400 |
| `volume` | « vol.3 » | — | `[observé]` |
| `number` | « no 1 » | — | `[observé]` |
| `pages` | « p. 1‑5 » | **« pp. »** quand `\iffieldpages` est vrai, **y compris pour une page unique** (`pages={7}` → « pp. 7 ») | `[observé]` `[artfull] … no 3, pp. 7` |
| aucun de `volume`, `number`, `pages` | — | **virgule orpheline finale** | `[observé]` `[artmin] … Revue X, 2013,` |
| `url` sans `volume` ni `number` (presse) | « Libération. 16 septembre 2014. URL : … » | « Libération, 16 septembre 2014, URL : … » | `[observé]` Lechner |

### 3.3 Branches

| ID | Ligne | Test | Vrai | Faux |
|---|---|---|---|---|
| B-bbx-389 | 389 | `\ifnameundef{author}` | repli institutionnel | auteur |
| B-bbx-390 | 390 | `\iffieldundef{shortinstitution}` | `institution` (ou rien) | sigle |
| B-bbx-391 | 391 | `\iflistundef{institution}` | rien | `institution` |
| B-bbx-280 | 280 | `\iffieldundef{issuetitle}` | rien | `, « issuetitle »` |
| B-bbx-285 | 285 | `\iffieldundef{issuetitlelabel}` | rien | `label : ` |
| B-bbx-400 | 400 | `\iffieldundef{monthtext}` | `month year` | `monthtext` |
| B-bbx-402 | 402 | `\iffieldundef{volume}` | rien | `vol. X, ` |
| B-bbx-403 | 403 | `\iffieldundef{number}` | rien | `nº X` |
| B-bbx-404 | 404 | `\iffieldundef{pages}` | rien | `, p./pp. …` |
| B-bbx-408 | 408 | `\iffieldpages{pages}` | « pp. » | « p. » |
| B-bbx-415/417/419/421 | 414-422 | `\ifboolexpr` : pas d'`author`, pas d'`editor`, avec `shortinstitution` et `institution` | `. institution` en fin | rien |
| B-bbx-425 | 425 | `\iffieldundef{url}` | rien | `. URL…` |

## 4. Driver `thesis` (`bbx:430-459`)

Séquence : `author` (433) → `\newunit` → `title` (italique, `bbx:73`) → si `type` : `. type` (436-438) → si `location` ou `institution` : `. ` + `location` + (si les deux) ` : ` + `institution` (439-449) → `\adddot\space` (450, inconditionnel) → `year` → si `pages` : `. pages` (452-454, format `bbx:81-86` : un chiffre seul donne « N p. », une plage `\ifnumerals` donne « N-M p. », sinon brut) → si `url` : `. URL…` (455-457).

| Champ | Guide 2026 (p. 5) | Particularité | Preuve |
|---|---|---|---|
| `type` | « Niveau » | — | `[observé]` |
| `discipline` | absent du guide 2026 ; présent dans le non daté (p. 3) | **jamais imprimé**, alors que `main.tex:348` affirme « Discipline affichée après le type de thèse » | `[observé]` `[Brice:2004] … Thèse d'État. Paris : …` |
| `location`/`institution` | « Ville : Établissement » | `institution` seule → « . Université X » ; `location` seule → « . Lyon » | `[observé]` `[thnoloc]`, `[thpages]` |
| `pages` | « 489 p. » | `3 vol.` reste brut ; `12-30` donne « 12-30 p. » | `[observé]` |

Branches : B-bbx-436 (`type`), B-bbx-439a/439b (`location` ou `institution`), B-bbx-442 (`location`), B-bbx-443 (`institution`), B-bbx-445 (`location`, pour le choix du séparateur), B-bbx-452 (`pages`), B-bbx-455 (`url`), B-bbx-82/84 (format `pages[thesis]` : `\ifnumeral`, `\ifnumerals`).

Écart : le guide 2026 met une virgule avant le niveau (« controverse, Thèse de doctorat »), le style un point `[observé]`.

## 5. Driver `movie` (`bbx:462-477`)

Séquence : si `director` (toujours absent, voir `05`) ou `author` : `NOM, Prénom, réal.` (465-467 ; « réal. » est **littéral**, ce n'est pas une bibstring) → `\newunit` → `title` (italique) → si `medium` : ` [medium]` (470) → `\setunit{\adddot\space}` → si `publisher` : `publisher` + `\setunit{\addcomma\space}` (472) → `year` → si `year` : `\adddot` (474) → si `extent` : ` extent` (475).

| Cas | Sortie observée | Guide 2026 (p. 6) |
|---|---|---|
| `Jaeggi:2003` (`director` + `author`) | « Jaeggi, Danielle, réal. *A l'écoute…* [cassette vidéo]. Alcome, 2003. 1 cass. vidéo VHS, 52 min. » | (exemple du guide non daté p. 3, identique hors casse) |
| `capra` (`author`, `medium=DVD`, `extent`) | « Capra, Frank, réal. *Mr. Smith goes to Washington* [DVD]. 1939. 2 h 05 min » | « CAPRA, Frank. *Mr. Smith goes to Washington*. 1939. DVD. 2 h 05 min. » |
| `movdir` (`director` seul) | « *Le procès de Nuremberg*. 2006. » (le réalisateur est perdu) | « DELAGE, Christian. … » |
| sans `year` | pas de point final ajouté par le driver | — |

Branches : B-bbx-465 (`director`, toujours vrai en pratique), B-bbx-466 (`author`), B-bbx-470 (`medium`), B-bbx-472 (`publisher`), B-bbx-474 (`year`), B-bbx-475 (`extent`). Preuves : `[observé]` `bib.tex`.

## 6. Driver `online` (`bbx:480-492`)

### 6.1 Structure

`\printonlinenameblock` (483) → `\newunit` → `\printonlinetitleblock` (485) → si `journaltitle` défini : `\printonlinejournalblock` ; sinon `\printonlinenonjournalblock` (486-490) → `finentry`.

### 6.2 Arbre de décision complet `[code]`, vérifié par observation

```mermaid
flowchart TD
  S[online] --> N{"entrysubtype = podcast ?<br/>bbx:237"}
  N -- oui --> NP{author ?}
  NP -- oui --> A1[author]
  NP -- non --> NP2{publisher ?}
  NP2 -- oui --> A2[publisher]
  NP2 -- non --> A3[institution ou rien]
  N -- non --> NA{author ?}
  NA -- oui --> A1
  NA -- non --> A3
  A1 & A2 & A3 --> T{"entrysubtype = website ?<br/>bbx:243"}
  T -- oui --> TW["« title ». puis setunit espace"]
  T -- non --> TI["title italique puis setunit point-espace"]
  TW & TI --> J{"journaltitle ?<br/>bbx:486"}
  J -- oui --> JB["journaltitle [en ligne]. date-inline, vol. V, nº N, p. P. URL…<br/>bbx:292-307"]
  J -- non --> W{"website ?<br/>bbx:310"}
  W -- oui --> WB["platform|publisher . pubdate , updatedate . URL…<br/>bbx:229-234"]
  W -- non --> P{"podcast ?<br/>bbx:312"}
  P -- oui --> PB["platform . pubdate , updatedate . duration . (series) . URL…<br/>bbx:255-262"]
  P -- non --> DB["platform|publisher . pubdate , updatedate [. duration si video] . URL…<br/>bbx:264-277"]
```

### 6.3 Dates

| Date | Source `.bbl` | Rendu | Branches |
|---|---|---|---|
| Publication | `pubdate` (champ `date` du `.cfg:23`) ; Biber produit `pubyear`, `pubmonth`, `pubday` `[observé]` dans `loc.bbl` | `\printonlinepubdatevalue` (131-143) : `aaaa` / `mois-abrégé aaaa` / `j mois-abrégé aaaa`, via `\mkbibmonth` et donc la forme courte (`french.lbx:461-472`) | B-bbx-132, 133, 136 |
| Mise à jour | `updatedate` ; Biber produit `updateyear`… (champs non déclarés en tant que tels, mais transmis) `[observé]` | `, date` **sans libellé** (« 4 mars 2020, 6 mai 2021 ») | B-bbx-153, 155, 158 |
| Consultation | `urldate` (standard) | `[consulté le j mois-abrégé aaaa]`, ou `[consultée le …]` si `entrysubtype=video` (191-193). **L'option `urldate=long` n'a aucun effet**, car le style n'utilise pas `\printurldate`. | B-bbx-172, 175, 178, 188, 191 |
| `journaltitle` + `pubdate` | mois minuscule après un point : « Revue en ligne [en ligne]. fév. 2019 » | B-bbx-296, 299, 302 |

Le guide 2026 écrit les dates en toutes lettres (« [consulté le 4 avril 2023] »). Le style produit « [consulté le 4 avr. 2023] » `[observé]` pour **tous** les types, y compris `book`, `article` et `report`.

### 6.4 Matrice des sorties observées (`bib.tex`, `loc.tex`)

| Entrée | `journaltitle` | `entrysubtype` | Responsable | Sortie (extrait) |
|---|---|---|---|---|
| `Mondon:2023:IA` | non | website | author | « Mondon, Aurélie. « Comprendre… ». 12 oct. 2023. URL : … [consulté le 15 jan. 2024]. » |
| `PresidenceRepublique…` | non | website | institution | « Présidence de la République. « Entrez… ». 2018. URL : … » |
| `MemoireDesHommes:2013` | non | website | aucun (`platform`) | « « Mémoire des hommes ». France. Ministère de la défense. 2013. URL : … » |
| `SciencesPo:2017` | non | video | institution | « Sciences Po. *Sciences Po passe le bac…*. YouTube. 12 juin 2017. URL : … [consultée le 14 juin 2017]. » |
| `Has:2016:Zotero` | non | video | author, `duration=7:09` | « … YouTube. 2016. 7:09. URL : … » |
| `onlvidnodur` | non | video | author, `publisher` | « Vid, Eo. *Vidéo sans durée*. Editeur Vid. avr. 2021. URL : … » |
| `FranceCulture…` | non | podcast | publisher | « France Culture. *La France reconnaît…*. Radio France. 1 fév. 2023. 15 min. (Guerre en Ukraine, le podcast). URL : … » |
| `onlpodnone` | non | podcast | institution | « Radio Inst. *Podcast anonyme*. 2020. URL : https://example.org/p. » |
| `onlpodser` | non | podcast | author + `updatedate` | « Pod, Cast. *Episode*. Plat. 2 jan. 2022, mars 2022. 1:02:03. (Série P). URL : … » |
| `GlobalWebIndex:2020` | non | statistic (branche par défaut) | institution | « Global WebIndex. *COVID-19…*. Statista. 2020. URL : … » |
| `onlstat` (`duration`) | non | statistic | institution | la durée **n'est pas** imprimée (seulement pour `video`, `bbx:268`) |
| `onlother` | non | autre | author | « Autre, Sous. *Sous-type inconnu*. Pub. URL : https://example.org/x. » |
| `onlnone` | non | absent | aucun | « *Ressource sans responsable*. URL : … » |
| `onlorg` / `ai1` | non | absent | **organization** | `organization` **jamais imprimé** : « *ChatGPT 3*. URL : … » ; `note` non plus |
| `RindeRokkan:1959` | oui | absent | author | « Rinde, Erik et Rokkan, Stein. *Toward…*. *The Journal of conflict resolution* [en ligne]. mars 1959, vol. 3, nº 1, p. 1-5. URL : … » |
| `onljnoauth` | oui | absent | aucun | « *Article en ligne sans auteur*. *Revue L* [en ligne]. URL : https://example.org/jl. » |

Branches de cette partie : B-bbx-191, 198, 203, 204, 208, 215, 216, 221, 225, 237, 238a, 238b, 239, 243, 246, 258, 259, 268, 270, 296, 299, 302, 310, 312, 486. Format `duration` (`bbx:111-128`) : B-bbx-114 (deux segments séparés par « : »), B-bbx-116 (`\duration` défini : jamais vrai dans le dépôt).

## 7. Driver `report` (`bbx:495-536`)

### 7.1 Séquence

| # | Ligne | Instruction |
|---|---|---|
| 1 | 499-503 | `author` ; sinon `shortinstitution` ; sinon `institution` |
| 2 | 504-505 | `\setunit{. }` `title` (italique via `\scpo@titleformat`) |
| 3 | 506-512 | `\setunit{. }` ; si `type` : `type[ nº number]` ; sinon, si `number` : « Rapport nº number » (`\bibstring{report}` = « Rapport », `\bibstring{number}` = « nº ») |
| 4 | 513-524 | `\setunit{. }` ; si `organization` **en tant que champ** (`\iffieldundef`, toujours vrai, car `organization` est une **liste**) … ; sinon, s'il n'y a ni `author` ni `shortinstitution` : rien ; sinon `\printlist{institution}` |
| 5 | 525-527 | `\setunit{. }` `year` [` (series)`] |
| 6 | 528-529 | `\setunit{. }` `note` |
| 7 | 530-533 | `\setunit{. }` `pagetotal` (« N p. », `bbx:87`) ; sinon `pages` (`bbx:88-93` : « p. N » ou « pp. N-M ») |
| 8 | 534 | si `url` : `\newunit` `\printonlineaccess` |

### 7.2 Cas observés

| Entrée | Sortie (`bib.tex`) | Remarque |
|---|---|---|
| `Insee:2020` | « Insee. *Démographie…*. Rapport nº 001641607. Institut national de la statistique… . 2020 (Séries chronologiques). 150 p. » | `series` collé à l'année |
| `UNEP:2024…` (`shortinstitution` = `institution`) | « United Nations Environment Programme. *Adaptation Gap Report 2024*. United Nations Environment Programme. 2024. 116 p. » | institution répétée (convention de `main.tex:690`) |
| `Legacy:Report:Example` (sans auteur ni sigle) | « Example Institution. *Legacy Report Example*. 2021. pp. 37-87 » | l'institution n'est pas répétée (B-bbx-517/519) |
| `reporg` (`organization`) | « *Rapport organisation*. Note nº 7. 2020 » | **`organization` perdue** |
| `repauthinst` (`author`, `institution`, `organization`) | « Aut, Eur. *Rapport auteur org*. Inst Aut. 2017. 20 p. » | `organization` ignorée |
| `reptype` (`type`, `number`, `note`, `url`) | « Rap, Porteur. *Rapport typé*. Working Paper nº 12. Inst R. 2019. Note R. URL : … » | — |
| `repshort` (`pages=7`) | « SIG. *Rapport sigle*. Institution Longue. 2018. p. 7 » | — |
| `repnone` | « *Rapport orphelin*. 2020 » | — |

Branches : B-bbx-499, 500, 507, 508, 512, 514 (**branche fausse inatteignable** avec une donnée de type liste), 517, 519, 527, 531, 534 ; format `pages[report]` B-bbx-89, 91.

## 8. Effet de `scpo@fullcitepostnote` et de la fin d'entrée, par driver

| Driver | Fin d'entrée sans postnote (`\fullcite` dans le texte) | Avec postnote `[45]` | Preuve |
|---|---|---|---|
| `book` | point final seulement s'il est littéral (« 318 p. ») ou vient d'une URL (`\printonlineaccess`) | « … 318 p. P. 45 » : majuscule après le point, pas de point final dans le texte | `[observé]` `loc` S29, `bib.tex` |
| `book` avec URL | « URL : https://example.org/u. » | « URL : https://example.org/u, p. 45 » (point supprimé, `bbx:204`) | `[observé]` |
| `incollection`/`article`/`thesis`/`report` | pas de point final | « …, p. 45 » | `[observé]` |
| `report` avec `pagetotal` | — | « 134 p. p. 45 » : espace sans virgule (`sciencespo.cbx:57-61`) | `[observé]` `loc` S28 |
| `online` | point après la date de consultation ou l'URL | « [consulté le 15 jan. 2024], p. 45 » | `[observé]` |
| en note (`\footfullcite`, `\footcite` en première citation) | `\bibfootnotewrapper` ajoute le point final (`\addperiod`) | idem, avec un point final | `[observé]` |

## 9. Types sans driver propre

Résolution : `\usedriver` cherche `blx@bbx@<type>`. Les alias de `standard.bbx:740-752` s'appliquent, puis `*` → `misc`. Les formats du style restreints à un type (`[incollection]`, `[article]`…) **ne s'appliquent pas** aux types aliasés, puisque le type de l'entrée ne change pas.

| Type | Driver effectif | Formats du style appliqués | Sortie observée (`bib.tex`) |
|---|---|---|---|
| `@inbook` | `standard.bbx:197` | `title` générique masqué par `[inbook]` hérité (guillemets) ; noms `labelname` | « Inb, Auteur (2001). « Partie de livre ». In : *Livre parent*. Paris : P, p. 10-20 » |
| `@collection` | `standard.bbx:151` | — | « Coll, Editeur, éd. (2002). *Collectif*. Paris : P » |
| `@proceedings` | `standard.bbx:569` | — | « Proc, Editeur, éd. (2003). *Actes du colloque*. Lyon : P » |
| `@inproceedings` | `standard.bbx:297` | — | « Comm, Auteur (2003). « Communication ». In : *Actes du colloque*. Lyon : P, p. 1-9 » |
| `@manual` | `standard.bbx:387` | `title` italique (style) | « *Manuel* (2004). Org Man » |
| `@patent` | `standard.bbx:502` | `url` générique (« url : » en petites capitales) | « Parienti, Raoul (15 sept. 2021). « Système… ». Brev. franç. FR3127052A1. url : … (visité le 5 avr. 2023) » |
| `@reference` | alias → `collection` (`standard.bbx:746`) | — | « *Encyclopædia Britannica* (2009). Chicago : Britannica Academic » |
| `@inreference` | alias → **`incollection` du style** (`standard.bbx:748`) | driver du style, mais pas les formats `[incollection]` : titre en italique, `editortype` brut « (director) », `pages` générique « p. » s'ajoutant au « p. » du driver, URL en double | « *Art collection* in. *Encyclopædia Britannica*. Chicago : Britannica Academic. 2009. p. URL : url : https://… » ; « Suwaj… *Administration Theory* in Bertrand Badie, … (director). … 2011. p. p. 24-26 » |
| `@unpublished` | `standard.bbx:695` | — | « Inedit, Auteur (2005). « Manuscrit ». Document de travail » |
| `@misc` | `standard.bbx:434` | — | « Divers, Jean (2014). *Document divers*. Polycopié » ; carte : « Avramtchev, Luben (1986). *Carte minérale du Québec*. Echelle 1 : 1 500 000. Ministère de l'énergie… » |
| `@booklet`, `@periodical`, `@dataset`, `@software` (→ `misc`), `@mvbook` (→ `book` du style), `@bookinbook`/`@suppbook` (→ `inbook`), `@suppcollection` (→ `incollection` du style), `@review`/`@suppperiodical` (→ `article` du style) | idem | — | non observé `[déduit]` |

## 10. Tri

| Élément | Code | Effet | Preuve |
|---|---|---|---|
| Gabarit | `bbx:9-33` | `presort` → `sortkey` (`final` : s'il est présent, il clôt le tri) → première présente de `sortname`, `author`, `editor`, `translator`, `shortauthor`, `shorteditor`, `shortinstitution`, `institution`, `organization`, `publisher` → `sortyear`/`year` → `sorttitle`/`title` → `volume`/`0` | `[code]` |
| Sélection | `sorting=nyt` | posée par `authoryear.bbx:147` | `[code]` |
| Locale | `.blg` : « Sorting list 'nyt/global//global/global' … locale 'fr-FR' », « No sort tailoring available for locale 'fr-FR' » | collation Unicode fr-FR, `variable = non-ignorable` (les espaces comptent) | `[observé]` `main.blg` |
| Entrées sans aucun nom de tri | — | placées **en tête** (clé vide), puis par année, puis par titre ; les entrées sans `year` viennent après celles qui en ont | `[observé]` `bib.tex` : « *Le procès de Nuremberg*. 2006. », « *Rapport orphelin*. 2020. », puis `onljnoauth`, `MemoireDesHommes`, `onlnone` |
| Tri sur un champ non imprimé | — | `organization`, `publisher`, `editor` ou `translator` classent l'entrée à une lettre qui **n'apparaît pas** en tête de l'entrée imprimée | `[observé]` « *ChatGPT 3* » classé à O (OpenAI) ; « *Art collection* » à B (Britannica Academic) ; « *Ouvrage dirigé* » à E |
| `sortkey` | `final` | `Zzz` avec `sortkey=AAA` classé avant `Aaa` | `[observé]` |
| Ex aequo (même auteur, même année) | — | départagés par le titre (« Alpha » avant « Bêta ») ; `extradate` est calculé par Biber, mais **aucun driver ne l'imprime** : pas de « 2000a/2000b » | `[observé]` |
| CSL `note-french` | `sciences-po-ecole-doctorale-note-french.csl:438-441` | clé auteur, puis `issued` **décroissant** | `[code]` → écart d'ordre pour un même auteur (R-GEN-03 dans `10`) |

## 11. Noms

| Sujet | Code / origine | Constat | Preuve |
|---|---|---|---|
| `maxnames`/`minnames` = 3 dans `\AtBeginDocument` | `bbx:36-39` | **Sans effet** : biblatex réinitialise `\c@maxnames`/`\c@minnames` à partir de `maxcitenames`/`mincitenames` (`biblatex.sty:7463-7467`) pour chaque entrée. Valeurs effectives : `maxnames=3`, **`minnames=1`** (défauts biblatex) ; Biber reçoit les mêmes valeurs par le `.bcf`. | `[observé]` instrumentation `\AtEveryCitekey` : « maxnames=3 minnames=1 » pour toutes les clés |
| Options passées au chargement | — | **Respectées** : `maxnames=5,minnames=5` affiche les 4 auteurs ; `maxnames=1` donne « Hermet, Guy et al. » | `[observé]` `opt_maxn5`, `opt_maxn1` |
| 4 auteurs ou plus | — | « Aaa, Un et al. », alors que la CSL (`et-al-min="4" et-al-use-first="3"`, l. 389, 437) donne 3 noms puis *et al.* | `[observé]` |
| `and others` explicite | `bbx:62-69` | « Hermet, Guy, Badie, Bertrand, Birnbaum, Pierre et al. » (conforme au guide non daté p. 2) | `[observé]` |
| Délimiteurs | `bbx:42-44` | « , » entre noms, « et » avant le dernier, espace insécable avant « et al. » | `[observé]` |
| Inversion | `bbx:48-56` | **tous** les noms en « Nom, Prénom » (« Rinde, Erik et Rokkan, Stein »), alors que le guide 2026 (p. 4) écrit « RINDE, Erik et Stein ROKKAN » et la CSL `name-as-sort-order="first"` (l. 50) | `[observé]` |
| Casse | `french.lbx:62-63` | nom de famille en **petites capitales** (`\textsc`), pas en majuscules. C'est conforme à la CSL (`font-variant="small-caps"`, l. 51), non au guide imprimé (« NOM »). Pour une entrée `langid=english`, la citation complète est en casse normale et les formes abrégées en petites capitales. | `[observé]` rendu `pdftoppm` (images `img_s10`, `img_s22`) |
| `labelname` | Biber : `author`, sinon `editor` | sert aux formes abrégées (`cite:name`) et au tracker *op. cit.* (`namehash`) | `[observé]` « Editeur, Seul, *Ouvrage dirigé*, *Op. cit.* » |
| Auteur institutionnel | `institution` (liste), `shortinstitution` (champ) | imprimé par les drivers `article`, `report` et `online` ; ce n'est **pas** un `labelname` : pas de *Idem* ni d'*op. cit.* par auteur (voir `04`) | `[code]` |
| `organization` | — | jamais imprimé, sauf par les drivers hérités (`@manual`) | `[observé]` |
| `editor` + `editortype` | `bbx:360-361` | seulement dans `incollection` : « in Prénom NOM (dir.) » | `[observé]` |
| Réalisateur | `bbx:465-467` | « NOM, Prénom, réal. » via `author` uniquement | `[observé]` |

## Sources consultées

- `style/sciencespo.bbx:1-538` ; `style/sciencespo.cbx:27-63` ; `style/sciencespo-common.def:1-23`.
- `/usr/share/texlive/texmf-dist/tex/latex/biblatex/biblatex.sty`, l. 3998-4001, 4108-4112, 4555-4580, 7450-7470 ; `biblatex.def`, l. 175, 561-591 ; `bbx/standard.bbx`, l. 28-752 ; `bbx/authoryear.bbx`, l. 147-154 ; `lbx/french.lbx`, l. 57-63, 391-392, 461-472.
- `documentation/citer-sources-rediger-bibliographie-fr-2026.pdf`, p. 3-7 ; `documentation/sciences-po-ecole-doctorale-note-french.csl`, l. 48-58, 389, 437-441.
- Essais : `bib.tex` et `loc.tex` (§ 6 de `08`) ; `pdftotext -layout bib.pdf` ; `pdftoppm -png -r 150` (pages 11, 28, 39 de `loc.pdf`) ; `pdftoppm -r 110` (page 1 de `bib.pdf`).
