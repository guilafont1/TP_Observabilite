import logging
import os

import requests
from flask import Flask, request

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(name)s %(message)s")
logger = logging.getLogger(__name__)

app = Flask(__name__)
DATABASE_URL = os.getenv("DATABASE_URL", "http://localhost:5003")


@app.route("/data")
def get_data():
    slow = request.args.get("slow") == "1"
    url = f"{DATABASE_URL}/query" + ("?slow=1" if slow else "")
    logger.info("Appel database slow=%s url=%s", slow, url)
    response = requests.get(url, timeout=30)
    if response.status_code >= 400:
        logger.error("Erreur database status=%s", response.status_code)
    return response.json()


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5002)
