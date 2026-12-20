-- Configuration l3build du paquet biblatex-sciencespo.
-- À lancer uniquement dans l'image TeX Live : `make ctan`, ou
-- `docker compose run --rm latex l3build <cible>`.

module = "biblatex-sciencespo"

-- Répertoire de travail d'l3build, séparé des sorties de latexmk (build/)
-- pour que `l3build clean` n'efface pas les caches de build/.cache.
builddir = "./build/l3build"

-- Le style : fichiers livrés tels quels (pas de .dtx ni de .ins)
sourcefiledir = "tex"
sourcefiles   = {"*.bbx", "*.cbx", "*.dbx", "*.def"}
installfiles  = sourcefiles
unpackfiles   = { }

-- Documentation : le PDF versionné est fourni tel quel (produit par `make demo`),
-- avec sa source et les .bib d'exemple ; l3build ne le recompile pas.
docfiledir    = "doc"
docfiles      = {"biblatex-sciencespo.tex", "biblatex-sciencespo.pdf", "*.bib"}
typesetfiles  = { }

textfiles     = {"README.md", "LICENSE"}
ctanreadme    = "README.md"

-- Ne jamais effacer de PDF ou de journal hors de builddir
cleanfiles    = {"*.zip"}

-- Tests : à définir par l'agent testeur (testfiles/). XeLaTeX, comme le manuel.
stdengine     = "xetex"
checkengines  = {"xetex"}
typesetexe    = "xelatex"
