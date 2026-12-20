# Mission : rédiger le prompt d'un agent cartographe

Tu es un ingénieur en prompts. **Tu ne cartographies pas le dépôt toi-même.** Ton livrable est un **prompt unique et autonome** destiné à un second agent IA, le « cartographe ». Celui-ci produira une cartographie du dépôt sous forme de fichiers Markdown.

Cette cartographie servira ensuite à un troisième agent, le « testeur ». Il devra **concevoir lui-même, sans modèle préexistant**, un harnais de tests. Il produira ensuite une suite **exhaustive** de tests de non-régression du style bibliographique, en particulier des locutions latines *Ibid.*, *Idem*/*Id.*, *Eadem*/*Ead.*, *Op. cit.*, *Loc. cit.*, etc.

Le prompt que tu rédiges doit donc produire une cartographie **orientée vers la testabilité**, et pas une simple visite guidée. Elle doit donner au testeur tout ce dont il a besoin pour :

- choisir sa méthode d'observation ;
- définir ses oracles ;
- énumérer de façon exhaustive les cas à couvrir.

Tu peux (et tu devrais) explorer le dépôt **en lecture seule** pour ancrer ton prompt dans les faits. N'écris rien dans le dépôt.

---

## 1. Contexte du projet (faits vérifiés le 2026-11-15 sur `main`, à reconfirmer)

- **Dépôt** : `/home/aurelien/workspace/biblatex-sciences-po-fr`, branche **`main`**. La cartographie décrit `main` uniquement : ne pas s'appuyer sur d'autres branches.
- **But** : un style biblatex/Biber qui reproduit fidèlement les normes bibliographiques de Sciences Po Paris.
- **Références normatives**, par ordre de priorité :
  1. `documentation/citer-sources-rediger-bibliographie-fr-2026.pdf` : le guide officiel, édition 2026, qui fait foi.
  2. `documentation/sciences-po-ecole-doctorale-note-french.csl` : citations en note.
  3. `documentation/sciences-po-ecole-doctorale-author-date.csl` : style auteur-date.
  4. Documents secondaires, pour repérer les écarts entre éditions uniquement : `…-fr-2024.pdf`, `…-fr.pdf` (non daté) et `grille-criteriee-bibliographie-2024.pdf`.
- **Cœur du style (`style/`)** :
  - `sciencespo.bbx` (environ 540 lignes) :
    - hérite de `authoryear` ;
    - drivers `book`, `incollection`, `article`, `thesis`, `movie`, `online` et `report` ;
    - macros, formats de champs et tri.
  - `sciencespo.cbx` (environ 260 lignes) :
    - hérite de `verbose-trad1` ;
    - `\mkibid` met les locutions en italique ;
    - redéfinit `\cite`, `\parencite`, `\footcite`, `\footcitetext`, `\smartcite`, `\fullcite` et `\footfullcite` ;
    - redéfinit `cite:opcit`, `cite:loccit` et `cite:postnote:ibidpage` ;
    - ajoute des variantes propres à `report` et à `online` (`cite:report:*`, `cite:online:*`) et `cite:title:nolabelname*`.
  - `sciencespo-common.def` :
    - `\scpo@titleformat` ;
    - le booléen `scpo@fullcitepostnote` ;
    - les bibstrings français `ibidem` (Ibid.), `opcit` (Op. cit.), `loccit` (Loc. cit.), `report`, `director`, `bytranslator` et `url`.
  - `biblatex-dm.cfg` : datamodel étendu, qui ajoute :
    - `shortinstitution` (`report` et `online`) ;
    - `monthtext` et `issuetitlelabel` (`article`) ;
    - `discipline` (`thesis`) ;
    - `medium` et `extent` (`movie`) ;
    - `platform`, `duration`, `pubdate`, `pubyear`, `pubmonth`, `pubday` et `updatedate` (`online`).
- **Constat important sur `main`** : le style **ne personnalise pas** *Idem*/*Eadem*. Cette logique vient de `verbose-trad1` (`idemtracker`) et des chaînes de `french.lbx` (`idem`, `eadem`, `eidem`, `eaedem`, en minuscules, selon `gender`).

  `main.tex` (vers les lignes 425 à 450) documente pourtant *Id.*/*Ead.* comme fonctionnels. L'écart entre la norme, la documentation et le comportement réel est **à établir**, et c'est un enjeu central des futurs tests.
