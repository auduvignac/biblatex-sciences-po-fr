# 07 — Inventaire des sources bibliographiques (`bibliographies/*.bib`)

**Résumé.**
- 6 fichiers et **37 enregistrements** : 8 `@book`, 7 `@article`, 5 `@report`, 9 `@online`, 3 `@incollection`, 2 `@thesis`, 1 `@movie` et 2 `@xdata`.
- Les entrées reproduisent les exemples des guides. Elles ne couvrent qu'une petite partie de l'espace des cas :
  - aucune n'a `gender`, `langid`, `shorttitle`, `shorthand` ni `editor` hors `incollection` ;
  - aucune n'a quatre auteurs réels ni `organization`.
- `director` (`films.bib:2`) est supprimé par Biber ; `discipline` (`theses.bib:5`) n'est jamais imprimé.
- La section 3 liste les cas **non représentés**, avec la branche de code qu'ils exerceraient (identifiants `B-…` de `11-espace-de-tests.md` § 4).

## 1. Inventaire par entrée

Colonnes « main.tex » : § de `06` où la clé est passée à `\bookexample`/`\onlineexample` (citée par `\fullcite`, `\cite` et `\footciteexamplelocal`) ; « 2ᵉ » = utilisée comme clé B des locutions ; « démo » = seulement `\nocite{*}`.

