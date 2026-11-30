# Projet CI/CD – Introduction au DevOps (ISG Sousse)

Application Python (Flask) + 3 pipelines Jenkins + Docker multi-stage + smoke tests.

## Structure
```
app/main.py, tests/, requirements.txt : application du chef (ne pas écraser)
scripts/smoke_test.py  smoke test (PASSED/FAILED)
Dockerfile           multi-stage, ARG PYTHON_VERSION / APP_VERSION
Jenkinsfile.pr       pipeline 1 : PR vers dev
Jenkinsfile.dev      pipeline 2 : push sur dev
Jenkinsfile.release  pipeline 3 : tag vX.Y.Z
```

## Workflow Git
- `main` : protégée (GitHub > Settings > Branches : Require pull request + status checks)
- `dev` : intégration
- `feature/*` : une branche par fonctionnalité, PR vers `dev`

```bash
git checkout dev && git pull
git checkout -b feature/ajout-endpoint
# ... commits ...
git push -u origin feature/ajout-endpoint     # puis ouvrir une PR vers dev (déclenche pipeline 1)
# après merge dans dev -> pipeline 2 se déclenche
git checkout main && git merge dev && git push
git tag v1.0.0 && git push origin v1.0.0       # déclenche pipeline 3
```

## Configuration Jenkins
Prérequis : Jenkins avec Docker accessible (utilisateur jenkins dans le groupe docker), plugins
GitHub, GitHub Branch Source, Pipeline, Pipeline: Multibranch.

| Job | Type | Script Path | Déclencheur |
|---|---|---|---|
| app-pr | Multibranch | Jenkinsfile.pr | Discover pull requests (vers dev) |
| app-dev | Pipeline | Jenkinsfile.dev | Webhook GitHub push (branche dev) |
| app-release | Multibranch | Jenkinsfile.release | Discover tags, filtre `v*` |

Webhook GitHub : `http://<jenkins>/github-webhook/` (événements : push, pull request).
Si Jenkins est local : exposer avec ngrok ou utiliser "Scan Repository Now"/Poll SCM.

## Test local sans Jenkins
```bash
docker build --build-arg PYTHON_VERSION=3.12 -t devops-app .
docker run -d --name t devops-app
docker exec t python /app/smoke_test.py http://localhost:3000 /tmp/smoke.txt
docker rm -f t
```

## Démo passed / failed
Pour provoquer un FAILED : casser `/health` dans `app/main.py` (ex. renvoyer `"KO", 500`), ce qui fait échouer pytest et le smoke test, pousser une PR.
