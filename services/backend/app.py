import os

import requests
from flask import Flask

app = Flask(__name__)
DATABASE_URL = os.getenv("DATABASE_URL", "http://localhost:5003")


@app.route("/data")
def get_data():
    response = requests.get(f"{DATABASE_URL}/query", timeout=5)
    return response.json()


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5002)
