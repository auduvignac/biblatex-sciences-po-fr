# Tests de non-régression du style `sciencespo`

Les tests disent, pour chaque règle, si le style la respecte. Leurs références
expriment **le rendu attendu** (`dev/decisions.md`, guide 2026, CSL
`note-french`), jamais le rendu actuel : un écart connu est un test qui échoue,
marqué comme tel.

## Lancer les tests

| Commande | Effet |
|---|---|
| `make check` | tous les tests (`l3build check` dans l'image TeX Live) |
| `make check T=loc-ibid` | un seul test |
| `SCPO_VERBOSE=1 make check` | affiche aussi les écarts connus et le rendu des cas à décider |

Sorties dans `build/l3build/test/` : `<test>.xetex.log` (rendu réduit),
`<test>.xetex.diff` (échecs), `<test>.xetex.rapport` (écarts connus, cas à
décider). La CI (`.github/workflows/tests.yml`) lance la même commande à chaque
PR, à chaque push sur `main` et chaque lundi avec la dernière image TeX Live.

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
note 3: <sc>Dupont</sc>, Jean. <i>Premier livre</i>. <i>Op. cit.</i>, p.~45.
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

Ne sont pas montrés : liens et ancres `hyperref`, crénages, corrections
d'italique, numéro d'appel de la note.

## Écrire un test

```latex
\documentclass{article}
% \def\SCPOoptions{ibidpage=true} % options de chargement supplémentaires
\input{scpo-test}
\begin{document}

\CAS{seq10}{A, B, A : forme d'Op. cit.}
\ECART{P-35}
x\footcite{A} y\footcite{B} z\VERIFIER\footcite{A}

\end{document}
```

| Macro | Effet |
|---|---|
| `\CAS{id}{description}` | nouveau cas : nouvelle page, `\citereset`, numéros de note remis à 1 ; `id` est la clé de comparaison |
| `\VERIFIER` | la prochaine note de bas de page est vérifiée |
| `\VERIFIERTEXTE{…}` | le rendu de l'argument dans le corps du texte est vérifié |
| `\ECART{P-xx}` | le cas échoue aujourd'hui ; `P-xx` est le point de `dev/decisions.md` qui le corrigera |
| `\ADECIDER{question}` | aucune source ne tranche : rendu affiché, non comparé |

Le `.tlg` est **écrit à la main** :

```
% commentaire : source de l'attendu (decisions.md, page du guide, CSL)
== seq10 | A, B, A : forme d'Op. cit.
note 3: <sc>Dupont</sc>, Jean. <i>Premier livre</i>. <i>Op. cit.</i>
```

Un cas à décider a lui aussi son bloc, sans rendu attendu :

```
== seq13 | A, note sans citation, A
@adecider
```

Seul l'`id` de la ligne `==` compte ; les lignes vides et `%` sont ignorées.
Chaque cas du `.lvt` doit avoir son bloc dans le `.tlg`, et inversement : un
cas retiré par erreur, même à décider, fait échouer le test.
**Ne jamais lancer `l3build save`** : il remplacerait l'attendu par le rendu
actuel, écarts compris.

Règles :
- une seule question par cas ; ne vérifier que la note qui porte la règle
  testée (les notes qui préparent la situation ne sont pas vérifiées) ;
- ajouter une fixture à `fixtures.bib` plutôt que d'en modifier une ;
- un `.tlg` existant ne se modifie qu'avec une justification dans la PR et
  l'accord du mainteneur (`CLAUDE.md`).

## Statuts

| Statut | Condition | Résultat |
|---|---|---|
| conforme | rendu = attendu | succès |
| échec | rendu ≠ attendu, cas non marqué | **échec** |
| écart connu | rendu ≠ attendu, cas marqué `\ECART` | succès (listé dans le rapport) |
| XPASS | rendu = attendu, cas marqué `\ECART` | **échec** : la marque doit être retirée |
| à décider | cas marqué `\ADECIDER` | jamais comparé (rendu dans le rapport) |
| erreur | erreur TeX ou citation indéfinie dans le cas | **échec**, quel que soit le statut (même `\ECART` ou `\ADECIDER`) |
| incohérence | identifiant en double ; cas présent d'un seul côté ; `\ADECIDER` d'un côté, `@adecider` absent de l'autre | **échec** |

## Protocole quand le styliste corrige un écart

Le styliste ne modifie jamais `testfiles/`, pas même pour retirer une marque
(décision du mainteneur, 2026-12-20).

1. Le styliste ouvre sa PR de correction. La CI échoue avec
   `XPASS : l'écart P-xx est corrigé ; le testeur doit retirer \ECART{P-xx}`.
2. Le testeur vérifie que le cas passe pour la bonne raison, puis ajoute
   **dans la même PR** un commit qui retire la marque :
   `[test] [testfiles] remove known-gap mark for P-xx`.
3. La CI repasse au vert ; la PR contient la correction et la levée de la
   marque, chacune faite par son rôle.

## Tests

| Test | Contenu |
|---|---|
| `loc-ibid` | *Ibid.* : même page, autre page, nouvelle page, rapport, note libre, plusieurs citations dans une note |
| `loc-opcit` | *Op. cit.* (forme, page, titre court, langue) ; *Idem* et *Loc. cit.* désactivés par défaut |
| `loc-contextes` | citations dans le texte et leurs liens avec les notes (T-05 à T-07), sigle (T-08) |

Les identifiants `seqNN` renvoient au tableau des séquences de
`dev/cartographie/04-locutions-latines.md`, § 8.
