@echo off
cd /d "%~dp0.."
call .venv\Scripts\activate.bat
set OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318
set OTEL_SERVICE_NAME=flask-hello-otel
set OTEL_TRACES_EXPORTER=otlp
set OTEL_EXPORTER_OTLP_PROTOCOL=http/protobuf
opentelemetry-instrument python app.py
