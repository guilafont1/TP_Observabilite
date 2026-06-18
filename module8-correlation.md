# Module 8 – Corrélation Logs / Traces / Métriques

## Pipeline logs activé

Dans `otel.yaml` :

```yaml
logs:
  receivers: [otlp]
  exporters: [debug/logs]
```

Les applications envoient leurs logs via `OTEL_LOGS_EXPORTER=otlp` et `OTEL_PYTHON_LOG_CORRELATION=true`.

## Génération de logs applicatifs

Chaque service Flask émet des logs structurés :

| Service | Exemple de log |
|---------|----------------|
| frontend | `Requete recue sur frontend GET /` |
| backend | `Appel database slow=False url=...` |
| database | `Execution requete database slow=True delay=2.00s` |

## Relation entre les trois piliers

```
         Trace ID (ex: abc123...)
              │
    ┌─────────┼─────────┐
    ▼         ▼         ▼
  Logs     Traces   Métriques
  (détail) (parcours) (agrégats)
```

| Pilier | Question à laquelle il répond | Outil |
|--------|------------------------------|-------|
| **Métriques** | « Y a-t-il un problème ? » (latence P95, taux d'erreur) | Prometheus / Grafana |
| **Traces** | « Où est le problème ? » (quel service, quel span) | Jaeger |
| **Logs** | « Pourquoi ? » (contexte, paramètres, messages) | Collector (`docker logs otel-collector`) |

## Vérification

```powershell
.\scripts\start-services.ps1
.\scripts\generate-traffic.ps1
docker logs otel-collector 2>&1 | Select-String -Pattern "LogRecord|frontend|database" | Select-Object -Last 20
```

Les logs OTLP apparaissent dans les logs du Collector avec le même `trace_id` que la trace Jaeger correspondante.

## Investigation croisée (Module 9)

1. **Grafana** : alerte latence P95 > 500 ms
2. **Jaeger** : ouvrir la trace lente, identifier le span `database GET /query`
3. **Logs** : retrouver `Latence elevee detectee sur database` avec le même Trace ID
