# Module 5 - Démarre les 3 services distribués (frontend, backend, database)
$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $Root

if (-not (Test-Path ".venv")) {
    py -m venv .venv
}

& .\.venv\Scripts\Activate.ps1
$env:PIP_DISABLE_PIP_VERSION_CHECK = "1"

if (-not (Test-Path ".venv\.bootstrap-done")) {
    Write-Host "Installation des dependances (premiere fois)..."
    pip install -q -r requirements.txt
    opentelemetry-bootstrap -a install 2>$null
    New-Item -Path ".venv\.bootstrap-done" -ItemType File -Force | Out-Null
}

$otelEnv = @(
    "set OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318",
    "set OTEL_TRACES_EXPORTER=otlp",
    "set OTEL_METRICS_EXPORTER=otlp",
    "set OTEL_EXPORTER_OTLP_PROTOCOL=http/protobuf"
) -join "&& "

function Start-OtelService {
    param(
        [string]$Name,
        [string]$AppPath,
        [int]$Port
    )

    $cmd = "$otelEnv && set OTEL_SERVICE_NAME=$Name && opentelemetry-instrument python $AppPath"
    Start-Process cmd -ArgumentList "/k", $cmd -WorkingDirectory $Root
    Write-Host "  $Name -> http://localhost:$Port"
}

Write-Host "Demarrage des services distribues (Module 5)..."
Start-OtelService -Name "database" -AppPath "services\database\app.py" -Port 5003
Start-Sleep -Seconds 2
Start-OtelService -Name "backend" -AppPath "services\backend\app.py" -Port 5002
Start-Sleep -Seconds 2
Start-OtelService -Name "frontend" -AppPath "services\frontend\app.py" -Port 5001
Write-Host ""
Write-Host "3 fenetres cmd ouvertes. Puis : .\scripts\generate-traffic.ps1"
Write-Host "Jaeger : http://localhost:16686"
