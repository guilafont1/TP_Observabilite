import os

import requests
from flask import Flask

app = Flask(__name__)
BACKEND_URL = os.getenv("BACKEND_URL", "http://localhost:5002")


@app.route("/")
def index():
    response = requests.get(f"{BACKEND_URL}/data", timeout=5)
    return {"frontend": "ok", "backend": response.json()}


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5001)
