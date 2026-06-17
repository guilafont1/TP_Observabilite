"""Validation rapide de l'instrumentation (Module 4)."""
import time

from app import app

client = app.test_client()
client.get("/")
time.sleep(5)
