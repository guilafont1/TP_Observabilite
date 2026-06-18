# Module 9 – Root Cause Analysis (RCA)

## Description de l'incident

**Symptôme** : la latence des requêtes utilisateur est passée brutalement de ~50 ms à ~2 secondes.

**Impact** : toutes les requêtes passant par `frontend → backend → database` sont ralenties. L'expérience utilisateur se dégrade fortement (temps de réponse perçu comme inacceptable).

**Détection** : alerte Grafana « Latence P95 > 500 ms » + observation du dashboard SRE.

---

## Chronologie

| Heure (simulation) | Événement |
|--------------------|-----------|
| T+0 | Fonctionnement nominal — database répond en ~50 ms |
| T+1 | Activation du mode incident (`INCIDENT_MODE=true` sur database) |
| T+2 | Premières requêtes lentes détectées dans Prometheus |
| T+3 | Alerte Grafana déclenchée (P95 > 500 ms) |
| T+4 | Analyse Jaeger : span `GET /query` du service `database` = ~2000 ms |
| T+5 | Logs : `Execution requete SQL simulee (delay=2.00s, incident=True)` |
| T+6 | Cause identifiée — désactivation du mode incident |

---

## Cause racine

Le service **database** (`services/database/app.py`) simule une requête SQL avec un délai configurable :

- **Normal** : `time.sleep(0.05)` → 50 ms
- **Incident** : `time.sleep(2.0)` → 2000 ms quand `INCIDENT_MODE=true`

Le goulot d'étranglement se situe sur le span **`GET /query`** du service `database`. Les spans parent (`backend`, `frontend`) héritent de cette latence.

---

## Analyse dans Jaeger

1. Ouvrir http://localhost:16686
2. Service : `frontend` → **Find Traces**
3. Sélectionner une trace lente (> 1 s)
4. Observer :
   - **Trace ID** : identifiant commun aux 3 services
   - **Span problématique** : `database` / `GET /query` (~2000 ms)
   - **Parent spans** : `backend GET /data` (~2010 ms), `frontend GET /` (~2020 ms)

---

## Impact utilisateur

- Temps de réponse frontend : ~50 ms → ~2 s (**×40**)
- Débit potentiellement réduit (connexions occupées plus longtemps)
- Risque de timeouts si seuil < 2 s

---

## Actions correctives

1. Désactiver `INCIDENT_MODE` et redémarrer le service database
2. Vérifier le retour à la normale dans Grafana (P95 < 100 ms)
3. Confirmer dans Jaeger que les nouvelles traces sont rapides

```powershell
# Arreter database, relancer sans incident
.\scripts\start-services.ps1
```

---

## Actions préventives

| Action | Objectif |
|--------|----------|
| Alerte Grafana P95 > 500 ms | Détection rapide (Exercice 2) |
| Dashboards SRE (SLI/SLA) | Suivi continu de la disponibilité |
| Traces distribuées | Identifier le service fautif en minutes |
| Logs corrélés (trace ID) | Contexte supplémentaire pour le debug |
| Timeout sur appels inter-services | Éviter la propagation en cascade |
| Sonde synthetic / healthcheck | Détecter la latence avant les utilisateurs |

---

## Reproduction de l'incident

```powershell
.\scripts\simulate-incident.ps1
```

Puis analyser dans Jaeger, Prometheus et Grafana.
