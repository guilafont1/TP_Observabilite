# TP OpenTelemetry – Journal d'avancement

> Travaux pratiques **Installation, Utilisation et Exploitation** (14h)  
> Document de suivi : ce qui a été fait, module par module, avec les commandes de validation.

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

| # | Module | Durée TP | Statut | Livrable principal |
|---|--------|----------|--------|-------------------|
| 1 | Découverte OpenTelemetry | 1h | ✅ Fait | `module1-reponses.md` |
| 2 | Plateforme d'observabilité | 2h | ✅ Fait | `docker-compose.yml` |
| 3 | OTel Collector | 2h | ✅ Fait | `otel.yaml` |
| 4 | Instrumentation Flask | 2h | ✅ Fait | `app.py`, `scripts/start-app.ps1` |
| 5 | Traces distribuées | 2h | ✅ Fait | `services/frontend|backend|database/` |
| 6 | Métriques Prometheus | 1h30 | ✅ Fait | pipeline `metrics`, scrape `otel` |
| 7 | Dashboards Grafana | 1h30 | ✅ Fait | `grafana/dashboards/`, alerte latence |
| 8 | Collecte des logs | 1h | ✅ Fait | pipeline `logs`, `module8-correlation.md` |
| 9 | Incident SRE | 1h | ✅ Fait | `module9-rca.md`, `simulate-incident.ps1` |
| 10 | Kubernetes (bonus) | 2h | ✅ Fait | `kubernetes/values-otel-collector.yaml` |

### Compétences validées (PDF)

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
| 2 | Alerte Grafana latence > 500 ms | ✅ procédure `grafana/ALERTE-LATENCE.md` |
| 3 | Second service + appels inter-services | ✅ architecture 3 services |
| 4 | Dashboard supervision production | ✅ dashboards Applicatif + SRE |

---

## Architecture finale

```
  frontend:5001 ──► backend:5002 ──► database:5003
         │                │                 │
         └────────────────┴─────────────────┘
                          │ OTLP (traces, métriques, logs)
                   OTel Collector :4317/:4318
                    ┌──────┼──────┐
                    ▼      ▼      ▼
                 Jaeger  Prom  debug(logs)
                 :16686  :8889
                           │
                      Prometheus :9090
                           │
                      Grafana :3000
```

---

## Démarrage rapide

```powershell
cd c:\Users\julie\Documents\TP_Observabilite

# Stack Docker (Jaeger, Prometheus, Grafana, Collector, node-exporter)
docker compose up -d

# Python (première fois)
py -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
opentelemetry-bootstrap -a install

# Services applicatifs (3 fenêtres cmd)
.\scripts\start-services.ps1

# Trafic
.\scripts\generate-traffic.ps1

# Incident SRE (module 9)
.\scripts\simulate-incident.ps1
```

### Interfaces

| Outil | URL | Identifiants |
|-------|-----|--------------|
| Jaeger | http://localhost:16686 | — |
| Prometheus | http://localhost:9090 | — |
| Grafana | http://localhost:3000 | admin / admin |
| Métriques Collector | http://localhost:8889/metrics | — |

---

## Structure du projet

```
TP_Observabilite/
├── README.md                         # Ce journal d'avancement
├── module1-reponses.md               # Module 1 – théorie
├── module8-correlation.md            # Module 8 – corrélation logs/traces/métriques
├── module9-rca.md                    # Module 9 – document RCA
├── app.py                            # Module 4 – Flask simple
├── otel.yaml                         # Modules 3, 6, 8 – config Collector
├── docker-compose.yml                # Module 2+ – stack complète
├── services/
│   ├── common.py                     # Logging corrélé (modules 8-9)
│   ├── frontend/app.py               # Module 5
│   ├── backend/app.py
│   └── database/app.py               # Module 9 – mode incident
├── prometheus/prometheus.yml         # Module 6 – scrape otel + node
├── grafana/
│   ├── provisioning/                 # Module 7 – datasource, dashboards, alertes
│   └── dashboards/                   # Dashboards Applicatif + SRE
├── kubernetes/                       # Module 10 – Helm
│   ├── README.md
│   └── values-otel-collector.yaml
└── scripts/
    ├── start-app.ps1                 # Module 4
    ├── start-services.ps1            # Modules 5-8
    ├── generate-traffic.ps1          # Modules 5-6
    └── simulate-incident.ps1         # Module 9
```

