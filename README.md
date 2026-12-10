# Projet DevOps - Pipeline CI/CD avec Jenkins et Docker

Projet du module Introduction au DevOps (ISG Sousse, 3 LIG).

## Application

API Flask minimale avec quatre routes : `/`, `/health`, `/version`, `/info`.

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

1. Build & Smoke sur Pull Request vers `dev` → `ci/Jenkinsfile.pr`
2. Build complet sur push `dev` (+ parallélisation Python 3.11/3.12) → `ci/Jenkinsfile.dev`
3. Build versionné sur tag `vX.Y.Z` → `ci/Jenkinsfile.release`

Chaque pipeline : **Checkout → Setup → Build → Run (Docker) → Smoke Test → Archive Artifacts** (+ Cleanup).

## Docker

    make build        # image multi-stage projet-devops:v1.0.0
    make run          # conteneur sur http://localhost:3000
    make smoke        # smoke test : PASSED / FAILED

## Versioning

Le fichier `VERSION` est la source unique de vérité (lu par l'API et le
pipeline release). Pour créer une release :

    make tag          # crée le tag v1.0.0
    git push origin v1.0.0   # déclenche le pipeline versionné

## Auteurs

| Nom                 | GitHub                                                         | Contributions principales                                                      |
| ------------------- | -------------------------------------------------------------- | ------------------------------------------------------------------------------ |
| **Prenom NOM 1**    | [@houasyassinethegoat](https://github.com/houasyassinethegoat) | API Flask, tests, `.dockerignore`                                              |
| **Oussema Khedira** | [@ton-username](https://github.com/ton-username)               | Dockerfile multi-stage, scripts smoke/build, pipelines Jenkins, Makefile, docs |

Détail complet : [docs/CONTRIBUTIONS.md](docs/CONTRIBUTIONS.md) ·
Architecture : [docs/architecture.md](docs/architecture.md)

<!-- demo pipeline PR -->
