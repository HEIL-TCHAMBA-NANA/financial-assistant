# Point de reprise de l'exécution

Mis à jour le 15 décembre 2026. À lire en premier pour reprendre le travail.

## Mission en cours
**Mission 014 — préparation du plan jusqu'à V1.0** (15 décembre 2026) : plan proposé dans `plans/V1.0-GLOBAL-PLAN.md`, **en attente de validation** ; aucun code applicatif modifié. Décisions DM-01 à DM-20 à prendre selon les lots.

Mission précédente : la Mission 011 (POR, ADR-082) est **close** :
- V0.2.1 validée par le propriétaire ;
- données réelles autorisées et mises en service.

Production : **maintenance et observation en usage réel** jusqu'au **8 février 2027**, en parallèle du développement (Mission 014 : l'observation ne bloque plus).

## État
| Élément | État |
|---|---|
| Version en production | 0.2.1+2, tag `v0.2.1` (`6dbea9f`), APK sha256 `38859b93…f49b`, certificat `2B:96:E9:87:…:E8:0B` |
| `main` | `e4e37f0` (PR #14) ; PR #1 à #14 fusionnées |
| Tests | 552 réussis, 3 ignorés |
| Téléphone de production | Pixel 4a (Android 14) : APK signé installé ; données réelles saisies par le propriétaire |
| Second téléphone | S20-3R (Android 8.1) : nettoyé le 15 décembre 2026, aucune variante installée |
| Référence | `V0.2.1_FINAL_REPORT.md` |

## Règles en vigueur
- **Protection de la production** (`MAINTENANCE.md` §1), entre autres :
  - aucun accès à la base ni à l'écran de production ;
  - ne jamais demander la clé de récupération ni les secrets de signature ;
  - aucune désinstallation sans autorisation explicite.
- **Correctifs V0.2.x** : uniquement après signalement classé (P0 à P4) et validation du propriétaire. Livraison selon `RELEASE_PROCEDURE.md`.
- **Pas d'initiative** : aucune implémentation (V0.2.x, V0.3 à V1.0) avant la validation du plan global. Hors périmètre jusqu'à V1.0 : backend, Contabo, synchronisation, IA externe, RAG, web, investissements, version publique.
- **Aucun push** sans autorisation du propriétaire.

## Échéances
- **2 janvier 2027** : réévaluation des trois exceptions de sécurité (MNT-007), correction des dépendances privilégiée, aucun renouvellement automatique. Échéance dure : 6 janvier 2027 (la CI échoue ensuite).
- **8 février 2027** : fin du premier cycle complet, puis bilan de la phase d'observation.

## Décisions à demander au propriétaire
- suppression éventuelle des bases conservées après restauration (KI-006) ;
- priorités après observation.

## Prochaine action précise
Attendre la validation du plan `plans/V1.0-GLOBAL-PLAN.md` et les premières décisions (DM-01, DM-15, puis V0.2.2). En parallèle, traiter les retours d'usage : classer, inscrire dans `KNOWN_ISSUES.md`, proposer un correctif V0.2.x. Échéance de sécurité : 2 janvier 2027 (MNT-007).