- **Document de démonstration** : `main.tex` (environ 1 150 lignes, XeLaTeX avec `fontspec`).
  - Il charge biblatex avec `style=sciencespo`, `pagetracker=true`, `loccittracker=true` et `autolang=other`.
  - Il a un mode démonstration (`\demobib`) et contient un tableau des locutions latines.
  - Ses sources sont dans `bibliographies/*.bib` : articles, films, livres, online, rapports et thèses.
- **Chaîne de compilation** :
  - `Makefile`, avec les cibles `pdf`, `pdf-demo` et `clean`, et les variables `DEMO=1` et `USE_DOCKER=1`. Il règle `TEXINPUTS`, `BIBINPUTS` et `BSTINPUTS` sur `style/` et `bibliographies/`.
  - `latexmkrc`, avec une sortie dans `build/`.
  - `scripts/pdf-demo.sh`, `Dockerfile` et `docker-compose.yml`.
  - Incohérence à signaler : `latexmkrc` déclare `pdflatex`, mais le Makefile force `-xelatex`.
- **Tests** : **aucun test n'existe sur `main`**. Il n'y a ni répertoire `tests/`, ni harnais, ni fixtures. Le testeur partira de zéro.
- **Divers** :
  - `documentation/` contient des diagrammes Mermaid (`.mmd` et `.png`) sur les flux de compilation et les modèles d'entrées ;
  - `main.pdf` est versionné ;
  - `prompts/` (non suivi) contient des prompts de travail : à ignorer.

Si tes vérifications contredisent un de ces points, corrige-le dans le prompt et signale-le-moi.

---

## 2. Ce que le prompt du cartographe doit exiger

### 2.1 Livrables (fichiers Markdown)

Le cartographe écrit **uniquement** dans `documentation/cartographie/`. Propose l'arborescence ci-dessous ; tu peux l'ajuster si tu le justifies.

| Fichier | Contenu attendu |
|---|---|
| `00-index.md` | But de la cartographie, carte des fichiers, ordre de lecture conseillé pour le testeur, glossaire (driver, bibmacro, bibstring, tracker, `.bbl`, `.bcf`, `.blg`, etc.). |
| `01-architecture.md` | Héritage biblatex (`authoryear`, `verbose-trad1`, `french.lbx`) et ordre de chargement des fichiers `style/*`. Pour chaque comportement : est-il hérité, redéfini ou ajouté ? Inclure un diagramme Mermaid des dépendances. |
| `02-bbx-drivers.md` | Pour **chaque driver** : séquence des macros, champs lus, champs obligatoires et optionnels, ponctuation, formats, comportement quand un champ manque. Une section sur le tri et une sur les noms (auteur institutionnel, `editor`, réalisateur). |
| `03-cbx-citations.md` | Pour chaque commande de citation : wrapper, bibmacros, comportement en première citation et dans les suivantes, gestion de la prénote et de la postnote. |
| `04-locutions-latines.md` | **Document critique.** Machine à états complète des locutions (détail en 2.2). |
| `05-datamodel-et-def.md` | Champs ajoutés et types concernés. Booléens, commandes et bibstrings de `sciencespo-common.def`. Bibstrings hérités de `french.lbx` qui sont réellement utilisés. |
| `06-main-tex.md` | Structure du document de documentation : sections, exemples, mode `\demobib`, options de chargement, entrées citées. Comparaison entre ce qui est *affirmé* dans le texte et ce qui est *implémenté*. |
| `07-inventaire-bib.md` | Pour chaque entrée de `bibliographies/*.bib` : clé, type, champs, cas particulier illustré. Repérer les types et les combinaisons de champs **non représentés**. |
| `08-build-et-outillage.md` | Comment compiler de façon reproductible, hors Docker et avec Docker, sans réseau et dans un répertoire temporaire. Outils présents ou absents sur la machine, avec leurs versions (`latexmk`, `xelatex`, `biber`, `pdftotext`, `pdftoppm`, `python3`). Durée d'une compilation. |
| `09-observabilite-et-testabilite.md` | Remplace l'analyse de tests existants (il n'y en a pas). Voir 2.3. |
| `10-matrice-conformite.md` | **Document critique.** Tableau : *règle du guide 2026 / CSL → implémentation (fichier:ligne) → exemple dans `main.tex` ou `*.bib` → statut* (`conforme`, `écart`, `non implémenté` ou `à vérifier`). Couvrir **tous** les types de documents et **toutes** les règles de citation du guide, y compris ceux que le style ne gère pas. |
| `11-espace-de-tests.md` | Le catalogue exhaustif des cas à couvrir, **sans proposer d'implémentation**. Voir 2.4. |
| `12-points-ouverts.md` | Incohérences, risques, questions pour le mainteneur, écarts entre les éditions du guide. |

