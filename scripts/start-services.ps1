# Module 5-9 - Demarre les 3 services distribues
$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $Root

if (-not (Test-Path ".venv")) {
    py -m venv .venv
}

& .\.venv\Scripts\Activate.ps1
$env:PIP_DISABLE_PIP_VERSION_CHECK = "1"
$env:PYTHONPATH = $Root

if (-not (Test-Path ".venv\.bootstrap-done")) {
    Write-Host "Installation des dependances (premiere fois)..."
    pip install -q -r requirements.txt
    opentelemetry-bootstrap -a install 2>$null
    New-Item -Path ".venv\.bootstrap-done" -ItemType File -Force | Out-Null
}

$otelEnv = @(
    "set PYTHONPATH=$Root",
    "set OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318",
    "set OTEL_TRACES_EXPORTER=otlp",
    "set OTEL_METRICS_EXPORTER=otlp",
    "set OTEL_LOGS_EXPORTER=otlp",
    "set OTEL_EXPORTER_OTLP_PROTOCOL=http/protobuf"
) -join "&& "

function Start-OtelService {
    param(
        [string]$Name,
        [string]$Module,
        [int]$Port,
        [string]$ExtraEnv = ""
    )

    $cmd = "$otelEnv $ExtraEnv && set OTEL_SERVICE_NAME=$Name && opentelemetry-instrument python -m $Module"
    Start-Process cmd -ArgumentList "/k", $cmd -WorkingDirectory $Root
    Write-Host "  $Name -> http://localhost:$Port"
}

Write-Host "Demarrage des services distribues..."
Start-OtelService -Name "database" -Module "services.database.app" -Port 5003
Start-Sleep -Seconds 2
Start-OtelService -Name "backend" -Module "services.backend.app" -Port 5002
Start-Sleep -Seconds 2
Start-OtelService -Name "frontend" -Module "services.frontend.app" -Port 5001
Write-Host ""
Write-Host "Puis : .\scripts\generate-traffic.ps1"
Write-Host "Incident : .\scripts\simulate-incident.ps1"
