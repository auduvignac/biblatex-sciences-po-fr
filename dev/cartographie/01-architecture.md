# 01 — Architecture et héritage

**Résumé.**
- Le style `sciencespo` est une surcouche de quatre fichiers (`style/`). Il s'appuie sur trois styles biblatex 3.17 : `authoryear.bbx`, qui hérite lui-même de `standard.bbx`, et `verbose-trad1.cbx`.
- Le module de langue `french.lbx` fournit les chaînes (*idem*, *eadem*…) et les petites capitales des noms de famille.
- `sciencespo-common.def` est chargé **deux fois** : une fois par le `.bbx`, une fois par le `.cbx`. Cela n'a pas d'effet de bord, car il ne contient que des `\provide…` et des déclarations idempotentes.
- `biblatex-dm.cfg` est chargé automatiquement, avant tout style, dès qu'il est trouvé dans le chemin TeX.
- La règle de lecture : tout ce qui n'est pas redéfini dans `style/` vient de l'héritage. C'est le cas des bibmacros `cite`, `cite:ibid`, `cite:idem` et `cite:save`, des types sans driver propre et des chaînes non surchargées.

Niveaux de preuve : `[code]` = lu dans le code ; `[observé]` = constaté sur une compilation exploratoire (voir `08-build-et-outillage.md` § 6) ; `[déduit]` = raisonnement.

## 1. Fichiers et versions

| Rôle | Fichier | Version / lignes |
|---|---|---|
| Style bibliographique | `style/sciencespo.bbx` | `\ProvidesFile` 2025/12/13, 538 l. `[code]` |
| Style de citation | `style/sciencespo.cbx` | `\ProvidesFile` **2024**/12/13, 257 l. `[code]` |
| Définitions communes | `style/sciencespo-common.def` | 2025/12/13, 23 l. `[code]` |
| Datamodel | `style/biblatex-dm.cfg` | 28 l., sans `\ProvidesFile` `[code]` |
| biblatex | `/usr/share/texlive/texmf-dist/tex/latex/biblatex/biblatex.sty` | 3.17 (2022/02/02), l. 15-16 ; 16 101 l. `[code]` |
| Définitions génériques | `/usr/share/texlive/texmf-dist/tex/latex/biblatex/biblatex.def` | 3 121 l. `[code]` |
| Datamodel par défaut | `/usr/share/texlive/texmf-dist/tex/latex/biblatex/blx-dm.def` | 1 605 l. `[code]` |
| Bbx parent | `/usr/share/texlive/texmf-dist/tex/latex/biblatex/bbx/authoryear.bbx` | 3.17, 293 l. `[code]` |
| Bbx grand-parent | `/usr/share/texlive/texmf-dist/tex/latex/biblatex/bbx/standard.bbx` | 3.17, 1 000 l. `[code]` |
| Cbx parent | `/usr/share/texlive/texmf-dist/tex/latex/biblatex/cbx/verbose-trad1.cbx` | 3.17, 294 l. `[code]` |
| Langue | `/usr/share/texlive/texmf-dist/tex/latex/biblatex/lbx/french.lbx` | 3.17, 670 l. `[code]` |
| Backend | Biber | 2.17 `[observé]` |

## 2. Ordre de chargement réel

Ordre relevé dans le `.log` du document minimal `min1.tex` (§ 6 de `08`) `[observé]` :

1. `blx-dm.def`, le datamodel par défaut ;
2. `style/biblatex-dm.cfg`, chargé par `biblatex.sty:6892` (`\blx@inputonce{biblatex-dm.cfg}…`), **quel que soit le style** ;
3. `biblatex.def`, avec les formats, les commandes de citation génériques, `\fullcite`, `\citeauthor`… ;
4. `style/sciencespo.bbx` :
   - l. 4 → `authoryear.bbx`, qui charge `standard.bbx` (`authoryear.bbx:4`) ;
   - l. 5 → `sciencespo-common.def` (**1ᵉʳ chargement**) ;
