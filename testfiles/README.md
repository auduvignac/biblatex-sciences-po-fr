# Tests de non-régression du style `sciencespo`

Les tests disent, pour chaque règle, si le style la respecte. Leurs références
expriment **le rendu attendu** (`dev/decisions.md`, guide 2026, CSL
`note-french`), jamais le rendu actuel : un écart connu est un test qui échoue,
marqué comme tel.

## Lancer les tests

| Commande | Effet |
|---|---|
| `make check` | tous les tests (`l3build check` dans l'image TeX Live) ; les écarts connus font échouer la suite |
| `make check ECARTS=tolerer` | régressions seules : les écarts connus ne font pas échouer |
| `make check T=loc-ibid` | un seul test |
| `make check SCPO_VERBOSE=1` | affiche aussi les écarts connus et le rendu des cas à décider et hors périmètre |
| `make ctan` | l'archive CTAN ; ses tests préalables tolèrent les écarts connus, pas les régressions |

Sorties dans `build/l3build/test/` : `<test>.xetex.log` (rendu réduit),
`<test>.xetex.diff` (échecs), `<test>.xetex.rapport` (écarts connus, cas à
décider).

La CI (`.github/workflows/tests.yml`) tourne à chaque PR, à chaque push sur
`main` et chaque lundi avec la dernière image TeX Live, en deux jobs
(décision T-11) :

| Job | Rouge si | Rôle |
|---|---|---|
| `conformite` | il reste au moins un écart connu, ou une régression | état d'avancement : on réduit les écarts au fur et à mesure |
| `non-regression` | un cas conforme change, XPASS, erreur ou incohérence | garde-fou : une PR ne doit jamais le faire passer au rouge |

`main` n'exige aucun statut : on peut fusionner avec `conformite` rouge. Le
résumé de chaque job compte les écarts restants par point de
`dev/decisions.md`.

## Fonctionnement

1. Un test `<nom>.lvt` charge `support/scpo-test.tex` : XeLaTeX, babel
   français, `csquotes`, `hyperref` et `\usepackage[style=sciencespo]{biblatex}`
   **sans options** (les défauts sont ceux de `dev/decisions.md`). Les données
   viennent de `support/fixtures.bib`.
2. l3build compile trois fois, Biber après la première passe (`build.lua`).
3. Chaque note précédée de `\VERIFIER` est composée dans une `\hbox` (pas de
   coupure de ligne), montrée dans le `.log` (`\showbox`) puis restituée telle
   quelle dans la vraie note.
4. `harnais.lua` réduit le `.log` à une ligne par note vérifiée et compare
   le résultat au `.tlg`, **cas par cas**.

### Forme du rendu

```
note 3: <sc>Dupont</sc>, Jean. <i>Premier livre</i>. <i>Op.~cit.</i> p.~45.
```

| Notation | Sens |
|---|---|
| `<i>…</i>`, `<sc>…</sc>`, `<b>…</b>` | italique, petites capitales, gras |
| `<sup>…</sup>` | exposant (« n<sup>o</sup> ») |
| `<tt>…</tt>` | chasse fixe : URL (dans les tests, `\url` est composé comme du texte, sans lien) |
| espace | espace sécable |
| `~` | espace insécable |
| `\,` | espace fine insécable (avant « ; », « ! », « ? ») |
| `\:` | espace fine sécable (rare : une fine devrait être insécable) |
| `␣␣`, `~~` | espace doublée : espaces consécutives de plus de 0,55 em au total (défaut visible) |
| `␣` en tête ou en fin | espace sécable au début ou à la fin du rendu capturé (sinon invisible dans le `.tlg`) |

Ne sont pas montrés : liens et ancres `hyperref`, crénages, corrections
d'italique, numéro d'appel de la note.

## Écrire un test

```latex
\documentclass{article}
% \def\SCPOoptions{loccit=true} % options de chargement supplémentaires
\input{scpo-test}
\begin{document}

\CAS{sigle-page}{SH, SH[45] : sigle avec page (T-21)}
\ECART{T-21}
x\footcite{SH} y\VERIFIER\footcite[45]{SH}

\end{document}
```

| Macro | Effet |
|---|---|
| `\CAS{id}{description}` | nouveau cas : nouvelle page, `\citereset`, numéros de note remis à 1 ; `id` est la clé de comparaison |
| `\VERIFIER` | la prochaine note de bas de page est vérifiée |
| `\VERIFIERTEXTE{…}` | le rendu de l'argument dans le corps du texte est vérifié |
| `\ECART{P-xx, …}` | le cas échoue aujourd'hui ; liste des points de `dev/decisions.md` qui le corrigeront ; le `.tlg` enregistre aussi le rendu fautif (`actuel:`) |
| `\ADECIDER{question}` | aucune source ne tranche : rendu affiché, non comparé |
| `\HORSPERIMETRE{T-xx}` | usage exclu par le point T-xx de `dev/decisions.md` : rendu affiché, non comparé, mais toute erreur fait échouer (le document doit compiler) |

Le `.tlg` est **écrit à la main** :

```
% commentaire : source de l'attendu (decisions.md, page du guide, CSL)
== seq21 | A, B, A2, B, A : Op. cit. malgré A2 cité entre-temps
note 5: <sc>Dupont</sc>, Jean. <i>Premier livre</i>. <i>Op.~cit.</i>
```

Un écart connu enregistre en plus le rendu fautif d'aujourd'hui, dans des
lignes `actuel:`. Elles seules sont copiées du rendu (rapport ou log réduit),
après avoir vérifié que la différence avec l'attendu est bien le défaut décrit
par les points de `\ECART` :

```
== sigle-page | SH, SH[45] : sigle avec page (T-21)
% T-21 : la page est précédée de « . », visible après un sigle
note 2: DPT. p.~45.
actuel: note 2: DPT, p.~45.
```

Ainsi, une régression ailleurs dans le rendu d'un cas déjà fautif ne passe pas
pour l'écart connu : elle fait échouer le test (« écart modifié »).

Un cas à décider a lui aussi son bloc, sans rendu attendu :

```
== seq13 | A, note sans citation, A
@adecider
```

De même pour un cas hors périmètre, avec le point de `decisions.md` qui l'exclut :

```
== imbrique | B, puis footcite[45]{N} dont le champ note contient \cite[12]{B} : compile sans erreur (T-23)
@hors T-23
```

Seul l'`id` de la ligne `==` compte ; les lignes vides et `%` sont ignorées.
Chaque cas du `.lvt` doit avoir son bloc dans le `.tlg`, et inversement : un
cas retiré par erreur, même à décider, fait échouer le test.
**Ne jamais lancer `l3build save`** : il remplacerait l'attendu par le rendu
actuel, écarts compris. Seules les lignes `actuel:` reprennent le rendu.

Règles :
- une seule question par cas ; ne vérifier que la note qui porte la règle
  testée (les notes qui préparent la situation ne sont pas vérifiées) ;
- ajouter une fixture à `fixtures.bib` plutôt que d'en modifier une ;
- tout ajout ou retrait d'une marque `\ECART` s'accompagne de la mise à jour
  de `dev/ecarts-connus.md` (explication lisible des écarts restants) ;
- un `.tlg` existant ne se modifie qu'avec une justification dans la PR et
  l'accord du mainteneur (`CLAUDE.md`).

## Statuts

| Statut | Condition | Résultat |
|---|---|---|
| conforme | rendu = attendu | succès |
| échec | rendu ≠ attendu, cas non marqué | **échec** |
| écart connu | rendu ≠ attendu, cas marqué `\ECART{…}`, qui liste **tous** les points de `decisions.md` nécessaires pour que le cas passe | **échec** par défaut (CI `conformite` rouge) ; toléré avec `SCPO_ECARTS=tolerer` (`non-regression`, `make ctan`) |
| écart modifié | cas marqué `\ECART`, rendu ≠ attendu et ≠ rendu fautif enregistré (`actuel:`) | **échec**, même avec `SCPO_ECARTS=tolerer` : régression, ou correction partielle à examiner |
| XPASS | rendu = attendu, cas marqué `\ECART` | **échec** : la marque et les lignes `actuel:` doivent être retirées |
| à décider | cas marqué `\ADECIDER` | jamais comparé (rendu dans le rapport) |
| hors périmètre | cas marqué `\HORSPERIMETRE{T-xx}` | jamais comparé (rendu dans le rapport, « non garanti ») ; succès s'il compile sans erreur |
| erreur | erreur TeX ou citation indéfinie dans le cas | **échec**, quel que soit le statut (même `\ECART`, `\ADECIDER` ou `\HORSPERIMETRE`) |
| incohérence | identifiant en double ; cas présent d'un seul côté ; `\ADECIDER` d'un côté, `@adecider` absent de l'autre ; `\ECART` sans lignes `actuel:`, ou l'inverse ; `\ECART` et `\ADECIDER` ensemble ; `\HORSPERIMETRE` avec `\ECART` ou `\ADECIDER`, ou d'un seul côté (`@hors`), ou avec un rendu attendu ; point de `\ECART` ou de `\HORSPERIMETRE` absent de la première colonne des tableaux de `dev/decisions.md` | **échec** |

## Protocole quand le styliste corrige un écart

Le styliste ne modifie jamais `testfiles/`, pas même pour retirer une marque
(décision du mainteneur, 2026-12-20).

1. Le styliste ouvre sa PR de correction. Le job `non-regression` échoue :
   - `XPASS` pour chaque cas désormais conforme ;
   - `écart modifié` pour chaque cas encore fautif dont le rendu a changé
     (une correction qui n'en lève qu'une partie : l'issue #46 a corrigé P-35
     et T-13 sur seq21, alors marqué `\ECART{P-20, P-35, T-13}`) ;
   - échec simple si un cas conforme a régressé : c'est au styliste de
     corriger.
2. Le testeur vérifie chaque cas : un XPASS doit passer pour la bonne raison,
   et un écart modifié ne doit plus différer de l'attendu que par les points
   restants. Puis il ajoute **dans la même PR** un commit qui retire les
   marques levées (et leurs lignes `actuel:`), met à jour les lignes `actuel:`
   des écarts modifiés et le fichier `dev/ecarts-connus.md` :
   `[test] [testfiles] remove known-gap mark for P-xx`.
3. `non-regression` repasse au vert, et `conformite` compte un écart de
   moins ; la PR contient la correction et la levée de la marque, chacune
   faite par son rôle.

## Tests

| Test | Contenu |
|---|---|
| `loc-ibid` | *Ibid.* : même page, autre page, plage, indication qui n'est pas une page, nouvelle page, rapport, note libre, plusieurs citations dans une note, citation multiple (T-22), après une citation avec page |
| `loc-opcit` | *Op. cit.* (forme, page, plage, chapitre, titre court, langue, titres qui finissent par « ? » ou « ! ») ; *Idem* et *Loc. cit.* désactivés par défaut ; sigles avec page (T-21, T-25) ; citation multiple ; citation complète avec page d'un rapport et d'un chapitre (T-16) ; citation dans un champ (hors périmètre, T-23) |
| `loc-contextes` | citations dans le texte et leurs liens avec les notes (T-05 à T-07), sigle (T-08) |
| `loc-loccit` | *Loc. cit.* réactivé par `loccittracker=context` (P-21 avec le titre, T-17) |
| `cit-complete` | citation complète en note par type (livre, article, chapitre, entrée de dictionnaire, thèse, rapport), sans et avec page citée (T-16, T-30) |
| `cit-articles` | articles : volume, numéro et pages, avec ou sans date (T-41, issue #66) ; article en ligne avec page citée (T-45, issue #69) |
| `cit-champs` | champs habituels de biblatex (`date`, `editor`, `edition`, plusieurs auteurs), en citation complète ; mois en toutes lettres (issues #58 et #61) ; page ou moment cité d'une page web, d'une vidéo, d'un podcast (T-45, issue #69) |
| `cit-tomes` | livres en plusieurs tomes : `volume`, `volumes`, `maintitle` (T-42, issue #62) |
| `cit-chapitres` | chapitres, `@inbook`, `@suppbook`, `@bookinbook`, `@inproceedings` (P-25, T-28, T-42, T-44, issue #68) |
| `cit-doi`, `cit-doi-option`, `cit-doi-false` | DOI et URL, par défaut, avec `doi=true` et avec `doi=false` (T-43, issue #62) |
| `cit-langue-russe`, `cit-langue-italien` | sources en russe et en italien dans un document en français (T-39) |
| `cit-langue-variante`, `cit-langue-noms` | variante de langue (`british`) ; commande des noms modifiée par l'utilisateur (T-39, P-16) |
| `cit-langue`, `cit-langue-anglais` | `autolang=other` : source en anglais dans un document en français, et document rédigé en anglais (T-39) |
| `loc-notes-chapitres`, `loc-notes-perpage` | numérotation des notes qui repart à 1 par chapitre (`report`) ou par page (`footmisc`) (T-01, T-22, P-06) |
| `loc-notes-equation` | notes dans un `align` d'`amsmath`, composé deux fois (T-01, T-22) |
| `loc-notes-numero` | notes de numéro explicite : `\footnotetext[n]`, notes de `tabularx` avec `hyperref` (T-22) |
| `loc-option-ibidpage-true`, `loc-option-ibidpage-false` | option native `ibidpage` : page omise ou répétée après *Ibid.* (P-19) |
| `loc-option-citepages-separate` | option native `citepages=separate` : page citée imprimée une seule fois (T-16) |
| `loc-option-ibidtracker-context` | réglage natif `ibidtracker=context` : pas d'*Ibid.* sans page après une page (T-22) |
| `loc-option-loccit` | option du style `loccit=true` (T-10) : *Loc. cit.* avec le titre, *Idem* toujours désactivé |
| `loc-option-idem` | option du style `idem=true` (T-10) : *Idem* / *Eadem* (forme à décider), *Loc. cit.* toujours désactivé |

Les identifiants `seqNN` renvoient au tableau des séquences de
`dev/cartographie/04-locutions-latines.md`, § 8. Les autres identifiants
(`opcit-article`, `loccit-livre`…) décrivent le cas.
