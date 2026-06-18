@echo off
cd /d "%~dp0.."
call .venv\Scripts\activate.bat
set PYTHONPATH=%CD%
set OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318
set OTEL_TRACES_EXPORTER=otlp
set OTEL_METRICS_EXPORTER=otlp
set OTEL_LOGS_EXPORTER=otlp
set OTEL_EXPORTER_OTLP_PROTOCOL=http/protobuf

start "database" cmd /k "set OTEL_SERVICE_NAME=database&& opentelemetry-instrument python -m services.database.app"
timeout /t 2 /nobreak >nul
start "backend" cmd /k "set OTEL_SERVICE_NAME=backend&& opentelemetry-instrument python -m services.backend.app"
timeout /t 2 /nobreak >nul
start "frontend" cmd /k "set OTEL_SERVICE_NAME=frontend&& opentelemetry-instrument python -m services.frontend.app"

echo Services demarres. Trafic : .\scripts\generate-traffic.ps1
