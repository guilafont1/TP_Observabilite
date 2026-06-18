# Module 4 - Démarrage de l'application Flask instrumentée
$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $Root

if (-not (Test-Path ".venv")) {
    py -m venv .venv
}

& .\.venv\Scripts\Activate.ps1
pip install -q -r requirements.txt
opentelemetry-bootstrap -a install

$env:OTEL_EXPORTER_OTLP_ENDPOINT = "http://localhost:4318"
$env:OTEL_SERVICE_NAME = "flask-hello-otel"
$env:OTEL_TRACES_EXPORTER = "otlp"
$env:OTEL_METRICS_EXPORTER = "otlp"
$env:OTEL_LOGS_EXPORTER = "otlp"
$env:OTEL_EXPORTER_OTLP_PROTOCOL = "http/protobuf"

Write-Host "Démarrage sur http://localhost:5000 (OTLP -> $env:OTEL_EXPORTER_OTLP_ENDPOINT)"
opentelemetry-instrument python app.py
