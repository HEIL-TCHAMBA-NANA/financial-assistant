# Point de reprise de l'exécution

Mis à jour le 16 décembre 2026. À lire en premier pour reprendre le travail.

## Mission en cours
**Mission 015 — jusqu'à V1.0** (ADR-086, plan `plans/V1.0-GLOBAL-PLAN.md` validé le 15 décembre 2026).

| Élément | État |
|---|---|
| Version en cours | V0.5 (coach et discipline) ; V0.3 et V0.4 complètes et fusionnées |
| Lot en cours | V0.5-1 (moteur de règles, centre d'alertes) sur `feat/v0.5-1-alertes` ; implémenté, PR à fusionner après CI |
| Schéma | v15 (`coach_v15.drift`) ; migrations depuis v7 à v14 testées (données fictives, interruption, sauvegardes) |
| Version | 0.3.0+5 |
| Décisions prises | DM-01 à DM-08, DM-10, DM-11, DM-13, DM-15, DM-17 à DM-19, DM-21 |
| Décisions restantes | DM-09 (appliquée, à confirmer), DM-12, DM-14, DM-16, DM-20 (`DECISIONS_PENDING.md`) |
| Production | V0.2.2+3 en usage réel, installée le 15 décembre 2026 et vérifiée par le propriétaire ; aucune installation sans autorisation explicite (la fusion d'une PR n'autorise pas l'installation) |

Mission précédente : la Mission 011 (POR, ADR-082) est **close**.

## État
| Élément | État |
|---|---|
| Version en production | 0.2.2+3, tag `v0.2.2` (`0646a3e`), APK sha256 `7301553c…8a2a`, certificat `2B:96:E9:87:…:E8:0B` |
| `main` | `e4ae5f5` (PR #28) |
| Tests | 723 réussis, 3 ignorés (local, V0.5-1) |
| Téléphone de production | Pixel 4a (Android 14) : APK signé installé ; données réelles saisies par le propriétaire |
| Second téléphone | S20-3R (Android 8.1) : nettoyé le 15 décembre 2026, aucune variante installée |
| Référence | `V0.2.1_FINAL_REPORT.md` |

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
- installation de V0.3 et V0.4 sur le Pixel, après sauvegarde ;
- priorités après observation.

## Prochaine action précise
Fusionner V0.5-1 si la CI est verte. Puis V0.5-2 : intentions d'achat, capacité, priorité et délais de réflexion (US-090 à 095, DM-17), schéma v16. Un ADR précède le code. Ensuite V0.5-3 : discipline, habitudes et bilans (US-020, 096, 098 à 104, DM-18), versets (DM-19).
