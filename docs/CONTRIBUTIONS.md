# Contributions au projet

Ce document trace **qui a fait quoi** — il est mis à jour à chaque fusion de
Pull Request. Il sert de référence pour le rapport et la soutenance.

> 📝 **À compléter** : remplacer les placeholders `Prenom NOM` / `ton-username`
> par les vrais noms et pseudos GitHub.

| Fichier / Zone                                   | Contribution                                                                              | Contributeur                            | PR             |
| ------------------------------------------------ | ----------------------------------------------------------------------------------------- | --------------------------------------- | -------------- |
| `app/`, `tests/`, `requirements.txt`             | API Flask initiale (routes `/`, `/health`, `/version`) + 3 tests pytest                   | **Prenom NOM 1** (@houasyassinethegoat) | commit initial |
| `.dockerignore`                                  | Exclusion du contexte de build Docker                                                     | **Prenom NOM 1** (@houasyassinethegoat) | #1             |
| `Dockerfile`                                     | Dockerisation **multi-stage** (builder + runtime slim, utilisateur non-root, HEALTHCHECK) | **Oussema Khedira** (@ton-username)     | À venir        |
| `VERSION` + `app/main.py`                        | Versioning : source unique de vérité pour `vX.Y.Z`, route `/info`                         | **Oussema Khedira** (@ton-username)     | À venir        |
| `scripts/smoke.sh`                               | Script smoke Passed/Failed + rapport dans `artifacts/`                                    | **Oussema Khedira** (@ton-username)     | À venir        |
| `scripts/build.sh`, `scripts/pipeline_report.py` | Script de build loggé + génération du rapport de pipeline                                 | **Oussema Khedira** (@ton-username)     | À venir        |
| `ci/Jenkinsfile.pr`                              | Pipeline 1 : Build & Smoke sur PR vers `dev` (7 stages)                                   | **Oussema Khedira** (@ton-username)     | À venir        |
| `ci/Jenkinsfile.dev`                             | Pipeline 2 : build complet sur push `dev` + **parallélisation Python 3.11/3.12**          | **Oussema Khedira** (@ton-username)     | À venir        |
| `ci/Jenkinsfile.release`                         | Pipeline 3 : build versionné sur tag `vX.Y.Z` + vérification de la version servie         | **Oussema Khedira** (@ton-username)     | À venir        |
| `Makefile`                                       | Raccourcis standardisés (test, build, run, smoke, tag)                                    | **Oussema Khedira** (@ton-username)     | À venir        |
| `docs/`, `README.md`                             | Documentation d'architecture + suivi des contributions                                    | **Oussema Khedira** (@ton-username)     | À venir        |

## Convention des commits

Format _conventional commits_ : `type: description` en minuscules.

- `feat:` nouvelle fonctionnalité — ex. `feat: route /info avec métadonnées du projet`
- `fix:` correction de bug
- `docs:` documentation
- `ci:` pipelines Jenkins
- `chore:` divers (.gitignore, .dockerignore…)
