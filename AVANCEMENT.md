# TP OpenTelemetry – Document d'avancement

> Travaux pratiques **Installation, Utilisation et Exploitation** (14h)  
> **Document unique** : progression, théorie, validation, incident SRE, Kubernetes.

---

## Progression globale

```
Module  1  [████████████████████] 100 %  Découverte OTel
Module  2  [████████████████████] 100 %  Plateforme (Jaeger, Prometheus, Grafana)
Module  3  [████████████████████] 100 %  OTel Collector
Module  4  [████████████████████] 100 %  Instrumentation Flask
Module  5  [████████████████████] 100 %  Traces distribuées
Module  6  [████████████████████] 100 %  Métriques → Prometheus
Module  7  [████████████████████] 100 %  Dashboards Grafana
Module  8  [████████████████████] 100 %  Collecte des logs
Module  9  [████████████████████] 100 %  Investigation incident SRE (RCA)
Module 10  [████████████████████] 100 %  Kubernetes / Helm (bonus)
```

| # | Module | Durée | Statut | Livrable |
|---|--------|-------|--------|----------|
| 1 | Découverte OpenTelemetry | 1h | ✅ | Section [Module 1](#module-1--découverte-dopentelemetry) |
| 2 | Plateforme d'observabilité | 2h | ✅ | `docker-compose.yml` |
| 3 | OTel Collector | 2h | ✅ | `otel.yaml` |
| 4 | Instrumentation Flask | 2h | ✅ | `app.py`, `scripts/start-app.ps1` |
| 5 | Traces distribuées | 2h | ✅ | `services/` |
| 6 | Métriques Prometheus | 1h30 | ✅ | `prometheus/prometheus.yml` |
| 7 | Dashboards Grafana | 1h30 | ✅ | `grafana/dashboards/` |
| 8 | Collecte des logs | 1h | ✅ | pipeline `logs` dans `otel.yaml` |
| 9 | Incident SRE | 1h | ✅ | Section [Module 9](#module-9--investigation-incident-sre-rca) |
| 10 | Kubernetes (bonus) | 2h | ✅ | Section [Module 10](#module-10--kubernetes-bonus) |

### Compétences validées

- [x] Comprendre l'architecture OpenTelemetry
- [x] Installer un OpenTelemetry Collector
- [x] Instrumenter une application
- [x] Collecter métriques, logs et traces
- [x] Exporter vers Jaeger
- [x] Exporter vers Prometheus
- [x] Construire des dashboards Grafana
- [x] Corréler logs, métriques et traces
- [x] Réaliser une investigation SRE
- [x] Déployer OpenTelemetry sur Kubernetes (bonus)

### Exercices complémentaires

| # | Exercice | Statut |
|---|----------|--------|
| 1 | Exporter traces vers Jaeger | ✅ `otlp/jaeger` dans `otel.yaml` |
| 2 | Alerte Grafana latence > 500 ms | ✅ Section [Alerte Grafana](#alerte-grafana--latence-p95--500-ms) |
| 3 | Multi-services inter-connectés | ✅ frontend → backend → database |
| 4 | Dashboard supervision production | ✅ `tp-production.json` |

---

## Architecture

```
  frontend:5001 ──► backend:5002 ──► database:5003
         │                │                 │
         └────────────────┴─────────────────┘
                          │ OTLP (traces, métriques, logs)
                   OTel Collector :4317/:4318/:8889
                    ┌──────┼──────┐
                    ▼      ▼      ▼
                 Jaeger  Prom  debug(logs)
                 :16686  :8889
                           │
                      Prometheus :9090
                           │
                      Grafana :3000
```

### Rôle des applications simulées

| Service | Port | Rôle | Routes |
|---------|------|------|--------|
| **frontend** | 5001 | Interface utilisateur | `GET /`, `GET /slow` |
| **backend** | 5002 | Logique métier | `GET /data` |
| **database** | 5003 | Base de données simulée | `GET /query` |

---

## Démarrage rapide

```powershell
cd c:\Users\julie\Documents\TP_Observabilite

docker compose up -d

# Python (première fois)
py -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
opentelemetry-bootstrap -a install

.\scripts\start-services.ps1
.\scripts\generate-traffic.ps1
.\scripts\trigger-incident.ps1   # module 9
```

### Interfaces

| Outil | URL | Identifiants |
|-------|-----|--------------|
| Jaeger | http://localhost:16686 | — |
| Prometheus | http://localhost:9090 | — |
| Grafana | http://localhost:3000 | admin / admin |
| Collector metrics | http://localhost:8889/metrics | — |

### Structure du projet

```
TP_Observabilite/
├── AVANCEMENT.md              # Ce document
├── app.py                     # Module 4
├── otel.yaml                  # Modules 3, 6, 8
├── docker-compose.yml         # Module 2+
├── services/                  # Modules 5, 8, 9
├── prometheus/prometheus.yml  # Module 6
├── grafana/                   # Module 7
├── k8s/                       # Module 10 (kubectl)
├── kubernetes/                # Module 10 (Helm)
└── scripts/
```

---

## Checklist de validation

| Étape | Action | Résultat attendu |
|-------|--------|------------------|
| 1 | `docker compose up -d` | 5 conteneurs UP |
| 2 | `.\scripts\start-services.ps1` | 3 fenêtres cmd |
| 3 | `.\scripts\generate-traffic.ps1` | 20× OK |
| 4 | Jaeger → service `frontend` | Traces 5 spans |
| 5 | Prometheus → `sum(http_server_duration_milliseconds_count)` | Valeur > 0 |
| 6 | Grafana → TP → Dashboard Applicatif | Courbes visibles |
| 7 | `.\scripts\trigger-incident.ps1` | Latence ~2 s |
| 8 | `docker logs otel-collector` | Traces + logs |

---

## Module 1 – Découverte d'OpenTelemetry

### Concepts fondamentaux

| Pilier | Rôle |
|--------|------|
| **Logs** | Événements textuels horodatés (erreurs, debug, audit) |
| **Métriques** | Mesures numériques agrégées (CPU, latence, débit) |
| **Traces** | Parcours d'une requête (spans liés par Trace ID) |

```
Application → OpenTelemetry SDK → OTel Collector → Backend (Jaeger, Prometheus, Grafana)
```

### Questions de réflexion

**1. Pourquoi les logs seuls ne suffisent-ils plus ?**  
Dans un système distribué, corréler manuellement des milliers de logs est impraticable. Les logs ne donnent ni agrégations temporelles ni graphe de dépendances. Ils restent utiles pour le détail, mais doivent être complétés par métriques et traces.

**2. Monitoring vs observabilité ?**  
Le **monitoring** surveille des métriques prédéfinies avec des seuils. L'**observabilité** permet de comprendre des problèmes non anticipés en posant des questions ad hoc sur l'état interne du système.

**3. Pourquoi les traces distribuées ?**  
Une requête traverse plusieurs services. Sans traces (Trace ID, Span ID, parent/child), impossible de reconstituer le parcours, identifier le goulot ou mesurer la latence par service.

---

## Module 2 – Plateforme d'observabilité

**Réalisé** : Jaeger, Prometheus, Grafana, node-exporter via `docker-compose.yml`.

```powershell
docker compose up -d
docker compose ps
```

---

## Module 3 – OpenTelemetry Collector

**Réalisé** : `otel.yaml` avec receiver OTLP (`0.0.0.0`), pipelines traces/metrics/logs.

| Composant | Config |
|-----------|--------|
| Receiver | `receivers.otlp` |
| Exporters | `debug`, `otlp/jaeger`, `prometheus` |
| Pipelines | `traces`, `metrics`, `logs` |

```powershell
docker logs -f otel-collector
```

---

## Module 4 – Instrumentation Flask

**Réalisé** : `app.py`, `opentelemetry-instrument`, export OTLP.

```powershell
.\scripts\start-app.ps1
curl http://localhost:5000
```

---

## Module 5 – Traces distribuées

**Réalisé** : 3 services instrumentés, propagation HTTP, export Jaeger.

```
frontend  GET /
  └── backend  GET /data
        └── database  GET /query
```

```powershell
.\scripts\start-services.ps1
.\scripts\generate-traffic.ps1
# Jaeger → service "frontend" → Find Traces
```

---

## Module 6 – Collecte des métriques

**Réalisé** : exporter `prometheus` sur `:8889`, scrape job `otel`, `OTEL_METRICS_EXPORTER=otlp`.

| Métrique TP | PromQL |
|-------------|--------|
| request_count | `http_server_duration_milliseconds_count` |
| request_duration | `http_server_duration_milliseconds_bucket` |
| error_rate | ratio `http_status_code=~"5.."` |

```powershell
curl http://localhost:8889/metrics
# Prometheus : sum(http_server_duration_milliseconds_count)
```

---

## Module 7 – Dashboards Grafana

**Réalisé** :
- Datasource Prometheus auto-provisionnée (`uid: prometheus-tp-tp`)
- **TP - Dashboard Applicatif** : requêtes, latence P50, erreurs, débit
- **TP - Dashboard SRE** : CPU, mémoire, SLI, latence P95, SLA 99.9 %
- **TP - Supervision Production** (exercice 4)

```powershell
# Grafana → Dashboards → dossier TP
# Plage : Last 15 minutes + trafic actif
.\scripts\generate-traffic.ps1
```

> **Important** : utiliser le label `exported_job` (frontend, backend, database), pas `job` (qui vaut `otel`).

```promql
sum(rate(http_server_duration_milliseconds_count{exported_job="frontend"}[5m]))
histogram_quantile(0.95, sum(rate(http_server_duration_milliseconds_bucket{exported_job=~"frontend|backend|database"}[5m])) by (le, exported_job))
```

### Alerte Grafana – Latence P95 > 500 ms

1. http://localhost:3000 → **Alerting** → **Alert rules** → **New alert rule**
2. Requête :
   ```promql
   histogram_quantile(0.95, sum(rate(http_server_duration_milliseconds_bucket{exported_job=~"frontend|backend|database"}[5m])) by (le))
   ```
3. Condition : **IS ABOVE** `500`, durée **1m**
4. Test : `.\scripts\trigger-incident.ps1`

---

## Module 8 – Collecte des logs

**Réalisé** : pipeline `logs` dans `otel.yaml`, logging Python, `OTEL_LOGS_EXPORTER=otlp`.

### Corrélation Logs / Traces / Métriques

```
         Trace ID
              │
    ┌─────────┼─────────┐
    ▼         ▼         ▼
  Logs     Traces   Métriques
```

| Pilier | Question | Outil |
|--------|----------|-------|
| Métriques | Y a-t-il un problème ? | Prometheus / Grafana |
| Traces | Où est le problème ? | Jaeger |
| Logs | Pourquoi ? | `docker logs otel-collector` |

```powershell
docker logs otel-collector 2>&1 | Select-String "LogRecord|frontend|database" | Select-Object -Last 20
```

---

## Module 9 – Investigation incident SRE (RCA)

### Scénario

Latence : **50 ms → 2 secondes** via la route `GET /slow` → `?slow=1` → `database sleep(2.0)`.

```powershell
.\scripts\trigger-incident.ps1
```

### Description de l'incident

**Symptôme** : latence brutale ~50 ms → ~2 s.  
**Impact** : dégradation UX, risque de timeouts.  
**Détection** : dashboard SRE + alerte Grafana P95 > 500 ms.

### Chronologie

| Heure | Événement |
|-------|-----------|
| T+0 | Fonctionnement nominal (~50 ms) |
| T+1 | Requêtes `/slow` déclenchées |
| T+2 | P95 > 500 ms dans Prometheus |
| T+3 | Jaeger : span `database GET /query` ~2000 ms |
| T+4 | Logs : `Latence elevee detectee sur database` |

### Cause racine

Service **database** : `sleep(2.0)` quand `?slow=1`. Span problématique : **`GET /query`** (~2000 ms).

### Analyse Jaeger

1. Service `frontend` → **Find Traces**
2. Ouvrir une trace lente
3. Observer : Trace ID commun, span `database` = goulot

### Actions correctives

1. Supprimer/désactiver la route `/slow` en production
2. Ajouter des timeouts côté backend
3. Vérifier P95 < 500 ms dans Grafana

### Actions préventives

- Alerte Grafana P95 > 500 ms
- Dashboards SRE (SLI/SLA 99.9 %)
- Traces distribuées pour identifier le service fautif
- Logs corrélés par Trace ID
- Circuit breaker sur appels inter-services

---

## Module 10 – Kubernetes (bonus)

### Option A – kubectl

```bash
kubectl apply -f k8s/
kubectl get pods -n observability
kubectl port-forward -n observability svc/otel-collector 4318:4318 8889:8889
```

Fichiers : `k8s/namespace.yaml`, `otel-collector-configmap.yaml`, `otel-collector-deployment.yaml`, `otel-collector-service.yaml`.

### Option B – Helm

```bash
helm repo add open-telemetry https://open-telemetry.github.io/opentelemetry-helm-charts
helm repo update
helm install otel-collector open-telemetry/opentelemetry-collector \
  -f kubernetes/values-otel-collector.yaml \
  -n observability --create-namespace
kubectl get pods -n observability
```

### Métriques K8s à observer

| Dimension | Exemples |
|-----------|----------|
| Pods | CPU, mémoire, redémarrages |
| Nodes | Capacité, pression disque |
| Containers | Usage par conteneur |
| Namespaces | Agrégation par namespace |

**Prérequis** : `kubectl` + cluster (minikube, kind, Docker Desktop K8s), `helm` pour l'option B.

---

## Arrêt

```powershell
docker compose down
```

---

## Suite (hors TP)

Stack moderne recommandée : **Tempo + Loki + Prometheus + Grafana** pour la production Kubernetes.
