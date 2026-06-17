# Génération de trafic pour les modules 5 et 6
$ErrorActionPreference = "Stop"

Write-Host "Generation de trafic vers frontend (x20)..."
1..20 | ForEach-Object {
    try {
        $r = Invoke-RestMethod -Uri "http://localhost:5001/" -TimeoutSec 10
        Write-Host "  [$_] OK - $($r.frontend)"
    } catch {
        Write-Host "  [$_] ERREUR - $($_.Exception.Message)"
    }
    Start-Sleep -Milliseconds 200
}

Write-Host ""
Write-Host "Verifier :"
Write-Host "  Jaeger     -> http://localhost:16686  (service: frontend)"
Write-Host "  Prometheus -> http://localhost:9090   (job: otel)"
Write-Host "  Metriques  -> http://localhost:8889/metrics"
