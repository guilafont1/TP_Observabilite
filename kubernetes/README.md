# Module 10 – Déploiement Kubernetes (Bonus)

Déploiement du OpenTelemetry Collector via Helm, conforme au TP.

## Prérequis

- `kubectl` configuré sur un cluster (minikube, kind, Docker Desktop K8s…)
- `helm` 3.x installé

## Étapes

```bash
# 1. Ajouter le dépôt Helm
helm repo add open-telemetry https://open-telemetry.github.io/opentelemetry-helm-charts
helm repo update

# 2. Déployer le Collector
helm install otel-collector open-telemetry/opentelemetry-collector \
  -f kubernetes/values-otel-collector.yaml \
  --namespace observability \
  --create-namespace

# 3. Vérification
kubectl get pods -n observability
kubectl get svc -n observability
```

## Métriques Kubernetes à observer

Une fois le collector déployé avec les receivers `kubeletstats` / `k8s_cluster` (config avancée) :

| Dimension | Exemples |
|-----------|----------|
| **Pods** | `k8s_pod_cpu_usage`, état des pods |
| **Nodes** | capacité CPU/mémoire des nœuds |
| **Containers** | usage par conteneur |
| **Namespaces** | agrégation par namespace |

## Fichiers

- `values-otel-collector.yaml` — values Helm adaptées au TP (receivers OTLP, exporters debug + prometheus)

## Notes

- Ce module est un **bonus** : le TP complet (modules 1-9) fonctionne sans Kubernetes.
- Adapter `values-otel-collector.yaml` selon votre cluster (storage class, ingress, etc.).