5. `style/sciencespo.cbx` :
   - l. 4 → `verbose-trad1.cbx` ;
   - l. 5 → `sciencespo-common.def` (**2ᵉ chargement**) ;
6. `biblatex.cfg` ;
7. `french.lbx` (langue du document : `babel` `french`). Les `\DefineBibliographyStrings{french}` du `.def` s'appliquent **après** le `.lbx`, si bien que les surcharges l'emportent.

Le double chargement est sans effet de bord `[code]` :
- `\providecommand` (`.def:4`) et `\providebool` (`.def:10`) ne redéfinissent rien ;
- `\NewBibliographyString` (`.def:13-14`) et `\DefineBibliographyStrings` (`.def:15-23`) sont réexécutés à l'identique ;
- aucune erreur n'apparaît dans les journaux `[observé]`.

## 3. Diagramme des dépendances

```mermaid
flowchart TD
  subgraph doc[Document]
    M["main.tex ou document de test<br/>biblatex chargé avec style=sciencespo"]
  end
  subgraph repo[style/ du dépôt]
    BBX[sciencespo.bbx]
    CBX[sciencespo.cbx]
    DEF[sciencespo-common.def]
    CFG[biblatex-dm.cfg]
  end
  subgraph tl[TeX Live 2022 — biblatex 3.17]
    STY[biblatex.sty]
    BDEF[biblatex.def]
    DM[blx-dm.def]
    AY[authoryear.bbx]
    STD[standard.bbx]
    VT1[verbose-trad1.cbx]
    LBX[french.lbx]
  end
  BIBER[("Biber 2.17<br/>.bcf → .bbl")]
  M --> STY
  STY --> DM
  STY -->|l. 6892, automatique| CFG
  STY --> BDEF
  STY --> BBX
  STY --> CBX
  STY --> LBX
  BBX -->|l. 4| AY --> STD
  BBX -->|l. 5| DEF
  CBX -->|l. 4| VT1
  CBX -->|l. 5 second chargement| DEF
  CFG -.datamodel écrit dans le .bcf.-> BIBER
  BIBER -.bbl.-> STY
```

## 4. Hérité, redéfini ou ajouté — par comportement

Légende : **H** = hérité sans modification ; **R** = redéfini par le style ; **A** = ajouté par le style. Les deux côtés sont cités quand ils existent. Toutes les lignes de ce tableau sont `[code]`.

### 4.1 Bibliographie (`.bbx`)