---

## Trace d'avancement détaillée

### ✅ Module 1 – Découverte d'OpenTelemetry

**Objectif** : comprendre logs, métriques, traces et l'architecture OTel.

**Réalisé** :
- Réponses aux 3 questions de réflexion du PDF
- Schéma Application → SDK → Collector → Backend

**Fichier** : [`module1-reponses.md`](module1-reponses.md)

**Validation** : lecture et reprise des concepts en module 5.

---

### ✅ Module 2 – Plateforme d'observabilité

**Objectif** : déployer Jaeger, Prometheus, Grafana.

**Réalisé** :
- `docker-compose.yml` avec les 3 services (+ node-exporter en module 7)
- Ports exposés : 16686, 9090, 3000

**Validation** :
```powershell
docker compose up -d
docker compose ps
# Jaeger   → http://localhost:16686
# Prom     → http://localhost:9090
# Grafana  → http://localhost:3000
```

---

### ✅ Module 3 – OpenTelemetry Collector

**Objectif** : installer et configurer le Collector (receiver, exporter, pipeline).

**Réalisé** :
- Image `otel/opentelemetry-collector-contrib`
- `otel.yaml` : receiver OTLP sur `0.0.0.0` (compatible Docker Windows)
- Pipelines `traces`, `metrics`, `logs` (évolution modules 6 et 8)

**Composants identifiés** :

| Composant | Fichier / section |
|-----------|-------------------|
| Receiver | `receivers.otlp` |
| Exporter | `exporters.debug`, `otlp/jaeger`, `prometheus` |
| Pipeline | `service.pipelines` |

**Validation** :
```powershell
docker logs -f otel-collector
```

---

### ✅ Module 4 – Instrumentation Flask

**Objectif** : instrumenter une app Flask et envoyer des traces au Collector.

**Réalisé** :
- `app.py` — endpoint `Hello OTel`
- `opentelemetry-bootstrap -a install`
- `opentelemetry-instrument python app.py`
- Variables OTLP configurées

**Validation** :
```powershell
.\scripts\start-app.ps1
curl http://localhost:5000
docker logs otel-collector --tail 20   # span GET /
```

---

### ✅ Module 5 – Traces distribuées

**Objectif** : architecture `frontend → backend → database`, analyse Jaeger.

**Réalisé** :
- 3 services Flask instrumentés avec propagation de contexte HTTP
- Export traces vers Jaeger (`otlp/jaeger`)
- Scripts `start-services.ps1`, `generate-traffic.ps1`

**Chaîne de spans attendue** :
```
frontend  GET /
  └── backend  GET /data
        └── database  GET /query
```

**Validation** :
```powershell
.\scripts\start-services.ps1
.\scripts\generate-traffic.ps1
# Jaeger → service "frontend" → Find Traces
# Observer Trace ID, Span ID, parent/child, durée
```

---

### ✅ Module 6 – Collecte des métriques

**Objectif** : exporter métriques vers Prometheus via le Collector.

**Réalisé** :
- Exporter `prometheus` sur `0.0.0.0:8889`
- Pipeline `metrics` dans `otel.yaml`
- Scrape job `otel` dans `prometheus/prometheus.yml`
- `OTEL_METRICS_EXPORTER=otlp` sur les applications

**Métriques observables** :

| Métrique TP | PromQL / métrique OTel |
|-------------|------------------------|
| request_count | `http_server_duration_milliseconds_count` |
| request_duration | `http_server_duration_milliseconds_bucket` |
| error_rate | ratio `5xx` / total |
| cpu_usage / memory | `node_*` (node-exporter, module 7) |

**Validation** :
```powershell
curl http://localhost:8889/metrics
# Prometheus → query : sum(http_server_duration_milliseconds_count)
```

---

### ✅ Module 7 – Dashboards Grafana

**Objectif** : dashboards applicatif et SRE, SLI/SLA, alerte latence.

**Réalisé** :
- Provisioning automatique Prometheus comme datasource
- Dashboard **TP - Dashboard Applicatif** : requêtes, latence, erreurs, débit
- Dashboard **TP - Dashboard SRE** : CPU, mémoire, disponibilité, erreur, latence P95, SLI, SLA 99.9 %
- Alerte **Latence P95 > 500 ms** — procédure dans [`grafana/ALERTE-LATENCE.md`](grafana/ALERTE-LATENCE.md) (exercice complémentaire 2)
- `node-exporter` pour métriques hôte

