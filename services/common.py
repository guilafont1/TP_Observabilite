import logging
import os


def setup_logging(service_name: str) -> logging.Logger:
    level = os.getenv("LOG_LEVEL", "INFO").upper()
    logging.basicConfig(
        level=level,
        format="%(asctime)s %(levelname)s [service=%(name)s trace=%(otelTraceID)s span=%(otelSpanID)s] %(message)s",
    )
    return logging.getLogger(service_name)