| Comportement | Statut | Côté style | Côté hérité |
|---|---|---|---|
| Style de base auteur-année (`sorting=nyt`, `pagetracker`, `labeldateparts`, `mergedate`) | H | `sciencespo.bbx:4` | `authoryear.bbx:147` |
| Gabarit de tri `nyt` | R | `sciencespo.bbx:9-33` | défini dans `biblatex.def` (gabarit `nyt` par défaut) |
| `maxnames`/`minnames` = 3 dans `\AtBeginDocument` | A, mais **inopérant** `[observé]` | `sciencespo.bbx:36-39` | écrasé à chaque entrée par `biblatex.sty:7463-7467` (`\c@maxnames\blx@maxcitenames`…) |
| Délimiteurs de noms `multinamedelim`, `finalnamedelim`, `andothersdelim` | R | `sciencespo.bbx:42-44` | `biblatex.def` (délimiteurs par défaut) |
| Format de nom `labelname` (Nom, Prénom pour tous les noms) | R | `sciencespo.bbx:48-56` | `biblatex.def` |
| Alias `author`, `editor` → `labelname` | R | `sciencespo.bbx:57-58` | `authoryear.bbx:152-153` (→ `sortname`) |
| Alias `translator` | H (→ `sortname`) | — | `authoryear.bbx:154` |
| Alias `director` → `labelname` | A (sans effet : champ absent du datamodel, voir `05`) | `sciencespo.bbx:59` | — |
| Bibmacro `name:andothers` | R | `sciencespo.bbx:62-69` | `biblatex.def` |
| Format `title` générique | R | `sciencespo.bbx:72` | `biblatex.def:579` |
| Formats `title` par type (`article`, `inbook`, `incollection`, `inproceedings`, `patent`, `thesis`, `unpublished`) | H, sauf `[thesis]` (R) | `sciencespo.bbx:73` (`[thesis]`) | `biblatex.def:580-582` (guillemets) |
| Formats `journaltitle`, `booktitle[incollection]`, `issuetitle[article]`, `edition`, `pages[…]`, `pagetotal[report]`, `url[…]`… | R/A | `sciencespo.bbx:74-109, 128` | `biblatex.def:561-591` |
| Petites capitales du nom de famille (`\mkbibnamefamily`) | H (langue) | — | `french.lbx:57-63` (`\textsc{\textnohyphenation{#1}}`) |
| Drivers `book`, `incollection`, `article`, `thesis`, `movie`, `online`, `report` | R | `sciencespo.bbx:318, 352, 385, 430, 462, 480, 495` | `standard.bbx:66, 248, 28, 658, —, 469, 617` (`movie` n'existe pas dans `standard.bbx` : sans le style, il retomberait sur `misc` via l'alias `*` de `standard.bbx:752`) |
| Drivers des autres types (`misc`, `inbook`, `collection`, `proceedings`, `inproceedings`, `manual`, `patent`, `unpublished`, `booklet`, `periodical`, `dataset`…) | H | — | `standard.bbx:114-728` ; alias `standard.bbx:740-752` |
| Commandes `\printonline…`, `\printarticleissuetitle`, `\scpoformatduration` | A | `sciencespo.bbx:111-315` | — |

### 4.2 Citations (`.cbx`)

