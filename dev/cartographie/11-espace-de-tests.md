# 11 — Espace de tests (catalogue, sans implémentation)

**Résumé.**
- L'espace des cas est décrit comme un **produit de dimensions** (§ 1), puis réduit de façon argumentée (§ 2).
- Le catalogue compte **195 cas** numérotés (§ 3). Chacun donne ses dimensions, une entrée `.bib` minimale, la séquence de commandes, la sortie attendue (source normative, ou « norme absente : référence = comportement actuel, à valider »), la sortie produite quand elle est connue, le statut présumé et le niveau de preuve.
- La couverture (§ 4) montre que les **93 règles** de `10-matrice-conformite.md` et les **159 tests conditionnels** sont tous couverts. Ces tests comprennent ceux de `style/` (147) et 12 tests hérités de `verbose-trad1.cbx` pertinents pour les locutions, soit 318 issues. 304 issues sont couvertes ; 14 sont **inatteignables**, chacune avec sa justification.
- Aucun script, harnais ni fichier `.tex` de test n'est livré. Les fixtures nommées (A, A2, B, AST, L, R, W) sont définies au § 3.0.

Répartition des statuts présumés : conforme : 20 ; inconnu : 102 ; inconnu (à vérifier) : 8 ; écart : 56 ; écart (non implémenté) : 9.
Répartition par domaine : LIV : 14 ; CHA : 7 ; ART : 15 ; THE : 5 ; FIL : 4 ; ONL : 21 ; RAP : 11 ; HER : 12 ; CMD : 18 ; LOC : 50 ; GNR : 9 ; LNG : 5 ; OPT : 8 ; TRI : 8 ; DM : 5 ; INV : 3.

## 1. Dimensions

