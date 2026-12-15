# Point de reprise de l'exécution

Mis à jour le 15 décembre 2026. À lire en premier pour reprendre le travail.

## Mission en cours
**Mission 015 — jusqu'à V1.0** (ADR-086, plan `plans/V1.0-GLOBAL-PLAN.md` validé le 15 décembre 2026).

| Élément | État |
|---|---|
| Version en cours | V0.2.2 (maintenance) |
| Lot en cours | Plan documentaire (PR `docs/plan-v1.0`), puis V0.2.2 : MNT-007, MNT-001, MNT-002, MNT-005 |
| Décisions prises | DM-01, DM-15 |
| Décisions restantes | DM-02 à DM-14, DM-16 à DM-20 (`DECISIONS_PENDING.md`). Prochain groupe bloquant : groupe 2, au début de V0.3-1 |
| Production | V0.2.1+2 en usage réel ; aucune installation sans autorisation explicite |

Mission précédente : la Mission 011 (POR, ADR-082) est **close**.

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
