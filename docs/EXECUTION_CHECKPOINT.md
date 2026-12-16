# Point de reprise de l'exécution

Mis à jour le 16 décembre 2026. À lire en premier pour reprendre le travail.

## Mission en cours
**Aucune.** La Mission 015, jusqu'à V1.0, est **terminée** le 16 décembre 2026 (ADR-086, plan `plans/V1.0-GLOBAL-PLAN.md` validé le 15 décembre 2026).

| Élément | État |
|---|---|
| Version en cours | Aucune ; V1.0.0 en production |
| Lot en cours | Aucun |
| Schéma | v18 (`data_v18.drift`) ; migrations depuis v7 à v17 testées (données fictives, interruption, sauvegardes) |
| Version | 1.0.0+6 |
| Décisions prises | DM-01 à DM-08, DM-10 à DM-13, DM-15 à DM-21 |
| Décisions restantes | DM-09 (appliquée, à confirmer), DM-14 (non bloquante) |
| Production | 1.0.0+6 en usage réel, installée le 16 décembre 2026 et vérifiée par le propriétaire ; aucune installation sans autorisation explicite (la fusion d'une PR n'autorise pas l'installation) |

Mission précédente : la Mission 011 (POR, ADR-082) est **close**.

## État
| Élément | État |
|---|---|
| Version en production | 1.0.0+6, tag `v1.0.0` (`efa9b8f`), APK sha256 `0b8b9721…c58e`, certificat `2B:96:E9:87:…:E8:0B` |
| `main` | `efa9b8f` (PR #35), puis documentation |
| Tests | 827 réussis, 5 ignorés (local, V1.0-4) |
| Téléphone de production | Pixel 4a (Android 14) : APK signé installé ; données réelles saisies par le propriétaire |
| Second téléphone | S20-3R (Android 8.1) : nettoyé le 15 décembre 2026, aucune variante installée |
| Référence | `V1.0_DELIVERY.md` |

## Règles en vigueur
- **Protection de la production** (`MAINTENANCE.md` §1), entre autres :
  - aucun accès à la base ni à l'écran de production ;
  - ne jamais demander la clé de récupération ni les secrets de signature ;
  - aucune désinstallation sans autorisation explicite.
- **Correctifs V0.2.x** : uniquement après signalement classé (P0 à P4) et validation du propriétaire. Livraison selon `RELEASE_PROCEDURE.md`.
- **Autonomie encadrée** (ADR-086) : implémentation des US autorisées, branches, PR, CI et fusion des PR intermédiaires conformes ; validation humaine pour les points de la Mission 015 §12. Hors périmètre jusqu'à V1.0 : backend, Contabo, synchronisation, IA externe, RAG, web, investissements, version publique.
- Push et PR autorisés par la Mission 015 ; jamais de force push ni de réécriture d'historique.

## Échéances
- 2 janvier 2027 : réévaluation des exceptions (MNT-007) **sans objet**, les trois exceptions sont retirées (ADR-087).
- **8 février 2027** : fin du premier cycle complet, puis bilan de la phase d'observation.

## Décisions à demander au propriétaire
- confirmer DM-09 (graphiques sans bibliothèque) ; DM-14 quand il le souhaite ;
- priorités après le bilan d'observation.

## Prochaine action précise
Aucune en cours. Suivre les signalements (`KNOWN_ISSUES.md`), puis faire le bilan du 8 février 2027. **Ne pas commencer V1.1 sans accord explicite.**