| Fichier:l. | Clé | Type | `entrysubtype` | Champs | Cas illustré | `main.tex` |
|---|---|---|---|---|---|---|
| `articles.bib:2` | `Leca:2001` | article | — | author, title, journaltitle, monthtext, year, volume (romain `LI`), number (`1-2`), pages | volume et numéro, `monthtext` | 6.5 (l. 858) ; 4.3 (`\footcite[5]`) |
| `articles.bib:14` | `Simeant:1993` | article | — | author (avec `\'e`), title, journaltitle, monthtext, year, number, pages | sans volume, numéros regroupés | 6.5 (l. 874) |
| `articles.bib:25` | `Rinde:Rokkan:1959:Common` | **xdata** | — | author (2), title, journaltitle, year, volume, number, pages | données partagées | — (non imprimable) |
| `articles.bib:36` | `Rinde:Rokkan:1959` | article | — | xdata | 2 auteurs, langue étrangère, xdata | 6.5 (l. 890) |
| `articles.bib:41` | `Rinde:Rokkan:1959:Online` | article | — | xdata, url, urldate | même chose, avec URL | 6.5 (l. 908) |
| `articles.bib:48` | `Lechner:2014:Eotone` | article | — | author, title, journaltitle, monthtext, year, url, urldate | presse en ligne (sans volume, numéro ni pages) | 6.6 (l. 963) |
| `articles.bib:59` | `IHEMI:2025:LIREC75` | article | — | shortinstitution, sortkey, institution, **subtitle sans title**, issuetitlelabel, issuetitle, journaltitle, year, monthtext, number, url, urldate, `language={french}` | revue institutionnelle, dossier thématique | 6.5 (l. 947) |
| `articles.bib:75` | `Sibony2015:RDN` | article | — | author, title (finit par « ? »), journaltitle, issuetitle, monthtext, year, number, pages | `issuetitle` sans label | 6.5 (l. 925) |
| `films.bib:1` | `Jaeggi:2003` | movie | — | **director** (supprimé), author, title, medium, publisher, year, extent | film VHS | démo seulement |
| `livres.bib:2` | `Boursin:1991` | book | — | author, title, edition, publisher, location, year, pages | mention d'édition | 6.2 (l. 510) ; 2ᵉ (l. 524, 541) |
| `livres.bib:13` | `Castanet:2023` | book | — | idem | édition longue | 6.2 (l. 524) |
| `livres.bib:24` | `Fitoussi:1995` | book | — | author, title, publisher, location, year, pages | sans édition | 6.2 (l. 541) ; 4.3 ; 2ᵉ (20 fiches) |
| `livres.bib:34` | `Benjamin:2018` | book | — | + translator, origyear, series, number (`classiques`, non numérique) | traduit, date originale, collection | 6.2 (l. 560) |
| `livres.bib:48` | `Lazar:1991` | book | — | author (3), pages `VIII-204 p.` | 3 auteurs | 6.2 (l. 577) |
| `livres.bib:58` | `Hermet:2000` | book | — | author (3 + `others`) | *et al.* explicite | 6.2 (l. 593) |
| `livres.bib:68` | `Pilkington:1998` | book | — | + note, url, urldate | e-book anglais (sans `langid`) | 6.2 (l. 611) |
| `livres.bib:81` | `Vernant:2000` | book | — | + series, number (`430`) | collection numérotée | 6.2 (l. 628) ; 4.3 |
| `livres.bib:93` | `Hassenteufel:1993` | incollection | — | author, title, editor, editortype=`director`, booktitle, publisher, location, year, pages | chapitre | 6.4 (l. 796) |
| `livres.bib:106` | `Blancheton:2017:Crises:Common` | **xdata** | — | author, title, editor (2), editortype, booktitle, publisher, location, year, pages | données partagées | — |
| `livres.bib:118` | `Blancheton:2017:Crises` | incollection | — | xdata, series | chapitre en collection, 2 directeurs (dont l'auteur) | 6.4 (l. 815) |
| `livres.bib:124` | `Blancheton:2017:Crises:Online` | incollection | — | xdata, url, urldate | chapitre en ligne | 6.4 (l. 835) |
| `online.bib:1` | `GlobalWebIndex:2020` | online | statistic | institution, title, platform, pubdate (année), urldate, url | statistique (branche par défaut) | 6.11 (l. 1131) |
| `online.bib:11` | `SciencesPo:2017` | online | video | institution, title, platform, pubdate (j-m-a), urldate, url (avec `&`) | vidéo institutionnelle | 6.9 (l. 1075) |
| `online.bib:21` | `Has:2016:Zotero` | online | video | author, title (avec `{LaTeX}`), platform, pubdate, duration `7:09`, urldate, url | vidéo avec durée | 6.9 (l. 1059) |
| `online.bib:32` | `FranceCulture:2023:Holodomor` | online | podcast | **publisher** (responsable), title (avec « »), platform, pubdate, duration, series, urldate, url | podcast institutionnel | 6.10 (l. 1113) |
| `online.bib:44` | `Levy:2023:IAPodcast` | online | podcast | author, title, platform, pubdate, duration, series, urldate, url | podcast nominatif | 6.10 (l. 1095) |
| `online.bib:56` | `RindeRokkan:1959` | online | — | author (2), title, **journaltitle**, pubdate `1959-03`, volume, number, pages, urldate, url | article en ligne (branche `journaltitle`) | **démo seulement** |
| `online.bib:68` | `MemoireDesHommes:2013` | online | website | title, platform, pubdate, urldate, url | site sans responsable | **démo seulement** |
| `online.bib:77` | `PresidenceRepublique:2018:BoutiqueElysee` | online | website | institution (entre accolades), title, pubdate, urldate, url | page web institutionnelle | 6.8 (l. 1040) ; 2ᵉ (l. 1025) |
| `online.bib:86` | `Mondon:2023:IA` | online | website | author, title, pubdate (j-m-a), urldate, url | page web nominative | 6.8 (l. 1025) ; 2ᵉ (6 fiches) |
| `rapports.bib:1` | `Insee:2020` | report | — | shortinstitution, sortkey, title, number, institution, year, series, pagetotal | sans auteur, avec sigle | 6.3 (l. 686) ; 2ᵉ (l. 722-753) |
| `rapports.bib:12` | `EC:2022:AAR` | report | — | shortinstitution, sortkey, title, institution, number `(2022) 5064306`, year, pagetotal | sigle ≠ institution | 6.3 (l. 722) |
| `rapports.bib:22` | `Claeys:2005:PolicyMix` | report | — | author, title, institution, number, year, url, urldate | working paper avec auteur | 6.3 (l. 740) |
| `rapports.bib:32` | `UNEP:2024:AdaptationGap` | report | — | shortinstitution = institution, sortkey, title, year, pagetotal | sans sigle réel | 6.3 (l. 704) |
| `rapports.bib:41` | `Legacy:Report:Example` | report | — | title, institution, year, pages `37-87` | sans sigle, `pages` | 6.3 (l. 753) |
| `theses.bib:1` | `Brice:2004` | thesis | — | author, title, type, **discipline**, location, institution, year, pages `3 vol.` | thèse d'État | 6.7 (l. 990) |
| `theses.bib:12` | `Delanoue:2018` | thesis | — | author, title, type, location, institution, year, pages `489`, url, urldate | thèse avec URL | 6.7 (l. 1008) |

Vérifications `[code]` :
- `grep -n "gender\|langid\|shorttitle\|shorthand\|organization\|sortname\|presort" bibliographies/*.bib` ne renvoie que des `sortkey` ;
- `language` n'apparaît qu'en `articles.bib:72`.

## 2. Couverture des types et sous-types

| Type / sous-type | Entrées | Driver | Commentaire |
|---|---|---|---|
| `book` | 8 | `bbx:318` | pas de `book` sans auteur, sans lieu ni éditeur, avec `editor`, `pagetotal` ou `subtitle` |
| `incollection` | 3 | `bbx:352` | toujours `editortype=director` |
| `article` | 7 | `bbx:385` | un seul cas institutionnel (`IHEMI`) |
| `report` | 5 | `bbx:495` | aucun `type`, `note`, `organization` ni `series` + `pages` |
| `thesis` | 2 | `bbx:430` | toujours `location` + `institution` |
| `movie` | 1 | `bbx:462` | `director` perdu |
| `online` `website` | 3 | `bbx:251` | — |
| `online` `video` | 2 | `bbx:264` | pas de vidéo sans durée ni de vidéo avec `publisher` |
| `online` `podcast` | 2 | `bbx:255` | pas de podcast avec `updatedate` ni de podcast sans `platform` |
| `online` `statistic` | 1 | `bbx:264` (défaut) | — |
| `online` + `journaltitle` | 1 | `bbx:292` | démo seulement |
| `online` sans `entrysubtype` ni `journaltitle` | 0 | `bbx:264` | — |
| `xdata` | 2 | — | héritage de champs |

## 3. Cas non représentés et branches concernées

Les identifiants de branches (`B-bbx-N`, `B-cbx-N`, `B-vt1-N`) sont définis dans `11-espace-de-tests.md` § 4.

| # | Cas absent | Branche(s) exercée(s) | Intérêt |
|---|---|---|---|
| N1 | `gender` (7 valeurs + invalide) | `vt1:140` (`cite:idem`) | forme *Eadem*… (voir `04` § 5) |
| N2 | `langid` ≠ français | `\blx@beglangcite`, chaînes du `.def` | langue (`04` § 7) ; relance permanente |
| N3 | `shorttitle` | `cbx:155-157, 188-190, 219-221` | titre court avant *Op. cit.* |
| N4 | `shorthand` | `vt1:108, 123` | sigle, `cbx:noidem` |
| N5 | 4 auteurs ou plus réels | `bbx:63-68` | *et al.* avec `minnames=1` |
| N6 | `book` avec `editor` seul | `labelname` = editor ; `editor` non imprimé | perte d'information |
| N7 | `book` sans `location`/`publisher` | `bbx:333-335` | « : » orphelin |
| N8 | `book` + `pagetotal` | ignoré | — |
| N9 | `incollection` sans `editor` / sans `editortype` / `editortype` non chaîne | B-bbx-361, B-bbx-98 | « in. » orphelin |
| N10 | `incollection` + `number` de collection | B-bbx-379 | « (Coll, 4) » |
| N11 | `article` sans `volume`, `number` ni `pages` | B-bbx-402/403/404 | virgule orpheline |
| N12 | `article` avec `month` sans `monthtext` | B-bbx-400 | « mars 2010 » |
| N13 | `article` à page unique | B-bbx-408 | « pp. 7 » |
| N14 | `article` institutionnel sans sigle | B-bbx-390/391 | — |
| N15 | `thesis` sans `location` ou sans `institution` | B-bbx-439-445 | — |
| N16 | `thesis` sans `type` | B-bbx-436 | — |
| N17 | `movie` sans `author` (ou avec `director` seul) | B-bbx-466 | réalisateur perdu |
| N18 | `movie` sans `medium`, `publisher`, `year` ou `extent` | B-bbx-470-475 | — |
| N19 | `online` avec `updatedate` | B-bbx-153-161 | date sans libellé |
| N20 | `online` `video` sans `duration`, avec `publisher` | B-bbx-215-216, B-bbx-268-270 | — |
| N21 | `online` `podcast` sans `author` ni `publisher` | B-bbx-238 | repli sur `institution` |
| N22 | `online` sans aucun responsable ou avec `organization` | B-bbx-239, B-cbx-198-200 | `organization` perdue |
| N23 | `online` sans `urldate`, sans `url` | B-bbx-188, B-bbx-198, B-bbx-203 | — |
| N24 | `online` `statistic` avec `duration` | B-bbx-268 | durée ignorée |
| N25 | `online` sous-type inconnu | B-bbx-310/312 (faux, faux) | branche par défaut |
| N26 | `online` + `journaltitle` sans `pubdate`, `volume`, `number` ou `pages` | B-bbx-296/299/302 | — |
| N27 | `report` avec `type`, `type` + `number`, `note`, `organization` | B-bbx-507-519 | `organization` perdue |
| N28 | `report` avec auteur + `pagetotal` + postnote | `cbx:57-61` | « N p. p. 45 » |
| N29 | `report` sans `shortinstitution` ni `institution` | B-cbx-166 | préfixe vide |
| N30 | `pubdate` partielle (`aaaa-mm`) | B-bbx-133/136 | « mars 1959 » |
| N31 | `duration` à 3 segments | B-bbx-114 | brut |
| N32 | Types sans driver : `inbook`, `collection`, `proceedings`, `inproceedings`, `manual`, `patent`, `reference`, `inreference`, `unpublished`, `misc`… | `standard.bbx` | rendu auteur-année (`02` § 9) |
| N33 | Types du guide 2026 sans exemple : carte, entrée de dictionnaire, brevet, prompt d'IA, citation secondaire | aucun driver | voir `10` |
| N34 | Deux entrées d'un même auteur et d'une même année | tri, `extradate` | pas de « a/b » |
| N35 | Entrée sans aucun nom de tri | `bbx:14-24` | placée en tête |
| N36 | Même auteur, deux œuvres (pour *Idem*/*Op. cit.*) | `vt1:111, 117` | *Idem* ; suppression d'*Op. cit.* |

## Sources consultées

- `bibliographies/articles.bib:1-84`, `films.bib:1-9`, `livres.bib:1-128`, `online.bib:1-93`, `rapports.bib:1-46`, `theses.bib:1-22` (lecture intégrale et extraction automatique des champs par expression régulière, en Python).
- `main.tex:510-1131` (`grep -n "^|{"`) ; `main.bbl` et `demo.bbl` des copies compilées.
- `style/sciencespo.bbx`, `style/sciencespo.cbx`.
