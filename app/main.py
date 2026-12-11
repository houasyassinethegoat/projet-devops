"""Petite API Flask servant de support au pipeline CI/CD."""
import os
from flask import Flask, jsonify

app = Flask(__name__)


@app.route("/")
def home():
    return "Hello DevOps"


@app.route("/healthz")
def health():
    """Endpoint utilisé par le smoke test du pipeline."""
    return "OK", 200


@app.route("/version")
def version():
    return jsonify(name="projet-devops", version=os.environ.get("APP_VERSION", "1.0.2"))


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=3000)
