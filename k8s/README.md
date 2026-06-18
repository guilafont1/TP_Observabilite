# Module 10 – Déploiement Kubernetes (Bonus)

## Option A – Manifests fournis (kubectl)

```bash
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/otel-collector-configmap.yaml
kubectl apply -f k8s/otel-collector-deployment.yaml
kubectl apply -f k8s/otel-collector-service.yaml
kubectl get pods -n observability
kubectl get svc -n observability
```

Vérification :

```bash
kubectl port-forward -n observability svc/otel-collector 4318:4318 8889:8889
curl http://localhost:8889/metrics
```

## Option B – Helm (comme dans le TP)

```bash
helm repo add open-telemetry https://open-telemetry.github.io/opentelemetry-helm-charts
helm repo update
helm install otel-collector open-telemetry/opentelemetry-collector -n observability --create-namespace
kubectl get pods -n observability
```

## Métriques Kubernetes à observer

Une fois le cluster instrumenté (kubelet stats, cAdvisor, ou OTel K8s receiver) :

| Dimension | Exemples |
|-----------|----------|
| Pods | CPU, mémoire, redémarrages |
| Nodes | Capacité, pression disque |
| Containers | Usage ressources par conteneur |
| Namespaces | Agrégation par namespace |

## Prérequis

- `kubectl` configuré sur un cluster (minikube, kind, Docker Desktop K8s)
- `helm` pour l'option B
