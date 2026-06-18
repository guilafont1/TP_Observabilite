import logging
import time

from flask import Flask, request

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(name)s %(message)s")
logger = logging.getLogger(__name__)

app = Flask(__name__)


@app.route("/query")
def query():
    slow = request.args.get("slow") == "1"
    delay = 2.0 if slow else 0.05
    logger.info("Execution requete database slow=%s delay=%.2fs", slow, delay)
    time.sleep(delay)
    if slow:
        logger.warning("Latence elevee detectee sur database (%.0f ms)", delay * 1000)
    return {"database": "ok", "rows": [{"id": 1, "name": "item"}]}


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5003)
