# 03 — Commandes de citation (`style/sciencespo.cbx` et héritage)

**Résumé.**
- Le style redéfinit 7 commandes : `\cite`, `\parencite`, `\footcite`, `\footcitetext`, `\smartcite`, `\fullcite` et `\footfullcite`. Les cinq premières sont copiées de `verbose-trad1`, avec un précode de boucle qui positionne le booléen `scpo@fullcitepostnote`.
- La position (première citation, *Ibid.*, *Idem*, *Op. cit.*, *Loc. cit.*) est décidée par la bibmacro `cite` héritée (voir `04`). Le style n'intervient que sur la **postnote** (`scpo:postnote`) et sur le **titre** (`cite:title` → `cite:title:nolabelname` → variantes `report`/`online`).
- **Toutes** les commandes définies par `\DeclareCiteCommand` mettent à jour les trackers, y compris `\fullcite` et `\footfullcite`. Seules les commandes passées par la bibmacro `cite` enregistrent l'ancre de lien (`cite:save`).

Notation : `cbx:N` = `style/sciencespo.cbx` ; `vt1:N` = `/usr/share/texlive/texmf-dist/tex/latex/biblatex/cbx/verbose-trad1.cbx` ; `bdef:N` = `/usr/share/texlive/texmf-dist/tex/latex/biblatex/biblatex.def` ; `bsty:N` = `/usr/share/texlive/texmf-dist/tex/latex/biblatex/biblatex.sty`.

## 1. Mécanique commune de `\DeclareCiteCommand`

Chaque clé passe par `\blx@citeprint` (`bsty:11319-11360`) `[code]`. Dans l'ordre :
1. `\blx@pagetracker` ;
2. le hook `\AtEveryCitekey` ;
3. `\blx@beglangcite` ;
4. le **code de boucle** ;
5. puis `\blx@citetracker`, `\blx@ibidtracker`, `\blx@idemtracker`, `\blx@opcittracker` et `\blx@loccittracker` ;
6. le **postcode** à la dernière clé.

Conséquence : **les trackers sont mis à jour après chaque clé, par toute commande déclarée avec `\DeclareCiteCommand`**. Seules les commandes qui posent `\boolfalse{citetracker}` dans leur précode y échappent (`\citeauthor`, `\citetitle`, `\citeyear`, `\citedate` : `bdef:2172-2240` ; le prélude de `\textcite` : `vt1:213-218`). `[code]`

## 2. Commandes redéfinies

Précode commun : `\usebibmacro{prenote}`. Délimiteur commun : `\multicitedelim` = `\addsemicolon\space` (`bdef:97`).

| Commande | Ligne | Wrapper | Boucle | Postcode | Contexte |
|---|---|---|---|---|---|
| `\cite` | `cbx:94-103` | aucun | booléen `scpo@fullcitepostnote` + `\finentrypunct` (99-100 ; le second est inopérant, voir `02` § 0) → `citeindex` → **`cite`** | `cite:postnote` → `cite:postnote:ibidpage` (R) → `scpo:postnote` ; `\boolfalse{scpo@fullcitepostnote}` | texte, ou note si on l'appelle dans `\footnote` |
| `\parencite` | `cbx:105-114` | `\mkbibparens` | idem | idem | texte, entre parenthèses |
| `\footcite` | `cbx:116-125` | `\mkbibfootnote` | idem | idem | note : majuscule initiale et point final par `\bibfootnotewrapper` |
| `\footcitetext` | `cbx:127-136` | `\mkbibfootnotetext` | idem | idem | note (texte seul, appel par `\footnotemark`) |
| `\smartcite` | `cbx:138-147` | `\iffootnote\mkbibparens\mkbibfootnote` | idem | idem | note si on l'appelle dans le texte ; parenthèses si on l'appelle dans une note |
| `\fullcite` | `cbx:27-37` | aucun | booléen + `\finentrypunct` → `\usedriver{\DeclareNameAlias{sortname}{default}}{entrytype}` | **`scpo:postnote`** (direct, sans `cite:postnote`) ; `\boolfalse{…}` | texte |
| `\footfullcite` | `cbx:39-49` | `\mkbibfootnote` | idem | idem | note |

`cite:postnote` est fixé par l'option `citepages` au chargement : `permit` (défaut, `vt1:39-43`) → `cite:postnote:ibidpage`. Les valeurs `suppress`, `omit` et `separate` (`vt1:45-93`) redéfinissent aussi `cite:full:citepages`. Voir § 6.

### Différences avec l'héritage

