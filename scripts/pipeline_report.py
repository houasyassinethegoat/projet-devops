#!/usr/bin/env python3
"""Génère artifacts/pipeline-report.md — rapport d'exécution du pipeline.

Appelé par les Jenkinsfiles avant le stage « Archive Artifacts » afin
d'archiver un récapitulatif lisible du build (exigence énoncé :
« rapport de pipeline » parmi les artefacts).
Aucune dépendance externe : uniquement la bibliothèque standard.
"""
import os
from datetime import datetime, timezone
from pathlib import Path

CHAMPS = [
    ("Build number", "BUILD_NUMBER"),
    ("Job", "JOB_NAME"),
    ("Branche / tag", "GIT_BRANCH"),
    ("Tag déclencheur", "TAG_NAME"),
    ("Commit", "GIT_COMMIT"),
    ("URL du build", "BUILD_URL"),
    ("Image Docker", "IMAGE_NAME"),
]


def main() -> None:
    out_dir = Path("artifacts")
    out_dir.mkdir(exist_ok=True)

    lines = [
        "# Rapport de pipeline — projet-devops",
        "",
        f"Généré le : {datetime.now(timezone.utc).isoformat()}",
        "",
    ]
    for label, var in CHAMPS:
        lines.append(f"- **{label}** : `{os.environ.get(var, 'n/a')}`")

    smoke = out_dir / "smoke-result.txt"
    if smoke.exists():
        lines += ["", "## Smoke test", "", "```", smoke.read_text(encoding="utf-8"), "```"]

    report = out_dir / "pipeline-report.md"
    report.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"[report] écrit : {report}")


if __name__ == "__main__":
    main()
