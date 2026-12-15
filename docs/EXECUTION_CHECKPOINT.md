# Point de reprise de l'exécution

Mis à jour le 15 décembre 2026. À lire en premier pour reprendre le travail.

## Mission en cours
**Mission 015 — jusqu'à V1.0** (ADR-086, plan `plans/V1.0-GLOBAL-PLAN.md` validé le 15 décembre 2026).

| Élément | État |
|---|---|
| Version en cours | V0.2.2 (maintenance) |
| Lot en cours | V0.2.2 : PR #17 et #18 fusionnées ; candidate signée prête, **non installée** ; V0.2.3 en attente de la décision DM-13 |
| Candidate | 0.2.2+3, commit `0646a3e`, sha256 `7301553cc8b9b4f9edbd9277a19d0b913c8bfce257567866c43b34b479e28a2a`, même identifiant et même certificat que la production, pas de permission INTERNET ; `~/financial-assistant-signing/releases/financial-assistant-0.2.2+3-prod.apk` |
| Schéma | v8 (`maintenance_v8.drift`) ; migration v7 → v8 testée (données fictives, interruption) |
| Version | 0.2.2+3 |
| Décisions prises | DM-01, DM-15 |
| Décisions restantes | DM-02 à DM-14, DM-16 à DM-20 (`DECISIONS_PENDING.md`). Prochain groupe bloquant : groupe 2, au début de V0.3-1 |
| Production | V0.2.1+2 en usage réel ; aucune installation sans autorisation explicite (la fusion d'une PR n'autorise pas l'installation) |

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
- **Autonomie encadrée** (ADR-086) : implémentation des US autorisées, branches, PR, CI et fusion des PR intermédiaires conformes ; validation humaine pour les points de la Mission 015 §12. Hors périmètre jusqu'à V1.0 : backend, Contabo, synchronisation, IA externe, RAG, web, investissements, version publique.
- Push et PR autorisés par la Mission 015 ; jamais de force push ni de réécriture d'historique.

## Échéances
- 2 janvier 2027 : réévaluation des exceptions (MNT-007) **sans objet**, les trois exceptions sont retirées (ADR-087).
- **8 février 2027** : fin du premier cycle complet, puis bilan de la phase d'observation.

## Décisions à demander au propriétaire
- suppression éventuelle des bases conservées après restauration (KI-006) ;
- priorités après observation.

## Prochaine action précise
Deux décisions du propriétaire : installation de la candidate 0.2.2+3 (`RELEASE_PROCEDURE.md`, sauvegarde préalable obligatoire) et politique DM-13 pour V0.2.3. Sans attendre : écran de consultation seule des copies de récupération, études MNT-003 et MNT-006.
