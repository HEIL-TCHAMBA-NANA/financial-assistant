# Point de reprise de l'exécution

Mis à jour le 15 décembre 2026. À lire en premier pour reprendre le travail.

## Mission en cours
**Aucune mission de développement.** La Mission 011 (POR, ADR-082) est **close** :
- V0.2.1 validée par le propriétaire ;
- données réelles autorisées et mises en service.

Phase actuelle : **maintenance et observation en usage réel**, validée par le propriétaire jusqu'au **8 février 2027** (`MAINTENANCE.md` §5). Missions précédentes, dont la 011 (POR), toutes closes. On attend les retours du propriétaire.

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
- **Pas d'initiative** : ne pas commencer V0.3, V0.4, V0.5, le backend, la synchronisation, l'IA, le RAG ni le web. Backlog de maintenance MNT-001 à MNT-007 enregistré (`BACKLOG.md`) : aucune implémentation sans autorisation.
- **Aucun push** sans autorisation du propriétaire.

## Échéances
- **2 janvier 2027** : réévaluation des trois exceptions de sécurité (MNT-007), correction des dépendances privilégiée, aucun renouvellement automatique. Échéance dure : 6 janvier 2027 (la CI échoue ensuite).
- **8 février 2027** : fin du premier cycle complet, puis bilan de la phase d'observation.

## Décisions à demander au propriétaire
- suppression éventuelle des bases conservées après restauration (KI-006) ;
- priorités après observation.

## Prochaine action précise
Attendre les retours d'usage du propriétaire. Pour chaque retour : classer, inscrire dans `KNOWN_ISSUES.md`, proposer un correctif V0.2.x, puis attendre la validation.
