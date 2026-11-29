"""Petite API Flask servant de support au pipeline CI/CD."""
from flask import Flask, jsonify

app = Flask(__name__)


@app.route("/")
def home():
    return "Hello DevOps"


@app.route("/health")
def health():
    """Endpoint utilisé par le smoke test du pipeline."""
    return "OK", 200


@app.route("/version")
def version():
    return jsonify(name="projet-devops", version="1.0.0")


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=3000)