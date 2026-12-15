# Point de reprise de l'exécution

Mis à jour le 15 décembre 2026. À lire en premier pour reprendre le travail.

## Mission en cours
**Aucune mission de développement.** La Mission 011 (POR, ADR-082) est **close** :
- V0.2.1 validée par le propriétaire ;
- données réelles autorisées et mises en service.

Phase actuelle : **observation en usage réel** (`MAINTENANCE.md` §5). On attend les retours du propriétaire.

## État
| Élément | État |
|---|---|
| Version en production | 0.2.1+2, tag `v0.2.1` (`6dbea9f`), APK sha256 `38859b93…f49b`, certificat `2B:96:E9:87:…:E8:0B` |
| `main` | `1901c22` (PR #12) ; PR #1 à #12 fusionnées |
| Tests | 552 réussis, 3 ignorés |
| Téléphone de production | Pixel 4a (Android 14) : APK signé installé ; données réelles saisies par le propriétaire |
| Second téléphone | S20-3R (Android 8.1) : contient encore la prod de test (données fictives), à nettoyer avec l'accord du propriétaire |
| Référence | `V0.2.1_FINAL_REPORT.md` |

## Règles en vigueur
- **Protection de la production** (`MAINTENANCE.md` §1), entre autres :
  - aucun accès à la base ni à l'écran de production ;
  - ne jamais demander la clé de récupération ni les secrets de signature ;
  - aucune désinstallation sans autorisation explicite.
- **Correctifs V0.2.x** : uniquement après signalement classé (P0 à P4) et validation du propriétaire. Livraison selon `RELEASE_PROCEDURE.md`.
- **Pas d'initiative** : ne pas commencer V0.3, V0.4, V0.5, le backend, la synchronisation, l'IA, le RAG ni le web. Ne pas implémenter les limitations de `KNOWN_ISSUES.md` sans décision.
- **Aucun push** sans autorisation du propriétaire.

## Échéances
- **6 janvier 2027** : réévaluation des exceptions de sécurité de compilation ; sinon la CI échoue. Une prolongation exige l'accord du propriétaire.
- **8 février 2027** : fin du premier cycle complet, puis bilan de la phase d'observation.

## Décisions à demander au propriétaire
- confirmation de H3 (clé papier en deux lieux, première sauvegarde hors du téléphone) ;
- nettoyage du S20-3R ;
- suppression éventuelle des bases conservées après restauration (KI-006) ;
- priorités après observation.

## Prochaine action précise
Attendre les retours d'usage du propriétaire. Pour chaque retour : classer, inscrire dans `KNOWN_ISSUES.md`, proposer un correctif V0.2.x, puis attendre la validation.