| Point | `verbose-trad1` | `sciencespo` | Preuve |
|---|---|---|---|
| Boucle | `citeindex`, `cite` (`vt1:175-176`) | ajoute le booléen et `\finentrypunct` avant | `[code]` |
| Postcode | `cite:postnote` | idem, puis remise à faux du booléen | `[code]` |
| `\fullcite` | `bdef:2156-2163` : `\usedriver` + `postnote` hérité | postnote via `scpo:postnote`, booléen | `[code]` |

## 3. Commandes héritées utilisables

| Commande | Définition | Wrapper / comportement | Trackers | Observé (`loc` S26, `loc2`) |
|---|---|---|---|---|
| `\autocite` | `bdef:2344` : `autocite=footnote` (`vt1:97`) → `\smartcite` | note | oui | « c107 » → note complète, puis « *Ibid.* » |
| `\autocites`, `\smartcites` | `bdef:2328` | idem | oui | `[déduit]` |
| `\cites`, `\parencites`, `\footcites`, `\footcitetexts` | `bdef:2323-2326` | chaque sous-citation passe par la commande redéfinie ; délimiteur `\multicitedelim` | oui ; un sous-élément est vu comme une citation **non isolée** : `ibidtracker=constrict` réinitialise *Ibid.* (`bsty:11508-11512`) | `\footcites[45]{A}[12]{B}` → « Dupont, Jean, *Premier livre*, *Op. cit.*, p. 45 ; Fitoussi…, *Op. cit.*, p. 12. » ; `\cites{dupont1}{dupont2}` dans le texte → « idem, *Premier livre* ; Dupont, Jean. *Second livre*… » |
| `\textcite` | `vt1:247-270` | imprime `labelname` dans le texte, puis délègue à `\footcite` | le prélude désactive les trackers ; le `\footcite` délégué les met à jour | « a Dupont, Jean.⁶⁷ » ; note 67 complète ; `\footcite` suivant → « *Ibid.* » |
| `\textcites` | `vt1:284-292` | idem | idem | `[déduit]` |
| `\supercite`, `\supercites` | `bsty:12476` : avertissement « not provided by this style », repli sur `\cite` | — | — | `[code]` |
| `\citeauthor` | `bdef:2172` | `\printnames{labelname}` | **non** (`\boolfalse{citetracker}`) | « Vernant, Jean-Pierre. » |
| `\citetitle` | `bdef:2194` | `\printfield[citetitle]{labeltitle}` : guillemets pour `article` et `incollection` (formats hérités `bdef:460-462`), italique sinon (`cbx:13`) | non | « *Entre mythe et politique* » ; « « Les 50 ans de la RFSP… » » |
| `\citeyear`, `\citedate` | `bdef:2216-2240` | `year` / date | non | « 2000 » |
| `\nocite` | — | aucune sortie | **non** : ne met à jour aucun tracker et n'interrompt pas une chaîne *Ibid.* | `[observé]` `noc.tex` : `\nocite{A}` puis `\footcite{A}` → citation complète ; `\cite{B}\nocite{B}\cite{B}` → « … puis *Ibid.* » |
| `\mancite` | `bsty:11049-11054` | réinitialise les trackers *ibid*, *idem*, *op. cit.* et *loc. cit.* | — | « *Voir Dupont*.\mancite » puis `\footcite{A}` → « Dupont, Jean, *Premier livre*. » (ni *Ibid.* ni *Op. cit.*) |

## 4. Bibmacros appelées et chaîne de dispatch

### 4.1 Graphe d'appel

```mermaid
flowchart TD
  CMD["cite, footcite, parencite, smartcite, footcitetext"] --> CITE[cite — vt1:103]
  CITE -->|1re citation| FULL[cite:full — vt1:127 → \usedriver]
  CITE -->|shorthand| SH[cite:shorthand — vt1:164]
  CITE -->|ibid| IBID[cite:ibid — vt1:156]
  CITE -->|idem| IDEM[cite:idem — vt1:139] --> TITLE
  CITE -->|labelname indéfini| TITLE[cite:title — R cbx:252]
  CITE -->|labelname défini| NAME[cite:name — vt1:135]
  NAME -->|opcit ∧ loccit| LOC[cite:loccit — R cbx:72]
  NAME -->|opcit ∧ ¬loccit| OPC[cite:opcit — R cbx:150]
  NAME -->|¬opcit| TITLE
  TITLE -->|labelname défini| T1["printfield citetitle labeltitle, avec lien"]
  TITLE -->|labelname indéfini| NL[cite:title:nolabelname — cbx:245]
  NL -->|report| NLR[cite:title:nolabelname:report — cbx:231]
  NL -->|online| NLO[cite:title:nolabelname:online — cbx:237]
  NL -->|autre type| T1
  NLR -->|loccit ∨ opcit ∨ citeseen| RO[cite:report:opcit — cbx:182]
  NLR -->|sinon| RT[cite:report:title — cbx:226]
  NLO -->|loccit ∨ opcit ∨ citeseen| OO[cite:online:opcit — cbx:210]
  NLO -->|sinon| OT["cite:online:prefix + titre"]
  RO --> RP[cite:report:prefix — cbx:164]
  RT --> RP
  RO -->|loccit| LOC
  OO --> OP[cite:online:prefix — cbx:197]
  OO -->|loccit| LOC
  CITE --> SAVE[cite:save — vt1:99]
  CMD --> PN[cite:postnote → cite:postnote:ibidpage R cbx:66 → scpo:postnote cbx:53]
```

