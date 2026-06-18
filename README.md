# TP OpenTelemetry

Travaux pratiques d'observabilité : OpenTelemetry, Jaeger, Prometheus, Grafana.

## Documentation

**Toute la trace d'avancement est dans un seul fichier :**

👉 **[AVANCEMENT.md](AVANCEMENT.md)**

Contenu : progression modules 1–10, théorie, commandes, validation, RCA, Kubernetes, checklist.

## Démarrage rapide

```powershell
docker compose up -d
.\scripts\start-services.ps1
.\scripts\generate-traffic.ps1
```

| Outil | URL |
|-------|-----|
| Jaeger | http://localhost:16686 |
| Prometheus | http://localhost:9090 |
| Grafana | http://localhost:3000 (admin / admin) |