### 2.2 Exigences sur `04-locutions-latines.md`

Le cartographe reconstitue, à partir du code de `main` **et du code hérité de biblatex** (lire `verbose-trad1.cbx` et `french.lbx` dans la distribution TeX installée, avec leur chemin et leur version), pour chaque locution :

- **Déclenchement** : la condition exacte, avec les tests biblatex (`\ifciteibid`, `\ifciteidem`, `\ifopcit`, `\ifloccit`, `\ifciteseen`) et les options en jeu.
- **Trackers** : l'effet de chacun (`pagetracker`, `loccittracker`, `citetracker`, `ibidtracker`, `idemtracker`, `opcittracker`), sa valeur par défaut héritée et la valeur fixée dans `main.tex`.
- **Réinitialisations** : changement de page, autre source citée entre-temps, citation multiple, citation dans le texte ou en note, `\fullcite`.
- **Genre** : le rôle de `gender` (`sm`, `sf`, `sn`, `pm`, `pf`, `pn`, `pp`) et ce qui se passe quand il est absent.
- **Forme** : casse (*idem* ou *Idem* en début de note), abréviation (*Id.* ou *Idem*), italique, ponctuation, lien hypertexte, position de la postnote.
- **Cas particuliers** : les variantes propres à `report` et à `online`.
- **Norme** : la règle correspondante du guide 2026 ou de la CSL `note-french`, citée avec la page, et l'écart éventuel. La norme, la documentation de `main.tex` et le code doivent être comparés **séparément**.

Exiger aussi :

- un diagramme d'états Mermaid ;
- un tableau de séquences types, avec pour chacune la sortie **attendue selon la norme** et la sortie **produite** (`[observé]` si le cartographe a compilé, sinon `[déduit]`). Exemples de séquences : A ; A même page ; A autre page ; B même auteur ; A après B ; A sur une nouvelle page ; deux sources dans une même note.

### 2.3 Exigences sur `09-observabilite-et-testabilite.md`

Le testeur choisira sa propre méthode. Le cartographe doit lui fournir les éléments de choix, **sans en imposer aucun** :

- **Ce qui est observable** et ce que chaque source permet de vérifier :
  - le texte extrait du PDF (`pdftotext`, avec ou sans `-layout`) ;
  - le `.bbl` produit par Biber ;
  - les journaux (`.log`, `.blg` : avertissements, références non résolues, champs inconnus) ;
  - le rendu image (`pdftoppm`), pour l'italique et les petites capitales ;
  - l'instrumentation possible côté TeX (par exemple écrire des marqueurs ou des valeurs de champs dans un fichier auxiliaire).
