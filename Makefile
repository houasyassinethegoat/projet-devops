# ============================================================================
# Makefile — raccourcis standardisés du projet DevOps
# (rigueur + clarté : les mêmes commandes pour tout le monde, en local et en CI)
#
# Usage : make <cible>   (liste complète : make help)
# ============================================================================
IMAGE   := projet-devops
VERSION := $(shell cat VERSION 2>/dev/null || echo 0.0.0)

.PHONY: help install test build run smoke clean tag

help: ## Affiche les cibles disponibles
	@echo "Cibles disponibles :"
	@echo "  make install  — installe les dépendances Python"
	@echo "  make test     — lance les tests pytest"
	@echo "  make build    — construit l'image Docker $(IMAGE):v$(VERSION)"
	@echo "  make run      — lance le conteneur sur http://localhost:3000"
	@echo "  make smoke    — smoke test contre le conteneur local"
	@echo "  make clean    — arrête/supprime le conteneur local"
	@echo "  make tag      — crée le tag Git v$(VERSION)"

install: ## Dépendances Python
	pip install -r requirements.txt

test: ## Tests unitaires
	python -m pytest -q

build: ## Image Docker versionnée depuis le fichier VERSION
	docker build -t $(IMAGE):v$(VERSION) .

run: ## Conteneur local
	docker run -d --name $(IMAGE)-local -p 3000:3000 $(IMAGE):v$(VERSION)

smoke: ## Smoke test (Passed/Failed)
	bash scripts/smoke.sh http://localhost:3000/health

clean: ## Supprime le conteneur local
	docker rm -f $(IMAGE)-local || true

tag: ## Crée le tag Git vX.Y.Z (déclenche le pipeline versionné)
	git tag -a v$(VERSION) -m "Release v$(VERSION)"
	@echo "Tag v$(VERSION) créé — à pousser avec : git push origin v$(VERSION)"
