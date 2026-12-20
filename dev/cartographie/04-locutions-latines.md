# 04 — Locutions latines (*Ibid.*, *Idem*/*Eadem*, *Op. cit.*, *Loc. cit.*)

**Résumé.**
- Le **choix** de la locution est entièrement hérité : bibmacro `cite` de `verbose-trad1.cbx:103-125` et trackers de `biblatex.sty`. Le style n'agit que sur la **forme** : chaînes capitalisées, italique, titre court avant *Op. cit.*, variantes `report`/`online` et séparateur de postnote.
- ***Idem* fonctionne**, mais seulement pour le motif A, B, A : A est une œuvre **déjà citée**, B est d'un auteur à la **liste de noms identique**, et les notes sont **consécutives**.
  - Il imprime « *Idem*, *Titre* », « *Eadem* », « *Eidem* » ou « *Eaedem* » selon `gender`, en **toutes lettres**. La forme *Id.*/*Ead.* n'existe pas.
  - Sans `gender`, c'est « *Idem* ». Avec un `gender` invalide, on obtient la chaîne brute « idemxx » collée au titre.
- La seule norme applicable est la CSL `note-french` (*Ibid.*, *Ibid.* + locator, `subsequent` → *Op. cit.*). Pour *Idem*, *Eadem* et *Loc. cit.* : **norme absente dans le corpus**.
- Le comportement produit s'écarte de la CSL même pour *Op. cit.* : virgules au lieu de points, titre omis devant *Loc. cit.*, *Op. cit.* supprimé quand le même auteur a été cité entre-temps pour une autre œuvre.

Notation : `vt1` = `/usr/share/texlive/texmf-dist/tex/latex/biblatex/cbx/verbose-trad1.cbx` (biblatex 3.17, 2022/02/02) ; `bsty` = `/usr/share/texlive/texmf-dist/tex/latex/biblatex/biblatex.sty` (3.17) ; `lbx` = `/usr/share/texlive/texmf-dist/tex/latex/biblatex/lbx/french.lbx` (3.17) ; `cbx` = `style/sciencespo.cbx` ; `def` = `style/sciencespo-common.def` ; `csl` = `documentation/sciences-po-ecole-doctorale-note-french.csl` (`<updated>` 2025-08-26).

Les observations proviennent des documents `loc.tex`, `loc2.tex`, `opt_*.tex` et `noc.tex`, compilés avec les options exactes de `main.tex:29-39`, sauf mention contraire. Les commandes et extraits sont décrits dans `08-build-et-outillage.md` § 6.

## 1. Logique d'aiguillage (bibmacro `cite`, `vt1:103-125`)

Ordre d'évaluation exact `[code]` :

```
cite:citepages                                  (vt1:104)
\global\togglefalse{cbx:loccit}                 (vt1:105)
\bibhypertarget{cite<instcount>}{               (vt1:106)
  \ifciteseen                                   (vt1:107)  — tracker citetracker
    \iffieldundef{shorthand}                    (vt1:108)
      \ifciteibid → cite:ibid                   (vt1:109-110)
      sinon \ifciteidem ∧ ¬cbx:noidem
            → cite:idem + cite:title            (vt1:111-113)
      sinon \ifnameundef{labelname}
            → cite:title                        (vt1:114-115) [→ dispatch report/online, cbx:245]
      sinon cite:name +                         (vt1:116)
            \ifopcit
              \ifloccit → cite:loccit           (vt1:117-119)
              sinon     → cite:opcit            (vt1:120)
            sinon → cite:title                  (vt1:121)
      cite:save                                 (vt1:122)
    sinon cite:shorthand (pose cbx:noidem)      (vt1:123, 164-166)
  sinon cite:full + cite:save                   (vt1:124-125)
}
```

Il n'y a **aucun test `\ifentrytype`** dans la bibmacro `cite`. Les tests par type viennent après, dans `cite:title:nolabelname` (`cbx:245-250`) et dans `cite:loccit` redéfini (`cbx:73-78`).

## 2. Trackers

### 2.1 Valeurs

| Tracker | Valeurs | Défaut biblatex | Défaut hérité du style | `main.tex` | Valeur effective observée (`\meaning`) |
|---|---|---|---|---|---|
| `citetracker` | true, false, context, strict, constrict | false | `context` (`vt1:95`) | — | `\blx@ifseen@context` |
| `ibidtracker` | idem | false | `constrict` (`vt1:95`) | — | `\blx@ifcitesingle{\blx@mpfnsave\blx@ibidtracker@context}…` = constrict |
| `idemtracker` | idem (`strict` = alias de `true`) | false | `constrict` (`vt1:96`) | — | `\blx@mpfnsave\blx@idemtracker@context` = constrict |
| `opcittracker` | idem | false | `context` (`vt1:96`) | — | context |
| `loccittracker` | idem | false | `context` (`vt1:96`) | **`true`** (`main.tex:33`) | `\blx@loccit@tracker{text}` = global |
| `pagetracker` | true, false, page, spread | false | `true` (`authoryear.bbx:147`) | `true` (`main.tex:34`) | true |

Les options passées à `\usepackage` l'emportent sur celles du style `[observé]` (`loccittracker`). `[observé]` instrumentation `PROBE` dans `loc.log` et `opt_default.log`.

### 2.2 Sémantique (`biblatex.pdf` § 3.1.2.3, p. 64-66 ; code `bsty`)

| Mode | Texte | Note | Code |
|---|---|---|---|
| `true` (global) | une seule mémoire, partagée par le texte et les notes | idem | `bsty:11491-11494` (ibid) |
| `context` | mémoire « texte » distincte de la mémoire « note » | idem | `bsty:11496-11501`, tests `bsty:2942-2948` |
| `strict` | comme `true`, mais une citation de **plusieurs clés** réinitialise *Ibid.* et *Op. cit.*, et n'est pas comparable | idem | `bsty:11503-11506`, test `\blx@ifcitesingle` (`bsty:11844-11849` : `citetotal = 1`) |
| `constrict` (ibid, opcit) | = `strict` + `context` ; **aucune contrainte de numéro de note dans le texte** | de plus, la note courante et la précédente doivent être **identiques ou consécutives** (`\value{@mpfn} − lastmpfn < 2`, `bsty:3075-3080`) | `bsty:11508-11512`, test `bsty:2958-2967` |
| `constrict` (idem) | = `context` | contrainte de notes consécutives, **sans** contrainte de citation isolée | `bsty:11555-11557`, `bsty:2984-2991` |
| loccit `strict`/`constrict` | vérifie aussi que la postnote est numérique (`\ifnumerals`) | — | `bsty:11686-11712` |

**`constrict` dans le corps du texte** (question de `main.tex`, `\locutiontests`) `[code]` + `[observé]` :
- les `\cite` successifs dans le texte produisent bien *Ibid.*, *Idem* (en minuscules), *Op. cit.* et *Loc. cit.* (`loc` S19 ; `opt_main` O4) ;
- la contrainte de notes consécutives ne s'applique **pas** au texte ;
- seule une citation de plusieurs clés (`\cite{A,B}`, `\cites`) casse *Ibid.*

**`pagetracker`** n'a **aucun effet** sur les locutions de ce style. `verbose-trad1` n'utilise ni `\ifsamepage` ni `\iffirstonpage` `[code]` (aucune occurrence dans `vt1`). `[observé]` `loc` S07 : *Ibid.* dans la première note d'une nouvelle page. Le commentaire « Active ibid./op. cit. » de `main.tex:34` est donc inexact.

### 2.3 Effet de l'option `strict` de `verbose-trad1` (`vt1:23-26`)

| Valeur | Effet | Observé |
|---|---|---|
| `strict=true` | `ibidtracker=constrict,idemtracker=constrict` (= défaut) | `opt_stricttrue` identique à `opt_main` |
| `strict=false` | `ibidtracker=context,idemtracker=context` | `opt_strictfalse` : `\footcite{A,B}` puis `\footcite{B}` → « *Ibid.* » (au lieu de « *Idem*, titre ») ; A, note libre, A → « *Ibid.* » (au lieu de *Op. cit.*) |
| `ibidtracker=true,…` (global) | identique à `strict=false` dans ces séquences | `opt_globaltr` |
| tous les trackers à `false` | plus aucune locution : « Dupont, Jean, *Premier livre*, p. 45. » | `opt_trackfalse` |

## 3. Réinitialisations

| Événement | *Ibid.* | *Idem* | *Op. cit.* | *Loc. cit.* | `citeseen` | Code / preuve |
|---|---|---|---|---|---|---|
| Autre source citée entre-temps | perdu | perdu si autre auteur | conservé (dernier par auteur) | conservé si même postnote | — | `[observé]` S10, S11 |
| Autre œuvre du **même** auteur citée entre-temps | perdu | **déclenché** au retour (A, B, A → « *Idem*, *A* ») | **perdu** pour A : le dernier de l'auteur est B → « Nom, *Titre* » sans *Op. cit.* | perdu | — | `[observé]` S18, `loc2` G |
| Note sans citation entre deux notes (`\footnote{x}`) | perdu (constrict) | perdu (constrict) | conservé | conservé | — | `[observé]` S20, O8 |
| Changement de page | **sans effet** | sans effet | sans effet | sans effet | — | `[observé]` S07, S12 |
| `\cite{A,B}`, `\footcite{A,B}` | réinitialisé (non isolé) | mis à jour avec le dernier auteur (B) | réinitialisé (constrict) | — | — | `bsty:11508-11512` ; `[observé]` S13 |
| `\cites{A}{B}` / `\footcites` | chaque sous-citation compte comme non isolée : pas d'*Ibid.* | possible (minuscule en milieu de note) | possible | — | — | `[observé]` S25, S26 l |
| Texte → note (et inversement) | mémoire séparée | séparée | séparée | **commune** (loccit global, `main.tex:33`) | séparée | `[observé]` S14 ; `[déduit]` pour loccit |
| `\fullcite` / `\footfullcite` | met à jour (même contexte) | idem | idem | idem | idem | `[observé]` S15b |
| `\citereset` | tous réinitialisés (`bsty:2277-2287`) | oui | oui | oui | oui (dans la `refsection` courante) | `[code]` |
| Début de `refsection` | `\blx@ibidreset@force` etc. (`bsty:1086-1089`) | oui | oui | oui | nouvelle liste propre à la section | `[code]` |
| **Après** `\end{refsection}` | la mémoire *Ibid.* n'est **pas restaurée** : une note qui suit une `refsection` peut afficher *Ibid.* pour une citation faite **dans** la `refsection` | — | — | — | — | `[observé]` S30 : note 125 A (section 0), note 126 A (dans `refsection`), note 127 A → « *Ibid.* » |
| `refsegment` | aucun effet sur les trackers (aucune occurrence dans les resets) | — | — | — | — | `[déduit]` (non observé) |
| `shorthand` | — | `cite:shorthand` pose `cbx:noidem` : la citation suivante ne peut pas être *Idem* | — | — | — | `vt1:164-166, 111` ; `[observé]` `loc2` SH : « DPT. » puis « Dupont, Jean, *Premier livre*. » |
| `\mancite` | réinitialisé | réinitialisé | réinitialisé | réinitialisé | — | `bsty:11049-11054` ; `[observé]` `loc2` MANCITE |
| `\nocite` | aucun effet | aucun | aucun | aucun | aucun | `[observé]` `noc.tex` |
| `\citeauthor`, `\citetitle`, `\citeyear`, prélude de `\textcite` | aucun effet (trackers désactivés) | — | — | — | — | `biblatex.def:2172-2240`, `vt1:213-218` |
| Flottants | trackers désactivés sauf `trackfloats` | — | — | — | — | doc biblatex p. 64-66 `[déduit]` |

## 4. Fiches par locution

### 4.1 *Ibid.*

| Rubrique | Contenu |
|---|---|
| Déclenchement | `\ifciteseen` ∧ pas de `shorthand` ∧ `\ifciteibid` (`vt1:107-110`). `\ifciteibid` (constrict) exige : citation isolée, même clé que la dernière citation du même contexte et, en note, des notes identiques ou consécutives (`bsty:2958-2967`). `[code]` |
| Trackers | `citetracker` (context), `ibidtracker` (constrict). Options : `strict`, `ibidpage` (`vt1:20-21`). |
| Réinitialisations | § 3. |
| Genre | sans objet. |
| Forme | Chaîne `ibidem` = « Ibid. » (`def:16`) : **déjà capitalisée**, donc « *Ibid.* » partout, y compris au milieu d'une note (« … 100 p. ; *Ibid.* ; *Ibid.*, p. 45. », `loc2` SAMEFN) et dans le texte (« y *Ibid.* », S19). Italique par `\mkibid` (`cbx:8`) `[observé]` (image). Lien vers l'ancre `cite<instcount>` de la dernière `cite:save` (`vt1:157-159`). Postnote : « *Ibid.*, p. 45 » (`postnotedelim`, `cbx:62`) ; **« *Ibid.* p. 12 » sans virgule** pour un `report` avec `pagetotal` (`cbx:57-61`, `[observé]` S16 note 38). Avec `ibidpage=true` et la même page : « *Ibid.* » seul (`vt1:160-161` + `cbx:67`, `[observé]` `opt_ibidpage` O1). |
| Langue | Forme abrégée toujours avec les chaînes françaises du `.def`, y compris pour `langid=english` (« *Ibid.*, p. 5. », `loc` S22). |
| Cas particuliers | `report`/`online` sans auteur : *Ibid.* normal (S16, S17). Lien vide après `\footfullcite` (`03` § 8). |
| Norme | CSL `<if position="ibid-with-locator">` (`csl:392-396`) : terme `ibid` capitalisé et en italique, puis `label` court (« p. ») avec suffixe insécable, puis locator, **sans délimiteur** : `pandoc-citeproc` produit « *Ibid.*p. 45 » `[observé]`, probable défaut de la CSL ; la CSL auteur-date met une virgule (`author-date.csl:398-406`). `<else-if position="ibid">` (`csl:397-399`) → « *Ibid.* » ; pour CSL, le même locator répété donne `ibid` sans page (`pandoc-citeproc` : note [4] « *Ibid* »). Guide 2026 : **silencieux** (seule mention générale p. 3). Guide 2024 : silencieux (p. 2, même phrase). Non daté : silencieux. |
| Documentation `main.tex` | l. 411-413 : « deux citations consécutives renvoient à la même œuvre… (*ibid.*, p. 45) » ; tableau l. 432-436 : « Activée par défaut (`ibidtracker=true`) » → valeur fausse (c'est `constrict`). |

### 4.2 *Idem* / *Eadem* / *Eidem* / *Eaedem*

| Rubrique | Contenu |
|---|---|
| Déclenchement | `\ifciteseen` (**l'œuvre citée a déjà été citée dans ce contexte**) ∧ pas de `shorthand` ∧ ¬`\ifciteibid` ∧ `\ifciteidem` ∧ ¬`cbx:noidem` (`vt1:107-111`). `\ifciteidem` compare le **`fullhash`** (liste complète des noms de `labelname`) au dernier mémorisé (`bsty:2970-2991`). En constrict et en note, les notes doivent être consécutives. **Conséquence** : B cité pour la première fois juste après A du même auteur donne une citation **complète**, pas *Idem* (S08, S09). *Idem* n'apparaît qu'au **retour** sur une œuvre déjà vue (motif A, B, A ; `loc2` G) ou lors d'une répétition après une citation de plusieurs clés (S13, S25). |
| Trackers | `citetracker` (context), `idemtracker` (constrict) ; `strict=false` → context. |
| Réinitialisations | § 3 ; `shorthand` → `cbx:noidem`. |
| Genre | `\bibstring[\mkibid]{idem\thefield{gender}}` (`vt1:140`), puis `\setunit{\printdelim{nametitledelim}}` (`vt1:141`) et `cite:title` (`vt1:113`). Chaînes `lbx:442-449`. Voir § 5. Aucune entrée du dépôt ne renseigne `gender` `[code]` (`grep -n gender bibliographies/*.bib` : aucun résultat). |
| Forme | Chaînes `lbx` en **minuscules**, forme longue = forme courte = « idem » : il **n'existe pas de forme *Id.*/*Ead.***. Capitalisation automatique par `\bibsentence` en tête de note (`\bibfootnotewrapper`) → « *Idem* » ; **minuscule** dans le texte (« c *idem*, *Premier livre*. Début. *idem*, *Second livre*. » : la ponctuation du texte n'est pas vue par biblatex, `loc2` TXT) et au milieu d'une note (« … 2002. ; *idem*, *Premier livre*. », O3). Italique (`\mkibid`). **Pas de lien** sur *Idem* ; le titre est lié. Séparateur « , » (`nametitledelim`). Postnote : « *Idem*, *Premier livre*, p. 45. » (`loc2` IDEMPAGE). Titre : `shorttitle` **n'est pas** utilisé, c'est `labeltitle` (« *Idem*, *Troisième* » parce que Biber pose `labeltitle` ← `shorttitle`… voir § 4.2 bis). |
| Langue | Chaînes françaises (`langid=english` → « *Idem*, *English book* », `loc2` G eng1). |
| Cas particuliers | Entrées sans `labelname` (rapport, en ligne institutionnels) : pas de `fullhash`, donc jamais *Idem* (`loc2` « IDEM report », « IDEM online noauthor » → *Op. cit.*). `labelname` = `editor` : *Idem* possible `[déduit]`. Liste de noms identique en *ordre* et en *contenu* requise (`fullhash`). |
| Norme | **Norme absente dans le corpus.** CSL `note-french` : aucun terme ni position *idem* (`csl:389-436`) ; sur le motif A, B, A, la CSL produit « DUPONT, Jean. *Premier livre*. *Op. cit.* » `[observé]` `pandoc-citeproc` note [10]. Guides 2026, 2024 et non daté : silencieux. |
| Documentation `main.tex` | l. 414-415 : « *Id.* / *Ead.* désignent le même auteur que la référence précédente, lorsqu'il s'agit d'une œuvre différente » ; tableau l. 439-443 : « Activée par défaut (`idemtracker=true`). Dépend du style choisi. » |

**§ 4.2 bis — Titre affiché après *Idem*.** `cite:title` (`cbx:252-255`) imprime `\printfield[citetitle]{labeltitle}`. Biber dérive `labeltitle` de `shorttitle` s'il existe, sinon de `title` (gabarit `labeltitle` par défaut). D'où « *Idem*, *Troisième* » pour `dupontst` (`shorttitle={Troisième}`) `[observé]` `loc2` « IDEM ST ».

**Trois colonnes distinctes : *Idem*/*Eadem*.**

| Aspect | Norme (corpus) | Documentation (`main.tex`) | Comportement réel (`main`, biblatex 3.17) |
|---|---|---|---|
| Existence | absente (CSL : non ; guides : non) | présentée comme fonctionnelle (l. 414-415, 439-443) | existe, via l'héritage `verbose-trad1` `[observé]` |
| Condition | — | « même auteur que la référence précédente, œuvre différente » | œuvre **déjà citée** + même `fullhash` que la citation précédente + notes consécutives (constrict) ; jamais à la première citation de l'autre œuvre `[observé]` |
| Forme | — | « *Id.* / *Ead.* » (abrégée) | « *Idem* », « *Eadem* », « *Eidem* », « *Eaedem* » en toutes lettres, capitalisée en tête de note, minuscule ailleurs `[observé]` |
| Genre | — | *Ead.* sous-entend la gestion du genre | `gender` requis (absent de toutes les entrées) ; sans lui, toujours « *Idem* » `[observé]` |
| Activation | — | « par défaut (`idemtracker=true`) » | `idemtracker=constrict` par défaut (`vt1:96`) `[observé]` |
| Suite | — | non précisée | « *Idem*, *Titre* [, p. N] » |

### 4.3 *Op. cit.*

| Rubrique | Contenu |
|---|---|
| Déclenchement | `\ifciteseen` ∧ ¬shorthand ∧ ¬ibid ∧ ¬idem ∧ `labelname` défini ∧ `\ifopcit` ∧ ¬`\ifloccit` (`vt1:116-120`). `\ifopcit` est vrai si l'entrée est la **dernière citée pour ce `namehash`** dans le contexte (`bsty:2994-3028`, mise à jour `bsty:11609-11615`). Sans `labelname` : dispatch `cite:title:nolabelname:{report,online}` (`cbx:231-242`), qui imprime *Op. cit.* dès que `\ifciteseen` est vrai. |
| Trackers | `citetracker` (context), `opcittracker` (context : pas de contrainte de note ni de citation isolée). |
| Réinitialisations | § 3. |
| Genre | sans objet. |
| Forme | `cite:opcit` redéfini (`cbx:150-161`) : si `shorttitle` ou `labeltitle` existe, « titre court [lié], *Op. cit.* [lié] » ; sinon « *Op. cit.* » seul. Comme `labeltitle` existe presque toujours, la sortie est « Nom, Prénom, *Titre*, *Op. cit.* ». Format du titre : `cbx:opcitlabel` (`cbx:11-18`) : guillemets pour `article`/`incollection` (`\scpo@titleformat`) et pour `online` `website`, italique sinon. Chaîne `opcit` = « Op. cit. » (`def:17`) : majuscule **même après une virgule**. Postnote : « *Op. cit.*, p. 45 » (`loc` S25). |
| Langue | Chaînes françaises, y compris pour `langid=english` (« Smith, John, *English book*, *Op. cit.* », `loc2` E). |
| Cas particuliers | `report` sans auteur : « Insee, *Démographie…*, *Op. cit.* » (préfixe `shortinstitution`, `cbx:164-194`). `online` sans auteur : « Présidence de la République, « Entrez… », *Op. cit.* ». Ressource sans aucun responsable : « « Mémoire des hommes », *Op. cit.* ». `editor` seul : « Editeur, Seul, *Ouvrage dirigé*, *Op. cit.* ». Deux entrées aux mêmes auteurs (`Rinde:Rokkan:1959` et `…:Online`) : « Rinde, Erik et Rokkan, Stein, « Toward… ». » **sans** *Op. cit.* (`loc2` OPCIT xdata). |
| Norme | CSL `<else-if position="subsequent">` (`csl:400-414`) : groupe délimité par « . » : `author`, titre court (italique pour `bill book graphic legal_case motion_picture report song thesis`, sinon entre guillemets avec capitale initiale), terme `cited` = « Op. cit. » (`csl:23`) en italique suivi de « . », puis « p. locator ». Attendu : « DUPONT, Jean. *Premier livre*. *Op. cit.* p. 45 ». La CSL produit *Op. cit.* **à toute citation ultérieure non ibid**, même si une autre œuvre du même auteur a été citée entre-temps (`pandoc-citeproc` notes [7], [10]). Guides : silencieux. |
| Documentation `main.tex` | l. 416-418 ; tableau l. 446-450 : « Activée par défaut… (`opcittracker=true`) » → c'est `context` ; l. 322 : « Renseignez le champ `shorttitle` pour lever toute ambiguïté d'auteur lors d'un op. cit. » |

### 4.4 *Loc. cit.*

| Rubrique | Contenu |
|---|---|
| Déclenchement | Mêmes conditions que *Op. cit.*, plus `\ifloccit` : même postnote que la dernière citation de cette entrée (`bsty:3031-3071`) ; en mode `true`/`context`, **sans vérification du caractère numérique** (« ch », « chap. 2 » → *Loc. cit.*, `[observé]` S31, O2). Dans les variantes `report`/`online` sans auteur : `\ifloccit` testé en premier (`cbx:192, 212`). |
| Trackers | `loccittracker` : `context` hérité ; **`true` (global)** dans `main.tex:33`. Le commentaire « désactivé par défaut en pratique » (l. 33) et le tableau l. 453-458 sont inexacts : `[observé]` `opt_default` produit *Loc. cit.* sans aucune option. |
| Réinitialisations | § 3 ; la postnote suivante est supprimée par le toggle `cbx:loccit` (`cbx:91`, `cbx:66-69`). |
| Forme | `cite:loccit` redéfini (`cbx:72-91`) : pour `incollection`, `article`, `thesis` et `online`, « *labeltitle*, » avant *Loc. cit.* ; pour les autres types (`book`, `report`…), « Nom, Prénom, *Loc. cit.* » **sans titre**. Chaîne « Loc. cit. » (`def:18`) en italique, liée à l'ancre de la dernière citation (`cbx:89`). La page n'est **pas** répétée. |
| Langue | Chaînes françaises (`loc` S22 : « Smith, John, *Loc. cit.* »). |
| Cas particuliers | `report` sans auteur : « Insee, *Démographie…*, *Loc. cit.* » (S16) ; `online` sans auteur : « Présidence de la République, « Entrez… », *Loc. cit.* » (S17). |
| Norme | **Norme absente dans le corpus.** La CSL n'a pas de *loc. cit.* ; le même cas y donne « … *Op. cit.* p. 45 ». Guides : silencieux. |
| Documentation `main.tex` | l. 419-420 ; tableau l. 453-458 (« Désactivée par défaut. Nécessite `loccittracker=true`. Usage déconseillé en production. »). |

### 4.5 Formes voisines (non latines)

| Forme | Déclenchement | Sortie |
|---|---|---|
| Nom + titre court (sans locution) | `\ifciteseen` ∧ `labelname` ∧ ¬`\ifopcit` (`vt1:121`) | « Dupont, Jean, *Premier livre*. » (S18, `loc2` SH, MANCITE) |
| Titre seul | `\ifciteseen` ∧ ¬`labelname` ∧ type ∉ {report, online} (`cbx:250`) | `[déduit]` : « *Titre*. » |
| Sigle (`shorthand`) | `\ifciteseen` ∧ `shorthand` (`vt1:123`) | « DPT. » ; à la première citation : « … (ci-après DPT). » |

## 5. Genre : chaîne produite par valeur

`[observé]` `loc2` G (motif A, B, A ; troisième note) :

| `gender` | Chaîne `lbx` | Ligne `lbx` | Sortie |
|---|---|---|---|
| absent | `idem` | 442 | « *Idem*, *Premier livre*. » |
| `sm` | `idemsm` = idem | 443 | « *Idem*, *Masc un*. » |
| `sf` | `idemsf` = eadem | 444 | « *Eadem*, *Fem un*. » |
| `sn` | `idemsn` = idem | 445 | « *Idem*, *Neutre un*. » |
| `pm` | `idempm` = eidem | 446 | « *Eidem*, *Pm un*. » |
| `pf` | `idempf` = eaedem | 447 | « *Eaedem*, *Pf un*. » |
| `pn` | `idempn` = eadem | 448 | « *Eadem*, *Pn un*. » |
| `pp` | `idempp` = eidem | 449 | « *Eidem*, *Pp un*. » |
| invalide (`xx`) | `idemxx` indéfinie | — | « idemxx*Inval un*. » : chaîne brute, en minuscules, sans virgule ; avertissement « Bibliography string 'idemxx' undefined at entry 'gxx1' » dans le `.log`. **Biber ne valide pas** la valeur (aucun avertissement dans le `.blg`). |

## 6. Diagramme d'états des sorties

```mermaid
stateDiagram-v2
  [*] --> Complete: ¬citeseen (contexte texte/note)
  Complete --> Ibid: citeseen ∧ ¬shorthand ∧ citeibid
  Complete --> Sigle: citeseen ∧ shorthand
  Ibid --> IbidPage: postnote ≠ précédente (ou ibidpage=false)
  Ibid --> Ibid: même postnote ∧ ibidpage=true
  Complete --> IdemTitre: citeseen ∧ ¬citeibid ∧ citeidem ∧ ¬noidem
  Complete --> NomTitre: citeseen ∧ labelname ∧ ¬opcit
  Complete --> NomTitreOpcit: citeseen ∧ labelname ∧ opcit ∧ ¬loccit ∧ labeltitle défini
  Complete --> NomOpcit: citeseen ∧ labelname ∧ opcit ∧ ¬loccit ∧ ni shorttitle ni labeltitle
  Complete --> LocCit: citeseen ∧ labelname ∧ opcit ∧ loccit
  Complete --> PrefixeTitreOpcit: citeseen ∧ ¬labelname ∧ type ∈ (report, online) ∧ ¬loccit
  Complete --> PrefixeLocCit: citeseen ∧ ¬labelname ∧ type ∈ (report, online) ∧ loccit
  Complete --> TitreSeul: citeseen ∧ ¬labelname ∧ type ∉ (report, online)
  Sigle --> NomTitre: citation suivante même auteur (noidem bloque Idem)
  IbidPage --> Ibid
  NomTitreOpcit --> Ibid: même clé, note consécutive, citation isolée
  LocCit --> Ibid
  IdemTitre --> Ibid
  Ibid --> Complete: citereset, nouvelle refsection ou contexte jamais vu
  note right of Complete: Trackers context — texte et notes indépendants
  note right of Ibid: constrict — notes identiques ou consécutives, citation isolée
```

Libellés des états :

| État | Sortie type |
|---|---|
| Complete | citation complète (driver) |
| Ibid | « *Ibid.* » |
| IbidPage | « *Ibid.*, p. N », ou « *Ibid.* p. N » pour un `report` avec `pagetotal` |
| IdemTitre | « *Idem*, *Titre* » |
| NomTitre | « NOM, Prénom, *Titre* » |
| NomTitreOpcit | « NOM, Prénom, *Titre court*, *Op. cit.* » |
| NomOpcit | « NOM, Prénom, *Op. cit.* » (`[déduit]` : inatteignable en pratique) |
| LocCit | « NOM, Prénom, [*Titre*,] *Loc. cit.* » |
| PrefixeTitreOpcit | « Sigle, *Titre*, *Op. cit.* » |
| PrefixeLocCit | « Sigle, *Titre*, *Loc. cit.* » |
| TitreSeul | « *Titre* » |
| Sigle | « SIGLE » |

## 7. Langue (`autolang=other`, `langid`)

| Constat | Preuve |
|---|---|
| La citation complète (`\usedriver`) bascule dans la langue de `langid` : ponctuation anglaise (« London: Cass »), nom de famille **sans** petites capitales. | `[observé]` S22, `img_s22` |
| Les formes abrégées (*Ibid.*, *Op. cit.*, *Loc. cit.*, *Idem*, `cite:name`) restent en **français** : chaînes du `.def`, nom en petites capitales. | `[observé]` S22, `loc2` E |
| Les surcharges `report`, `director`, `bytranslator` et `url` n'existent qu'en français. En anglais, `\bibstring{report}` serait indéfini : non observé, aucune entrée `report` avec `langid`. | `[code]` `def:15-23` ; `[déduit]` |
| Une entrée avec `langid` d'une langue non chargée par `babel` provoque « Please rerun LaTeX » **à chaque passe** (`bsty:8948`). | `[observé]` `min1e.tex` |
| `language = {french}` (`articles.bib:72`) n'est **pas** `langid` : aucun effet sur la langue. | `[code]` |

## 8. Tableau des séquences types

Toutes les séquences sont en note (`\footcite`), après `\citereset`, avec les options de `main.tex`, sauf mention contraire. A = `dupont1` (livre, Dupont, Jean, *Premier livre*, `pages={100 p.}`), A2 = `dupont2` (même auteur), B = `Fitoussi:1995`. « Attendu (norme) » = CSL `note-french`, rendu par `pandoc-citeproc` quand c'est `[observé]`, sinon lecture de la CSL. Les noms de la CSL sont en petites capitales (« DUPONT »).

| # | Séquence | Commandes | Attendu (norme) | Produit | Preuve | Écart |
|---|---|---|---|---|---|---|
| 1 | A | `\footcite{A}` | « DUPONT, Jean. *Premier livre*. Paris : Seuil, 2001. 100 p. » | « Dupont, Jean. *Premier livre*. Paris : Seuil. 2001. 100 p. » (DUPONT en petites capitales) | `[observé]` S01 ; CSL `[observé]` | « Seuil. 2001 » contre « Seuil, 2001 » |
| 2 | A, A (même page, sans postnote) | `\footcite{A}` `\footcite{A}` | « *Ibid.* » | « *Ibid.* » | `[observé]` S02 | aucun |
| 3 | A, A (même page, même postnote) | `\footcite[45]{A}` ×2 | « *Ibid.* » (CSL : même locator → `ibid`) | « *Ibid.*, p. 45. » ; avec `ibidpage=true` : « *Ibid.* » | `[observé]` S03, `opt_ibidpage` ; CSL `[observé]` note [4] | page répétée (sans `ibidpage`) |
| 4 | A, A (postnote différente) | `\footcite[45]{A}` `\footcite[46]{A}` | « *Ibid.* p. 46 » (CSL littérale : « *Ibid.*p. 46 ») | « *Ibid.*, p. 46. » | `[observé]` S04 ; CSL `[observé]` | virgule ; la CSL elle-même est défectueuse |
| 5 | A, A (deux pages) | `\footcite{A}` `\newpage` `\footcite{A}` | « *Ibid.* » | « *Ibid.* » | `[observé]` S07 | aucun ; `pagetracker` sans effet |
| 6 | A, A2 (même auteur, autre œuvre), sans `gender` | `\footcite{A}` `\footcite{A2}` | citation complète de A2 | citation complète de A2 | `[observé]` S08 | aucun avec la CSL ; écart avec `main.tex` l. 414 (qui annonce *Id.*) |
| 7 | idem, avec `gender=sf` | `gsf1`, `gsf2` | complète | complète | `[observé]` S09 | idem |
| 8 | A, A2, A | `\footcite{A}` `\footcite{A2}` `\footcite{A}` | « DUPONT, Jean. *Premier livre*. *Op. cit.* » | « *Idem*, *Premier livre*. » | `[observé]` `loc2` G ; CSL `[observé]` note [10] | **écart** (*Idem* hors norme) |
| 9 | A, A2, A avec `gender` | 7 valeurs | norme absente | voir § 5 | `[observé]` | norme absente |
| 10 | A, B, A | `\footcite{A}` `\footcite{B}` `\footcite{A}` | « DUPONT, Jean. *Premier livre*. *Op. cit.* » | « Dupont, Jean, *Premier livre*, *Op. cit.* » | `[observé]` S10 ; CSL `[observé]` note [7] | ponctuation (« , » contre « . ») |
| 11 | A[45], B, A[45] | `\footcite[45]{A}` `\footcite{B}` `\footcite[45]{A}` | « DUPONT, Jean. *Premier livre*. *Op. cit.* p. 45 » | « Dupont, Jean, *Loc. cit.* » | `[observé]` S11 | **écart** (*Loc. cit.* hors norme ; titre et page omis) |
| 12 | A, B, A (nouvelle page) | idem + `\newpage` | *Op. cit.* | « Dupont, Jean, *Premier livre*, *Op. cit.* » | `[observé]` S12 | ponctuation |
| 13 | A, B, A (note libre intercalée) | `\footcite{A}` `\footnote{x}` `\footcite{A}` | CSL : `subsequent` (la note libre n'est pas une citation : selon le processeur, *ibid* possible) `[déduit]` | « Dupont, Jean, *Premier livre*, *Op. cit.* » | `[observé]` S20 | à vérifier |
| 14 | `\footcite{A,B}` puis `\footcite{B}` | | « FITOUSSI, Jean-Paul. *Le débat interdit*. *Op. cit.* » `[déduit]` (citation précédente multiple → pas d'*ibid*) | « *Idem*, *Le débat interdit : monnaie, Europe, pauvreté*. » ; avec `strict=false` : « *Ibid.* » | `[observé]` S13, `opt_strictfalse` | **écart** (*Idem* désigne ici la même œuvre) |
| 15 | A dans le texte, puis A en note | `\cite{A}` `\footcite{A}` | norme absente (CSL de notes) | complète dans le texte, complète en note | `[observé]` S14 | norme absente |
| 16 | `\fullcite{A}` (texte) puis `\footcite{A}` | | norme absente | complète, puis complète | `[observé]` S15a | — |
| 16b | `\footfullcite{A}` puis `\footcite{A}` | | « *Ibid.* » | « *Ibid.* » (lien vers une ancre inexistante) | `[observé]` S15b, `lnk.tex` | lien |
| 17 | Rapport sans auteur ×2, puis B, puis rapport, puis rapport[12] | `Insee:2020` | « INSEE. *Démographie…*. *Op. cit.* » (`report` → titre court en italique) `[déduit]` | « *Ibid.* » ; « Insee, *Démographie… (inclus Mayotte à partir de 2014)*, *Op. cit.* » ; « *Ibid.* p. 12. » ; « Insee, *Démographie…*, *Loc. cit.* » | `[observé]` S16 | ponctuation ; titre complet au lieu du titre court ; « *Ibid.* p. 12 » sans virgule, à la différence des autres types |
| 18 | Rapport sans auteur ni sigle | `Legacy:Report:Example`, `repnone` | `[déduit]` « *Legacy Report Example*. *Op. cit.* » | « Example Institution, *Legacy Report Example*, *Op. cit.* » ; « *Rapport orphelin*, *Op. cit.* » | `[observé]` S16b | ponctuation |
| 19 | Online sans auteur | `PresidenceRepublique…` | `webpage` → « « Entrez… ». *Op. cit.* » `[déduit]` | « Présidence de la République, « Entrez… », *Op. cit.* » | `[observé]` S17 | ponctuation |
| 20 | Online sans aucun responsable / `organization` | `MemoireDesHommes:2013`, `onlorg` | `[déduit]` | « « Mémoire des hommes », *Op. cit.* » ; « *Ressource d'organisation*, *Op. cit.* » (organisation perdue) | `[observé]` S17b | `organization` ignorée |
| 21 | Deux œuvres du même auteur sans `shorttitle` (A, B, A2, B, A) | | « DUPONT, Jean. *Premier livre*. *Op. cit.* » | « Dupont, Jean, *Premier livre*. » (**sans** *Op. cit.*) | `[observé]` S18 | **écart** |
| 22 | Idem avec `shorttitle` (A′, B, A′) | `dupontst` | « DUPONT, Jean. *Troisième*. *Op. cit.* » | « Dupont, Jean, *Troisième*, *Op. cit.* » | `[observé]` S18b | ponctuation |
| 23 | Texte : A, A, A2, B, A, A[45], B, A[45] | `\cite` | norme absente | « … y *Ibid.* z (complète A2) w (complète B) v Dupont, Jean, *Premier livre*. u *Ibid.*, p. 45. t Fitoussi…, *Op. cit.* s Dupont, Jean, *Loc. cit.* » | `[observé]` S19 | constrict actif dans le texte |
| 24 | `shorthand` | `sh1` ×2, A, A2 | — | « … (ci-après DPT). » ; « DPT. » | `[observé]` S23 | — |
| 25 | Anglais A, B, A, A[5], B, A[5] | `eng1` | — | « Smith, John, *English book*, *Op. cit.* » ; « *Ibid.*, p. 5. » ; « Smith, John, *Loc. cit.* » | `[observé]` `loc2` E | langue (§ 7) |
| 26 | `\cite{A}` ; `\cite{A}` ; `\cite[45]{A}` dans **une** note | `\footnote{…}` | `[déduit]` | « … 100 p. ; *Ibid.* ; *Ibid.*, p. 45. » | `[observé]` `loc2` SAMEFN | — |
| 27 | Après `refsection` | A ; `refsection`{A} ; A | — | complète ; complète ; « *Ibid.* » | `[observé]` S30 | *Ibid.* traverse la fin de la `refsection` |

## Sources consultées

- `style/sciencespo.cbx:8-24, 53-91, 150-255` ; `style/sciencespo-common.def:15-23` ; `main.tex:29-39, 321-322, 360-461`.
- `/usr/share/texlive/texmf-dist/tex/latex/biblatex/cbx/verbose-trad1.cbx:12-26, 95-171` ; `/usr/share/texlive/texmf-dist/tex/latex/biblatex/lbx/french.lbx:442-452` ; `/usr/share/texlive/texmf-dist/tex/latex/biblatex/biblatex.sty:1078-1089, 2277-2287, 2895-3092, 8935-8955, 11049-11054, 11491-11760, 11844-11849`.
- `/usr/share/texlive/texmf-dist/doc/latex/biblatex/biblatex.pdf` : options des trackers p. 64-66 ; `\ifciteibid` et suivants p. 253-255 ; `\bibsentence` et `\bibstring` p. 278 ; `\bibfootnotewrapper` (texte extrait par `pdftotext -layout`).
- `documentation/sciences-po-ecole-doctorale-note-french.csl:17-32, 389-436` ; `documentation/sciences-po-ecole-doctorale-author-date.csl:395-421` ; guide 2026, p. 1-7 (aucune occurrence d'*ibid*, *idem*, *op. cit.* ni *loc. cit.* : `grep -i` sur le texte extrait) ; guide 2024, p. 2 ; guide non daté, p. 1-3.
- Essais : `loc.tex`, `loc2.tex`, `opt_*.tex`, `noc.tex`, `lnk.tex`, `min1e.tex` ; `pandoc seq.md --filter pandoc-citeproc --csl=…note-french.csl` (0,57 s).
