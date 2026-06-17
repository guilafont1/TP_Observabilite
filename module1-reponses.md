# Module 1 – Découverte d'OpenTelemetry

## Concepts fondamentaux

| Pilier | Rôle |
|--------|------|
| **Logs** | Événements textuels horodatés (erreurs, debug, audit) |
| **Métriques** | Mesures numériques agrégées dans le temps (CPU, latence, débit) |
| **Traces** | Parcours d'une requête à travers les services (spans liés par Trace ID) |

### Architecture OpenTelemetry

```
Application → OpenTelemetry SDK → OpenTelemetry Collector → Backend (Jaeger, Prometheus, Grafana…)
```

Le **SDK** instrumente le code (auto ou manuel). Le **Collector** reçoit, transforme et route les signaux. Les **backends** stockent et visualisent.

---

## Questions de réflexion

### 1. Pourquoi les logs seuls ne suffisent-ils plus ?

Les logs isolés ne donnent qu'une vue locale et désordonnée d'un système distribué. Dans une architecture microservices, une requête traverse plusieurs services : corréler manuellement des milliers de lignes de log devient impraticable. Les logs ne capturent pas non plus les agrégations temporelles (taux d'erreur, percentiles de latence) ni le graphe de dépendances entre services. Ils restent indispensables pour le détail contextuel, mais doivent être complétés par des métriques (vue globale) et des traces (parcours bout-en-bout).

### 2. Quelle est la différence entre monitoring et observabilité ?

Le **monitoring** consiste à surveiller des métriques prédéfinies et à déclencher des alertes quand des seuils sont dépassés. On sait *quoi* surveiller à l'avance.

L'**observabilité** va plus loin : capacité à comprendre l'état interne d'un système à partir de ses sorties (logs, métriques, traces), y compris pour des problèmes **non anticipés**. On peut poser des questions ad hoc (« pourquoi cette requête met 2 s ? », « quel service est en cause ? ») sans avoir instrumenté ce scénario précisément.

### 3. Pourquoi les traces distribuées sont-elles devenues indispensables ?

Avec les architectures distribuées (microservices, conteneurs, serverless), une requête utilisateur traverse plusieurs processus et réseaux. Sans traces distribuées, il est impossible de reconstituer le chemin complet, d'identifier le goulot d'étranglement ou de mesurer la latence par service. Les traces (Trace ID, Span ID, parent/child) permettent de visualiser la chronologie, les dépendances et les temps d'attente réseau — essentiel pour le débogage et l'analyse d'incidents SRE.
