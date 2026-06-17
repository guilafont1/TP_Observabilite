# TP OpenTelemetry – Modules 1 à 6

Travaux pratiques d'observabilité : déploiement de la stack, instrumentation applicative, traces distribuées et collecte de métriques.

## Avancement

| Module | Sujet | Statut |
|--------|-------|--------|
| 1 | Découverte OpenTelemetry | Fait |
| 2 | Plateforme (Jaeger, Prometheus, Grafana) | Fait |
| 3 | OpenTelemetry Collector | Fait |
| 4 | Instrumentation Flask simple | Fait |
| 5 | Traces distribuées (frontend → backend → database) | Fait |
| 6 | Collecte métriques → Prometheus | Fait |
| 7+ | Dashboards Grafana, logs, incident SRE… | À faire |

## Architecture déployée

```
                    ┌─────────────┐
                    │  frontend   │ :5001
                    └──────┬──────┘
                           │ HTTP
                    ┌──────▼──────┐
                    │   backend   │ :5002
                    └──────┬──────┘
                           │ HTTP
                    ┌──────▼──────┐
                    │  database   │ :5003
                    └──────┬──────┘
                           │ OTLP (traces + métriques)
                    ┌──────▼──────────────┐
                    │  OTel Collector     │ :4317/:4318
                    └──┬──────────────┬───┘
                       │              │
                ┌──────▼──────┐  ┌────▼────────┐
                │   Jaeger    │  │ Prometheus  │ :8889/metrics
                │   :16686    │  │   :9090     │
                └─────────────┘  └──────┬──────┘
                                        │
                                 ┌──────▼──────┐
                                 │   Grafana   │ :3000
                                 └─────────────┘
```

## Structure du projet

```
TP_Observabilite/
├── app.py                      # App Flask simple (Module 4)
├── services/
│   ├── frontend/app.py         # Service frontend (Module 5)
│   ├── backend/app.py          # Service backend (Module 5)
│   └── database/app.py         # Service database simulé (Module 5)
├── otel.yaml                   # Config Collector (traces → Jaeger, métriques → Prometheus)
├── docker-compose.yml          # Stack observabilité
├── prometheus/prometheus.yml   # Scrape Prometheus + OTel Collector
├── module1-reponses.md         # Réponses théoriques (Module 1)
├── requirements.txt
├── test_trace.py               # Validation rapide Module 4
└── scripts/
    ├── start-app.ps1           # Lance l'app simple (Module 4)
    ├── start-services.ps1      # Lance les 3 services (Module 5)
    └── generate-traffic.ps1    # Génère du trafic (Modules 5 & 6)
```

---

## Prérequis

- Docker Desktop démarré
- Python 3 (`py` sur Windows)
- Ports libres : `16686`, `9090`, `3000`, `4317`, `4318`, `8889`, `5001`–`5003`

---

## Démarrage rapide (Modules 5 & 6)

```powershell
cd c:\Users\julie\Documents\TP_Observabilite

# 1. Stack observabilité
docker compose up -d

# 2. Environnement Python (première fois)
py -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
opentelemetry-bootstrap -a install

# 3. Services distribués (3 fenêtres cmd)
.\scripts\start-services.ps1

# 4. Générer du trafic
.\scripts\generate-traffic.ps1
```

---

## Détail par module

### Module 1 – Découverte d'OpenTelemetry

Réponses aux 3 questions de réflexion : [module1-reponses.md](module1-reponses.md)

- Pourquoi les logs seuls ne suffisent plus
- Différence monitoring vs observabilité
- Importance des traces distribuées

---

### Module 2 – Plateforme d'observabilité

Services déployés via `docker-compose.yml` :

| Service | URL | Identifiants |
|---------|-----|--------------|
| Jaeger | http://localhost:16686 | — |
| Prometheus | http://localhost:9090 | — |
| Grafana | http://localhost:3000 | admin / admin |

```powershell
docker compose up -d
docker compose ps
```

---

### Module 3 – OpenTelemetry Collector

Fichier `otel.yaml` — composants :

