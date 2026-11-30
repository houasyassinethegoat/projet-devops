"""Smoke test : vérifie que l'API répond correctement.

Usage : python smoke_test.py <url_base> <fichier_resultat>
Code de sortie : 0 = PASSED, 1 = FAILED
"""
import sys
import time
import urllib.request

CHECKS = [
    ("/health", 200, "OK"),
    ("/", 200, "Hello DevOps"),
    ("/version", 200, "version"),
]


def check(base, path, status, expected, retries=15, delay=1):
    """Réessaie quelques secondes : le serveur met un instant à démarrer."""
    last = "pas de réponse"
    for _ in range(retries):
        try:
            with urllib.request.urlopen(base + path, timeout=3) as r:
                body = r.read().decode()
                if r.status == status and expected in body:
                    return True, f"{path} -> {r.status}"
                last = f"{path} -> {r.status}, contenu inattendu"
        except Exception as e:
            last = f"{path} -> {e}"
        time.sleep(delay)
    return False, last


def main():
    base = sys.argv[1] if len(sys.argv) > 1 else "http://localhost:3000"
    out = sys.argv[2] if len(sys.argv) > 2 else "smoke.txt"
    lines, ok = [], True
    for path, status, expected in CHECKS:
        passed, msg = check(base, path, status, expected)
        lines.append(f"[{'PASSED' if passed else 'FAILED'}] {msg}")
        ok = ok and passed
    lines.append(f"SMOKE RESULT: {'PASSED' if ok else 'FAILED'}")
    report = "\n".join(lines)
    print(report)
    with open(out, "w", encoding="utf-8") as f:
        f.write(report + "\n")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())