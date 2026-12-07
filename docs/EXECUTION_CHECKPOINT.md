# Point de reprise de l'exécution (ADR-082)

Mis à jour le 7 décembre 2026 (V0.2.1). À lire en premier pour reprendre le travail.

## Mission en cours
Mission globale POR (ADR-082) : autonomie encadrée jusqu'à **V0.2.1**. On s'arrête à ce jalon, sans commencer V0.3.

## État
| Étape | État |
|---|---|
| A. Lot 4 | **Terminé** : PR #4 fusionnée (merge 71325f5) |
| B. Lot 5 | **Terminé** : PR #5 fusionnée (merge 5a205f8) |
| C. Clôture technique V0.1 | **Terminé** : `V0.1_TECHNICAL_CLOSURE.md` |
| D. V0.2 lot 1 | **Terminé** : PR #6 fusionnée (merge 6334b12) |
| E. V0.2 lot 2 | **Terminé** : PR #7 fusionnée (merge 6b7e35b) ; CI de `main` verte (run 47765377213) |
| F. V0.2 lot 3 | **Terminé** : PR #8 fusionnée (merge 717bbd1). CI de `main` en échec sur un test intermittent (run 47771118138), corrigé en G |
| G. V0.2.1 | **Terminé techniquement** sur `feature/v0.2.1-por`. Restent : PR, CI, fusion |

## V0.2.1 : réalisé
- Recette générale **exécutée sur le téléphone** du propriétaire (version courte décidée par lui) : `MANUAL_TESTS_V0.2.1.md`, section « Résultats ».
- Défauts R-1 à R-3 corrigés et vérifiés sur le téléphone.
- Test de lecture concurrente stabilisé.
- APK 0.2.1+2 recompilés, prod signée avec la clé de débogage.
- Dossier de livraison : `V0.2.1_DELIVERY.md`.
- Évaluation de REAL_DATA_READINESS : **données réelles non autorisées**.

## Tests
- **Automatiques :** 551 réussis, 3 ignorés (captures), analyse propre.
- **Sur téléphone :**
  - non faits : S12, S13, G11, et une partie des points A et C ;
  - tout le reste est OK (une limitation, L-1).

## Risques ouverts
- Exceptions de sécurité de compilation : échéance **6 janvier 2027**.
- Clé de base non liée à l'authentification (risque résiduel accepté par ADR-081).
- `busy_timeout` inopérant dans sqlite3mc : l'application n'ouvre qu'une seule connexion.
- Hypothèses H-1 à H-5 non validées.

## Décisions à demander au propriétaire
- H-1 à H-5 (ADR-083) ;
- transition de cycle plus courte qu'un mois (ADR-084) ;
- AC-144-01 (compensation des arrondis) ;
- limitation L-1 (masquage dès la sortie) ;
- création de la clé de signature de production (US-145) ;
- suppression des bases conservées après restauration ;
- validation de la V0.2.1 ;
- autorisation des données réelles.

## Prochaine action précise
Pousser `feature/v0.2.1-por`, ouvrir la PR, attendre une CI verte, puis fusionner si les conditions d'ADR-082 sont réunies. Ensuite **s'arrêter** : V0.2.1 est le dernier jalon de la mission, et la suite dépend des décisions du propriétaire.
