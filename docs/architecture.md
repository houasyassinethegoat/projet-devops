# Architecture du pipeline CI/CD — projet-devops

## Vue d'ensemble

```
                 ┌────────────────────────── GitHub ──────────────────────────┐
                 │                                                            │
 feature/x ──PR──▶ dev ──────────────merge──────────────▶ main               │
    │            │                                        │                   │
    │            │ push                                tag vX.Y.Z              │
    ▼            ▼                                        ▼                   │
 PIPELINE 1   PIPELINE 2                              PIPELINE 3            │
 Build&Smoke  Build complet                           Build versionné       │
    │            │                                        │                   │
    └────────────┴──────────────── Jenkins ───────────────┘                   │
                        │                                                     │
                 docker build / run / smoke / archiveArtifacts                │
                        ▼                                                     │
                 artefacts archivés (logs, smoke, rapport)                    │
                 └────────────────────────────────────────────────────────────┘
```

## Les 3 pipelines (exigence énoncé : ≥ 3 pipelines, ≥ 6 stages)

| # | Pipeline | Jenkinsfile | Trigger | Stages |
|---|---|---|---|---|
| 1 | Build & Smoke sur PR | `ci/Jenkinsfile.pr` | Pull Request vers `dev` | Checkout → Setup → Build → Run (Docker) → Smoke Test → Archive Artifacts → Cleanup |
| 2 | Build complet | `ci/Jenkinsfile.dev` | push sur `dev` | idem + **parallélisation Python 3.11 / 3.12** (Setup & Build en `parallel`) |
| 3 | Build versionné | `ci/Jenkinsfile.release` | tag `vX.Y.Z` | idem + vérification que la version servie = version release |

## Rôle de chaque stage

1. **Checkout** — `checkout scm` : récupère le commit exact (PR / push / tag) ; log git pour la traçabilité.
2. **Setup** — environnement Python : venv + dépendances. Sur le pipeline 2, ×2 en parallèle (Python 3.11 et 3.12 dans des conteneurs `python:3.x-slim`).
3. **Build** — tests pytest (rapport JUnit) puis `docker build` multi-stage (logs capturés dans `artifacts/`).
4. **Run (Docker)** — `docker run -d` du conteneur fraîchement construit sur le port 3000.
5. **Smoke Test** — `scripts/smoke.sh` interroge `/health` : **exit 0 = Passed, exit 1 = Failed** ; le résultat est écrit dans `artifacts/`.
6. **Archive Artifacts** — `archiveArtifacts artifacts/**` : logs de build, résultats smoke, rapport de pipeline, rapports pytest.
7. **Cleanup** — suppression du conteneur et de l'image de test ; répété dans `post { always }` pour ne jamais laisser un port bloqué, même en cas d'échec.

## Dockerisation

- **Multi-stage** : stage *builder* (pip install) → stage *runtime* (`python:3.12-slim`) ne récupérant que `/install` → image finale minimale.
- Utilisateur **non-root** (`appuser`), `HEALTHCHECK` natif, `COPY VERSION` pour le versioning.
- `.dockerignore` réduit le contexte de build (`.git`, tests, docs exclus) → builds plus rapides.

## Versioning

- `VERSION` à la racine = **source unique de vérité** (lu par l'API `/version`, le Makefile et le pipeline release).
- Tags Git `vX.Y.Z` (SemVer) → déclenchent le pipeline 3, qui vérifie que la version **servie** par le conteneur est bien celle du tag.