| # | Dimension | Valeurs énumérées |
|---|---|---|
| D1 | Type d'entrée | `book`, `incollection`, `article`, `thesis`, `movie`, `online`, `report` (drivers du style) ; `inbook`, `collection`, `proceedings`, `inproceedings`, `manual`, `patent`, `reference`, `inreference`, `unpublished`, `misc`, `booklet`, `periodical`, `dataset`, `software`, `mvbook`, `bookinbook`, `suppbook`, `suppcollection`, `review`, `suppperiodical` (héritage, `02` § 9) ; `xdata` |
| D2 | `entrysubtype` (`online`) | absent, `website`, `video`, `podcast`, `statistic`, autre valeur |
| D3 | Présence de chaque champ lu par le driver | présent / absent, pour chaque champ des tableaux de `02` §§ 1-7 (environ 60 couples type × champ) |
| D4 | Nature du responsable | 1 personne ; 2 ; 3 ; 4 et plus (*et al.*) ; 3 + `others` ; `institution` ; `institution` + `shortinstitution` ; `shortinstitution` = `institution` ; `organization` ; `editor` avec ou sans `editortype` (chaîne localisable ou non) ; `publisher` (podcast) ; réalisateur (`director` / `author`) ; `translator` ; aucun |
| D5 | `gender` | absent, `sm`, `sf`, `sn`, `pm`, `pf`, `pn`, `pp`, invalide |
| D6 | `langid` | absent, `french`, `english`, autre (`german`) ; `language` sans `langid` |
| D7 | Commande de citation | `\cite`, `\parencite`, `\footcite`, `\footcitetext`, `\smartcite`, `\autocite`, `\fullcite`, `\footfullcite`, `\textcite`, `\cites`/`\footcites`, `\citeauthor`/`\citetitle`/`\citeyear`, `\supercite`, `\nocite`, `\mancite` |
| D8 | Contexte | corps du texte ; note (`\footnote` ou wrapper) ; `\footcitetext` ; flottant ; à l'intérieur d'une `refsection` |
| D9 | Position | première ; consécutive (même note, note suivante) ; après une note sans citation ; après interruption par une autre source ; après interruption par une autre œuvre du **même** auteur ; nouvelle page ; après `\citereset` ; après `\mancite` ; autre `refsection` (à l'ouverture, après la fermeture) ; `refsegment` ; citation de plusieurs clés |
| D10 | Prénote et postnote | absentes ; prénote seule ; page (`45`) ; plage (`45-46`, `45--46`) ; texte libre (`chap. 2`) ; `\pno`, `\ppno` ; « `p.45` » (littéral de `main.tex`) ; identique ou différente de la précédente |
| D11 | Titres et sigles | `shorttitle` présent ou absent ; `title` absent (`labeltitle` indéfini) ; `subtitle` ; `shorthand` |
| D12 | Options | `ibidtracker`, `idemtracker`, `opcittracker`, `loccittracker`, `citetracker` ∈ {true, false, context, strict, constrict} ; `pagetracker` ∈ {true, false, page, spread} ; `strict` ; `ibidpage` ; `citepages` ∈ {permit, suppress, omit, separate} ; `maxnames`/`minnames` ; `url` ; `urldate` ; `autolang` |
| D13 | Bibliographie finale | tri (avec ou sans nom de tri ; `sortkey` ; `presort` ; même auteur et même année ; années différentes) ; filtres `\printbibliography[type=…]` ; mode `\demobib` |
| D14 | Moteur | XeLaTeX (référence), pdfLaTeX, LuaLaTeX |

## 2. Combinaisons et réduction

### 2.1 Classement des produits

| Produit de dimensions | Classe | Justification |
|---|---|---|
| D5 (`gender`) × responsable non nominal (institution, organisation, aucun) | **interdit** | pas de `labelname`, donc pas de `fullhash` : *Idem* est impossible (`04` § 4.2) |
| D5 × D9 ≠ « retour sur une œuvre déjà vue après une autre œuvre du même auteur » | **redondant** | `cite:idem` n'est atteint qu'à `vt1:111` ; ailleurs, `gender` n'est jamais lu |
| D2 × type ≠ `online` | **interdit** | `entrysubtype` n'est lu que par `bbx:191, 237-312` et `cbx:16, 20` |
| D6 × locutions | **redondant** au-delà d'une langue étrangère | les formes abrégées restent françaises (`04` § 7) |
| D7 : `\parencite`, `\footcitetext`, `\smartcite` × D9 | **redondant** avec `\cite`/`\footcite` | même boucle (`cbx:94-147`) et même bibmacro `cite` ; seuls le wrapper et le contexte diffèrent |
| D7 : `\citeauthor`/`\citetitle`/`\citeyear` × D9 | **redondant** | les trackers sont désactivés (`biblatex.def:2172-2240`) |
| D12 : `strict=true` × D9 | **redondant** avec le défaut | `strict=true` = `constrict` (`vt1:23-25`) |
| D12 : `pagetracker` × D9 | **redondant** | non lu par `verbose-trad1` |
| D4 : `director` seul × autres dimensions | **redondant** avec « aucun responsable » | `director` est supprimé par Biber |
| D14 × D9 | **hors périmètre** pour l'aiguillage | logique indépendante du moteur ; texte identique entre pdfLaTeX et XeLaTeX (`08` § 4) |
| D1 types hérités × D9 | **pertinent, à faible priorité** | même aiguillage `cite` ; seuls le rendu complet et `cite:title` diffèrent |
| D1 × D3 × première citation | **pertinent** | chaque champ correspond à une branche (`02`) |
| D9 × D10 × D11 × D12 (`ibidpage`, `strict`, trackers) | **pertinent** | cœur des locutions |
| Flottants (D8) | **hors périmètre** (`trackfloats` non utilisé) | à ajouter si la question se pose |

### 2.2 Stratégies de réduction possibles (au choix du testeur)

| Stratégie | Principe | Taille | Risque |
|---|---|---|---|
| Par branches de code (adoptée pour ce catalogue) | au moins un cas par issue (V/F) de chaque test conditionnel, plus les règles de `10` | ~190 cas | les interactions entre branches ne sont pas toutes couvertes |
| Par paires | toutes les paires de valeurs des dimensions pertinentes (outil de type *pairwise*) | quelques centaines de cas | génère des combinaisons interdites, qu'il faut filtrer (§ 2.1) |
| Par séquences de positions | automate des états de `04` § 6 : chaque transition × {texte, note} × {avec, sans postnote} | ~60 séquences | ne couvre pas les drivers |
| Exhaustive locale | produit complet sur D9 × D10 × D12 pour un seul type (`book`) | ~1 000 | coût de compilation (~10 s par document, `08` § 4) : regrouper plusieurs séquences par document |

Ce catalogue suit la première stratégie, avec en plus les séquences exigées pour les locutions (`04` § 8). Les cas peuvent être regroupés dans un même document : une séquence par page, `\citereset` entre deux séquences, sauf quand la séquence teste justement la réinitialisation.

## 3.0 Fixtures nommées

```bibtex
@book{A,   author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
@book{A2,  author={Dupont, Jean}, title={Second livre}, location={Paris}, publisher={Seuil}, year={2002}}
@book{B,   author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
@book{AST, author={Dupont, Jean}, title={Troisième livre au titre long}, shorttitle={Troisième}, location={Paris}, publisher={Seuil}, year={2003}}
@article{L, author={Leca, Jean}, title={Les 50 ans de la RFSP}, journaltitle={Revue française de science politique}, monthtext={fév.-avr. 2001}, year={2001}, volume={LI}, number={1-2}, pages={5-17}}
@report{R, shortinstitution={Insee}, sortkey={Insee}, title={Démographie}, number={001641607}, institution={Institut national de la statistique et des études économiques}, year={2020}, series={Séries chronologiques}, pagetotal={150}}
@online{W, institution={{Présidence de la République}}, entrysubtype={website}, title={Entrez dans la boutique}, pubdate={2018}, urldate={2023-04-05}, url={https://www.elysee.fr/x}}
```

Sauf mention contraire, les cas utilisent les options de `main.tex:29-39`, un document XeLaTeX minimal (`09` § 3) et `\citereset` avant la séquence. « Produit » cite les essais de `08` § 6 quand la preuve est `[observé]`. Les noms de famille y sont en petites capitales, que la transcription `pdftotext` ne restitue pas.


## 3. Catalogue


### 3.1 Livres (`book`)


**1. T-LIV-001 — Livre complet minimal**

- Dimensions : book ; champs author,title,location,publisher,year,pages ; \fullcite texte ; première
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\fullcite{A}`
- Attendu : « DUPONT, Jean. *Premier livre*. Paris : Seuil. 2001. 100 p. » (G26 p.3)
- Produit : « Dupont, Jean. *Premier livre*. Paris : Seuil. 2001. 100 p. » (DUPONT en petites capitales), sans point final ajouté
- Statut présumé : **conforme** — preuve [observé]
- Couvre : branches bbx-325V, bbx-336V, bbx-339V, bbx-343V, bbx-347V, cbx-30V, bbx-64V, bbx-66F ; règles R-LIV-01, R-LIV-02, R-LIV-06, R-LIV-08, R-GEN-04, R-GEN-09

**2. T-LIV-002 — Livre traduit, date originale, collection**

- Dimensions : book ; translator, origyear, series, number non numérique ; \fullcite + bibliographie
- Entrée minimale :

  ```bibtex
  @book{T, author={Benjamin, Walter}, title={Le surréalisme : et autres textes}, translator={Mannoni, Olivier}, publisher={Payot}, location={Paris}, year={2018}, origyear={1927}, pages={119 p.}, series={Petite bibliothèque Payot}, number={classiques}}
  ```
- Séquence : `\fullcite{T} \printbibliography`
- Attendu : « … Traduit par Olivier MANNONI. Paris : Payot. [1927] 2018. 119 p. (Petite bibliothèque Payot, classiques). » (G26 p.3)
- Produit : citation : « Traduit par Olivier Mannoni » ; bibliographie : « Traduit par Mannoni, Olivier »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches bbx-325F, bbx-336F, bbx-343F, bbx-346F ; règles R-LIV-03, R-LIV-07, R-LIV-09

**3. T-LIV-003 — Livre numérique avec URL et note**

- Dimensions : book ; note, url, urldate ; \fullcite sans postnote
- Entrée minimale :

  ```bibtex
  @book{P, author={Pilkington, Hilary}, title={Migration, Displacement and Identity in Post-Soviet Russia}, publisher={Taylor \& Francis}, location={London}, year={1998}, pages={265 p.}, note={ProQuest Ebook Central}, url={https://ebookcentral.proquest.com/x}, urldate={2023-04-04}}
  ```
- Séquence : `\fullcite{P}`
- Attendu : « …Russia, London : Taylor & Francis. 1998. ProQuest Ebook Central, 265 p. URL : … [consulté le 4 avril 2023]. » (G26 p.3)
- Produit : « …Russia. London : Taylor & Francis. 1998. ProQuest Ebook Central. 265 p. URL : … [consulté le 4 avr. 2023]. »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches bbx-339F, bbx-347F, bbx-198F, bbx-203F, bbx-188F, bbx-191F, bbx-172F, bbx-175F, bbx-178F, bbx-208F ; règles R-LIV-11, R-GEN-10, R-GEN-11

**4. T-LIV-004 — Livre avec URL et postnote en citation complète**

- Dimensions : book ; url, urldate ; \fullcite[45]
- Entrée minimale :

  ```bibtex
  (entrée P de T-LIV-003)
  ```
- Séquence : `\fullcite[45]{P}`
- Attendu : « … [consulté le 4 avril 2023], p. 45 » [déduit du guide]
- Produit : « … [consulté le 4 avr. 2023], p. 45 » (pas de point après « ] »)
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches bbx-208V, cbx-30F, cbx-54F, cbx-58F ; règles R-GEN-11

**5. T-LIV-005 — URL sans date de consultation**

- Dimensions : book ; url sans urldate ; \fullcite, puis \fullcite[45]
- Entrée minimale :

  ```bibtex
  @book{U, author={Url, Sansdate}, title={Livre url sans date}, location={Paris}, publisher={P}, year={2010}, url={https://example.org/u}}
  ```
- Séquence : `\fullcite{U} ; \fullcite[45]{U}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « … URL : https://example.org/u. » ; « … URL : https://example.org/u, p. 45 »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches bbx-203V, bbx-204F, bbx-204V ; règles R-GEN-10

**6. T-LIV-006 — Collection numérotée**

- Dimensions : book ; series + number numérique
- Entrée minimale :

  ```bibtex
  @book{V, author={Vernant, Jean-Pierre}, title={Entre mythe et politique}, publisher={Seuil}, location={Paris}, year={2000}, pages={658 p.}, series={Points. Essais}, number={430}}
  ```
- Séquence : `\fullcite{V}`
- Attendu : « (Points. Essais ; 430) » (GND p.2) ou « (Points. Essais ; n˚ 430) » (CSL l.380-386)
- Produit : « (Points. Essais, 430) »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches bbx-343F, bbx-346F ; règles R-LIV-10

**7. T-LIV-007 — Collection sans numéro**

- Dimensions : book ; series sans number
- Entrée minimale :

  ```bibtex
  @book{S, author={Coll, Ection}, title={Titre}, location={Paris}, publisher={P}, year={2000}, series={Coll}}
  ```
- Séquence : `\fullcite{S}`
- Attendu : « … 2000. (Coll). » (G26 p.3)
- Produit : « … 2000. (Coll) » [déduit]
- Statut présumé : **conforme** — preuve [déduit]
- Couvre : branches bbx-343F, bbx-346V ; règles R-LIV-09

**8. T-LIV-008 — Mention d'édition textuelle et numérique**

- Dimensions : book ; edition = « Nouv. éd. » puis edition = 3
- Entrée minimale :

  ```bibtex
  @book{E1, author={Boursin, Jean-Louis}, title={Comprendre la statistique descriptive}, edition={Nouv. éd.}, publisher={A. Colin}, location={Paris}, year={1991}, pages={168 p.}}
  @book{E2, author={Auteur, Trad}, title={Livre}, edition={3}, location={Paris}, publisher={P}, year={2010}}
  ```
- Séquence : `\fullcite{E1} ; \fullcite{E2}`
- Attendu : « Nouv. éd. » (G26 p.3) ; « 3e éd. » (CSL l.327-331)
- Produit : « Nouv. éd. » ; « 3. »
- Statut présumé : **écart** — preuve [observé]
- Couvre : règles R-LIV-04, R-LIV-05

**9. T-LIV-009 — Livre sans lieu ni éditeur**

- Dimensions : book ; location et publisher absents
- Entrée minimale :

  ```bibtex
  @book{NL, author={Sans, Lieu}, title={Sans lieu ni éditeur}, year={2012}}
  ```
- Séquence : `\fullcite{NL}`
- Attendu : pas de « : » orphelin (invariant) ; la CSL écrit « [s.l.] : [s.n.] » (l.186-213)
- Produit : « Sans, Lieu. *Sans lieu ni éditeur* : 2012. »
- Statut présumé : **écart** — preuve [observé]
- Couvre : règles R-LIV-06

**10. T-LIV-010 — Ouvrage dirigé sans auteur**

- Dimensions : book ; editor seul
- Entrée minimale :

  ```bibtex
  @book{ED, editor={Editeur, Seul}, title={Ouvrage dirigé}, location={Paris}, publisher={P}, year={2011}}
  ```
- Séquence : `\fullcite{ED} \printbibliography`
- Attendu : directeur affiché (G26 p.2 : auteur connu)
- Produit : « *Ouvrage dirigé*. Paris : P. 2011. » (editor perdu ; classé à « Editeur »)
- Statut présumé : **écart (non implémenté)** — preuve [observé]
- Couvre : règles R-LIV-12, R-GEN-01

**11. T-LIV-011 — Sous-titre et nombre de pages total**

- Dimensions : book ; subtitle, pagetotal
- Entrée minimale :

  ```bibtex
  @book{ST, author={Sous, Titre}, title={Titre}, subtitle={Sous-titre}, location={Paris}, publisher={P}, year={2000}, pagetotal={200}}
  ```
- Séquence : `\fullcite{ST}`
- Attendu : « Titre : sous-titre. … 200 p. » [déduit]
- Produit : subtitle et pagetotal ignorés [déduit du code bbx:323, 342]
- Statut présumé : **écart** — preuve [déduit]
- Couvre : règles R-LIV-01

**12. T-LIV-012 — Trois auteurs**

- Dimensions : book ; 3 auteurs
- Entrée minimale :

  ```bibtex
  @book{L3, author={Lazar, Marc and Waller, Michael and Courtois, Stephane}, title={Comrades and brothers}, publisher={Cass}, location={London}, year={1991}, pages={VIII-204 p.}}
  ```
- Séquence : `\fullcite{L3}`
- Attendu : « LAZAR, Marc, Michael WALLER et Stéphane COURTOIS » (CSL l.50 : seul le premier inversé)
- Produit : « Lazar, Marc, Waller, Michael et Courtois, Stephane »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches bbx-64V, bbx-64F, bbx-66F ; règles R-GEN-05

**13. T-LIV-013 — Trois auteurs et others**

- Dimensions : book ; author = 3 noms and others
- Entrée minimale :

  ```bibtex
  @book{H, author={Hermet, Guy and Badie, Bertrand and Birnbaum, Pierre and others}, title={Dictionnaire}, publisher={A. Colin}, location={Paris}, year={2000}, pages={287 p.}}
  ```
- Séquence : `\fullcite{H}`
- Attendu : « HERMET, Guy, BADIE, Bertrand, BIRNBAUM, Pierre et al. » (GND p.2)
- Produit : identique (petites capitales)
- Statut présumé : **conforme** — preuve [observé]
- Couvre : branches bbx-64V, bbx-66V ; règles R-GEN-07

**14. T-LIV-014 — Quatre auteurs**

- Dimensions : book ; 4 auteurs ; options par défaut
- Entrée minimale :

  ```bibtex
  @book{Q, author={Aaa, Un and Bbb, Deux and Ccc, Trois and Ddd, Quatre}, title={Quatre auteurs}, location={Paris}, publisher={P}, year={2010}}
  ```
- Séquence : `\footcite{Q} ; \printbibliography`
- Attendu : 3 premiers noms puis *et al.* (CSL l.389, 437)
- Produit : « Aaa, Un et al. » (minnames effectif = 1)
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches bbx-64V, bbx-66V ; règles R-GEN-06, R-CIT-11

### 3.2 Chapitres (`incollection`)


**15. T-CHA-001 — Chapitre complet**

- Dimensions : incollection ; editor, editortype=director, pages en plage
- Entrée minimale :

  ```bibtex
  @incollection{C1, author={Hassenteufel, Patrick}, title={Les automnes infirmiers}, editor={Fillieule, Olivier}, editortype={director}, booktitle={Sociologie de la protestation}, publisher={l'Harmattan}, location={Paris}, year={1993}, pages={93-120}}
  ```
- Séquence : `\fullcite{C1}`
- Attendu : « HASSENTEUFEL, Patrick. « Les automnes infirmiers » in Olivier FILLIEULE (dir.). *Sociologie de la protestation*. Paris : l'Harmattan. 1993, p. 93-120. » (G26 p.4)
- Produit : « … in Olivier Fillieule (dir.). *Sociologie de la protestation*. Paris : l'Harmattan. 1993. p. 93-120 »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches bbx-361F, bbx-98V, bbx-372V, bbx-376V, bbx-380V ; règles R-CHA-01, R-CHA-02, R-CHA-03, R-CHA-04

**16. T-CHA-002 — Chapitre en collection, deux directeurs**

- Dimensions : incollection ; series ; 2 editors
- Entrée minimale :

  ```bibtex
  @incollection{C2, author={Blancheton, Bertrand}, title={Chapitre IV}, editor={Bonin, Hubert and Blancheton, Bertrand}, editortype={director}, booktitle={Crises}, publisher={Droz}, location={Genève}, year={2017}, pages={103-110}, series={Publications d'histoire économique}}
  ```
- Séquence : `\fullcite{C2}`
- Attendu : « … in Hubert BONIN et Bertrand BLANCHETON (dir.). … (Publications…). » (G26 p.4)
- Produit : « … in Hubert Bonin et Bertrand Blancheton (dir.). … 2017. p. 103-110. (Publications…) »
- Statut présumé : **conforme** — preuve [observé]
- Couvre : branches bbx-376F, bbx-379V ; règles R-CHA-02, R-CHA-05

**17. T-CHA-003 — Chapitre : série numérotée, editortype=editor**

- Dimensions : incollection ; series + number ; editortype=editor
- Entrée minimale :

  ```bibtex
  @incollection{C3, author={Chap, Trois}, title={Chapitre}, editor={Dir, Un}, editortype={editor}, booktitle={Livre hôte}, location={Paris}, publisher={P}, year={2015}, pages={5-9}, series={Coll}, number={4}}
  ```
- Séquence : `\fullcite{C3}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « … in Un Dir (éd.). … p. 5-9. (Coll, 4) »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches bbx-379F, bbx-98V

**18. T-CHA-004 — Chapitre en ligne**

- Dimensions : incollection ; url, urldate
- Entrée minimale :

  ```bibtex
  (C2 + url={https://www.cairn.info/x}, urldate={2018-11-06})
  ```
- Séquence : `\fullcite{C2o}`
- Attendu : « … URL : … [consulté le 6 novembre 2018]. » (G26 p.4)
- Produit : « … URL : … [consulté le 6 nov. 2018]. »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches bbx-380F ; règles R-CHA-06, R-GEN-11

**19. T-CHA-005 — Chapitre sans editortype, page unique**

- Dimensions : incollection ; editor sans editortype ; pages=5
- Entrée minimale :

  ```bibtex
  @incollection{C5, author={Chap, Deux}, title={Chapitre}, editor={Dir, Un}, booktitle={Livre hôte}, location={Paris}, publisher={P}, year={2015}, pages={5}}
  ```
- Séquence : `\fullcite{C5}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « … in Un Dir. *Livre hôte*. Paris : P. 2015. p. 5 » (le libellé « p. » est le même pour page et pages : la branche n'est pas visible)
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches bbx-361V, bbx-372F

**20. T-CHA-006 — editortype non localisable**

- Dimensions : incollection ; editortype={coordinateur}
- Entrée minimale :

  ```bibtex
  (C5 + editortype={coordinateur})
  ```
- Séquence : `\fullcite{C6}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « (coordinateur) » [déduit, bbx:98-100]
- Statut présumé : **inconnu** — preuve [déduit]
- Couvre : branches bbx-98F

**21. T-CHA-007 — Chapitre sans directeur, lieu, éditeur ni pages**

- Dimensions : incollection minimal
- Entrée minimale :

  ```bibtex
  @incollection{CM, author={Chap, Itre}, title={Chapitre minimal}, booktitle={Livre hôte}, year={2015}}
  ```
- Séquence : `\fullcite{CM}`
- Attendu : pas de « in » ni de « p. » orphelins (invariant)
- Produit : « Chap, Itre. « Chapitre minimal » in. *Livre hôte* : 2015. p. »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches bbx-361V ; règles R-CHA-07

### 3.3 Articles (`article`)


**22. T-ART-001 — Article complet**

- Dimensions : article ; monthtext, volume, number, pages (plage)
- Entrée minimale :

  ```bibtex
  @article{L, author={Leca, Jean}, title={Les 50 ans de la RFSP}, journaltitle={Revue française de science politique}, monthtext={fév.-avr. 2001}, year={2001}, volume={LI}, number={1-2}, pages={5-17}}
  ```
- Séquence : `\fullcite{L}`
- Attendu : « LECA, Jean. « Les 50 ans de la RFSP ». *Revue française de science politique*. fév.-avr. 2001, vol. LI no 1-2. p. 5-17. » (G26 p.4, GND p.2)
- Produit : « Leca, Jean. « Les 50 ans… ». *Revue…*, fév.-avr. 2001, vol. LI, nº 1-2, pp. 5-17 »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches bbx-389F, bbx-280V, bbx-400F, bbx-402F, bbx-403F, bbx-404F, bbx-408V, bbx-415F, bbx-425V, def-5aV ; règles R-ART-01, R-ART-02, R-ART-03, R-ART-04, R-ART-05

**23. T-ART-002 — Article sans volume**

- Dimensions : article ; number + pages
- Entrée minimale :

  ```bibtex
  @article{S, author={Siméant, Johanna}, title={Violence d'un répertoire}, journaltitle={Cultures et conflits}, monthtext={print.-été 1993}, year={1993}, number={9-10}, pages={315-338}}
  ```
- Séquence : `\fullcite{S}`
- Attendu : « … print.-été 1993, n° 9-10, p. 315-338. » (GND p.2)
- Produit : « … print.-été 1993, nº 9-10, pp. 315-338 »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches bbx-402V ; règles R-ART-04

**24. T-ART-003 — Article sans monthtext (xdata), anglais**

- Dimensions : article par xdata ; year sans monthtext
- Entrée minimale :

  ```bibtex
  @xdata{X, author={Rinde, Erik and Rokkan, Stein}, title={Toward…: Introduction}, journaltitle={The Journal of Conflict Resolution}, year={1959}, volume={3}, number={1}, pages={1-5}}
  @article{R1, xdata={X}}
  ```
- Séquence : `\fullcite{R1}`
- Attendu : « RINDE, Erik et Stein ROKKAN. « Toward…: Introduction ». *The Journal of Conflict Resolution*. 1959, vol.3 no 1. p. 1-5. » (G26 p.4)
- Produit : « Rinde, Erik et Rokkan, Stein. « Toward… : Introduction ». *The Journal…*, 1959, vol. 3, nº 1, pp. 1-5 »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches bbx-400V ; règles R-ART-02, R-ART-03, R-ART-07, R-GEN-05

**25. T-ART-004 — Article en ligne**

- Dimensions : article ; url, urldate
- Entrée minimale :

  ```bibtex
  @article{R2, xdata={X}, url={http://www.jstor.org/stable/172864}, urldate={2017-01-24}}
  ```
- Séquence : `\fullcite{R2}`
- Attendu : « … p. 1-5. URL : … [consulté le 24 janvier 2017]. » (G26 p.4)
- Produit : « …, pp. 1-5. URL : … [consulté le 24 jan. 2017]. »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches bbx-425F ; règles R-GEN-11

**26. T-ART-005 — Article : une seule page**

- Dimensions : article ; pages=7
- Entrée minimale :

  ```bibtex
  @article{AF, author={Art, Complet}, title={Article complet}, journaltitle={Revue}, month={3}, year={2010}, volume={2}, number={3}, pages={7}}
  ```
- Séquence : `\fullcite{AF}`
- Attendu : « p. 7 » (G26 p.4)
- Produit : « Revue, mars 2010, vol. 2, nº 3, pp. 7 »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches bbx-400V, bbx-408V ; règles R-ART-04

**27. T-ART-006 — Article : pages non numériques**

- Dimensions : article ; pages={s.p.}
- Entrée minimale :

  ```bibtex
  (AF + pages={s.p.})
  ```
- Séquence : `\fullcite{AFs}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « p. s.p. » [déduit, bbx:408-410]
- Statut présumé : **inconnu** — preuve [déduit]
- Couvre : branches bbx-408F

**28. T-ART-007 — Article sans volume, numéro ni pages**

- Dimensions : article minimal
- Entrée minimale :

  ```bibtex
  @article{AM, author={Revue, Auteur}, title={Article minimal}, journaltitle={Revue X}, year={2013}}
  ```
- Séquence : `\fullcite{AM}`
- Attendu : pas de virgule orpheline (invariant)
- Produit : « Revue, Auteur. « Article minimal ». *Revue X*, 2013, »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches bbx-402V, bbx-403V, bbx-404V ; règles R-ART-06

**29. T-ART-008 — Article institutionnel sans sigle**

- Dimensions : article ; institution sans author
- Entrée minimale :

  ```bibtex
  @article{AI, institution={Institut Sans Sigle}, title={Article institutionnel}, journaltitle={Revue}, year={2010}}
  ```
- Séquence : `\fullcite{AI}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Institut Sans Sigle. « Article institutionnel ». *Revue*, 2010, »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches bbx-389V, bbx-390V, bbx-391F, bbx-415V, bbx-417V, bbx-419V ; règles R-ART-08

**30. T-ART-009 — Article institutionnel avec sigle**

- Dimensions : article ; shortinstitution + institution
- Entrée minimale :

  ```bibtex
  @article{AS, shortinstitution={ISS}, institution={Institut Sigle}, title={Article sigle}, journaltitle={Revue}, monthtext={été 2010}, number={5}}
  ```
- Séquence : `\fullcite{AS}`
- Attendu : sigle en tête, nom complet en fin (main.tex:912)
- Produit : « ISS. « Article sigle ». *Revue*, été 2010, nº 5. Institut Sigle »
- Statut présumé : **conforme** — preuve [observé]
- Couvre : branches bbx-390F, bbx-419F, bbx-421F ; règles R-ART-08

**31. T-ART-010 — Article sans aucun responsable**

- Dimensions : article ; ni author ni institution
- Entrée minimale :

  ```bibtex
  @article{A0, title={Anonyme}, journaltitle={Revue}, year={2010}, pages={3}}
  ```
- Séquence : `\fullcite{A0}`
- Attendu : commence par le titre (G26 p.2)
- Produit : « « Anonyme ». *Revue*, 2010, pp. 3 » [déduit]
- Statut présumé : **inconnu** — preuve [déduit]
- Couvre : branches bbx-391V, bbx-421V ; règles R-GEN-08

**32. T-ART-011 — Article avec editor sans author**

- Dimensions : article ; editor
- Entrée minimale :

  ```bibtex
  @article{AE, editor={Dir, Ecteur}, shortinstitution={S}, institution={I}, title={T}, journaltitle={Revue}, year={2010}}
  ```
- Séquence : `\fullcite{AE}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : sigle en tête ; institution **non** répétée en fin (bbx:417) [déduit]
- Statut présumé : **inconnu** — preuve [déduit]
- Couvre : branches bbx-417F

**33. T-ART-012 — Revue institutionnelle avec dossier et sous-titre seul**

- Dimensions : article ; issuetitlelabel, issuetitle, subtitle sans title
- Entrée minimale :

  ```bibtex
  @article{IH, shortinstitution={{IHEMI}}, institution={{Institut des Hautes Etudes}}, subtitle={Leçons tirées du Japon}, issuetitlelabel={Dossier thématique}, issuetitle={Le volontariat}, journaltitle={LIREC}, year={2025}, monthtext={décembre 2025}, number={75}, url={https://www.ihemi.fr/x}, urldate={2026-03-14}}
  ```
- Séquence : `\fullcite{IH}`
- Attendu : main.tex:929 : « Institution abrégée. *Titre de la revue*, Dossier thématique : « Titre du numéro », mois année, nº y. Institution nom complet. URL… »
- Produit : « IHEMI. *LIREC*, Dossier thématique : « Le volontariat », décembre 2025, nº 75. Institut des Hautes Etudes. URL : … » (subtitle perdu)
- Statut présumé : **conforme** — preuve [observé]
- Couvre : branches bbx-280F, bbx-285F ; règles R-ART-08

**34. T-ART-013 — issuetitle sans libellé**

- Dimensions : article ; issuetitle seul
- Entrée minimale :

  ```bibtex
  @article{SB, author={Sibony, Laura}, title={Les réseaux sociaux transforment ils la guerre ?}, journaltitle={Revue Défense Nationale}, issuetitle={Cyberdéfense}, monthtext={nov. 2015}, year={2015}, number={784}, pages={49-52}}
  ```
- Séquence : `\fullcite{SB}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « … ? » *Revue Défense Nationale*, « Cyberdéfense », nov. 2015, nº 784, pp. 49-52 »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches bbx-285V

**35. T-ART-014 — Article de presse en ligne**

- Dimensions : article ; monthtext jour-mois-année, url
- Entrée minimale :

  ```bibtex
  @article{PR, author={Lechner, Marie}, title={Eotone, concert aux quatre vents}, journaltitle={Libération}, monthtext={16 septembre 2014}, year={2014}, url={https://next.liberation.fr/x}, urldate={2023-04-04}}
  ```
- Séquence : `\fullcite{PR}`
- Attendu : « LECHNER, Marie. « Eotone… ». *Libération*. 16 septembre 2014. URL : … [consulté le 4 avril 2023]. » (G26 p.5, gabarit)
- Produit : « … *Libération*, 16 septembre 2014, URL : … [consulté le 4 avr. 2023]. »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches bbx-402V, bbx-403V, bbx-404V, bbx-425F ; règles R-PRE-01, R-PRE-02

**36. T-ART-015 — Article de presse paginé**

- Dimensions : article presse ; pages
- Entrée minimale :

  ```bibtex
  (PR + pages={12})
  ```
- Séquence : `\fullcite{PRp}`
- Attendu : « … Pages. » (G26 p.5)
- Produit : « …, pp. 12 » [déduit]
- Statut présumé : **inconnu (à vérifier)** — preuve [déduit]
- Couvre : règles R-PRE-03

### 3.4 Thèses (`thesis`)


**37. T-THE-001 — Thèse complète avec URL**

- Dimensions : thesis ; type, location, institution, pages numériques, url
- Entrée minimale :

  ```bibtex
  @thesis{D, author={Delanoue, Elsa}, title={Débats et mobilisations}, type={Thèse de doctorat}, location={Rennes}, institution={Rennes 2}, year={2018}, pages={489}, url={http://www.theses.fr/2018REN20040}, urldate={2018-11-06}}
  ```
- Séquence : `\fullcite{D}`
- Attendu : « DELANOUE, Elsa. *Débats…*. Thèse de doctorat. Rennes : Rennes 2. 2018. 489 p. URL : … [consulté le 6 novembre 2018]. » (G26 p.5, gabarit)
- Produit : « Delanoue, Elsa. *Débats…*. Thèse de doctorat. Rennes : Rennes 2. 2018. 489 p. URL : … [consulté le 6 nov. 2018]. »
- Statut présumé : **conforme** — preuve [observé]
- Couvre : branches bbx-436F, bbx-439aF, bbx-439bF, bbx-442F, bbx-443F, bbx-445F, bbx-452F, bbx-455F, bbx-82V ; règles R-THE-01, R-THE-02, R-THE-03, R-THE-04, R-GEN-11

**38. T-THE-002 — Thèse : volumes et discipline**

- Dimensions : thesis ; pages={3 vol.}, discipline
- Entrée minimale :

  ```bibtex
  @thesis{BR, author={Brice, Catherine}, title={La monarchie}, type={Thèse d'\'Etat}, discipline={Histoire}, location={Paris}, institution={Institut d'études politiques}, year={2004}, pages={3 vol.}}
  ```
- Séquence : `\fullcite{BR}`
- Attendu : « … Thèse d'Etat : Histoire : Paris : … » (GND p.3)
- Produit : « … Thèse d'État. Paris : Institut d'études politiques. 2004. 3 vol. » (discipline absente)
- Statut présumé : **écart (non implémenté)** — preuve [observé]
- Couvre : branches bbx-82F, bbx-84F ; règles R-THE-05

**39. T-THE-003 — Thèse sans lieu**

- Dimensions : thesis ; institution sans location
- Entrée minimale :

  ```bibtex
  @thesis{TN, author={These, Sansloc}, title={Thèse sans lieu}, institution={Université X}, year={2016}}
  ```
- Séquence : `\fullcite{TN}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « … *Thèse sans lieu*. Université X. 2016 »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches bbx-439aV, bbx-439bF, bbx-442V, bbx-443F, bbx-445V, bbx-436V, bbx-452V, bbx-455V

**40. T-THE-004 — Thèse sans établissement, pages en plage**

- Dimensions : thesis ; location sans institution ; pages=12-30
- Entrée minimale :

  ```bibtex
  @thesis{TP, author={These, Pages}, title={Thèse pages}, location={Lyon}, year={2016}, pages={12-30}}
  ```
- Séquence : `\fullcite{TP}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « … *Thèse pages*. Lyon. 2016. 12-30 p. »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches bbx-439aF, bbx-443V, bbx-82F, bbx-84V

**41. T-THE-005 — Thèse sans lieu ni établissement**

- Dimensions : thesis ; type seul
- Entrée minimale :

  ```bibtex
  @thesis{TM, author={These, Min}, title={Thèse minimale}, year={2016}, type={Mémoire}}
  ```
- Séquence : `\fullcite{TM}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « These, Min. *Thèse minimale*. Mémoire. 2016 »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches bbx-439aV, bbx-439bV, bbx-436F

### 3.5 Films (`movie`)


**42. T-FIL-001 — Film complet (director + author)**

- Dimensions : movie ; director (supprimé), author, medium, publisher, year, extent
- Entrée minimale :

  ```bibtex
  @movie{J, director={Jaeggi, Danielle}, author={Jaeggi, Danielle}, title={A l'écoute de la terre}, medium={cassette vidéo}, publisher={Alcome}, year={2003}, extent={1 cass. vidéo VHS, 52 min.}}
  ```
- Séquence : `\fullcite{J}`
- Attendu : « NOM, Prénom. *Titre du film*. Distributeur. Année. Format. Durée. » (G26 p.6)
- Produit : « Jaeggi, Danielle, réal. *A l'écoute…* [cassette vidéo]. Alcome, 2003. 1 cass. vidéo VHS, 52 min. »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches bbx-465V, bbx-466F, bbx-470F, bbx-472F, bbx-474F, bbx-475F ; règles R-FIL-01, R-FIL-03

**43. T-FIL-002 — Film DVD sans distributeur**

- Dimensions : movie ; author, medium=DVD, extent
- Entrée minimale :

  ```bibtex
  @movie{CA, author={Capra, Frank}, title={Mr. Smith goes to Washington}, year={1939}, medium={DVD}, extent={2 h 05 min}}
  ```
- Séquence : `\fullcite{CA}`
- Attendu : « CAPRA, Frank. *Mr. Smith goes to Washington*. 1939. DVD. 2 h 05 min. » (G26 p.6)
- Produit : « Capra, Frank, réal. *Mr. Smith…* [DVD]. 1939. 2 h 05 min »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches bbx-472V ; règles R-FIL-01

**44. T-FIL-003 — Film : réalisateur seulement dans director**

- Dimensions : movie ; director seul
- Entrée minimale :

  ```bibtex
  @movie{MD, director={Delage, Christian}, title={Le procès de Nuremberg}, year={2006}}
  ```
- Séquence : `\fullcite{MD} \printbibliography`
- Attendu : « DELAGE, Christian. *Le procès de Nuremberg*. 2006. … » (G26 p.6)
- Produit : « *Le procès de Nuremberg*. 2006. » ; classé en tête de bibliographie
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches bbx-466V ; règles R-FIL-02

**45. T-FIL-004 — Film minimal**

- Dimensions : movie ; sans medium, publisher, year, extent
- Entrée minimale :

  ```bibtex
  @movie{FM, author={Real, Isateur}, title={Film}}
  ```
- Séquence : `\fullcite{FM}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Real, Isateur, réal. *Film*. » [déduit]
- Statut présumé : **inconnu** — preuve [déduit]
- Couvre : branches bbx-470V, bbx-474V, bbx-475V

### 3.6 Ressources en ligne (`online`)


**46. T-ONL-001 — Page web nominative**

- Dimensions : online website ; author, pubdate j-m-a, urldate
- Entrée minimale :

  ```bibtex
  @online{M, author={Mondon, Aurélie}, entrysubtype={website}, title={Comprendre les enjeux}, pubdate={2023-10-12}, urldate={2024-01-15}, url={https://www.exemple.fr/x}}
  ```
- Séquence : `\fullcite{M}`
- Attendu : « MONDON, Aurélie. « Comprendre les enjeux ». 12 octobre 2023. URL : … [consulté le 15 janvier 2024]. » (G26 p.7)
- Produit : « Mondon, Aurélie. « Comprendre les enjeux ». 12 oct. 2023. URL : … [consulté le 15 jan. 2024]. »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches bbx-237F, bbx-239F, bbx-243V, bbx-246V, bbx-486V, bbx-310V, bbx-215V, bbx-216V, bbx-225F, bbx-132F, bbx-133F, bbx-136F, bbx-153V, bbx-198F, bbx-203F, bbx-188F, bbx-191F, bbx-172F, bbx-175F, bbx-178F, bbx-208F ; règles R-WEB-02, R-WEB-03, R-GEN-11

**47. T-ONL-002 — Page web institutionnelle, année seule**

- Dimensions : online website ; institution ; pubdate=2018
- Entrée minimale :

  ```bibtex
  @online{W, institution={{Présidence de la République}}, entrysubtype={website}, title={Entrez dans la boutique}, pubdate={2018}, urldate={2023-04-05}, url={https://www.elysee.fr/x}}
  ```
- Séquence : `\fullcite{W}`
- Attendu : « PRÉSIDENCE DE LA RÉPUBLIQUE. « Entrez… ». 2018. URL : … [consulté le 5 avril 2023]. » (G26 p.7)
- Produit : « Présidence de la République. « Entrez… ». 2018. URL : … [consulté le 5 avr. 2023]. »
- Statut présumé : **conforme** — preuve [observé]
- Couvre : branches bbx-239V, bbx-133V ; règles R-WEB-01, R-WEB-02

**48. T-ONL-003 — Site sans responsable, avec plateforme**

- Dimensions : online website ; platform, sans author ni institution
- Entrée minimale :

  ```bibtex
  @online{MH, title={Mémoire des hommes}, entrysubtype={website}, platform={France. Ministère de la défense}, pubdate={2013}, urldate={2017-06-19}, url={http://www.memoiredeshommes.sga.defense.gouv.fr/}}
  ```
- Séquence : `\fullcite{MH}`
- Attendu : commence par le titre (G26 p.2)
- Produit : « « Mémoire des hommes ». France. Ministère de la défense. 2013. URL : … »
- Statut présumé : **conforme** — preuve [observé]
- Couvre : branches bbx-239V, bbx-215F ; règles R-GEN-08

**49. T-ONL-004 — Date de mise à jour complète**

- Dimensions : online website ; updatedate j-m-a
- Entrée minimale :

  ```bibtex
  @online{UP, author={Maj, Auteur}, entrysubtype={website}, title={Page mise à jour}, pubdate={2020-03-04}, updatedate={2021-05-06}, url={https://example.org/maj}, urldate={2022-07-08}}
  ```
- Séquence : `\fullcite{UP}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « … 4 mars 2020, 6 mai 2021. URL : … » (sans libellé)
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches bbx-153F, bbx-155F, bbx-158F

**50. T-ONL-005 — Podcast nominatif avec mise à jour partielle et durée à 3 segments**

- Dimensions : online podcast ; author, platform, updatedate aaaa-mm, duration h:mm:ss, series
- Entrée minimale :

  ```bibtex
  @online{PS, entrysubtype={podcast}, author={Pod, Cast}, title={Episode}, platform={Plat}, pubdate={2022-01-02}, updatedate={2022-03}, duration={1:02:03}, series={Série P}, url={https://example.org/pc}, urldate={2022-04-05}}
  ```
- Séquence : `\fullcite{PS}`
- Attendu : « NOM, Prénom. *Titre*. Durée. (Série). URL : … » (G26 p.6)
- Produit : « Pod, Cast. *Episode*. Plat. 2 jan. 2022, mars 2022. 1:02:03. (Série P). URL : … »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches bbx-237V, bbx-238aF, bbx-312V, bbx-310F, bbx-221F, bbx-158V, bbx-258F, bbx-259F, bbx-114F ; règles R-POD-01

**51. T-ONL-006 — Mise à jour : année seule**

- Dimensions : online ; updatedate={2021}
- Entrée minimale :

  ```bibtex
  (UP + updatedate={2021})
  ```
- Séquence : `\fullcite{UP2}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « …, 2021. » [déduit]
- Statut présumé : **inconnu** — preuve [déduit]
- Couvre : branches bbx-155V

**52. T-ONL-007 — Vidéo institutionnelle**

- Dimensions : online video ; institution, platform, pubdate j-m-a, sans durée
- Entrée minimale :

  ```bibtex
  @online{SP, entrysubtype={video}, institution={Sciences Po}, title={Sciences Po passe le bac}, platform={YouTube}, pubdate={2017-06-12}, urldate={2017-06-14}, url={https://www.youtube.com/watch?v=x}}
  ```
- Séquence : `\fullcite{SP}`
- Attendu : « … *Titre*. Année. Format. Durée. URL : … [consulté le …] » (G26 p.6)
- Produit : « Sciences Po. *Sciences Po passe le bac*. YouTube. 12 juin 2017. URL : … [consultée le 14 juin 2017]. »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches bbx-237F, bbx-239V, bbx-243F, bbx-246F, bbx-310F, bbx-312F, bbx-215F, bbx-268V, bbx-270V, bbx-191V ; règles R-VID-01, R-VID-02, R-GEN-12

**53. T-ONL-008 — Vidéo avec durée**

- Dimensions : online video ; author, duration m:ss
- Entrée minimale :

  ```bibtex
  @online{HA, entrysubtype={video}, author={Has, Chandra}, title={Zotero Reference Manager}, platform={YouTube}, pubdate={2016}, duration={7:09}, urldate={2023-04-05}, url={https://www.youtube.com/watch?v=K}}
  ```
- Séquence : `\fullcite{HA}`
- Attendu : « HAS, Chandra. *Zotero…*. 2016. 7:09. URL : … [consulté le 5 avril 2023]. » (G26 p.6)
- Produit : « Has, Chandra. *Zotero…*. YouTube. 2016. 7:09. URL : … [consultée le 5 avr. 2023]. »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches bbx-270F, bbx-114V, bbx-116F ; règles R-VID-01, R-VID-03, R-GEN-12

**54. T-ONL-009 — Durée avec \duration défini par le document**

- Dimensions : online video ; \newcommand\duration[2]{#1 min #2 s} dans le préambule de test
- Entrée minimale :

  ```bibtex
  (HA)
  ```
- Séquence : `\newcommand{\duration}[2]{#1~min~#2~s} \fullcite{HA}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « 7 min 09 s » [déduit, bbx:116-121]
- Statut présumé : **inconnu** — preuve [déduit]
- Couvre : branches bbx-116V

**55. T-ONL-010 — Podcast institutionnel (publisher)**

- Dimensions : online podcast ; publisher, platform, duration, series
- Entrée minimale :

  ```bibtex
  @online{FC, entrysubtype={podcast}, publisher={{France Culture}}, title={La France reconnaît l'Holodomor}, platform={Radio France}, pubdate={2023-02-01}, duration={15 min.}, series={Guerre en Ukraine, le podcast}, urldate={2023-04-03}, url={https://www.radiofrance.fr/x}}
  ```
- Séquence : `\fullcite{FC}`
- Attendu : « FRANCE CULTURE. *La France reconnaît…*. 15 min. (Guerre en Ukraine, le podcast). URL : … » (G26 p.6)
- Produit : « France Culture. *La France…*. Radio France. 1 fév. 2023. 15 min. (Guerre…). URL : … »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches bbx-238aV, bbx-238bF ; règles R-POD-01, R-POD-02

**56. T-ONL-011 — Podcast sans auteur ni éditeur, sans plateforme**

- Dimensions : online podcast ; institution
- Entrée minimale :

  ```bibtex
  @online{PN, entrysubtype={podcast}, title={Podcast anonyme}, institution={Radio Inst}, pubdate={2020}, url={https://example.org/p}}
  ```
- Séquence : `\fullcite{PN}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Radio Inst. *Podcast anonyme*. 2020. URL : https://example.org/p. »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches bbx-238aV, bbx-238bV, bbx-221V, bbx-258V, bbx-259V, bbx-203V

**57. T-ONL-012 — Vidéo avec éditeur, sans plateforme ni durée**

- Dimensions : online video ; publisher
- Entrée minimale :

  ```bibtex
  @online{VN, entrysubtype={video}, author={Vid, Eo}, title={Vidéo sans durée}, publisher={Editeur Vid}, pubdate={2021-04}, url={https://example.org/v}, urldate={2021-05-01}}
  ```
- Séquence : `\fullcite{VN}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Vid, Eo. *Vidéo sans durée*. Editeur Vid. avr. 2021. URL : … [consultée le 1 mai 2021]. »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches bbx-215V, bbx-216F, bbx-270V, bbx-136V

**58. T-ONL-013 — Statistique (branche par défaut) avec durée**

- Dimensions : online statistic ; institution, platform, duration
- Entrée minimale :

  ```bibtex
  @online{GW, entrysubtype={statistic}, institution={{Global WebIndex}}, title={COVID-19 level of concern}, platform={Statista}, pubdate={2020}, duration={3:00}, urldate={2020-09-01}, url={https://www-statista-com.acces-distant.sciencespo.fr/x}}
  ```
- Séquence : `\fullcite{GW}`
- Attendu : « GLOBALWEBINDEX. *COVID-19…*. Statista. 2020. URL : … [consulté le 1 septembre 2020]. » (G26 p.5)
- Produit : « Global WebIndex. *COVID-19…*. Statista. 2020. URL : … [consulté le 1 sept. 2020]. » (durée non imprimée)
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches bbx-268F ; règles R-STA-01, R-STA-02, R-STA-03

**59. T-ONL-014 — Sous-type inconnu**

- Dimensions : online ; entrysubtype={autre}
- Entrée minimale :

  ```bibtex
  @online{OO, entrysubtype={autre}, author={Autre, Sous}, title={Sous-type inconnu}, publisher={Pub}, url={https://example.org/x}}
  ```
- Séquence : `\fullcite{OO}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Autre, Sous. *Sous-type inconnu*. Pub. URL : https://example.org/x. »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches bbx-310F, bbx-312F

**60. T-ONL-015 — Ressource sans responsable ni date**

- Dimensions : online ; title, url, urldate
- Entrée minimale :

  ```bibtex
  @online{ON, title={Ressource sans responsable}, url={https://example.org}, urldate={2020-01-02}}
  ```
- Séquence : `\fullcite{ON}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « *Ressource sans responsable*. URL : https://example.org [consulté le 2 jan. 2020]. »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches bbx-225V, bbx-132V ; règles R-GEN-08

**61. T-ONL-016 — Article en ligne (journaltitle)**

- Dimensions : online ; journaltitle, pubdate aaaa-mm, volume, number, pages
- Entrée minimale :

  ```bibtex
  @online{RR, author={Rinde, Erik and Rokkan, Stein}, title={Toward…}, journaltitle={The Journal of conflict resolution}, pubdate={1959-03}, volume={3}, number={1}, pages={1-5}, urldate={2005-04-12}, url={http://www.jstor.org}}
  ```
- Séquence : `\fullcite{RR}`
- Attendu : GND p.3 : « … [en ligne]. March 1959, vol. 3, n° 1, … p.1-5. »
- Produit : « … *The Journal of conflict resolution* [en ligne]. mars 1959, vol. 3, nº 1, p. 1-5. URL : … »
- Statut présumé : **conforme** — preuve [observé]
- Couvre : branches bbx-486F, bbx-296F, bbx-299F, bbx-302F, bbx-136V

**62. T-ONL-017 — Article en ligne minimal**

- Dimensions : online ; journaltitle sans date, volume, numéro ni pages
- Entrée minimale :

  ```bibtex
  @online{OJ, title={Article en ligne sans auteur}, journaltitle={Revue L}, url={https://example.org/jl}}
  ```
- Séquence : `\fullcite{OJ}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « *Article en ligne sans auteur*. *Revue L* [en ligne]. URL : https://example.org/jl. »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches bbx-296V, bbx-299V, bbx-302V, bbx-132V

**63. T-ONL-018 — Ressource en ligne sans URL**

- Dimensions : online website ; sans url
- Entrée minimale :

  ```bibtex
  @online{NU, author={Sans, Url}, entrysubtype={website}, title={Sans URL}, pubdate={2020}}
  ```
- Séquence : `\fullcite{NU}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Sans, Url. « Sans URL ». 2020. » [déduit]
- Statut présumé : **inconnu** — preuve [déduit]
- Couvre : branches bbx-198V

**64. T-ONL-019 — Prompt d'IA (organization + note)**

- Dimensions : online ; organization, note, url, urldate
- Entrée minimale :

  ```bibtex
  @online{AI, organization={OpenAI}, title={ChatGPT 3}, note={Réponses aux questions de l'auteur}, url={https://chat.openai.com/}, urldate={2024-01-18}}
  ```
- Séquence : `\fullcite{AI}`
- Attendu : « OPENAI. CHATGPT 3. Réponses aux questions de l'auteur. URL : https://chat.openai.com/ [consulté le 18/01/2024] » (G26 p.7)
- Produit : « *ChatGPT 3*. URL : https://chat.openai.com/ [consulté le 18 jan. 2024]. »
- Statut présumé : **écart (non implémenté)** — preuve [observé]
- Couvre : règles R-IA-01

**65. T-ONL-020 — Titre en ligne en citation, selon le sous-type**

- Dimensions : online website / video ; \citetitle et forme Op. cit.
- Entrée minimale :

  ```bibtex
  @online{W, institution={{Présidence de la République}}, entrysubtype={website}, title={Entrez dans la boutique}, pubdate={2018}, urldate={2023-04-05}, url={https://www.elysee.fr/x}}
  (SP de T-ONL-007)
  ```
- Séquence : `\citetitle{W} \citetitle{SP}`
- Attendu : website : guillemets ; autre : italique (CSL l.403-410)
- Produit : « « Entrez… » » ; « *Sciences Po passe le bac* »
- Statut présumé : **conforme** — preuve [observé]
- Couvre : branches cbx-16V, cbx-16F, cbx-20V, cbx-20F ; règles R-CIT-07

### 3.7 Rapports (`report`)


**66. T-RAP-001 — Rapport institutionnel avec sigle, numéro, série, pagetotal**

- Dimensions : report ; shortinstitution, number, series, pagetotal
- Entrée minimale :

  ```bibtex
  @report{R, shortinstitution={Insee}, sortkey={Insee}, title={Démographie}, number={001641607}, institution={Institut national de la statistique et des études économiques}, year={2020}, series={Séries chronologiques}, pagetotal={150}}
  ```
- Séquence : `\fullcite{R}`
- Attendu : « Insee. *Démographie…*. Rapport 001641607. Institut national… , 2020 (Séries chronologiques) » (GND p.2) ; « … Rapport : N°… » (G26 p.4)
- Produit : « Insee. *Démographie*. Rapport nº 001641607. Institut national… . 2020 (Séries chronologiques). 150 p. »
- Statut présumé : **inconnu (à vérifier)** — preuve [observé]
- Couvre : branches bbx-499V, bbx-500F, bbx-507V, bbx-508F, bbx-514V, bbx-517V, bbx-519F, bbx-527F, bbx-531F, bbx-534V ; règles R-RAP-01, R-RAP-02, R-RAP-03, R-RAP-05, R-RAP-07

**67. T-RAP-002 — Rapport : sigle et institution distincts**

- Dimensions : report ; EC
- Entrée minimale :

  ```bibtex
  @report{EC, shortinstitution={European Commission}, sortkey={European Commission}, title={2021 Annual Activity Report}, institution={European External Action Service -- European Union}, number={(2022) 5064306}, year={2022}, pagetotal={134}}
  ```
- Séquence : `\fullcite{EC}`
- Attendu : « EUROPEAN COMMISSION. *2021 Annual Activity Report*, Rapport n°(2022)5064306. European External Action Service-European Union. 2022. 134 p. » (G26 p.4)
- Produit : « European Commission. *2021 Annual Activity Report*. Rapport nº (2022) 5064306. European External Action Service – European Union. 2022. 134 p. »
- Statut présumé : **écart** — preuve [observé]
- Couvre : règles R-RAP-01, R-RAP-05, R-RAP-06

**68. T-RAP-003 — Rapport avec auteur et URL**

- Dimensions : report ; author, institution, number, url
- Entrée minimale :

  ```bibtex
  @report{CL, author={Claeys, Peter}, title={Policy Mix and Debt Sustainability}, institution={CESifo Group Munich}, number={1406}, year={2005}, url={https://ideas.repec.org/x}, urldate={2017-01-24}}
  ```
- Séquence : `\fullcite{CL}`
- Attendu : « CLAEYS, Peter. *Policy Mix…*. Rapport 1406. CESifo Group Munich, 2005. URL : … [consulté le 24 janvier 2017]. » (G26 p.4)
- Produit : « Claeys, Peter. *Policy Mix…*. Rapport nº 1406. CESifo Group Munich. 2005. URL : … [consulté le 24 jan. 2017]. »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches bbx-499F, bbx-517F, bbx-531V, bbx-534F, bbx-527V ; règles R-RAP-03, R-RAP-04

**69. T-RAP-004 — Rapport : sigle = institution**

- Dimensions : report ; UNEP
- Entrée minimale :

  ```bibtex
  @report{UN, shortinstitution={United Nations Environment Programme}, title={Adaptation Gap Report 2024}, institution={United Nations Environment Programme}, year={2024}, pagetotal={116}}
  ```
- Séquence : `\fullcite{UN}`
- Attendu : institution non répétée [déduit]
- Produit : institution répétée (« United Nations Environment Programme. … United Nations Environment Programme. 2024. 116 p. »)
- Statut présumé : **écart** — preuve [observé]
- Couvre : règles R-RAP-04

**70. T-RAP-005 — Rapport sans sigle, pages en plage**

- Dimensions : report ; institution, pages=37-87
- Entrée minimale :

  ```bibtex
  @report{LG, title={Legacy Report Example}, institution={Example Institution}, year={2021}, pages={37-87}}
  ```
- Séquence : `\fullcite{LG}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Example Institution. *Legacy Report Example*. 2021. pp. 37-87 »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches bbx-500V, bbx-519V, bbx-89F, bbx-91V

**71. T-RAP-006 — Rapport : type et numéro, note**

- Dimensions : report ; type, number, note, url
- Entrée minimale :

  ```bibtex
  @report{RT, author={Rap, Porteur}, title={Rapport typé}, type={Working Paper}, number={12}, institution={Inst R}, year={2019}, note={Note R}, url={https://example.org/r}, urldate={2019-06-07}}
  ```
- Séquence : `\fullcite{RT}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « … Working Paper nº 12. Inst R. 2019. Note R. URL : … »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches bbx-507F, bbx-512F

**72. T-RAP-007 — Rapport : organisation**

- Dimensions : report ; organization, type sans… numéro
- Entrée minimale :

  ```bibtex
  @report{RO, organization={Org Y}, title={Rapport organisation}, year={2020}, number={7}, type={Note}}
  ```
- Séquence : `\fullcite{RO}`
- Attendu : organisme éditeur affiché (G26 p.4 « Institution »)
- Produit : « *Rapport organisation*. Note nº 7. 2020 » (organisation perdue)
- Statut présumé : **écart (non implémenté)** — preuve [observé]
- Couvre : branches bbx-514V ; règles R-RAP-08

**73. T-RAP-008 — Rapport : type sans numéro**

- Dimensions : report ; type seul
- Entrée minimale :

  ```bibtex
  @report{RY, author={A, B}, title={T}, type={Note de travail}, institution={I}, year={2020}}
  ```
- Séquence : `\fullcite{RY}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « … Note de travail. I. 2020 » [déduit]
- Statut présumé : **inconnu** — preuve [déduit]
- Couvre : branches bbx-512V

**74. T-RAP-009 — Rapport sans type ni numéro**

- Dimensions : report minimal
- Entrée minimale :

  ```bibtex
  @report{R0, title={Rapport orphelin}, year={2020}}
  ```
- Séquence : `\fullcite{R0}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « *Rapport orphelin*. 2020 »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches bbx-508V, bbx-500V

**75. T-RAP-010 — Rapport : page unique, page non numérique**

- Dimensions : report ; pages=7 ; pages={xii}
- Entrée minimale :

  ```bibtex
  @report{RS, shortinstitution={SIG}, institution={Institution Longue}, title={Rapport sigle}, year={2018}, pages={7}}
  (RS + pages={xii})
  ```
- Séquence : `\fullcite{RS} ; \fullcite{RSx}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « … 2018. p. 7 » ; « p. xii » [déduit]
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches bbx-89V, bbx-91F

**76. T-RAP-011 — Postnote d'un rapport avec et sans pagetotal**

- Dimensions : report ; \footcite[45] et \footfullcite[45]
- Entrée minimale :

  ```bibtex
  @report{R, shortinstitution={Insee}, sortkey={Insee}, title={Démographie}, number={001641607}, institution={Institut national de la statistique et des études économiques}, year={2020}, series={Séries chronologiques}, pagetotal={150}}
  (LG de T-RAP-005)
  ```
- Séquence : `\footcite[45]{R} ; \footcite[45]{LG}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « … 150 p. p. 45. » (espace) ; « …, p. 45. » (virgule)
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches cbx-58V, cbx-59F, cbx-59V

### 3.8 Types sans driver propre


**77. T-HER-001 — Type sans driver propre : @inbook**

- Dimensions : @inbook ; \fullcite ; driver hérité
- Entrée minimale :

  ```bibtex
  @inbook{IB, author={Inb, Auteur}, title={Partie de livre}, booktitle={Livre parent}, location={Paris}, publisher={P}, year={2001}, pages={10-20}}
  ```
- Séquence : `\fullcite{…}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Inb, Auteur (2001). « Partie de livre ». In : *Livre parent*. Paris : P, p. 10-20 »
- Statut présumé : **inconnu** — preuve [observé]

**78. T-HER-002 — Type sans driver propre : @collection**

- Dimensions : @collection ; \fullcite ; driver hérité
- Entrée minimale :

  ```bibtex
  @collection{CO, editor={Coll, Editeur}, title={Collectif}, location={Paris}, publisher={P}, year={2002}}
  ```
- Séquence : `\fullcite{…}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Coll, Editeur, éd. (2002). *Collectif*. Paris : P »
- Statut présumé : **inconnu** — preuve [observé]

**79. T-HER-003 — Type sans driver propre : @proceedings**

- Dimensions : @proceedings ; \fullcite ; driver hérité
- Entrée minimale :

  ```bibtex
  @proceedings{PC, editor={Proc, Editeur}, title={Actes du colloque}, location={Lyon}, publisher={P}, year={2003}}
  ```
- Séquence : `\fullcite{…}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Proc, Editeur, éd. (2003). *Actes du colloque*. Lyon : P »
- Statut présumé : **inconnu** — preuve [observé]

**80. T-HER-004 — Type sans driver propre : @inproceedings**

- Dimensions : @inproceedings ; \fullcite ; driver hérité
- Entrée minimale :

  ```bibtex
  @inproceedings{IP, author={Comm, Auteur}, title={Communication}, booktitle={Actes du colloque}, location={Lyon}, publisher={P}, year={2003}, pages={1-9}}
  ```
- Séquence : `\fullcite{…}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Comm, Auteur (2003). « Communication ». In : *Actes du colloque*. Lyon : P, p. 1-9 »
- Statut présumé : **inconnu** — preuve [observé]

**81. T-HER-005 — Type sans driver propre : @manual**

- Dimensions : @manual ; \fullcite ; driver hérité
- Entrée minimale :

  ```bibtex
  @manual{MA, organization={Org Man}, title={Manuel}, year={2004}}
  ```
- Séquence : `\fullcite{…}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « *Manuel* (2004). Org Man »
- Statut présumé : **inconnu** — preuve [observé]

**82. T-HER-006 — Type sans driver propre : @patent**

- Dimensions : @patent ; \fullcite ; driver hérité
- Entrée minimale :

  ```bibtex
  @patent{PA, author={Parienti, Raoul}, title={Système de transport collectif}, number={FR3127052A1}, type={patentfr}, date={2021-09-15}, url={https://worldwide.espacenet.com/x}, urldate={2023-04-05}}
  ```
- Séquence : `\fullcite{…}`
- Attendu : gabarit du guide (voir R-BRE-01 dans 10)
- Produit : « Parienti, Raoul (15 sept. 2021). « Système… ». Brev. franç. FR3127052A1. url : … (visité le 5 avr. 2023) »
- Statut présumé : **écart (non implémenté)** — preuve [observé]
- Couvre : règles R-BRE-01

**83. T-HER-007 — Type sans driver propre : @reference**

- Dimensions : @reference ; \fullcite ; driver hérité
- Entrée minimale :

  ```bibtex
  @reference{RF, title={Encyclopædia Britannica}, location={Chicago}, publisher={Britannica Academic}, year={2009}}
  ```
- Séquence : `\fullcite{…}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « *Encyclopædia Britannica* (2009). Chicago : Britannica Academic »
- Statut présumé : **inconnu** — preuve [observé]

**84. T-HER-008 — Type sans driver propre : @inreference sans auteur**

- Dimensions : @inreference sans auteur ; \fullcite ; driver hérité
- Entrée minimale :

  ```bibtex
  @inreference{IR, title={Art collection}, booktitle={Encyclopædia Britannica}, location={Chicago}, publisher={Britannica Academic}, year={2009}, url={https://academic.eb.com/x}, urldate={2023-04-04}}
  ```
- Séquence : `\fullcite{…}`
- Attendu : gabarit du guide (voir R-DIC-01 dans 10)
- Produit : « *Art collection* in. *Encyclopædia Britannica*. Chicago : Britannica Academic. 2009. p. URL : url : … »
- Statut présumé : **écart (non implémenté)** — preuve [observé]
- Couvre : règles R-DIC-01

**85. T-HER-009 — Type sans driver propre : @inreference avec auteur**

- Dimensions : @inreference avec auteur ; \fullcite ; driver hérité
- Entrée minimale :

  ```bibtex
  @inreference{IR2, author={Suwaj, Patrycja J.}, title={Administration Theory}, editor={Badie, Bertrand and Berg-Schlosser, Dirk and Morlino, Leonardo}, editortype={director}, booktitle={International Encyclopedia of Political Science}, location={Thousand Oaks}, publisher={SAGE}, year={2011}, pages={24-26}}
  ```
- Séquence : `\fullcite{…}`
- Attendu : gabarit du guide (voir R-DIC-02 dans 10)
- Produit : « Suwaj, Patrycja J. *Administration Theory* in Bertrand Badie, Dirk Berg-Schlosser et Leonardo Morlino (director). … 2011. p. p. 24-26 »
- Statut présumé : **écart (non implémenté)** — preuve [observé]
- Couvre : règles R-DIC-02

**86. T-HER-010 — Type sans driver propre : @unpublished**

- Dimensions : @unpublished ; \fullcite ; driver hérité
- Entrée minimale :

  ```bibtex
  @unpublished{UP0, author={Inedit, Auteur}, title={Manuscrit}, year={2005}, note={Document de travail}}
  ```
- Séquence : `\fullcite{…}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Inedit, Auteur (2005). « Manuscrit ». Document de travail »
- Statut présumé : **inconnu** — preuve [observé]

**87. T-HER-011 — Type sans driver propre : @misc (carte)**

- Dimensions : @misc (carte) ; \fullcite ; driver hérité
- Entrée minimale :

  ```bibtex
  @misc{MP, author={Avramtchev, Luben}, title={Carte minérale du Québec}, howpublished={Echelle 1 : 1 500 000}, organization={Ministère de l'énergie et des ressources}, year={1986}}
  ```
- Séquence : `\fullcite{…}`
- Attendu : gabarit du guide (voir R-CAR-01 dans 10)
- Produit : « Avramtchev, Luben (1986). *Carte minérale du Québec*. Echelle 1 : 1 500 000. Ministère de l'énergie… »
- Statut présumé : **écart (non implémenté)** — preuve [observé]
- Couvre : règles R-CAR-01

**88. T-HER-012 — Citation secondaire**

- Dimensions : @book cité via une prénote « cité dans »
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `\footcite[Galvan, 1996, cité dans][234]{B}`
- Attendu : « (Galvan, 1996, cité dans Müller, 1997, p. 234) » ou équivalent en note (G26 p.7) ; seule B en bibliographie
- Produit : « Galvan, 1996, cité dans Fitoussi, Jean-Paul. *Le débat interdit…*. … 318 p. P. 234. » [déduit]
- Statut présumé : **écart (non implémenté)** — preuve [déduit]
- Couvre : règles R-SEC-01, R-SEC-02

### 3.9 Commandes de citation


**89. T-CMD-001 — \cite dans le texte, sans puis avec postnote**

- Dimensions : \cite ; texte ; première ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\cite{A}. \cite[45]{A}.`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : citation complète ; puis « *Ibid.*, p. 45. »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches cbx-97V, cbx-97F ; règles R-LOC-04

**90. T-CMD-002 — \parencite**

- Dimensions : \parencite ; texte ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\parencite{A}. \parencite[45]{A}.`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « (Dupont, Jean. *Premier livre*. … 100 p.). » ; « (*Ibid.*, p. 45). »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches cbx-108V, cbx-108F ; règles R-LOC-04

**91. T-CMD-003 — \footcite**

- Dimensions : \footcite ; note ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\footcite{A} \footcite[45]{A}`
- Attendu : CSL l.415-433 puis l.392-396
- Produit : citation complète ; « *Ibid.*, p. 45. »
- Statut présumé : **conforme** — preuve [observé]
- Couvre : branches cbx-119V, cbx-119F ; règles R-CIT-01

**92. T-CMD-004 — \footcitetext**

- Dimensions : \footnotemark + \footcitetext ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `x\footnotemark \footcitetext{A} \footcitetext[45]{A}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : citation complète en note ; puis *Ibid.*
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches cbx-130V, cbx-130F

**93. T-CMD-005 — \smartcite dans le texte et dans une note**

- Dimensions : \smartcite ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @article{L, author={Leca, Jean}, title={Les 50 ans de la RFSP}, journaltitle={Revue française de science politique}, monthtext={fév.-avr. 2001}, year={2001}, volume={LI}, number={1-2}, pages={5-17}}
  ```
- Séquence : `\smartcite{L}. x\footnote{Dans une note \smartcite{L}.} \smartcite[3]{L}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : note complète ; « (*Ibid.*). » dans la note
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches cbx-138V, cbx-138F, cbx-141V, cbx-141F

**94. T-CMD-006 — \fullcite sans et avec postnote, dans le texte**

- Dimensions : \fullcite ; texte ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\fullcite{A} \fullcite[45]{A} \fullcite[Voir][45]{A}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « … 100 p. » (pas de point ajouté) ; « … 100 p. P. 45 » ; « Voir … P. 45 »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches cbx-30V, cbx-30F

**95. T-CMD-007 — \footfullcite avec postnote**

- Dimensions : \footfullcite ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `\footfullcite[45]{B} \footfullcite{B}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « … 318 p. P. 45. » ; citation complète
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches cbx-42F, cbx-42V

**96. T-CMD-008 — \autocite**

- Dimensions : \autocite (autocite=footnote → \smartcite) ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `\autocite{B} \autocite{B}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : note complète ; « *Ibid.* »
- Statut présumé : **inconnu** — preuve [observé]

**97. T-CMD-009 — \cites et \footcites**

- Dimensions : multicitation ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `\footcites{A}{B} \footcites[45]{A}[12]{B} \footcite{B}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « … 100 p. Fitoussi… 318 p. » (« ; » perdu) ; « Dupont, Jean, *Premier livre*, *Op. cit.*, p. 45 ; Fitoussi…, *Op. cit.*, p. 12. » ; « *Idem*, *Le débat interdit…*. »
- Statut présumé : **écart** — preuve [observé]
- Couvre : règles R-CIT-10

**98. T-CMD-010 — Plusieurs clés dans un \footcite (première citation)**

- Dimensions : \footcite{A2,A} ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  @book{A2, author={Dupont, Jean}, title={Second livre}, location={Paris}, publisher={Seuil}, year={2002}}
  ```
- Séquence : `\footcite{A} \footcite{A2,A}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « … 2002. ; idem, *Premier livre*. » (« . ; »)
- Statut présumé : **écart** — preuve [observé]
- Couvre : règles R-CIT-10

**99. T-CMD-011 — \textcite**

- Dimensions : \textcite puis \footcite ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\textcite{A}. \footcite{A}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Dupont, Jean.¹ » (note complète) ; puis « *Ibid.* »
- Statut présumé : **inconnu** — preuve [observé]

**100. T-CMD-012 — \citeauthor, \citetitle, \citeyear**

- Dimensions : sans effet sur les trackers ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  @article{L, author={Leca, Jean}, title={Les 50 ans de la RFSP}, journaltitle={Revue française de science politique}, monthtext={fév.-avr. 2001}, year={2001}, volume={LI}, number={1-2}, pages={5-17}}
  ```
- Séquence : `\footcite{A} \citeauthor{A} \citetitle{L} \citeyear{A} \footcite{A}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Dupont, Jean » ; « « Les 50 ans… » » ; « 2001 » ; *Ibid.* conservé
- Statut présumé : **inconnu** — preuve [observé]

**101. T-CMD-013 — \supercite**

- Dimensions : commande non fournie par le style ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\supercite{A}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : avertissement « not provided by this style », repli sur \cite (biblatex.sty:12476)
- Statut présumé : **inconnu** — preuve [déduit]

**102. T-CMD-014 — Prénote**

- Dimensions : prénote seule, puis avec postnote ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\footcite[Voir][45]{A} \footcite[Voir][45]{A} \footcite[Voir aussi][]{A}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Voir Dupont… P. 45. » ; « Voir *Ibid.*, p. 45. » ; « Voir aussi *Ibid.* »
- Statut présumé : **inconnu** — preuve [observé]

**103. T-CMD-015 — Formes de postnote**

- Dimensions : nombre, plage, \pno, \ppno, texte libre, « p.45 » ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\footcite[\pno~45]{A} \footcite[\ppno~45-46]{A} \footcite[45-46]{A} \footcite[45--46]{A} \footcite[chap. 2]{A} \footcite[p.45]{A}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « P. 45 » ; « *Ibid.*, p. 45-46 » ×3 ; « *Ibid.*, chap. 2 » ; « *Ibid.*, p.45 »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches cbx-54V, cbx-54F

**104. T-CMD-016 — Option citepages**

- Dimensions : permit, suppress, omit, separate ; \footcite[45] en première citation ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  @article{L, author={Leca, Jean}, title={Les 50 ans de la RFSP}, journaltitle={Revue française de science politique}, monthtext={fév.-avr. 2001}, year={2001}, volume={LI}, number={1-2}, pages={5-17}}
  ```
- Séquence : `\footcite[45]{A} \footcite{B} \footcite[45]{L}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : permit : « 100 p. P. 45. » ; suppress : « 2001., p. 45. » ; omit : « 2001., p. 45. » ; separate : « 100 p. Spéc. p. 45. »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches vt1-56V, vt1-56F, vt1-74V, vt1-74F

**105. T-CMD-017 — \nocite**

- Dimensions : \nocite sans effet sur les trackers ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  @book{A2, author={Dupont, Jean}, title={Second livre}, location={Paris}, publisher={Seuil}, year={2002}}
  ```
- Séquence : `\nocite{A} \footcite{A} ; \cite{A2}\nocite{A2}\cite{A2}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : citation complète ; « … puis *Ibid.* »
- Statut présumé : **inconnu** — preuve [observé]

**106. T-CMD-018 — Lien de *Ibid.* après \footfullcite**

- Dimensions : hyperref ; ancre cbx@lastcite ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\footfullcite{A} \footcite{A} \footcite[45]{A}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : *Ibid.* lié à « cite.0:cite » (ancre absente) ; la note suivante est liée à « cite.0:cite2 »
- Statut présumé : **écart** — preuve [observé]

### 3.10 Locutions et trackers


**107. T-LOC-001 — A**

- Dimensions : \footcite ; première ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\footcite{A}`
- Attendu : CSL l.415-433
- Produit : citation complète
- Statut présumé : **conforme** — preuve [observé]
- Couvre : branches vt1-107F ; règles R-CIT-01, R-CIT-02

**108. T-LOC-002 — A, A (même page, sans postnote)**

- Dimensions : *Ibid.* ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\footcite{A} \footcite{A}`
- Attendu : « *Ibid.* » (CSL l.397-399)
- Produit : « *Ibid.* »
- Statut présumé : **conforme** — preuve [observé]
- Couvre : branches vt1-107V, vt1-108V, vt1-109V, vt1-160aF ; règles R-CIT-03

**109. T-LOC-003 — A, A, même postnote**

- Dimensions : *Ibid.* + même page ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\footcite[45]{A} \footcite[45]{A}`
- Attendu : « *Ibid.* » (même locator → position ibid)
- Produit : « *Ibid.*, p. 45. »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches vt1-160aV, vt1-160bF, cbx-67F ; règles R-CIT-05

**110. T-LOC-004 — A, A, même postnote, ibidpage=true**

- Dimensions : option ibidpage ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\footcite[45]{A} \footcite[45]{A} \footcite[46]{A}`
- Attendu : « *Ibid.* » ; « *Ibid.* p. 46 »
- Produit : « *Ibid.* » ; « *Ibid.*, p. 46. »
- Statut présumé : **conforme** — preuve [observé]
- Couvre : branches vt1-160aV, vt1-160bV, cbx-67V ; règles R-CIT-05

**111. T-LOC-005 — A, A, postnote différente**

- Dimensions : *Ibid.* + locator ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\footcite[45]{A} \footcite[46]{A}`
- Attendu : « *Ibid.* p. 46 » (CSL l.392-396 ; littéralement « *Ibid.*p. 46 »)
- Produit : « *Ibid.*, p. 46. »
- Statut présumé : **inconnu (à vérifier)** — preuve [observé]
- Couvre : règles R-CIT-04

**112. T-LOC-006 — A puis A[45] ; A[45] puis A**

- Dimensions : *Ibid.* avec ajout ou retrait de page ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\footcite{A} \footcite[45]{A} ; \citereset \footcite[45]{A} \footcite{A}`
- Attendu : « *Ibid.* p. 45 » ; « *Ibid.* »
- Produit : « *Ibid.*, p. 45. » ; « *Ibid.* »
- Statut présumé : **inconnu (à vérifier)** — preuve [observé]
- Couvre : règles R-CIT-04

**113. T-LOC-007 — A, A sur deux pages**

- Dimensions : pagetracker sans effet ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\footcite{A} \newpage \footcite{A}`
- Attendu : « *Ibid.* »
- Produit : « *Ibid.* »
- Statut présumé : **conforme** — preuve [observé]
- Couvre : règles R-CIT-03

**114. T-LOC-008 — A, A2 (même auteur, première citation de A2)**

- Dimensions : pas d'*Idem* ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  @book{A2, author={Dupont, Jean}, title={Second livre}, location={Paris}, publisher={Seuil}, year={2002}}
  ```
- Séquence : `\footcite{A} \footcite{A2}`
- Attendu : citation complète de A2
- Produit : citation complète de A2
- Statut présumé : **conforme** — preuve [observé]
- Couvre : règles R-LOC-01

**115. T-LOC-009 — A, A2, A**

- Dimensions : *Idem* ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  @book{A2, author={Dupont, Jean}, title={Second livre}, location={Paris}, publisher={Seuil}, year={2002}}
  ```
- Séquence : `\footcite{A} \footcite{A2} \footcite{A}`
- Attendu : « DUPONT, Jean. *Premier livre*. *Op. cit.* » (CSL ; norme absente pour *Idem*)
- Produit : « *Idem*, *Premier livre*. »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches vt1-109F, vt1-111aV, vt1-111bF, cbx-253F ; règles R-LOC-01, R-CIT-06

**116. T-LOC-010 — A, B, A**

- Dimensions : *Op. cit.* ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `\footcite{A} \footcite{B} \footcite{A}`
- Attendu : « DUPONT, Jean. *Premier livre*. *Op. cit.* » (CSL l.400-414)
- Produit : « Dupont, Jean, *Premier livre*, *Op. cit.* »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches vt1-111aF, vt1-114F, vt1-117V, vt1-118F, cbx-151aV, cbx-151bF, cbx-155V, def-5aF, def-5bF ; règles R-CIT-06, R-CIT-07, R-CIT-09, R-GEN-14

**117. T-LOC-011 — A[45], B, A[45]**

- Dimensions : *Loc. cit.* (livre : sans titre) ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `\footcite[45]{A} \footcite{B} \footcite[45]{A}`
- Attendu : CSL : « DUPONT, Jean. *Premier livre*. *Op. cit.* p. 45 » ; *loc. cit.* : norme absente
- Produit : « Dupont, Jean, *Loc. cit.* »
- Statut présumé : **inconnu (à vérifier)** — preuve [observé]
- Couvre : branches vt1-118V, cbx-74F, cbx-75F, cbx-76F, cbx-77F, cbx-67V ; règles R-LOC-03

**118. T-LOC-012 — *Loc. cit.* d'un article**

- Dimensions : article ; A[5], B, A[5] ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @article{L, author={Leca, Jean}, title={Les 50 ans de la RFSP}, journaltitle={Revue française de science politique}, monthtext={fév.-avr. 2001}, year={2001}, volume={LI}, number={1-2}, pages={5-17}}
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `\footcite[5]{L} \footcite{B} \footcite[5]{L}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Leca, Jean, « Les 50 ans… », *Loc. cit.* » [déduit, cbx:73-85]
- Statut présumé : **inconnu** — preuve [déduit]
- Couvre : branches cbx-75V, cbx-80F ; règles R-LOC-03

**119. T-LOC-013 — *Loc. cit.* d'un article sans titre**

- Dimensions : article sans title (subtitle seul) ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  (IH de T-ART-012, avec author={Auteur, Un})
  ```
- Séquence : `\footcite[5]{IH} \footcite{B} \footcite[5]{IH}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Auteur, Un, *Loc. cit.* » (pas de titre : labeltitle indéfini) [déduit]
- Statut présumé : **inconnu** — preuve [déduit]
- Couvre : branches cbx-80V ; règles R-LOC-03

**120. T-LOC-014 — *Loc. cit.* d'un chapitre, d'une thèse, d'une ressource en ligne nominative**

- Dimensions : incollection, thesis, online ; X[5], B, X[5] ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  (C1, D, M)
  ```
- Séquence : `\footcite[5]{C1} \footcite{B} \footcite[5]{C1} (idem pour D et M)`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Hassenteufel, Patrick, « Les automnes… », *Loc. cit.* » ; idem avec titre [déduit]
- Statut présumé : **inconnu** — preuve [déduit]
- Couvre : branches cbx-74V, cbx-76V, cbx-77V ; règles R-LOC-03

**121. T-LOC-015 — *Loc. cit.* avec postnote non numérique**

- Dimensions : loccittracker=true (global) ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `\footcite[chap. 2]{A} \footcite{B} \footcite[chap. 2]{A}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Dupont, Jean, *Loc. cit.* »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : règles R-LOC-03

**122. T-LOC-016 — *Op. cit.* avec shorttitle**

- Dimensions : shorttitle ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{AST, author={Dupont, Jean}, title={Troisième livre au titre long}, shorttitle={Troisième}, location={Paris}, publisher={Seuil}, year={2003}}
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `\footcite{AST} \footcite{B} \footcite{AST}`
- Attendu : « DUPONT, Jean. *Troisième*. *Op. cit.* »
- Produit : « Dupont, Jean, *Troisième*, *Op. cit.* »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches cbx-151aF, cbx-155F ; règles R-CIT-06

**123. T-LOC-017 — *Op. cit.* sans titre (labeltitle indéfini)**

- Dimensions : book sans title ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{NT, author={Dupont, Jean}, location={Paris}, publisher={Seuil}, year={2005}}
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `\footcite{NT} \footcite{B} \footcite{NT}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Dupont, Jean, *Op. cit.* » [déduit, cbx:151-152]
- Statut présumé : **inconnu** — preuve [déduit]
- Couvre : branches cbx-151aV, cbx-151bV ; règles R-CIT-06

**124. T-LOC-018 — *Op. cit.* d'un article (titre court entre guillemets)**

- Dimensions : article ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @article{L, author={Leca, Jean}, title={Les 50 ans de la RFSP}, journaltitle={Revue française de science politique}, monthtext={fév.-avr. 2001}, year={2001}, volume={LI}, number={1-2}, pages={5-17}}
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `\footcite{L} \footcite{B} \footcite{L}`
- Attendu : « LECA, Jean. « Les 50 ans… ». *Op. cit.* » (CSL l.408)
- Produit : « Leca, Jean, « Les 50 ans… », *Op. cit.* » [déduit]
- Statut présumé : **écart** — preuve [déduit]
- Couvre : branches def-5aV ; règles R-CIT-06, R-CIT-07

**125. T-LOC-019 — *Op. cit.* d'un chapitre**

- Dimensions : incollection ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  (C1)
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `\footcite{C1} \footcite{B} \footcite{C1}`
- Attendu : « HASSENTEUFEL, Patrick. « Les automnes… ». *Op. cit.* »
- Produit : « Hassenteufel, Patrick, « Les automnes… », *Op. cit.* » [déduit]
- Statut présumé : **écart** — preuve [déduit]
- Couvre : branches def-5aF, def-5bV ; règles R-CIT-06, R-CIT-07

**126. T-LOC-020 — A, B, A sur une nouvelle page**

- Dimensions : *Op. cit.* ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `\footcite{A} \footcite{B} \newpage \footcite{A}`
- Attendu : « … *Op. cit.* »
- Produit : « Dupont, Jean, *Premier livre*, *Op. cit.* »
- Statut présumé : **écart** — preuve [observé]
- Couvre : règles R-CIT-06

**127. T-LOC-021 — A, note libre, A**

- Dimensions : constrict : notes non consécutives ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\footcite{A} \footnote{x} \footcite{A}`
- Attendu : *ibid* ou *subsequent* selon le processeur [déduit]
- Produit : « Dupont, Jean, *Premier livre*, *Op. cit.* »
- Statut présumé : **inconnu (à vérifier)** — preuve [observé]
- Couvre : règles R-CIT-06

**128. T-LOC-022 — \footcite{A,B} puis \footcite{B}**

- Dimensions : constrict : citation non isolée ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `\footcite{A,B} \footcite{B}`
- Attendu : « FITOUSSI, Jean-Paul. *Le débat interdit*. *Op. cit.* » [déduit]
- Produit : « *Idem*, *Le débat interdit…*. »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches vt1-111aV ; règles R-LOC-01

**129. T-LOC-023 — Même séquence, strict=false**

- Dimensions : option strict ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `\footcite{A,B} \footcite{B} ; \footcite{A} \footnote{x} \footcite{A}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « *Ibid.* » ; « *Ibid.* »
- Statut présumé : **inconnu** — preuve [observé]

**130. T-LOC-024 — A dans le texte, puis A en note**

- Dimensions : contextes séparés ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\cite{A}. x\footcite{A}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : citation complète dans les deux contextes
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : règles R-LOC-04

**131. T-LOC-025 — \fullcite (texte) puis \footcite**

- Dimensions : contextes séparés ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\fullcite{A}. x\footcite{A}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : complète, puis complète
- Statut présumé : **inconnu** — preuve [observé]

**132. T-LOC-026 — \footfullcite puis \footcite**

- Dimensions : même contexte ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\footfullcite{A} \footcite{A}`
- Attendu : « *Ibid.* »
- Produit : « *Ibid.* »
- Statut présumé : **conforme** — preuve [observé]
- Couvre : règles R-CIT-03

**133. T-LOC-027 — Rapport sans auteur : répétitions et interruption**

- Dimensions : report sans labelname ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @report{R, shortinstitution={Insee}, sortkey={Insee}, title={Démographie}, number={001641607}, institution={Institut national de la statistique et des études économiques}, year={2020}, series={Séries chronologiques}, pagetotal={150}}
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `\footcite{R} \footcite{R} \footcite{B} \footcite{R} \footcite[12]{R} \footcite{B} \footcite[12]{R}`
- Attendu : « INSEE. *Démographie*. *Op. cit.* » [déduit]
- Produit : complète ; « *Ibid.* » ; complète B ; « Insee, *Démographie*, *Op. cit.* » ; « *Ibid.* p. 12. » ; … ; « Insee, *Démographie*, *Loc. cit.* »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches vt1-114V, cbx-253V, cbx-246V, cbx-232aF, cbx-232aV, cbx-232bF, cbx-232cV, cbx-166aF, cbx-176F, cbx-184aV, cbx-184bF, cbx-188V, cbx-192F, cbx-192V ; règles R-CIT-06

**134. T-LOC-028 — Rapport sans auteur ni sigle ; rapport sans responsable**

- Dimensions : report ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  (LG de T-RAP-005)
  (R0 de T-RAP-009)
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `\footcite{LG} \footcite{B} \footcite{LG} \footcite{R0} \footcite{B} \footcite{R0}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Example Institution, *Legacy Report Example*, *Op. cit.* » ; « *Rapport orphelin*, *Op. cit.* »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches cbx-166aV, cbx-166bF, cbx-176V, cbx-166bV, cbx-168V, cbx-169V, cbx-170V

**135. T-LOC-029 — Rapport avec shorttitle, sans auteur**

- Dimensions : report ; shorttitle ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  (R + shorttitle={Démo})
  ```
- Séquence : `\footcite{Rs} \footcite{B} \footcite{Rs}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Insee, *Démo*, *Op. cit.* » [déduit]
- Statut présumé : **inconnu** — preuve [déduit]
- Couvre : branches cbx-184aF, cbx-188F

**136. T-LOC-030 — Rapport sans titre ni shorttitle, sans auteur**

- Dimensions : report ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @report{RN, shortinstitution={S}, institution={I}, year={2020}}
  ```
- Séquence : `\footcite{RN} \footcite{B} \footcite{RN}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « S, *Op. cit.* » [déduit]
- Statut présumé : **inconnu** — preuve [déduit]
- Couvre : branches cbx-184aV, cbx-184bV

**137. T-LOC-031 — Ressource en ligne sans auteur**

- Dimensions : online sans labelname ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @online{W, institution={{Présidence de la République}}, entrysubtype={website}, title={Entrez dans la boutique}, pubdate={2018}, urldate={2023-04-05}, url={https://www.elysee.fr/x}}
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `\footcite{W} \footcite{W} \footcite{B} \footcite{W} \footcite[3]{W} \footcite{B} \footcite[3]{W}`
- Attendu : « « Entrez… ». *Op. cit.* » [déduit]
- Produit : … « Présidence de la République, « Entrez… », *Op. cit.* » ; « *Ibid.*, p. 3. » ; … ; « Présidence de la République, « Entrez… », *Loc. cit.* »
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches cbx-246F, cbx-248V, cbx-238aF, cbx-238aV, cbx-238bF, cbx-238cV, cbx-198aV, cbx-198bF, cbx-204V, cbx-212F, cbx-212V, cbx-215aV, cbx-215bF, cbx-219V ; règles R-CIT-06

**138. T-LOC-032 — Ressource en ligne sans aucun responsable, ou avec organization**

- Dimensions : online ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  (MH de T-ONL-003)
  @online{OG, organization={Organisation X}, title={Ressource d'organisation}, url={https://example.org/o}, urldate={2020-01-01}}
  ```
- Séquence : `\footcite{MH} \footcite{B} \footcite{MH} \footcite{OG} \footcite{B} \footcite{OG}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « « Mémoire des hommes », *Op. cit.* » ; « *Ressource d'organisation*, *Op. cit.* » (organisation perdue)
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches cbx-198bV, cbx-200V

**139. T-LOC-033 — Ressource en ligne avec sigle ou shorttitle**

- Dimensions : online ; shortinstitution ; shorttitle ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  (W + shortinstitution={PR}, shorttitle={Boutique})
  ```
- Séquence : `\footcite{Ws} \footcite{B} \footcite{Ws}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « PR, « Boutique », *Op. cit.* » [déduit]
- Statut présumé : **inconnu** — preuve [déduit]
- Couvre : branches cbx-198aF, cbx-204F, cbx-215aF, cbx-219F

**140. T-LOC-034 — Ressource en ligne sans titre ni sigle**

- Dimensions : online ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @online{OT, institution={Inst}, url={https://example.org}}
  ```
- Séquence : `\footcite{OT} \footcite{B} \footcite{OT}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Inst, *Op. cit.* » [déduit]
- Statut présumé : **inconnu** — preuve [déduit]
- Couvre : branches cbx-215aV, cbx-215bV

**141. T-LOC-035 — Autre type sans labelname**

- Dimensions : article institutionnel cité deux fois de façon non consécutive ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  (AI de T-ART-008)
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `\footcite{AI} \footcite{B} \footcite{AI}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « « Article institutionnel » » (titre seul, sans *Op. cit.*) [déduit, cbx:250]
- Statut présumé : **inconnu** — preuve [déduit]
- Couvre : branches cbx-246F, cbx-248F

**142. T-LOC-036 — Deux œuvres du même auteur sans shorttitle**

- Dimensions : A, B, A2, B, A ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  @book{A2, author={Dupont, Jean}, title={Second livre}, location={Paris}, publisher={Seuil}, year={2002}}
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `\footcite{A} \footcite{B} \footcite{A2} \footcite{B} \footcite{A}`
- Attendu : « DUPONT, Jean. *Premier livre*. *Op. cit.* » (CSL)
- Produit : « Dupont, Jean, *Premier livre*. » (sans *Op. cit.*)
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches vt1-117F, cbx-253F ; règles R-CIT-08

**143. T-LOC-037 — Locutions dans le corps du texte**

- Dimensions : \cite ×8 ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  @book{A2, author={Dupont, Jean}, title={Second livre}, location={Paris}, publisher={Seuil}, year={2002}}
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `\cite{A}. \cite{A}. \cite{A2}. \cite{B}. \cite{A}. \cite[45]{A}. \cite{B}. \cite[45]{A}.`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : … *Ibid.* … « Dupont, Jean, *Premier livre*. » « *Ibid.*, p. 45. » « Fitoussi…, *Op. cit.* » « Dupont, Jean, *Loc. cit.* »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : règles R-LOC-04

**144. T-LOC-038 — *Idem* dans le texte et au milieu d'une note**

- Dimensions : casse de *idem* ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  @book{A2, author={Dupont, Jean}, title={Second livre}, location={Paris}, publisher={Seuil}, year={2002}}
  ```
- Séquence : `\cite{A}. \cite{A2}. \cite{A}. Début. \cite{A2}. ; \footcite{A} \footcite{A2,A}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « idem, *Premier livre*. Début. idem, *Second livre*. » ; « … 2002. ; idem, *Premier livre*. »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : règles R-LOC-01

**145. T-LOC-039 — *Idem* avec postnote et avec shorttitle**

- Dimensions : D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  @book{A2, author={Dupont, Jean}, title={Second livre}, location={Paris}, publisher={Seuil}, year={2002}}
  @book{AST, author={Dupont, Jean}, title={Troisième livre au titre long}, shorttitle={Troisième}, location={Paris}, publisher={Seuil}, year={2003}}
  ```
- Séquence : `\footcite{A} \footcite{A2} \footcite[45]{A} ; \footcite{AST} \footcite{A} \footcite{AST}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « *Idem*, *Premier livre*, p. 45. » ; « *Idem*, *Troisième*. »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : règles R-LOC-01

**146. T-LOC-040 — *Idem* impossible sans labelname**

- Dimensions : report/online institutionnels ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @report{R, shortinstitution={Insee}, sortkey={Insee}, title={Démographie}, number={001641607}, institution={Institut national de la statistique et des études économiques}, year={2020}, series={Séries chronologiques}, pagetotal={150}}
  (EC de T-RAP-002)
  ```
- Séquence : `\footcite{R} \footcite{EC} \footcite{R}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Insee, *Démographie*, *Op. cit.* »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : règles R-LOC-01

**147. T-LOC-041 — shorthand et noidem**

- Dimensions : shorthand ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{SH, author={Dupont, Jean}, shorthand={DPT}, title={Livre abrégé}, location={Paris}, publisher={Seuil}, year={2004}}
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\footcite{SH} \footcite{SH} ; \citereset \footcite{SH} \footcite{A} \footcite{SH} \footcite{A}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « … (ci-après DPT). » ; « DPT. » ; … ; « Dupont, Jean, *Premier livre*. »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches vt1-108F, vt1-111bV

**148. T-LOC-042 — Plusieurs citations dans une même note**

- Dimensions : \footnote{\cite ; \cite ; \cite} ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `x\footnote{\cite{A} ; \cite{A} ; \cite[45]{A}.}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « … 100 p. ; *Ibid.* ; *Ibid.*, p. 45. »
- Statut présumé : **inconnu** — preuve [observé]

**149. T-LOC-043 — \mancite**

- Dimensions : réinitialisation manuelle ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\footcite{A} x\footnote{Voir Dupont.\mancite} \footcite{A}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Dupont, Jean, *Premier livre*. »
- Statut présumé : **inconnu** — preuve [observé]

**150. T-LOC-044 — \citereset**

- Dimensions : réinitialisation ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\footcite{A} \citereset \footcite{A}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : citation complète
- Statut présumé : **inconnu** — preuve [déduit]

**151. T-LOC-045 — refsection : ouverture et fermeture**

- Dimensions : refsection ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\footcite{A} \begin{refsection}\footcite{A}\end{refsection} \footcite{A}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : complète ; complète ; « *Ibid.* » (traverse la fin de la refsection)
- Statut présumé : **écart** — preuve [observé]

**152. T-LOC-046 — refsegment**

- Dimensions : refsegment ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\footcite{A} \newrefsegment \footcite{A}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « *Ibid.* » [déduit : pas de remise à zéro]
- Statut présumé : **inconnu** — preuve [déduit]

**153. T-LOC-047 — labelname = editor**

- Dimensions : book avec editor seul ; *Op. cit.* ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  (ED de T-LIV-010)
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `\footcite{ED} \footcite{B} \footcite{ED}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Editeur, Seul, *Ouvrage dirigé*, *Op. cit.* »
- Statut présumé : **inconnu** — preuve [observé]

**154. T-LOC-048 — Deux entrées aux auteurs identiques et au même titre**

- Dimensions : xdata Rinde ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  (R1 et R2 de T-ART-003/004)
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `\footcite{R1} \footcite{R2} \footcite{B} \footcite{R1}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Rinde, Erik et Rokkan, Stein, « Toward… ». » (sans *Op. cit.*)
- Statut présumé : **inconnu** — preuve [observé]

**155. T-LOC-049 — loccittracker true contre context, texte et note**

- Dimensions : loccit global ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `x\footcite[45]{A} \cite[46]{A}. y\footcite{B} z\footcite[45]{A} (avec loccittracker=true, puis context)`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : true : *Op. cit.* (dernière postnote = 46, vue dans le texte) ; context : *Loc. cit.* [déduit]
- Statut présumé : **inconnu** — preuve [déduit]

**156. T-LOC-050 — Trackers désactivés**

- Dimensions : ibidtracker=idemtracker=opcittracker=loccittracker=false ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  @book{A2, author={Dupont, Jean}, title={Second livre}, location={Paris}, publisher={Seuil}, year={2002}}
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `\footcite[45]{A} \footcite[45]{A} ; \footcite{A} \footcite{A2} \footcite{A}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Dupont, Jean, *Premier livre*, p. 45. » ; « Dupont, Jean, *Premier livre*. »
- Statut présumé : **inconnu** — preuve [observé]

### 3.11 Genre (`gender`)


**157. T-GNR-001 — Genre : absent**

- Dimensions : book ; gender absent ; motif A, A2, A ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{G1, author={Nom, Prénom}, title={Un}, location={Paris}, publisher={P}, year={2001}}
  @book{G2, author={Nom, Prénom}, title={Deux}, location={Paris}, publisher={P}, year={2002}}
  ```
- Séquence : `\footcite{G1} \footcite{G2} \footcite{G1}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : *Idem*, *Un*.
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches vt1-111aV ; règles R-LOC-02

**158. T-GNR-002 — Genre : sm**

- Dimensions : book ; gender sm ; motif A, A2, A ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{G1, author={Nom, Prénom}, gender={sm}, title={Un}, location={Paris}, publisher={P}, year={2001}}
  @book{G2, author={Nom, Prénom}, gender={sm}, title={Deux}, location={Paris}, publisher={P}, year={2002}}
  ```
- Séquence : `\footcite{G1} \footcite{G2} \footcite{G1}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : *Idem*, *Un*.
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches vt1-111aV ; règles R-LOC-02

**159. T-GNR-003 — Genre : sf**

- Dimensions : book ; gender sf ; motif A, A2, A ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{G1, author={Nom, Prénom}, gender={sf}, title={Un}, location={Paris}, publisher={P}, year={2001}}
  @book{G2, author={Nom, Prénom}, gender={sf}, title={Deux}, location={Paris}, publisher={P}, year={2002}}
  ```
- Séquence : `\footcite{G1} \footcite{G2} \footcite{G1}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : *Eadem*, *Un*.
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches vt1-111aV ; règles R-LOC-02

**160. T-GNR-004 — Genre : sn**

- Dimensions : book ; gender sn ; motif A, A2, A ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{G1, author={Nom, Prénom}, gender={sn}, title={Un}, location={Paris}, publisher={P}, year={2001}}
  @book{G2, author={Nom, Prénom}, gender={sn}, title={Deux}, location={Paris}, publisher={P}, year={2002}}
  ```
- Séquence : `\footcite{G1} \footcite{G2} \footcite{G1}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : *Idem*, *Un*.
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches vt1-111aV ; règles R-LOC-02

**161. T-GNR-005 — Genre : pm**

- Dimensions : book ; gender pm ; motif A, A2, A ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{G1, author={Nom, Prénom}, gender={pm}, title={Un}, location={Paris}, publisher={P}, year={2001}}
  @book{G2, author={Nom, Prénom}, gender={pm}, title={Deux}, location={Paris}, publisher={P}, year={2002}}
  ```
- Séquence : `\footcite{G1} \footcite{G2} \footcite{G1}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : *Eidem*, *Un*.
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches vt1-111aV ; règles R-LOC-02

**162. T-GNR-006 — Genre : pf**

- Dimensions : book ; gender pf ; motif A, A2, A ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{G1, author={Nom, Prénom}, gender={pf}, title={Un}, location={Paris}, publisher={P}, year={2001}}
  @book{G2, author={Nom, Prénom}, gender={pf}, title={Deux}, location={Paris}, publisher={P}, year={2002}}
  ```
- Séquence : `\footcite{G1} \footcite{G2} \footcite{G1}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : *Eaedem*, *Un*.
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches vt1-111aV ; règles R-LOC-02

**163. T-GNR-007 — Genre : pn**

- Dimensions : book ; gender pn ; motif A, A2, A ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{G1, author={Nom, Prénom}, gender={pn}, title={Un}, location={Paris}, publisher={P}, year={2001}}
  @book{G2, author={Nom, Prénom}, gender={pn}, title={Deux}, location={Paris}, publisher={P}, year={2002}}
  ```
- Séquence : `\footcite{G1} \footcite{G2} \footcite{G1}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : *Eadem*, *Un*.
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches vt1-111aV ; règles R-LOC-02

**164. T-GNR-008 — Genre : pp**

- Dimensions : book ; gender pp ; motif A, A2, A ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{G1, author={Nom, Prénom}, gender={pp}, title={Un}, location={Paris}, publisher={P}, year={2001}}
  @book{G2, author={Nom, Prénom}, gender={pp}, title={Deux}, location={Paris}, publisher={P}, year={2002}}
  ```
- Séquence : `\footcite{G1} \footcite{G2} \footcite{G1}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : *Eidem*, *Un*.
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : branches vt1-111aV ; règles R-LOC-02

**165. T-GNR-009 — Genre : xx (invalide)**

- Dimensions : book ; gender xx (invalide) ; motif A, A2, A ; D8 contexte et D7 commande : ceux de la séquence ; D12 options : celles de main.tex sauf mention
- Entrée minimale :

  ```bibtex
  @book{G1, author={Nom, Prénom}, gender={xx}, title={Un}, location={Paris}, publisher={P}, year={2001}}
  @book{G2, author={Nom, Prénom}, gender={xx}, title={Deux}, location={Paris}, publisher={P}, year={2002}}
  ```
- Séquence : `\footcite{G1} \footcite{G2} \footcite{G1}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « idemxx*Titre* » (chaîne brute, sans virgule) + avertissement dans le .log
- Statut présumé : **écart** — preuve [observé]
- Couvre : branches vt1-111aV ; règles R-LOC-02

### 3.12 Langue


**166. T-LNG-001 — langid=english : citation complète et formes abrégées**

- Dimensions : book ; langid=english
- Entrée minimale :

  ```bibtex
  @book{EN, author={Smith, John}, langid={english}, title={English book}, location={London}, publisher={Cass}, year={1999}}
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `\footcite{EN} \footcite{EN} \footcite{B} \footcite{EN} \footcite[5]{EN} \footcite{B} \footcite[5]{EN}`
- Attendu : style de la langue de rédaction (G26 p.3)
- Produit : « Smith, John. *English book*. London: Cass. 1999. » (sans petites capitales) ; « *Ibid.* » ; « SMITH, John, *English book*, *Op. cit.* » ; « *Ibid.*, p. 5. » ; « SMITH, John, *Loc. cit.* »
- Statut présumé : **inconnu (à vérifier)** — preuve [observé]
- Couvre : règles R-GEN-13

**167. T-LNG-002 — langid=german**

- Dimensions : book ; langid=german
- Entrée minimale :

  ```bibtex
  @book{DE, author={Fremde, Hans}, langid={german}, title={Deutsches Buch}, location={Berlin}, publisher={V}, year={1990}}
  ```
- Séquence : `\fullcite{DE}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Fremde, Hans. *Deutsches Buch*. Berlin: V. 1990. »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : règles R-GEN-13

**168. T-LNG-003 — Relance permanente avec langid**

- Dimensions : 1 \footcite d'une entrée langid=english
- Entrée minimale :

  ```bibtex
  (EN)
  ```
- Séquence : `4 passes xelatex + biber ; grep -c 'Please rerun' *.log`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Please rerun LaTeX » à chaque passe
- Statut présumé : **écart** — preuve [observé]

**169. T-LNG-004 — language={french} n'est pas langid**

- Dimensions : article ; language
- Entrée minimale :

  ```bibtex
  @article{L, author={Leca, Jean}, title={Les 50 ans de la RFSP}, journaltitle={Revue française de science politique}, monthtext={fév.-avr. 2001}, year={2001}, volume={LI}, number={1-2}, pages={5-17}, language={french}}
  ```
- Séquence : `\fullcite{L}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : aucun effet sur la langue ni sur le rendu
- Statut présumé : **inconnu** — preuve [code]

**170. T-LNG-005 — Rapport en anglais : chaîne report**

- Dimensions : report ; langid=english ; number sans type
- Entrée minimale :

  ```bibtex
  @report{RE, author={A, B}, langid={english}, title={T}, number={5}, institution={I}, year={2020}}
  ```
- Séquence : `\fullcite{RE}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : chaîne « report » non définie en anglais par le style : sortie et avertissement à établir
- Statut présumé : **inconnu** — preuve [déduit]
- Couvre : règles R-GEN-13

### 3.13 Options


**171. T-OPT-001 — Options par défaut seules**

- Dimensions : style=sciencespo,backend=biber
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `séquences O1-O8 (08 § 6)`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : identique aux options de main.tex ; loccittracker=context
- Statut présumé : **inconnu** — preuve [observé]

**172. T-OPT-002 — strict=true**

- Dimensions : option de style
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `séquences O1-O8`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : identique au défaut (constrict)
- Statut présumé : **inconnu** — preuve [observé]

**173. T-OPT-003 — maxnames=5,minnames=5 au chargement**

- Dimensions : option
- Entrée minimale :

  ```bibtex
  (Q de T-LIV-014)
  ```
- Séquence : `\footcite{Q}`
- Attendu : 4 noms affichés (option respectée)
- Produit : « Aaa, Un, Bbb, Deux, Ccc, Trois et Ddd, Quatre. »
- Statut présumé : **inconnu** — preuve [observé]
- Couvre : règles R-GEN-06

**174. T-OPT-004 — maxnames=1,minnames=1**

- Dimensions : option
- Entrée minimale :

  ```bibtex
  (H de T-LIV-013)
  ```
- Séquence : `\footcite{H}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Hermet, Guy et al. »
- Statut présumé : **inconnu** — preuve [observé]

**175. T-OPT-005 — Trackers globaux (true)**

- Dimensions : ibidtracker=idemtracker=opcittracker=true
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  ```
- Séquence : `séquences O1-O8`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : comme strict=false
- Statut présumé : **inconnu** — preuve [observé]

**176. T-OPT-006 — pagetracker=false**

- Dimensions : option
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `\footcite{A} \newpage \footcite{A}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « *Ibid.* » (aucun changement) [déduit]
- Statut présumé : **inconnu** — preuve [déduit]

**177. T-OPT-007 — url=false**

- Dimensions : option
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}, url={https://example.org}}
  ```
- Séquence : `\fullcite{A}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : URL toujours imprimée ? (drivers sans toggle bbx:url) : à établir
- Statut présumé : **inconnu** — preuve [déduit]

**178. T-OPT-008 — urldate=long contre short**

- Dimensions : option
- Entrée minimale :

  ```bibtex
  (P de T-LIV-003)
  ```
- Séquence : `\fullcite{P} avec urldate=long puis short`
- Attendu : « 4 avril 2023 » (G26 p.3)
- Produit : « 4 avr. 2023 » dans les deux cas [déduit : le style n'utilise pas \printurldate]
- Statut présumé : **écart** — preuve [déduit]
- Couvre : règles R-GEN-11

### 3.14 Tri et bibliographie


**179. T-TRI-001 — Ordre alphabétique des auteurs**

- Dimensions : bibliographie
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  @book{B, author={Fitoussi, Jean-Paul}, title={Le débat interdit : monnaie, Europe, pauvreté}, location={Paris}, publisher={Arléa}, year={1995}, pages={318 p.}}
  @article{L, author={Leca, Jean}, title={Les 50 ans de la RFSP}, journaltitle={Revue française de science politique}, monthtext={fév.-avr. 2001}, year={2001}, volume={LI}, number={1-2}, pages={5-17}}
  ```
- Séquence : `\nocite{*} \printbibliography`
- Attendu : ordre alphabétique (G26 p.2)
- Produit : Dupont, Fitoussi, Leca
- Statut présumé : **conforme** — preuve [observé]
- Couvre : règles R-GEN-01

**180. T-TRI-002 — Entrées sans nom de tri**

- Dimensions : bibliographie
- Entrée minimale :

  ```bibtex
  (MD, R0, OJ, MH, ON)
  ```
- Séquence : `\nocite{*} \printbibliography`
- Attendu : classées par le titre ou par l'élément affiché [déduit]
- Produit : en tête de bibliographie, ordonnées par année puis par titre
- Statut présumé : **écart** — preuve [observé]
- Couvre : règles R-GEN-01

**181. T-TRI-003 — Tri sur un champ non imprimé**

- Dimensions : organization, publisher, editor
- Entrée minimale :

  ```bibtex
  (AI de T-ONL-019, IR, ED)
  ```
- Séquence : `\nocite{*} \printbibliography`
- Attendu : l'élément de tête de l'entrée détermine sa place
- Produit : « *ChatGPT 3* » à O ; « *Art collection* » à B ; « *Ouvrage dirigé* » à E
- Statut présumé : **écart** — preuve [observé]
- Couvre : règles R-GEN-01

**182. T-TRI-004 — sortkey final**

- Dimensions : sortkey
- Entrée minimale :

  ```bibtex
  @book{Z, author={Zzz, Tri}, sortkey={AAA}, title={Trié}, location={Paris}, publisher={P}, year={2000}}
  ```
- Séquence : `\nocite{*} \printbibliography`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « Zzz » avant « Aaa »
- Statut présumé : **inconnu** — preuve [observé]

**183. T-TRI-005 — Même auteur, même année**

- Dimensions : extradate
- Entrée minimale :

  ```bibtex
  @book{S1, author={Same, Auth}, title={Bêta}, location={Paris}, publisher={P}, year={2000}}
  @book{S2, author={Same, Auth}, title={Alpha}, location={Paris}, publisher={P}, year={2000}}
  ```
- Séquence : `\nocite{*} \printbibliography`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : Alpha puis Bêta ; pas de « 2000a/b »
- Statut présumé : **inconnu** — preuve [observé]

**184. T-TRI-006 — Même auteur, années différentes**

- Dimensions : ordre des années
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  @book{A2, author={Dupont, Jean}, title={Second livre}, location={Paris}, publisher={Seuil}, year={2002}}
  ```
- Séquence : `\nocite{*} \printbibliography`
- Attendu : année décroissante (CSL l.440)
- Produit : 2001 puis 2002 (croissante)
- Statut présumé : **écart** — preuve [observé]
- Couvre : règles R-GEN-03

**185. T-TRI-007 — Rubriques**

- Dimensions : \printbibliography[type=book] / [keyword=…]
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  @article{L, author={Leca, Jean}, title={Les 50 ans de la RFSP}, journaltitle={Revue française de science politique}, monthtext={fév.-avr. 2001}, year={2001}, volume={LI}, number={1-2}, pages={5-17}}
  ```
- Séquence : `\printbibliography[type=book] \printbibliography[type=article]`
- Attendu : rubriques classées alphabétiquement (G26 p.2)
- Produit : à établir
- Statut présumé : **inconnu (à vérifier)** — preuve [déduit]
- Couvre : règles R-GEN-02

**186. T-TRI-008 — presort et sortname**

- Dimensions : presort, sortname
- Entrée minimale :

  ```bibtex
  @book{PS1, author={Bbb, X}, presort={0}, title={T}, location={P}, publisher={P}, year={2000}}
  ```
- Séquence : `\nocite{*} \printbibliography`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : PS1 en tête [déduit]
- Statut présumé : **inconnu** — preuve [déduit]

### 3.15 Datamodel et Biber


**187. T-DM-001 — director supprimé par Biber**

- Dimensions : movie ; director
- Entrée minimale :

  ```bibtex
  (J, MD)
  ```
- Séquence : `biber ; inspecter le .bbl`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : pas de \name{director} ; aucun avertissement dans le .blg
- Statut présumé : **écart** — preuve [observé]
- Couvre : règles R-FIL-02

**188. T-DM-002 — Champs déclarés pour report/online, utilisés par article**

- Dimensions : article ; shortinstitution, institution
- Entrée minimale :

  ```bibtex
  (AS)
  ```
- Séquence : `biber ; .bbl`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : \field{shortinstitution} et \list{institution} présents
- Statut présumé : **inconnu** — preuve [observé]

**189. T-DM-003 — Parties de date de pubdate et updatedate**

- Dimensions : online
- Entrée minimale :

  ```bibtex
  (M, UP)
  ```
- Séquence : `biber ; .bbl`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : pubyear, pubmonth, pubday, updateyear… présents
- Statut présumé : **inconnu** — preuve [observé]

**190. T-DM-004 — gender invalide**

- Dimensions : book ; gender=xx
- Entrée minimale :

  ```bibtex
  (G1 de T-GNR-009)
  ```
- Séquence : `biber ; .bbl ; .blg`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : \field{gender}{xx} ; pas d'avertissement Biber
- Statut présumé : **inconnu** — preuve [observé]

**191. T-DM-005 — biblatex-dm.cfg introuvable**

- Dimensions : TEXINPUTS sans style/ pour le .cfg
- Entrée minimale :

  ```bibtex
  @article{L, author={Leca, Jean}, title={Les 50 ans de la RFSP}, journaltitle={Revue française de science politique}, monthtext={fév.-avr. 2001}, year={2001}, volume={LI}, number={1-2}, pages={5-17}}
  ```
- Séquence : `compilation avec le .cfg absent du chemin`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : monthtext perdu ; rendu « …, 2001, vol. LI… » [déduit]
- Statut présumé : **inconnu** — preuve [déduit]

### 3.16 Invariants


**192. T-INV-001 — Pas de double ponctuation**

- Dimensions : toutes les fixtures
- Entrée minimale :

  ```bibtex
  (toutes)
  ```
- Séquence : `\fullcite et \footcite de chaque entrée ; recherche de « ., », « . ; », « : 2 », « ,$ »`
- Attendu : aucune occurrence
- Produit : violé (T-LIV-009, T-ART-007, T-CMD-010, T-CMD-016)
- Statut présumé : **écart** — preuve [observé]
- Couvre : règles R-ART-06, R-LIV-06

**193. T-INV-002 — Pas de locution en première citation**

- Dimensions : toutes
- Entrée minimale :

  ```bibtex
  @book{A, author={Dupont, Jean}, title={Premier livre}, location={Paris}, publisher={Seuil}, year={2001}, pages={100 p.}}
  ```
- Séquence : `première citation de chaque entrée dans chaque contexte`
- Attendu : jamais *Ibid.*/*Idem*/*Op. cit.*/*Loc. cit.*
- Produit : respecté dans tous les essais
- Statut présumé : **conforme** — preuve [observé]
- Couvre : règles R-CIT-01

**194. T-INV-003 — Une clé citée = une entrée en bibliographie**

- Dimensions : toutes
- Entrée minimale :

  ```bibtex
  (toutes)
  ```
- Séquence : `\printbibliography ; compter`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : respecté ; les @xdata ne sont pas imprimées [déduit]
- Statut présumé : **inconnu** — preuve [déduit]

### 3.6 Ressources en ligne (`online`)


**195. T-ONL-021 — Date de consultation partielle**

- Dimensions : online ; urldate=2020 puis urldate=2020-05
- Entrée minimale :

  ```bibtex
  @online{UD, author={Date, Partielle}, entrysubtype={website}, title={T}, url={https://example.org}, urldate={2020}}
  (UD + urldate={2020-05})
  ```
- Séquence : `\fullcite{UD} ; \fullcite{UD2}`
- Attendu : norme absente : référence = comportement actuel, à valider
- Produit : « [consulté le 2020] » ; « [consulté le mai 2020] » [déduit, bbx:171-185]
- Statut présumé : **inconnu** — preuve [déduit]
- Couvre : branches bbx-175V, bbx-178V ; règles R-GEN-11

## 4. Couverture

### 4.1 Règles de `10-matrice-conformite.md`

| Règle | Cas |
|---|---|
| R-GEN-01 | T-LIV-010, T-TRI-001, T-TRI-002, T-TRI-003 |
| R-GEN-02 | T-TRI-007 |
| R-GEN-03 | T-TRI-006 |
| R-GEN-04 | T-LIV-001 |
| R-GEN-05 | T-LIV-012, T-ART-003 |
| R-GEN-06 | T-LIV-014, T-OPT-003 |
| R-GEN-07 | T-LIV-013 |
| R-GEN-08 | T-ART-010, T-ONL-003, T-ONL-015 |
| R-GEN-09 | T-LIV-001 |
| R-GEN-10 | T-LIV-003, T-LIV-005 |
| R-GEN-11 | T-LIV-003, T-LIV-004, T-CHA-004, T-ART-004, T-THE-001, T-ONL-001, T-OPT-008, T-ONL-021 |
| R-GEN-12 | T-ONL-007, T-ONL-008 |
| R-GEN-13 | T-LNG-001, T-LNG-002, T-LNG-005 |
| R-GEN-14 | T-LOC-010 |
| R-LIV-01 | T-LIV-001, T-LIV-011 |
| R-LIV-02 | T-LIV-001 |
| R-LIV-03 | T-LIV-002 |
| R-LIV-04 | T-LIV-008 |
| R-LIV-05 | T-LIV-008 |
| R-LIV-06 | T-LIV-001, T-LIV-009, T-INV-001 |
| R-LIV-07 | T-LIV-002 |
| R-LIV-08 | T-LIV-001 |
| R-LIV-09 | T-LIV-002, T-LIV-007 |
| R-LIV-10 | T-LIV-006 |
| R-LIV-11 | T-LIV-003 |
| R-LIV-12 | T-LIV-010 |
| R-RAP-01 | T-RAP-001, T-RAP-002 |
| R-RAP-02 | T-RAP-001 |
| R-RAP-03 | T-RAP-001, T-RAP-003 |
| R-RAP-04 | T-RAP-003, T-RAP-004 |
| R-RAP-05 | T-RAP-001, T-RAP-002 |
| R-RAP-06 | T-RAP-002 |
| R-RAP-07 | T-RAP-001 |
| R-RAP-08 | T-RAP-007 |
| R-CHA-01 | T-CHA-001 |
| R-CHA-02 | T-CHA-001, T-CHA-002 |
| R-CHA-03 | T-CHA-001 |
| R-CHA-04 | T-CHA-001 |
| R-CHA-05 | T-CHA-002 |
| R-CHA-06 | T-CHA-004 |
| R-CHA-07 | T-CHA-007 |
| R-ART-01 | T-ART-001 |
| R-ART-02 | T-ART-001, T-ART-003 |
| R-ART-03 | T-ART-001, T-ART-003 |
| R-ART-04 | T-ART-001, T-ART-002, T-ART-005 |
| R-ART-05 | T-ART-001 |
| R-ART-06 | T-ART-007, T-INV-001 |
| R-ART-07 | T-ART-003 |
| R-ART-08 | T-ART-008, T-ART-009, T-ART-012 |
| R-PRE-01 | T-ART-014 |
| R-PRE-02 | T-ART-014 |
| R-PRE-03 | T-ART-015 |
| R-THE-01 | T-THE-001 |
| R-THE-02 | T-THE-001 |
| R-THE-03 | T-THE-001 |
| R-THE-04 | T-THE-001 |
| R-THE-05 | T-THE-002 |
| R-STA-01 | T-ONL-013 |
| R-STA-02 | T-ONL-013 |
| R-STA-03 | T-ONL-013 |
| R-CAR-01 | T-HER-011 |
| R-DIC-01 | T-HER-008 |
| R-DIC-02 | T-HER-009 |
| R-FIL-01 | T-FIL-001, T-FIL-002 |
| R-FIL-02 | T-FIL-003, T-DM-001 |
| R-FIL-03 | T-FIL-001 |
| R-VID-01 | T-ONL-007, T-ONL-008 |
| R-VID-02 | T-ONL-007 |
| R-VID-03 | T-ONL-008 |
| R-POD-01 | T-ONL-005, T-ONL-010 |
| R-POD-02 | T-ONL-010 |
| R-BRE-01 | T-HER-006 |
| R-WEB-01 | T-ONL-002 |
| R-WEB-02 | T-ONL-001, T-ONL-002 |
| R-WEB-03 | T-ONL-001 |
| R-IA-01 | T-ONL-019 |
| R-SEC-01 | T-HER-012 |
| R-SEC-02 | T-HER-012 |
| R-CIT-01 | T-CMD-003, T-LOC-001, T-INV-002 |
| R-CIT-02 | T-LOC-001 |
| R-CIT-03 | T-LOC-002, T-LOC-007, T-LOC-026 |
| R-CIT-04 | T-LOC-005, T-LOC-006 |
| R-CIT-05 | T-LOC-003, T-LOC-004 |
| R-CIT-06 | T-LOC-009, T-LOC-010, T-LOC-016, T-LOC-017, T-LOC-018, T-LOC-019, T-LOC-020, T-LOC-021, T-LOC-027, T-LOC-031 |
| R-CIT-07 | T-ONL-020, T-LOC-010, T-LOC-018, T-LOC-019 |
| R-CIT-08 | T-LOC-036 |
| R-CIT-09 | T-LOC-010 |
| R-CIT-10 | T-CMD-009, T-CMD-010 |
| R-CIT-11 | T-LIV-014 |
| R-LOC-01 | T-LOC-008, T-LOC-009, T-LOC-022, T-LOC-038, T-LOC-039, T-LOC-040 |
| R-LOC-02 | T-GNR-001, T-GNR-002, T-GNR-003, T-GNR-004, T-GNR-005, T-GNR-006, T-GNR-007, T-GNR-008, T-GNR-009 |
| R-LOC-03 | T-LOC-011, T-LOC-012, T-LOC-013, T-LOC-014, T-LOC-015 |
| R-LOC-04 | T-CMD-001, T-CMD-002, T-LOC-024, T-LOC-037 |

Toutes les règles sont couvertes (93/93).

### 4.2 Branches conditionnelles de `style/` et branches héritées de `verbose-trad1.cbx`

ID = `B-<fichier>-<ligne>[lettre]` : `bbx` = `style/sciencespo.bbx`, `cbx` = `style/sciencespo.cbx`, `def` = `style/sciencespo-common.def`, `vt1` = `/usr/share/texlive/texmf-dist/tex/latex/biblatex/cbx/verbose-trad1.cbx`. La lettre distingue plusieurs tests sur une même ligne. **V** = le test est vrai (pour `\iffieldundef`, le champ est absent), **F** = faux.

| Branche | Test | Ligne (extrait) | V : cas | F : cas |
|---|---|---|---|---|
| B-bbx-64 | `\ifnumequal` | `test {\ifnumequal{\value{listcount}}{\value{liststop}}}` | T-LIV-001, T-LIV-012, T-LIV-013, T-LIV-014 | T-LIV-012 |
| B-bbx-66 | `\ifmorenames` | `test \ifmorenames` | T-LIV-013, T-LIV-014 | T-LIV-001, T-LIV-012 |
| B-bbx-82 | `\ifnumeral` | `\ifnumeral{#1}` | T-THE-001 | T-THE-002, T-THE-004 |
| B-bbx-84 | `\ifnumerals` | `{\ifnumerals{#1}` | T-THE-004 | T-THE-002 |
| B-bbx-89 | `\ifnumeral` | `\ifnumeral{#1}` | T-RAP-010 | T-RAP-005 |
| B-bbx-91 | `\ifnumerals` | `{\ifnumerals{#1}` | T-RAP-005 | T-RAP-010 |
| B-bbx-98 | `\ifbibstring` | `\ifbibstring{#1}` | T-CHA-001, T-CHA-003 | T-CHA-006 |
| B-bbx-114 | `\int_compare:nNnTF` | `\int_compare:nNnTF {\seq_count:N \l_tmpa_seq} = {2}` | T-ONL-008 | T-ONL-005 |
| B-bbx-116 | `\cs_if_exist:NTF` | `\cs_if_exist:NTF \duration` | T-ONL-009 | T-ONL-008 |
| B-bbx-132 | `\iffieldundef` | `\iffieldundef{pubyear}{}{%` | T-ONL-015, T-ONL-017 | T-ONL-001 |
| B-bbx-133 | `\iffieldundef` | `\iffieldundef{pubmonth}{%` | T-ONL-002 | T-ONL-001 |
| B-bbx-136 | `\iffieldundef` | `\iffieldundef{pubday}{%` | T-ONL-012, T-ONL-016 | T-ONL-001 |
| B-bbx-146 | `\iffieldundef` | `\iffieldundef{pubyear}{}{%` | inatteignable : `\printonlinepubdate` (bbx:145-150) n'est appelé nulle part : code mort | inatteignable : idem |
| B-bbx-153 | `\iffieldundef` | `\iffieldundef{updateyear}{}{%` | T-ONL-001 | T-ONL-004 |
| B-bbx-155 | `\iffieldundef` | `\iffieldundef{updatemonth}{%` | T-ONL-006 | T-ONL-004 |
| B-bbx-158 | `\iffieldundef` | `\iffieldundef{updateday}{%` | T-ONL-005 | T-ONL-004 |
| B-bbx-172 | `\iffieldundef` | `\iffieldundef{urlyear}%` | inatteignable : `\printonlineaccessdate` n'est appelé que si `urlyear` est défini (bbx:188 → 192-193) | T-LIV-003, T-ONL-001 |
| B-bbx-175 | `\iffieldundef` | `\iffieldundef{urlmonth}{%` | T-ONL-021 | T-LIV-003, T-ONL-001 |
| B-bbx-178 | `\iffieldundef` | `\iffieldundef{urlday}{%` | T-ONL-021 | T-LIV-003, T-ONL-001 |
| B-bbx-188 | `\iffieldundef` | `\iffieldundef{urlyear}%` | inatteignable : `\printonlineurldate` n'est appelé que si `urlyear` est défini (bbx:203 → 207) | T-LIV-003, T-ONL-001 |
| B-bbx-191 | `\iffieldequalstr` | `\ifboolexpr{ test{\iffieldequalstr{entrysubtype}{video}} }%` | T-ONL-007 | T-LIV-003, T-ONL-001 |
| B-bbx-198 | `\iffieldundef` | `\iffieldundef{url}%` | T-ONL-018 | T-LIV-003, T-ONL-001 |
| B-bbx-203 | `\iffieldundef` | `\iffieldundef{urlyear}%` | T-LIV-005, T-ONL-011 | T-LIV-003, T-ONL-001 |
| B-bbx-204 | `\ifbool` | `{\ifbool{scpo@fullcitepostnote}{}{\adddot}}%` | T-LIV-005 | T-LIV-005 |
| B-bbx-208 | `\ifbool` | `\ifbool{scpo@fullcitepostnote}{}{\adddot}%` | T-LIV-004 | T-LIV-003, T-ONL-001 |
| B-bbx-215 | `\iffieldundef` | `\iffieldundef{platform}` | T-ONL-001, T-ONL-012 | T-ONL-003, T-ONL-007 |
| B-bbx-216 | `\iflistundef` | `{\iflistundef{publisher}{}{\printlist{publisher}}}` | T-ONL-001 | T-ONL-012 |
| B-bbx-221 | `\iffieldundef` | `\iffieldundef{platform}{}{\printfield{platform}}%` | T-ONL-011 | T-ONL-005 |
| B-bbx-225 | `\iffieldundef` | `\iffieldundef{pubyear}{}{\adddot\space\printonlinepubdateinline}%` | T-ONL-015 | T-ONL-001 |
| B-bbx-237 | `\iffieldequalstr` | `\ifboolexpr{ test{\iffieldequalstr{entrysubtype}{podcast}} }%` | T-ONL-005 | T-ONL-001, T-ONL-007 |
| B-bbx-238a | `\ifnameundef` | `{\ifnameundef{author}{\iflistundef{publisher}{\printlist{institution}}` | T-ONL-010, T-ONL-011 | T-ONL-005 |
| B-bbx-238b | `\iflistundef` | `{\ifnameundef{author}{\iflistundef{publisher}{\printlist{institution}}` | T-ONL-011 | T-ONL-010 |
| B-bbx-239 | `\ifnameundef` | `{\ifnameundef{author}{\printlist{institution}}{\printnames{author}}}%` | T-ONL-002, T-ONL-003, T-ONL-007 | T-ONL-001 |
| B-bbx-243 | `\iffieldequalstr` | `\ifboolexpr{ test{\iffieldequalstr{entrysubtype}{website}} }%` | T-ONL-001 | T-ONL-007 |
| B-bbx-246 | `\iffieldequalstr` | `\ifboolexpr{ test{\iffieldequalstr{entrysubtype}{website}} }%` | T-ONL-001 | T-ONL-007 |
| B-bbx-258 | `\iffieldundef` | `\iffieldundef{duration}{}{\adddot\space\printfield{duration}}%` | T-ONL-011 | T-ONL-005 |
| B-bbx-259 | `\iffieldundef` | `\iffieldundef{series}{}{\adddot\space\mkbibparens{\printfield{series}}` | T-ONL-011 | T-ONL-005 |
| B-bbx-268 | `\iffieldequalstr` | `test{\iffieldequalstr{entrysubtype}{video}}` | T-ONL-007 | T-ONL-013 |
| B-bbx-270 | `\iffieldundef` | `not test{\iffieldundef{duration}}` | T-ONL-007, T-ONL-012 | T-ONL-008 |
| B-bbx-280 | `\iffieldundef` | `\iffieldundef{issuetitle}%` | T-ART-001 | T-ART-012 |
| B-bbx-285 | `\iffieldundef` | `\iffieldundef{issuetitlelabel}` | T-ART-013 | T-ART-012 |
| B-bbx-296 | `\iffieldundef` | `\iffieldundef{volume}{}{%` | T-ONL-017 | T-ONL-016 |
| B-bbx-299 | `\iffieldundef` | `\iffieldundef{number}{}{%` | T-ONL-017 | T-ONL-016 |
| B-bbx-302 | `\iffieldundef` | `\iffieldundef{pages}{}{%` | T-ONL-017 | T-ONL-016 |
| B-bbx-310 | `\iffieldequalstr` | `\ifboolexpr{ test{\iffieldequalstr{entrysubtype}{website}} }%` | T-ONL-001 | T-ONL-005, T-ONL-007, T-ONL-014 |
| B-bbx-312 | `\iffieldequalstr` | `{\ifboolexpr{ test{\iffieldequalstr{entrysubtype}{podcast}} }%` | T-ONL-005 | T-ONL-007, T-ONL-014 |
| B-bbx-325 | `\ifnameundef` | `\ifnameundef{translator}{}{%` | T-LIV-001 | T-LIV-002 |
| B-bbx-336 | `\iffieldundef` | `\iffieldundef{origyear}` | T-LIV-001 | T-LIV-002 |
| B-bbx-339 | `\iffieldundef` | `\iffieldundef{note}{}{\adddot\space\printfield{note}}%` | T-LIV-001 | T-LIV-003 |
| B-bbx-343 | `\iffieldundef` | `\iffieldundef{series}` | T-LIV-001 | T-LIV-002, T-LIV-006, T-LIV-007 |
| B-bbx-346 | `\iffieldundef` | `\iffieldundef{number}{}{\addcomma\space\printfield{number}}}}}%` | T-LIV-007 | T-LIV-002, T-LIV-006 |
| B-bbx-347 | `\iffieldundef` | `\iffieldundef{url}{}{\newunit\newblock\printonlineaccess}%` | T-LIV-001 | T-LIV-003 |
| B-bbx-361 | `\iffieldundef` | `\iffieldundef{editortype}{}{\addspace\mkbibparens{\printfield{editorty` | T-CHA-005, T-CHA-007 | T-CHA-001 |
| B-bbx-372 | `\iffieldpages` | `\iffieldpages{pages}` | T-CHA-001 | T-CHA-005 |
| B-bbx-376 | `\iffieldundef` | `\iffieldundef{series}` | T-CHA-001 | T-CHA-002 |
| B-bbx-379 | `\iffieldundef` | `\iffieldundef{number}{}{\addcomma\space\printfield{number}}}}%` | T-CHA-002 | T-CHA-003 |
| B-bbx-380 | `\iffieldundef` | `\iffieldundef{url}{}{\adddot\space\printonlineaccess}%` | T-CHA-001 | T-CHA-004 |
| B-bbx-389 | `\ifnameundef` | `\ifnameundef{author}` | T-ART-008 | T-ART-001 |
| B-bbx-390 | `\iffieldundef` | `{\iffieldundef{shortinstitution}` | T-ART-008 | T-ART-009 |
| B-bbx-391 | `\iflistundef` | `{\iflistundef{institution}{}{\printlist{institution}}}` | T-ART-010 | T-ART-008 |
| B-bbx-400 | `\iffieldundef` | `\iffieldundef{monthtext}{\printfield{month}\addspace\printfield{year}}` | T-ART-003, T-ART-005 | T-ART-001 |
| B-bbx-402 | `\iffieldundef` | `\iffieldundef{volume}{}{\printtext{vol.\addnbspace}\printfield{volume}` | T-ART-002, T-ART-007, T-ART-014 | T-ART-001 |
| B-bbx-403 | `\iffieldundef` | `\iffieldundef{number}{}{\printtext{n\textsuperscript{o}\addnbspace\pri` | T-ART-007, T-ART-014 | T-ART-001 |
| B-bbx-404 | `\iffieldundef` | `\iffieldundef{pages}` | T-ART-007, T-ART-014 | T-ART-001 |
| B-bbx-408 | `\iffieldpages` | `\iffieldpages{pages}` | T-ART-001, T-ART-005 | T-ART-006 |
| B-bbx-415 | `\ifnameundef` | `test {\ifnameundef{author}}` | T-ART-008 | T-ART-001 |
| B-bbx-417 | `\ifnameundef` | `test {\ifnameundef{editor}}` | T-ART-008 | T-ART-011 |
| B-bbx-419 | `\iffieldundef` | `not test {\iffieldundef{shortinstitution}}` | T-ART-008 | T-ART-009 |
| B-bbx-421 | `\iflistundef` | `not test {\iflistundef{institution}}` | T-ART-010 | T-ART-009 |
| B-bbx-425 | `\iffieldundef` | `\iffieldundef{url}{}{\adddot\space\printonlineaccess}%` | T-ART-001 | T-ART-004, T-ART-014 |
| B-bbx-436 | `\iffieldundef` | `\iffieldundef{type}` | T-THE-003 | T-THE-001, T-THE-005 |
| B-bbx-439a | `\iflistundef` | `\ifboolexpr{ not test{\iflistundef{location}} or not test{\iflistundef` | T-THE-003, T-THE-005 | T-THE-001, T-THE-004 |
| B-bbx-439b | `\iflistundef` | `\ifboolexpr{ not test{\iflistundef{location}} or not test{\iflistundef` | T-THE-005 | T-THE-001, T-THE-003 |
| B-bbx-442 | `\iflistundef` | `\iflistundef{location}{}{\printlist{location}}%` | T-THE-003 | T-THE-001 |
| B-bbx-443 | `\iflistundef` | `\iflistundef{institution}` | T-THE-004 | T-THE-001, T-THE-003 |
| B-bbx-445 | `\iflistundef` | `{\iflistundef{location}` | T-THE-003 | T-THE-001 |
| B-bbx-452 | `\iffieldundef` | `\iffieldundef{pages}` | T-THE-003 | T-THE-001 |
| B-bbx-455 | `\iffieldundef` | `\iffieldundef{url}` | T-THE-003 | T-THE-001 |
| B-bbx-465 | `\ifnameundef` | `\ifnameundef{director}` | T-FIL-001 | inatteignable : `director` n'existe pas dans le datamodel : Biber le supprime (05 § 2). Atteignable seulement si le datamodel est étendu |
| B-bbx-466 | `\ifnameundef` | `{\ifnameundef{author}{}{\printnames{author}\addcomma\space\printtext{r` | T-FIL-003 | T-FIL-001 |
| B-bbx-470 | `\iffieldundef` | `\iffieldundef{medium}{}{\space[\printfield{medium}]}%` | T-FIL-004 | T-FIL-001 |
| B-bbx-472 | `\iflistundef` | `\iflistundef{publisher}{}{\printlist{publisher}\setunit{\addcomma\spac` | T-FIL-002 | T-FIL-001 |
| B-bbx-474 | `\iffieldundef` | `\iffieldundef{year}{}{\adddot}%` | T-FIL-004 | T-FIL-001 |
| B-bbx-475 | `\iffieldundef` | `\iffieldundef{extent}{}{\space\printfield{extent}}%` | T-FIL-004 | T-FIL-001 |
| B-bbx-486 | `\iffieldundef` | `\iffieldundef{journaltitle}{%` | T-ONL-001 | T-ONL-016 |
| B-bbx-499 | `\ifnameundef` | `\ifnameundef{author}` | T-RAP-001 | T-RAP-003 |
| B-bbx-500 | `\iffieldundef` | `{\iffieldundef{shortinstitution}` | T-RAP-005, T-RAP-009 | T-RAP-001 |
| B-bbx-507 | `\iffieldundef` | `\iffieldundef{type}` | T-RAP-001 | T-RAP-006 |
| B-bbx-508 | `\iffieldundef` | `{\iffieldundef{number}` | T-RAP-009 | T-RAP-001 |
| B-bbx-512 | `\iffieldundef` | `\iffieldundef{number}{}{\addspace\bibstring{number}\addnbspace\printfi` | T-RAP-008 | T-RAP-006 |
| B-bbx-514 | `\iffieldundef` | `\iffieldundef{organization}` | T-RAP-001, T-RAP-007 | inatteignable : `organization` est une liste : `\iffieldundef` est toujours vrai |
| B-bbx-517 | `\ifnameundef` | `test {\ifnameundef{author}}` | T-RAP-001 | T-RAP-003 |
| B-bbx-519 | `\iffieldundef` | `test {\iffieldundef{shortinstitution}}` | T-RAP-005 | T-RAP-001 |
| B-bbx-527 | `\iffieldundef` | `\iffieldundef{series}{}{\addspace\mkbibparens{\printfield{series}}}%` | T-RAP-003 | T-RAP-001 |
| B-bbx-531 | `\iffieldundef` | `\iffieldundef{pagetotal}` | T-RAP-003 | T-RAP-001 |
| B-bbx-534 | `\iffieldundef` | `\iffieldundef{url}{}{\newunit\newblock\printonlineaccess}%` | T-RAP-001 | T-RAP-003 |
| B-cbx-16 | `\iffieldequalstr` | `\ifboolexpr{ test{\iffieldequalstr{entrysubtype}{website}} }` | T-ONL-020 | T-ONL-020 |
| B-cbx-20 | `\iffieldequalstr` | `\ifboolexpr{ test{\iffieldequalstr{entrysubtype}{website}} }` | T-ONL-020 | T-ONL-020 |
| B-cbx-30 | `\iffieldundef` | `\iffieldundef{postnote}` | T-LIV-001, T-CMD-006 | T-LIV-004, T-CMD-006 |
| B-cbx-42 | `\iffieldundef` | `\iffieldundef{postnote}` | T-CMD-007 | T-CMD-007 |
| B-cbx-54 | `\iffieldundef` | `\iffieldundef{postnote}` | T-CMD-015 | T-LIV-004, T-CMD-015 |
| B-cbx-58 | `\ifentrytype` | `test {\ifentrytype{report}}` | T-RAP-011 | T-LIV-004 |
| B-cbx-59 | `\iffieldundef` | `and not test {\iffieldundef{pagetotal}}` | T-RAP-011 | T-RAP-011 |
| B-cbx-67 | `\iftoggle` | `\iftoggle{cbx:loccit}` | T-LOC-004, T-LOC-011 | T-LOC-003 |
| B-cbx-74 | `\ifentrytype` | `test{\ifentrytype{incollection}}` | T-LOC-014 | T-LOC-011 |
| B-cbx-75 | `\ifentrytype` | `or test{\ifentrytype{article}}` | T-LOC-012 | T-LOC-011 |
| B-cbx-76 | `\ifentrytype` | `or test{\ifentrytype{thesis}}` | T-LOC-014 | T-LOC-011 |
| B-cbx-77 | `\ifentrytype` | `or test{\ifentrytype{online}}` | T-LOC-014 | T-LOC-011 |
| B-cbx-80 | `\iffieldundef` | `\iffieldundef{labeltitle}` | T-LOC-013 | T-LOC-012 |
| B-cbx-97 | `\iffieldundef` | `\iffieldundef{postnote}` | T-CMD-001 | T-CMD-001 |
| B-cbx-108 | `\iffieldundef` | `\iffieldundef{postnote}` | T-CMD-002 | T-CMD-002 |
| B-cbx-119 | `\iffieldundef` | `\iffieldundef{postnote}` | T-CMD-003 | T-CMD-003 |
| B-cbx-130 | `\iffieldundef` | `\iffieldundef{postnote}` | T-CMD-004 | T-CMD-004 |
| B-cbx-138 | `\iffootnote` | `\DeclareCiteCommand{\smartcite}[\iffootnote\mkbibparens\mkbibfootnote]` | T-CMD-005 | T-CMD-005 |
| B-cbx-141 | `\iffieldundef` | `\iffieldundef{postnote}` | T-CMD-005 | T-CMD-005 |
| B-cbx-151a | `\iffieldundef` | `\ifboolexpr{ test{\iffieldundef{shorttitle}} and test{\iffieldundef{la` | T-LOC-010, T-LOC-017 | T-LOC-016 |
| B-cbx-151b | `\iffieldundef` | `\ifboolexpr{ test{\iffieldundef{shorttitle}} and test{\iffieldundef{la` | T-LOC-017 | T-LOC-010 |
| B-cbx-155 | `\iffieldundef` | `\iffieldundef{shorttitle}` | T-LOC-010 | T-LOC-016 |
| B-cbx-166a | `\iffieldundef` | `\ifboolexpr{ test{\iffieldundef{shortinstitution}} and test{\iflistund` | T-LOC-028 | T-LOC-027 |
| B-cbx-166b | `\iflistundef` | `\ifboolexpr{ test{\iffieldundef{shortinstitution}} and test{\iflistund` | T-LOC-028 | T-LOC-028 |
| B-cbx-168 | `\ifnameundef` | `\ifnameundef{author}` | T-LOC-028 | inatteignable : `cite:report:prefix` n'est appelée que sans `labelname`, donc sans `author` |
| B-cbx-169 | `\ifnameundef` | `{\ifnameundef{editor}` | T-LOC-028 | inatteignable : idem, sans `editor` |
| B-cbx-170 | `\iffieldundef` | `{\iffieldundef{organization}` | T-LOC-028 | inatteignable : idem (`organization`, liste) |
| B-cbx-176 | `\iffieldundef` | `\iffieldundef{shortinstitution}` | T-LOC-028 | T-LOC-027 |
| B-cbx-184a | `\iffieldundef` | `\ifboolexpr{ test{\iffieldundef{shorttitle}} and test{\iffieldundef{la` | T-LOC-027, T-LOC-030 | T-LOC-029 |
| B-cbx-184b | `\iffieldundef` | `\ifboolexpr{ test{\iffieldundef{shorttitle}} and test{\iffieldundef{la` | T-LOC-030 | T-LOC-027 |
| B-cbx-188 | `\iffieldundef` | `\iffieldundef{shorttitle}` | T-LOC-027 | T-LOC-029 |
| B-cbx-192 | `\ifloccit` | `\ifloccit` | T-LOC-027 | T-LOC-027 |
| B-cbx-198a | `\iffieldundef` | `\ifboolexpr{ test{\iffieldundef{shortinstitution}} and test{\iflistund` | T-LOC-031 | T-LOC-033 |
| B-cbx-198b | `\iflistundef` | `\ifboolexpr{ test{\iffieldundef{shortinstitution}} and test{\iflistund` | T-LOC-032 | T-LOC-031 |
| B-cbx-200 | `\iffieldundef` | `\iffieldundef{organization}` | T-LOC-032 | inatteignable : idem (`organization`, liste) |
| B-cbx-204 | `\iffieldundef` | `\iffieldundef{shortinstitution}` | T-LOC-031 | T-LOC-033 |
| B-cbx-212 | `\ifloccit` | `\ifloccit` | T-LOC-031 | T-LOC-031 |
| B-cbx-215a | `\iffieldundef` | `\ifboolexpr{ test{\iffieldundef{shorttitle}} and test{\iffieldundef{la` | T-LOC-031, T-LOC-034 | T-LOC-033 |
| B-cbx-215b | `\iffieldundef` | `\ifboolexpr{ test{\iffieldundef{shorttitle}} and test{\iffieldundef{la` | T-LOC-034 | T-LOC-031 |
| B-cbx-219 | `\iffieldundef` | `\iffieldundef{shorttitle}` | T-LOC-031 | T-LOC-033 |
| B-cbx-232a | `\ifloccit` | `\ifboolexpr{ test{\ifloccit} or test{\ifopcit} or test{\ifciteseen} }` | T-LOC-027 | T-LOC-027 |
| B-cbx-232b | `\ifopcit` | `\ifboolexpr{ test{\ifloccit} or test{\ifopcit} or test{\ifciteseen} }` | inatteignable : `\ifopcit` est toujours faux sans `namehash` (biblatex.sty:2994-3028) | T-LOC-027 |
| B-cbx-232c | `\ifciteseen` | `\ifboolexpr{ test{\ifloccit} or test{\ifopcit} or test{\ifciteseen} }` | T-LOC-027 | inatteignable : on n'atteint cette bibmacro que depuis la branche `\ifciteseen` vraie de `cite` (vt1:107) |
| B-cbx-238a | `\ifloccit` | `\ifboolexpr{ test{\ifloccit} or test{\ifopcit} or test{\ifciteseen} }` | T-LOC-031 | T-LOC-031 |
| B-cbx-238b | `\ifopcit` | `\ifboolexpr{ test{\ifloccit} or test{\ifopcit} or test{\ifciteseen} }` | inatteignable : idem | T-LOC-031 |
| B-cbx-238c | `\ifciteseen` | `\ifboolexpr{ test{\ifloccit} or test{\ifopcit} or test{\ifciteseen} }` | T-LOC-031 | inatteignable : idem |
| B-cbx-246 | `\ifentrytype` | `\ifboolexpr{ test{\ifentrytype{report}} }` | T-LOC-027 | T-LOC-031, T-LOC-035 |
| B-cbx-248 | `\ifentrytype` | `{\ifboolexpr{ test{\ifentrytype{online}} }` | T-LOC-031 | T-LOC-035 |
| B-cbx-253 | `\ifnameundef` | `\ifnameundef{labelname}` | T-LOC-027 | T-LOC-009, T-LOC-036 |
| B-def-5a | `\ifentrytype` | `\ifboolexpr{ test{\ifentrytype{article}} or test{\ifentrytype{incollec` | T-ART-001, T-LOC-018 | T-LOC-010, T-LOC-019 |
| B-def-5b | `\ifentrytype` | `\ifboolexpr{ test{\ifentrytype{article}} or test{\ifentrytype{incollec` | T-LOC-019 | T-LOC-010 |
| B-vt1-107 | `\ifciteseen` | `verbose-trad1.cbx (hérité)` | T-LOC-002 | T-LOC-001 |
| B-vt1-108 | `\iffieldundef{shorthand}` | `verbose-trad1.cbx (hérité)` | T-LOC-002 | T-LOC-041 |
| B-vt1-109 | `\ifciteibid` | `verbose-trad1.cbx (hérité)` | T-LOC-002 | T-LOC-009 |
| B-vt1-111a | `\ifciteidem` | `verbose-trad1.cbx (hérité)` | T-LOC-009, T-LOC-022, T-GNR-001, T-GNR-002, T-GNR-003, T-GNR-004, T-GNR-005, T-GNR-006, T-GNR-007, T-GNR-008, T-GNR-009 | T-LOC-010 |
| B-vt1-111b | `\boolean{cbx:noidem}` | `verbose-trad1.cbx (hérité)` | T-LOC-041 | T-LOC-009 |
| B-vt1-114 | `\ifnameundef{labelname}` | `verbose-trad1.cbx (hérité)` | T-LOC-027 | T-LOC-010 |
| B-vt1-117 | `\ifopcit` | `verbose-trad1.cbx (hérité)` | T-LOC-010 | T-LOC-036 |
| B-vt1-118 | `\ifloccit` | `verbose-trad1.cbx (hérité)` | T-LOC-011 | T-LOC-010 |
| B-vt1-160a | `\ifloccit (cite:ibid)` | `verbose-trad1.cbx (hérité)` | T-LOC-003, T-LOC-004 | T-LOC-002 |
| B-vt1-160b | `togl{cbx:ibidpage}` | `verbose-trad1.cbx (hérité)` | T-LOC-004 | T-LOC-003 |
| B-vt1-56 | `citepages=omit : citecount=citetotal ∧ \iffieldpages{postnote}` | `verbose-trad1.cbx (hérité)` | T-CMD-016 | T-CMD-016 |
| B-vt1-74 | `citepages=separate : condition composée l.74-86` | `verbose-trad1.cbx (hérité)` | T-CMD-016 | T-CMD-016 |

Bilan : 159 tests, 318 issues ; 304 couvertes par au moins un cas ; 14 déclarées inatteignables, avec justification.

### 4.3 Remarques sur la couverture

- **Inatteignables.** Les issues déclarées inatteignables révèlent du code mort ou des tests sans effet : `\printonlinepubdate`, les branches `organization` et les préfixes `author`/`editor` de `cite:report:prefix`. Elles sont reportées dans `12-points-ouverts.md`. La bibmacro `cite:report:title` (`cbx:226-228`) est elle-même inatteignable, puisque `cbx:232` est toujours vrai.
- **Branches visuellement indiscernables.** `B-bbx-372` (« p. » pour `page` comme pour `pages`) : les deux issues produisent le même texte. Seule une instrumentation (`09` § 1.5) les distingue.
- **Issues couvertes seulement par des cas `[déduit]`** : elles doivent être confirmées par le testeur (par exemple B-bbx-116V, B-bbx-175V, B-bbx-178V, B-cbx-80V, B-cbx-151aV/151bV).

## Sources consultées

- Liste des branches : extraction par expression régulière (`\if…`, `\int_compare:nNnTF`, `\cs_if_exist:NTF`, hors `\ifboolexpr`) sur `style/sciencespo.bbx`, `style/sciencespo.cbx` et `style/sciencespo-common.def`, soit 147 tests. S'y ajoutent les 12 tests de `/usr/share/texlive/texmf-dist/tex/latex/biblatex/cbx/verbose-trad1.cbx:56-60, 74-86, 107-121, 160`.
- Règles : `10-matrice-conformite.md` (identifiants extraits automatiquement).
- Observations : essais de `08` § 6 (`loc`, `loc2`, `bib`, `opt_*`, `noc`, `lnk`, `min1e`).
- La cohérence entre identifiants de cas, de branches et de règles a été vérifiée par un script jetable, non livré.
