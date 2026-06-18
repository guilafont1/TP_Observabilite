import logging
import os

import requests
from flask import Flask

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(name)s %(message)s")
logger = logging.getLogger(__name__)

app = Flask(__name__)
BACKEND_URL = os.getenv("BACKEND_URL", "http://localhost:5002")


@app.route("/")
def index():
    logger.info("Requete recue sur frontend GET /")
    response = requests.get(f"{BACKEND_URL}/data", timeout=10)
    logger.info("Reponse backend recue status=%s", response.status_code)
    return {"frontend": "ok", "backend": response.json()}


@app.route("/slow")
def slow():
    logger.warning("Requete lente declenchee GET /slow")
    response = requests.get(f"{BACKEND_URL}/data?slow=1", timeout=30)
    return {"frontend": "slow", "backend": response.json()}


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5001)