**Fichiers** :
- `grafana/provisioning/datasources/prometheus.yml`
- `grafana/dashboards/tp-applicatif.json`
- `grafana/dashboards/tp-sre.json`
- `grafana/ALERTE-LATENCE.md`

**Validation** :
```powershell
docker compose up -d
# Grafana → Dashboards → dossier TP → TP - Dashboard Applicatif
# Garder les services Python actifs + .\scripts\generate-traffic.ps1
# Plage temporelle : Last 15 minutes
```

> **Note Grafana** : les métriques applicatives utilisent le label `exported_job` (frontend, backend, database), pas `job` (qui vaut `otel` = scrape Prometheus). Datasource UID : `prometheus-tp-tp`.

**Requêtes PromQL utiles** :
```promql
sum(rate(http_server_duration_milliseconds_count{exported_job="frontend"}[5m]))
histogram_quantile(0.95, sum(rate(http_server_duration_milliseconds_bucket{exported_job=~"frontend|backend|database"}[5m])) by (le, exported_job))
```

---

### ✅ Module 8 – Collecte des logs

**Objectif** : pipeline logs OTLP, logs applicatifs, corrélation avec traces/métriques.

**Réalisé** :
- Pipeline `logs` dans `otel.yaml` → exporter `debug`
- Logging Python avec `trace=` et `span=` (`services/common.py`)
- `OTEL_LOGS_EXPORTER=otlp`
- Document de corrélation

**Fichiers** : `module8-correlation.md`, `services/common.py`

**Validation** :
```powershell
.\scripts\generate-traffic.ps1
docker logs otel-collector 2>&1 | Select-String "Logs|database|frontend"
# Logs stdout des services : trace ID visible
```

---

### ✅ Module 9 – Investigation incident SRE

**Objectif** : simuler latence 50 ms → 2 s, produire un RCA.

**Réalisé** :
- Route `/slow` sur frontend → propagation `?slow=1` → database `sleep(2.0)`
- Scripts `trigger-incident.ps1` et `simulate-incident.ps1`
- Document RCA complet

**Fichiers** : `module9-rca.md`, `scripts/trigger-incident.ps1`, `scripts/simulate-incident.ps1`

**Validation** :
```powershell
.\scripts\trigger-incident.ps1
# Jaeger  → trace lente, span database ~2000 ms
# Grafana → dashboard SRE, latence P95 en hausse
# Lire   → module9-rca.md
```

---

### ✅ Module 10 – Kubernetes (bonus)

**Objectif** : déployer le Collector via Helm.

**Réalisé** :
- `kubernetes/values-otel-collector.yaml` + `kubernetes/README.md` (Helm)
- Manifests kubectl dans `k8s/` (namespace, ConfigMap, Deployment, Service)

**Validation Helm** (avec cluster K8s) :
```bash
helm repo add open-telemetry https://open-telemetry.github.io/opentelemetry-helm-charts
helm install otel-collector open-telemetry/opentelemetry-collector \
  -f kubernetes/values-otel-collector.yaml -n observability --create-namespace
kubectl get pods -n observability
```

**Validation kubectl** :
```bash
kubectl apply -f k8s/
kubectl get pods -n observability
```

---

## Checklist de validation (tout le TP)

| Étape | Commande / action | Résultat attendu |
|-------|-------------------|------------------|
| 1 | `docker compose up -d` | 5 conteneurs UP |
| 2 | `.\scripts\start-services.ps1` | 3 fenêtres cmd ouvertes |
| 3 | `.\scripts\generate-traffic.ps1` | 20× OK |
| 4 | Jaeger → service `frontend` | Traces avec 5 spans |
| 5 | Prometheus → `sum(http_server_duration_milliseconds_count)` | Valeur > 0 |
| 6 | Grafana → TP → Dashboard Applicatif | Courbes visibles |
| 7 | `.\scripts\trigger-incident.ps1` | Latence ~2 s dans Jaeger |
| 8 | `docker logs otel-collector` | Traces + logs OTLP |

## Arrêt de l'environnement

```powershell
# Fermer les fenêtres cmd Python
docker compose down
```

---

## Prochaines étapes (hors TP)

Stack moderne recommandée par le PDF : **Tempo + Loki + Prometheus + Grafana** pour un environnement Kubernetes de production.
