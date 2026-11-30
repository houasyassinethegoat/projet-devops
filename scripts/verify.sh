#!/usr/bin/env bash
# verify.sh — Auto-diagnostic du projet (contribution : pipeline 3 / release)
#
# Usage : bash scripts/verify.sh
# Verifie en 15 points : fichiers requis, coherence des liens entre fichiers
# (Jenkinsfile <-> scripts <-> VERSION), syntaxes, tests pytest, et la presence
# du tag de release sur GitHub. Tout doit etre OK avant la soutenance.
# ============================================================================
set -u
cd "$(dirname "$0")/.."   # toujours execute depuis la racine du depot

OK=0; NOK=0
check() {
  label="$1"; shift
  if "$@" >/dev/null 2>&1; then
    echo "  OK   $label"; OK=$((OK+1))
  else
    echo "  FAIL $label"; NOK=$((NOK+1))
  fi
}

BRANCHE=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "hors depot")
echo "=== Verification du projet - branche : $BRANCHE ==="
echo ""

echo "[1/5] Fichiers requis"
check "VERSION"                               test -f VERSION
check "Dockerfile"                            test -f Dockerfile
check "ci/Jenkinsfile.release"                test -f ci/Jenkinsfile.release
check "scripts/smoke.sh"                      test -f scripts/smoke.sh
check "scripts/pipeline_report.py"            test -f scripts/pipeline_report.py

echo "[2/5] Coherence du contenu"
check "VERSION au format X.Y.Z"               grep -qE '^[0-9]+\.[0-9]+\.[0-9]+$' VERSION
NB_STAGES=$(grep -c "stage(" ci/Jenkinsfile.release 2>/dev/null || echo 0)
check "Jenkinsfile.release : 6 stages ou plus ($NB_STAGES trouves)" test "$NB_STAGES" -ge 6
check "Jenkinsfile appelle scripts/smoke.sh"  grep -q "scripts/smoke.sh" ci/Jenkinsfile.release
check "Jenkinsfile appelle pipeline_report"   grep -q "pipeline_report.py" ci/Jenkinsfile.release
check "Dockerfile copie VERSION"              grep -q "COPY VERSION" Dockerfile
check "README mentionne le pipeline release"  grep -q "Jenkinsfile.release" README.md

echo "[3/5] Syntaxes"
check "smoke.sh (bash -n)"                    bash -n scripts/smoke.sh
check "pipeline_report.py (py_compile)"       python -m py_compile scripts/pipeline_report.py

echo "[4/5] Tests unitaires"
check "pytest : tous les tests passent"       python -m pytest -q

echo "[5/5] Tag de release sur GitHub"
TAG="v$(tr -d '[:space:]' < VERSION 2>/dev/null || echo 0.0.0)"
check "tag $TAG present sur origin"           bash -c "git ls-remote --tags origin 2>/dev/null | grep -q refs/tags/${TAG}\$"

echo ""
if [ "$NOK" -eq 0 ]; then
  echo "Resultat : $OK verifications OK - tout est vert, pret pour la soutenance."
else
  echo "Resultat : $OK OK, $NOK a corriger. Indices :"
  echo "  - module pytest/flask absent ?  -> pip install -r requirements.txt"
  echo "  - tag absent ?                  -> git tag -a $TAG -m \"Release $TAG\" && git push origin $TAG"
  echo "  - fichier manquant ?            -> ta PR est-elle fusionnee dans dev/main ?"
fi
