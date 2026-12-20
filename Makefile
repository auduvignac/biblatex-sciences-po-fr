.DEFAULT_GOAL := pdf
.PHONY: pdf demo watch clean update versions shell up down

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

# Compile le document dans build/main.pdf
pdf:
	$(RUN) latexmk main.tex

# Compile avec toute la bibliographie et met à jour main.pdf (versionné)
demo:
	$(RUN) latexmk -jobname=demo -pretex='\def\demobib{1}' main.tex
	cp build/demo.pdf main.pdf

# Recompile build/main.pdf à chaque sauvegarde (Ctrl+C pour arrêter)
watch:
	$(RUN) latexmk -pvc -view=none main.tex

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
# s'y attacher ensuite avec : docker exec -ti latex-sciencespo bash
up:
	docker compose up -d latex

# Arrête et supprime le conteneur démarré par `make up`
down:
	docker compose down
