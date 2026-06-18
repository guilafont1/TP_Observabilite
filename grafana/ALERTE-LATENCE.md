# Exercice complémentaire 2 – Alerte Grafana latence > 500 ms

## Création manuelle (recommandé)

1. Ouvrir http://localhost:3000 → **Alerting** → **Alert rules** → **New alert rule**
2. Requête Prometheus :
   ```promql
   histogram_quantile(0.95, sum(rate(http_server_duration_milliseconds_bucket{job=~"frontend|backend|database"}[5m])) by (le))
   ```
3. Condition : **IS ABOVE** `500`
4. For : `1m`
5. Titre : `Latence P95 > 500ms`

## Test

```powershell
.\scripts\simulate-incident.ps1
```

L'alerte doit se déclencher quand le service `database` est en mode incident (`INCIDENT_MODE=true`).
