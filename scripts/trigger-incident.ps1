# Module 9 - Déclenche le scénario d'incident (latence 50 ms -> 2 s)
$ErrorActionPreference = "Stop"

Write-Host "=== Scenario incident SRE (Module 9) ==="
Write-Host "Envoi de requetes normales..."
1..5 | ForEach-Object {
    try {
        $r = Invoke-RestMethod http://localhost:5001/ -TimeoutSec 10
        Write-Host "  [normal $_] OK"
    } catch { Write-Host "  [normal $_] ERREUR" }
    Start-Sleep -Milliseconds 300
}

Write-Host ""
Write-Host "Declenchement de la latence elevee (GET /slow -> database 2s)..."
1..10 | ForEach-Object {
    try {
        Measure-Command {
            Invoke-RestMethod http://localhost:5001/slow -TimeoutSec 30 | Out-Null
        } | ForEach-Object { Write-Host ("  [slow {0}] duree: {1:N0} ms" -f $_, $_.TotalMilliseconds) }
    } catch { Write-Host "  [slow $_] ERREUR - services demarres ?" }
    Start-Sleep -Milliseconds 500
}

Write-Host ""
Write-Host "Investigation :"
Write-Host "  Jaeger  -> http://localhost:16686  (trace frontend, span database)"
Write-Host "  Grafana -> http://localhost:3000   (dashboard SRE, latence P95)"
Write-Host "  RCA     -> module9-rca.md"