| Comportement | Statut | Côté style | Côté hérité |
|---|---|---|---|
| Options `citetracker=context`, `ibidtracker=constrict`, `idemtracker=constrict`, `opcittracker=context`, `loccittracker=context`, `autocite=footnote`, `citepages=permit` | H | — | `verbose-trad1.cbx:95-97` |
| Options de style `ibidpage`, `strict`, `citepages` | H | — | `verbose-trad1.cbx:20-33` |
| `\mkibid` → italique | R | `sciencespo.cbx:8` | `verbose-trad1.cbx:12` (`\providecommand`, identité) |
| Formats `cbx:opcitlabel`, `citetitle` (générique, `[online]`, `[thesis]`) | A/R | `sciencespo.cbx:11-24` | `biblatex.def:459-465` (`citetitle`) |
| `\fullcite`, `\footfullcite` | R | `sciencespo.cbx:27-49` | `biblatex.def:2156-2171` |
| `\cite`, `\parencite`, `\footcite`, `\footcitetext`, `\smartcite` | R (ajout du booléen `scpo@fullcitepostnote`) | `sciencespo.cbx:94-147` | `verbose-trad1.cbx:173-206` |
| `\textcite`, `\textcites` | H | — | `verbose-trad1.cbx:247-292` |
| `\citeauthor`, `\citetitle`, `\citeyear`, `\citedate` (trackers désactivés) | H | — | `biblatex.def:2172-2240` |
| `\cites`, `\parencites`, `\footcites`, `\footcitetexts`, `\smartcites`, `\supercites` | H (s'appuient sur les commandes redéfinies) | — | `biblatex.def:2323-2332` |
| `\autocite` → `\smartcite` | H | — | `biblatex.def:2344` |
| `\supercite` (non fourni par le style : avertissement, puis repli sur `\cite`) | H | — | `biblatex.sty:12476` |
| Bibmacro `cite` (aiguillage des locutions) | H | — | `verbose-trad1.cbx:103-125` |
| `cite:save`, `cite:full`, `cite:name`, `cite:idem`, `cite:ibid`, `cite:shorthand` | H | — | `verbose-trad1.cbx:99-101, 127-141, 156-166` |
| `cite:title` | R | `sciencespo.cbx:252-255` | `verbose-trad1.cbx:143-145` |
| `cite:opcit` | R | `sciencespo.cbx:150-161` | `verbose-trad1.cbx:147-148` |
| `cite:loccit` | R | `sciencespo.cbx:72-91` | `verbose-trad1.cbx:150-154` |
| `cite:postnote:ibidpage` | R | `sciencespo.cbx:66-69` | `verbose-trad1.cbx:168-171` |
| `scpo:postnote`, `cite:report:*`, `cite:online:*`, `cite:title:nolabelname*` | A | `sciencespo.cbx:53-63, 164-250` | — |
| Trackers (mise à jour, réinitialisation, tests `\ifciteibid`…) | H | — | `biblatex.sty:2895-3092` (tests), `11319-11760` (mises à jour), `2277-2287` (`\citereset`), `1078-1089` (`refsection`), `11049-11054` (`\mancite`) |

### 4.3 Chaînes de localisation

| Chaîne | Statut | Style | Hérité |
|---|---|---|---|
| `ibidem`, `opcit`, `loccit` (capitalisées, forme unique) | R (français seulement) | `sciencespo-common.def:16-18` | `french.lbx:450-452` (minuscules) |
| `bytranslator`, `url` | R (français seulement) | `.def:21-22` | `french.lbx:288`, `french.lbx:430` |
| `report`, `director` | A (français seulement) | `.def:13-14, 19-20` | — |
| `idem`, `idemsm` … `idempp` | H | — | `french.lbx:442-449` |
| `and`, `andothers`, `page`, `pages`, `in`, `number`, mois | H | — | `french.lbx:364-365, 391-392, 415, 418, 461-472` |

## 5. Ce que le testeur doit retenir

- La logique des locutions est **entièrement héritée** pour l'aiguillage (`verbose-trad1.cbx:103-125`) et les trackers (`biblatex.sty`). Le style n'agit que sur la **forme** : la casse et l'italique des chaînes, les titres courts avant *Op. cit.*, les variantes `report`/`online` et la postnote. Voir `04-locutions-latines.md`.
- Tout type sans driver du style suit le rendu **auteur-année standard** : l'année vient entre parenthèses après le nom, et « In : » remplace « in ». Voir `02` § 9.
- Les surcharges de chaînes sont limitées au français. Mais `autolang=other` ne bascule la langue que dans la citation complète (`\usedriver`) : les formes abrégées restent en français `[observé]`. Voir `04` § 7.

## Sources consultées

- `style/sciencespo.bbx:1-538`, `style/sciencespo.cbx:1-257`, `style/sciencespo-common.def:1-23`, `style/biblatex-dm.cfg:1-28`.
- `/usr/share/texlive/texmf-dist/tex/latex/biblatex/biblatex.sty`, l. 15-16, 1078-1089, 1596-1660, 2277-2287, 2895-3092, 3998, 4108-4109, 4555-4580, 6880-6892, 7450-7470, 11040-11054, 11319-11760, 11844-11849, 12476.
- `/usr/share/texlive/texmf-dist/tex/latex/biblatex/biblatex.def`, l. 97-136, 175, 451-465, 482, 561-591, 953-1004, 2150-2240, 2323-2345.
- `/usr/share/texlive/texmf-dist/tex/latex/biblatex/bbx/authoryear.bbx`, l. 1-10, 147-154 ; `/usr/share/texlive/texmf-dist/tex/latex/biblatex/bbx/standard.bbx`, l. 21-23, 28-752.
- `/usr/share/texlive/texmf-dist/tex/latex/biblatex/cbx/verbose-trad1.cbx`, l. 1-294 ; `/usr/share/texlive/texmf-dist/tex/latex/biblatex/lbx/french.lbx`, l. 6-107, 288, 364-472.
- Commande : `grep -o "(…sciencespo…|biblatex-dm.cfg|…)" min1.log`, pour l'ordre de chargement.
