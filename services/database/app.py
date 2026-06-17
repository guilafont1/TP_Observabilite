import time

from flask import Flask

app = Flask(__name__)


@app.route("/query")
def query():
    time.sleep(0.05)
    return {"database": "ok", "rows": [{"id": 1, "name": "item"}]}


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5003)