| Composant | Rôle |
|-----------|------|
| **Receiver** `otlp` | Reçoit traces et métriques (gRPC :4317, HTTP :4318) |
| **Exporter** `debug` | Affiche les traces dans les logs Docker |
| **Exporter** `otlp/jaeger` | Envoie les traces vers Jaeger (Module 5) |
| **Exporter** `prometheus` | Expose les métriques sur `:8889` (Module 6) |
| **Pipeline** `traces` | `otlp` → `debug` + `jaeger` |
| **Pipeline** `metrics` | `otlp` → `prometheus` |

```powershell
docker logs -f otel-collector
```

---

### Module 4 – Instrumentation Flask simple

Application minimale `app.py` retournant `Hello OTel`.

```powershell
.\scripts\start-app.ps1
curl http://localhost:5000
docker logs otel-collector --tail 20
```

Validation sans serveur :

```powershell
$env:OTEL_EXPORTER_OTLP_ENDPOINT = "http://localhost:4318"
$env:OTEL_SERVICE_NAME = "flask-hello-otel"
$env:OTEL_TRACES_EXPORTER = "otlp"
opentelemetry-instrument python test_trace.py
```

---

### Module 5 – Traces distribuées

Architecture simulée conforme au TP :

```
frontend (:5001) → backend (:5002) → database (:5003)
```

Chaque service est instrumenté automatiquement (`opentelemetry-instrument`). Les appels HTTP propagent le contexte de trace (Trace ID partagé).

**Lancement :**

```powershell
.\scripts\start-services.ps1
.\scripts\generate-traffic.ps1
```

**Analyse dans Jaeger** (http://localhost:16686) :

1. Sélectionner le service `frontend`
2. Cliquer **Find Traces**
3. Ouvrir une trace et observer :
   - **Trace ID** : identifiant unique de la requête bout-en-bout
   - **Span ID** : identifiant de chaque opération
   - **Parent Span** : span appelant (ex. `GET /` du frontend)
   - **Child Span** : spans enfants (appels HTTP vers backend, puis database)
   - **Durée** : temps total vs temps par service (identifier les goulots)

Exemple de chaîne de spans attendue :

```
frontend  GET /
  └── backend  GET /data
        └── database  GET /query
```

---

### Module 6 – Collecte des métriques

**Modifications apportées :**

1. `otel.yaml` — ajout exporter `prometheus` + pipeline `metrics`
2. `docker-compose.yml` — exposition du port `8889`
3. `prometheus/prometheus.yml` — scrape du job `otel` sur `otel-collector:8889`
4. Applications — `OTEL_METRICS_EXPORTER=otlp` pour envoyer les métriques au Collector

**Vérifications :**

```powershell
# Métriques brutes du Collector
curl http://localhost:8889/metrics

# Dans Prometheus (http://localhost:9090)
# Requêtes utiles :
#   http_server_duration_milliseconds_count
#   http_server_duration_milliseconds_bucket
#   http_server_active_requests
```

| Métrique TP | Équivalent OpenTelemetry |
|-------------|--------------------------|
| request_count | `http_server_duration_milliseconds_count` |
| request_duration | `http_server_duration_milliseconds` (histogramme) |
| error_rate | ratio de réponses 5xx sur `http_server_duration_*` |
| cpu_usage / memory_usage | métriques hôte (modules avancés / Module 7 SRE) |

**Cible Prometheus :**

```powershell
# Vérifier que le scrape OTel est UP
Invoke-RestMethod http://localhost:9090/api/v1/targets | Select-Object -ExpandProperty data | Select-Object -ExpandProperty activeTargets | Where-Object { $_.scrapePool -eq "otel" }
```

---

## Interfaces web

| Outil | URL | Ce qu'on y voit (modules 1-6) |
|-------|-----|-------------------------------|
| Jaeger | http://localhost:16686 | Traces distribuées `frontend` / `backend` / `database` |
| Prometheus | http://localhost:9090 | Métriques HTTP des services (job `otel`) |
| Grafana | http://localhost:3000 | Installé, dashboards au Module 7 |
| Collector metrics | http://localhost:8889/metrics | Endpoint Prometheus du Collector |

---

## Arrêt

```powershell
# Fermer les fenêtres cmd des services Python
docker compose down
```

---

## Suite du TP

- **Module 7** : dashboards Grafana (applicatif + SRE, SLI/SLA)
- **Module 8** : collecte des logs
- **Module 9** : investigation d'incident SRE (RCA)
- **Module 10** : déploiement Kubernetes (bonus)
