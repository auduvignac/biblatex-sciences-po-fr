.DEFAULT_GOAL := pdf
.PHONY: pdf demo watch clean update versions shell up down ctan check

# 1 : image Docker texlive/texlive:latest ; 0 : TeX Live installé sur la machine.
# En passant de l'un à l'autre, nettoyer d'abord : make clean pdf USE_DOCKER=0
USE_DOCKER ?= 1

ifeq ($(USE_DOCKER),1)
export HOST_UID := $(shell id -u)
export HOST_GID := $(shell id -g)
RUN = mkdir -p build/.cache/par && docker compose run --rm latex
else
RUN = env
endif

DOC = doc/biblatex-sciencespo.tex

# Compile le manuel dans build/biblatex-sciencespo.pdf
pdf:
	$(RUN) latexmk $(DOC)

# Compile avec toute la bibliographie et met à jour doc/biblatex-sciencespo.pdf (versionné)
demo:
	$(RUN) latexmk -jobname=demo -pretex='\def\demobib{1}' $(DOC)
	cp build/demo.pdf doc/biblatex-sciencespo.pdf

# Recompile build/biblatex-sciencespo.pdf à chaque sauvegarde (Ctrl+C pour arrêter)
watch:
	$(RUN) latexmk -pvc -view=none $(DOC)

# Vide build/ en conservant les caches de build/.cache
clean:
	rm -rf build/*

# Récupère la dernière image TeX Live
update:
	docker compose pull latex

versions:
	$(RUN) sh -c 'xelatex --version | head -n 1; biber --version; latexmk --version'

shell:
	$(RUN) bash

# Démarre le conteneur en arrière-plan, sans compiler ;
# s'y attacher ensuite avec : docker compose exec latex bash
up:
	docker compose up -d latex

# Arrête et supprime le conteneur démarré par `make up`
down:
	docker compose down

# Lance les tests de non-régression (testfiles/, voir testfiles/README.md).
# Les écarts connus font échouer la suite (T-11) ; régressions seules :
# make check ECARTS=tolerer. Un seul test : make check T=loc-ibid ;
# détail des écarts : make check SCPO_VERBOSE=1
ECARTS ?= echec
check:
	$(RUN) env SCPO_ECARTS=$(ECARTS) $(if $(SCPO_VERBOSE),SCPO_VERBOSE=1) l3build check $(T)

# Construit le zip CTAN (biblatex-sciencespo-ctan.zip) à partir de tex/, doc/ et README.md.
# Le PDF du manuel n'est pas recompilé : lancer `make demo` avant une publication.
# l3build ctan lance d'abord les tests : les écarts connus y sont tolérés (T-11),
# les régressions et erreurs empêchent la construction du zip.
ctan:
	$(RUN) env SCPO_ECARTS=tolerer l3build ctan
