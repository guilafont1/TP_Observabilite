@echo off
cd /d "%~dp0.."
call .venv\Scripts\activate.bat

set OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318
set OTEL_TRACES_EXPORTER=otlp
set OTEL_METRICS_EXPORTER=otlp
set OTEL_EXPORTER_OTLP_PROTOCOL=http/protobuf

start "database" cmd /k "set OTEL_SERVICE_NAME=database&& opentelemetry-instrument python services\database\app.py"
timeout /t 2 /nobreak >nul
start "backend" cmd /k "set OTEL_SERVICE_NAME=backend&& opentelemetry-instrument python services\backend\app.py"
timeout /t 2 /nobreak >nul
start "frontend" cmd /k "set OTEL_SERVICE_NAME=frontend&& opentelemetry-instrument python services\frontend\app.py"

echo Services demarres. Trafic : curl http://localhost:5001
