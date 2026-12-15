# Point de reprise de l'exécution

Mis à jour le 15 décembre 2026. À lire en premier pour reprendre le travail.

## Mission en cours
**Mission 015 — jusqu'à V1.0** (ADR-086, plan `plans/V1.0-GLOBAL-PLAN.md` validé le 15 décembre 2026).

| Élément | État |
|---|---|
| Version en cours | V0.3 (gestion budgétaire avancée) |
| Lot en cours | V0.3-1, partie B (rééquilibrage, répartition alternative, profil) sur `feat/v0.3-1b-reequilibrage-profil` |
| Schéma | v10 (`profile_v10.drift`) ; migrations depuis v7, v8 et v9 testées (données fictives, interruption, sauvegardes) |
| Version | 0.2.3+4 |
| Décisions prises | DM-01 à DM-05, DM-13, DM-15 |
| Décisions restantes | DM-06 à DM-12, DM-14, DM-16 à DM-20 (`DECISIONS_PENDING.md`). DM-09 : recommandation sans dépendance, à confirmer avant V0.3-3 |
| Production | V0.2.2+3 en usage réel, installée le 15 décembre 2026 et vérifiée par le propriétaire ; aucune installation sans autorisation explicite (la fusion d'une PR n'autorise pas l'installation) |

Mission précédente : la Mission 011 (POR, ADR-082) est **close**.

## État
| Élément | État |
|---|---|
| Version en production | 0.2.2+3, tag `v0.2.2` (`0646a3e`), APK sha256 `7301553c…8a2a`, certificat `2B:96:E9:87:…:E8:0B` |
| `main` | `c21783b` (PR #21) |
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
- groupe 3 de `DECISIONS_PENDING.md`, au début de V0.4 ;
- priorités après observation.

## Prochaine action précise
Fusionner la partie B si la CI est verte, puis V0.3-2 : sources et saisonnalité des revenus, revenus attendus, prévisions de fin de cycle (US-075, 076, 077, EF-046, EF-048). Ensuite V0.3-3 (statistiques et rapports).