- **Les limites de chaque source** : `pdftotext` perd l'italique, les coupures de ligne et les espaces insécables gênent la comparaison, et le placement en notes dépend de la pagination.
- **Les sources de non-déterminisme** : dates de compilation, `urldate`, polices, pagination qui influe sur `pagetracker` et donc sur *Ibid.*, versions de biblatex et de Biber.
- **Les conditions d'isolation** : comment compiler un document de test minimal qui charge `style/` sans toucher au dépôt (variables `TEXINPUTS` et `BIBINPUTS`, répertoire temporaire, `HOME` isolé, sans `shell-escape`).
- **Les oracles possibles**, avec leurs forces et leurs faiblesses : règles tirées du guide ou de la CSL, fichiers de référence (*golden files*) issus du rendu actuel, comparaison avec un rendu CSL (par exemple `citeproc`, s'il est disponible). Signaler le risque de figer des sorties fautives dans des fichiers de référence.

### 2.4 Exigences sur `11-espace-de-tests.md`

L'objectif final est l'**exhaustivité**. Le cartographe doit donc décrire l'espace des cas comme un **produit de dimensions**, puis le réduire de façon argumentée.

- **Dimensions** :
  - type d'entrée ;
  - présence ou absence de chaque champ, obligatoire et optionnel ;
  - nature du responsable (personne, plusieurs personnes, institution, éditeur scientifique, aucun) ;
  - genre et nombre ;
  - commande de citation ;
  - position (première citation, suivante, après interruption, nouvelle page) ;
  - prénote et postnote (absente, page, plage, texte libre) ;
  - options biblatex (trackers) ;
  - bibliographie finale (tri, regroupement).
- **Combinaisons** : indiquer lesquelles sont pertinentes, interdites ou redondantes, et pourquoi.
- **Catalogue** : une liste numérotée de cas. Pour chacun : identifiant stable, dimensions concernées, entrée `.bib` minimale, séquence de citations, sortie attendue avec sa source normative, et statut actuel présumé (`conforme`, `écart` ou `inconnu`).
- **Couverture** : un tableau qui montre que chaque règle de `10-matrice-conformite.md` et chaque branche conditionnelle du code (`\iffieldundef`, `\ifentrytype`, etc., avec fichier:ligne) est couverte par au moins un cas.

### 2.5 Règles de méthode à imposer au cartographe

1. **Lecture seule** partout, sauf dans `documentation/cartographie/`. Ne pas modifier `style/`, `main.tex`, `main.pdf`, `bibliographies/` ni `build/`. Pas de commit, pas de push, pas de changement de branche.
2. **Traçabilité** : chaque affirmation sur le code cite `chemin:ligne`, y compris pour les fichiers biblatex hérités. Chaque règle normative cite le document et la page du PDF, ou l'élément XML de la CSL.
3. **Niveau de preuve** : marquer chaque affirmation `[code]`, `[observé]` (après compilation) ou `[déduit]`. Ne rien inventer : si c'est inconnu, l'écrire.
4. **PDF** : lire avec `pdftotext -layout`, et utiliser `pdftoppm` quand la mise en forme compte.
5. **Compilation exploratoire autorisée**, pour passer de `[déduit]` à `[observé]`, aux conditions suivantes :
   - uniquement dans un répertoire créé par `mktemp -d`, avec des documents minimaux écrits pour l'occasion ;
   - jamais dans le dépôt ;
   - ces essais sont jetables : ce ne sont **pas** des tests et ils ne sont pas livrés. Les décrire seulement (commande, résultat) dans la cartographie ;
   - si les outils manquent, le noter et continuer.
6. **Exhaustivité vérifiable** : une checklist dans `00-index.md`, produite par `grep` sur `style/`, montre que chaque driver, chaque `DeclareCiteCommand`, chaque bibmacro (`newbibmacro` ou `renewbibmacro`), chaque format de champ, chaque bibstring et chaque champ du datamodel est traité au moins une fois.
7. **Style** : en français et factuel, des tableaux plutôt que de la prose. Chaque fichier commence par un résumé de 3 à 5 lignes et se termine par « Sources consultées ».
8. **Destinataire final** : le testeur doit pouvoir concevoir son harnais et écrire des tests exhaustifs **sans relire tout le code**. Ne pas lui imposer d'architecture de tests : lui donner les faits, les contraintes et les options.

---

## 3. Forme de ton livrable

- Un seul bloc Markdown, prêt à copier-coller, adressé au cartographe à la deuxième personne.
- Structure recommandée :
  1. rôle et objectif ;
  2. contexte (repris et corrigé à partir de la section 1) ;
  3. livrables ;
  4. exigences par fichier ;
  5. méthode et contraintes ;
  6. critères d'acceptation ;
  7. rapport final : fichiers créés, couverture obtenue, écarts majeurs entre norme et code, commandes lancées.
- Le prompt doit être **autonome** : le cartographe n'aura ni cette conversation ni ce méta-prompt.
- Longueur : celle qu'il faut pour lever toute ambiguïté, sans remplissage.
- Après le bloc, ajoute une note courte (5 lignes au plus) avec tes hypothèses et les faits de la section 1 que tu as corrigés.

## 4. Auto-vérification avant de rendre

- [ ] Le prompt interdit toute modification hors de `documentation/cartographie/`.
- [ ] Il exige des preuves `fichier:ligne`, y compris pour les fichiers biblatex hérités, et des niveaux de preuve.
- [ ] Il précise qu'aucun test n'existe et qu'il ne faut pas en écrire, seulement les rendre concevables.
- [ ] `04-locutions-latines.md`, `09-observabilite-et-testabilite.md`, `10-matrice-conformite.md` et `11-espace-de-tests.md` sont spécifiés en détail.
- [ ] Le guide 2026 est la référence principale ; les CSL sont secondaires.
- [ ] L'écart possible sur *Idem*/*Eadem* (hérité et non personnalisé sur `main`, alors que la documentation le dit fonctionnel) est signalé comme point à établir.
- [ ] Le prompt est compréhensible sans aucun autre contexte.
