# Projet DevOps - Pipeline CI/CD avec Jenkins et Docker

Projet du module Introduction au DevOps (ISG Sousse, 3 LIG).

## Application
API Flask minimale avec trois routes : `/`, `/health`, `/version`.

## Outils
Git/GitHub, Jenkins, Docker.

## Lancer en local
    python -m venv .venv
    .venv\Scripts\Activate.ps1
    pip install -r requirements.txt
    python -m pytest -q
    python -m app.main

## Workflow Git
- `main` : branche protégée (releases)
- `dev` : intégration
- `feature/*` : développement

## Pipelines Jenkins
1. Build & Smoke sur Pull Request vers `dev`
2. Build complet sur push `dev`
3. Build versionné sur tag `vX.Y.Z`