### 4.2 Quand `cite:title:nolabelname` intervient-il ?

Il intervient quand l'entrée **n'a pas de `labelname`**, c'est-à-dire ni `author` ni `editor` (cas typiques : `report`/`online` institutionnels, ressources anonymes) **et** qu'elle a déjà été citée sans être *Ibid.* `[code]` `vt1:114-115`. Ce cas a trois conséquences :

1. **Le test `\ifopcit` de la bibmacro `cite` n'est jamais atteint** pour ces entrées, faute de `labelname` (`vt1:114`).
   - La variante `report`/`online` refait elle-même un test `\ifloccit ∨ \ifopcit ∨ \ifciteseen` (`cbx:232, 238`).
   - Comme `\ifciteseen` est vrai par construction à cet endroit, **elle imprime toujours *Op. cit.* ou *Loc. cit.*** `[déduit]`, ce que confirme `[observé]` `loc` S16, S17 :
     - « Insee, *Démographie…*, *Op. cit.* » ;
     - « Présidence de la République, « Entrez… », *Op. cit.* ».
2. Pour les autres types sans `labelname` (`article` institutionnel, `book` anonyme…), seul le titre court est imprimé, sans *Op. cit.* `[code]` `cbx:250`.
3. `\ifopcit` et `\ifloccit` sont **toujours faux** sans `namehash` (`bsty:2994-3028`). Dans `cite:report:opcit`/`cite:online:opcit`, la branche *Loc. cit.* ne peut donc venir que du tracker *loc. cit.* (clé par entrée, pas par nom).
   - `[observé]` : « Insee, *Démographie…*, *Loc. cit.* » (S16, note 40).

**Après `cite:idem`** : la bibmacro `cite` appelle `cite:idem` puis `cite:title` (`vt1:112-113`). Le titre suit donc la même dispatch.
- Une entrée sans `labelname` n'a pas de `fullhash` : *Idem* n'est **jamais** déclenché pour elle `[observé]` `loc2` « IDEM report », « IDEM online noauthor ».
- En pratique, après *Idem*, seule la branche `T1` (titre lié) est atteinte.

### 4.3 Préfixes institutionnels

| Bibmacro | Ordre de repli | Défaut |
|---|---|---|
| `cite:report:prefix` (`cbx:164-179`) | si `shortinstitution` ou `institution` : sigle, sinon institution ; sinon `author` → `editor` → `organization` | `\iffieldundef{organization}` (`cbx:170`) teste un **champ**, alors qu'`organization` est une **liste** : la branche n'est jamais vraie `[déduit]` ; `[observé]` `repnone`/`onlorg` : pas de préfixe. Les branches `author`/`editor` sont inatteignables, puisque la bibmacro ne sert que sans `labelname`. |
| `cite:online:prefix` (`cbx:197-207`) | `shortinstitution` > `institution` > `organization` | même défaut sur `organization` `[observé]` « *Ressource d'organisation*, *Op. cit.* » |

## 5. Prénote et postnote

