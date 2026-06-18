# Module 9 - Simule l'incident de latence (50ms -> 2s)
$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $Root

Write-Host "=== Simulation incident SRE (Module 9) ==="
Write-Host ""

# Arreter le service database existant
Get-NetTCPConnection -LocalPort 5003 -ErrorAction SilentlyContinue |
    ForEach-Object { Stop-Process -Id $_.OwningProcess -Force -ErrorAction SilentlyContinue }

Start-Sleep -Seconds 2

$otelEnv = @(
    "set PYTHONPATH=$Root",
    "set OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318",
    "set OTEL_TRACES_EXPORTER=otlp",
    "set OTEL_METRICS_EXPORTER=otlp",
    "set OTEL_LOGS_EXPORTER=otlp",
    "set OTEL_EXPORTER_OTLP_PROTOCOL=http/protobuf",
    "set OTEL_SERVICE_NAME=database",
    "set INCIDENT_MODE=true"
) -join "&& "

$cmd = "$otelEnv && opentelemetry-instrument python -m services.database.app"
Start-Process cmd -ArgumentList "/k", $cmd -WorkingDirectory $Root

Write-Host "Database relancee en mode INCIDENT (delay=2s)"
Start-Sleep -Seconds 5

Write-Host "Generation de trafic..."
1..10 | ForEach-Object {
    try {
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        Invoke-RestMethod http://localhost:5001/ -TimeoutSec 15 | Out-Null
        $sw.Stop()
        Write-Host "  [$_] latence ~$($sw.ElapsedMilliseconds) ms"
    } catch {
        Write-Host "  [$_] ERREUR"
    }
}

Write-Host ""
Write-Host "Analyser :"
Write-Host "  Jaeger     -> http://localhost:16686  (trace lente, span database)"
Write-Host "  Grafana    -> http://localhost:3000   (dashboard SRE, alerte)"
Write-Host "  RCA        -> module9-rca.md"
Write-Host ""
Write-Host "Retour normal : fermer database et relancer .\scripts\start-services.ps1"