| Élément | Code | Comportement | Preuve |
|---|---|---|---|
| `prenote` | `bdef` (bibmacro `prenote`) ; précode | texte libre suivi d'une espace ; la majuscule n'est pas forcée | `[observé]` « Voir Dupont, Jean. … » ; « Voir *Ibid.*, p. 45. » |
| `scpo:postnote` | `cbx:53-63` | si `report` **et** `pagetotal` : `\setunit{\addspace}` ; sinon `\setunit{\printdelim{postnotedelim}}` (« , », `bdef:110`) ; puis `\printfield{postnote}` (format `\mkpageprefix`, `bdef:482` : « p. 45 ») | `[observé]` « 134 p. p. 45 » (rapport) ; « *Ibid.* p. 12 » (*Ibid.* de rapport, **sans virgule**) |
| `cite:postnote:ibidpage` | `cbx:66-69` (R de `vt1:168-171`) | si le toggle `cbx:loccit` est vrai (positionné par `cite:loccit`, ou par `cite:ibid` avec `ibidpage`) : postnote supprimée ; sinon `scpo:postnote` | `[observé]` « Dupont, Jean, *Loc. cit.* » sans page |
| Point final de champ | — | après « 100 p. », la virgule disparaît et la chaîne prend une majuscule : « 100 p. P. 45 » | `[observé]` `loc` S03 |
| `\pno`, `\ppno`, plages | `bdef:482` (`\mknormrange`) | `\pno~45` → « P. 45 » (en tête après un point) ; `45-46`, `\ppno~45-46` et `45--46` → « p. 45-46 » | `[observé]` `loc2` PNO |
| Postnote non numérique | — | imprimée telle quelle : « chap. 2 », « ch » | `[observé]` |
| Postnote en multicitation | `\cites` | une postnote par sous-citation | `[observé]` |

## 6. Option `citepages` (première citation avec postnote)

| Valeur | Effet observé (`opt_cp*`) |
|---|---|
| `permit` (défaut) | « … 2001. 100 p. P. 45. » ; article : « …, pp. 5-17, p. 45. » |
| `suppress` | `pages` et `pagetotal` sont effacés de **toute** citation complète, avec ou sans postnote : « … 2001., p. 45. » (**ponctuation orpheline « ., »**) ; « … 1995. » |
| `omit` | effacés seulement si la postnote est une page : « … 2001., p. 45. » ; « …, nº 1-2, p. 45. » |
| `separate` | « … 100 p. Spéc. p. 45. » ; article : « …, spéc. p. 45. » |

## 7. Première citation et citations suivantes

Résumé (le détail est dans `04-locutions-latines.md`) :

| Situation | Sortie | Preuve |
|---|---|---|
| Première citation dans le contexte (texte ou note) | citation complète (driver), suivie de « (ci-après SIGLE) » s'il y a un `shorthand` | `[observé]` |
| Citations suivantes | *Ibid.* / *Idem* + titre / nom + titre / nom + [titre court,] *Op. cit.* / nom + *Loc. cit.* / sigle | `[observé]` |
| Texte puis note | trackers `context` : la note redonne la citation complète | `[observé]` `loc` S14 |

## 8. Trackers et `\fullcite`

| Commande | `citeseen` | ibid / idem / opcit / loccit | `cite:save` (ancre `cbx@lastcite@clé`, `cbx:noidem`) | Preuve |
|---|---|---|---|---|
| `\fullcite` (texte) | mis à jour (contexte texte) | mis à jour (contexte texte) | **non** | `[code]` `bsty:11319-11360` |
| `\footfullcite` (note) | mis à jour (contexte note) | mis à jour (note) | **non** | `[observé]` `loc` S15b : `\footfullcite{A}` puis `\footcite{A}` → « *Ibid.* » |
| `\fullcite` puis `\footcite` (dans une note) | contexte différent → citation complète | — | — | `[observé]` S15a |
| Lien de *Ibid.*/*Loc. cit.* après `\footfullcite` | cible `cite\csuse{cbx@lastcite@clé}` : **vide** si la clé n'a jamais été citée par `cite`, d'où l'ancre `cite.0:cite`, absente du PDF ; sinon, ancre d'une **ancienne** citation (non effacée par `\citereset`) | — | — | `[observé]` `lnk.tex` (destinations extraites du PDF) ; `[déduit]` pour l'ancre périmée |
| `\fullcite` dans une `\footnote` (`\footciteexample`) | contexte note | idem | non | `[code]` |

## Sources consultées

- `style/sciencespo.cbx:1-257` ; `/usr/share/texlive/texmf-dist/tex/latex/biblatex/cbx/verbose-trad1.cbx:1-294`.
- `/usr/share/texlive/texmf-dist/tex/latex/biblatex/biblatex.def`, l. 97-136, 175, 459-465, 482, 2150-2240, 2323-2345 ; `biblatex.sty`, l. 2895-3092, 11319-11360, 11478-11760, 11844-11849, 12476.
- Essais : `loc.tex` (S03, S13-S16, S24-S29), `loc2.tex` (PNO, TEXTCITE, MANCITE), `opt_cpsuppress|cpomit|cpseparate.tex`, `lnk.tex` (extraction des `/D (…)` en Python).
