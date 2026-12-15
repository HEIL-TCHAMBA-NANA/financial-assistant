# Étude MNT-003 — Changer le type d'un portefeuille
15 décembre 2026. Étude seule, rien n'est implémenté. Décision liée : DM-14.

## Constat dans le code (V0.2.3)
- Le type (`CASH`, `MOBILE_MONEY`, `PREPAID_CARD`, `BANK_ACCOUNT`, `OTHER`) ne sert aujourd'hui qu'à l'icône et au libellé. Aucun service ni calcul n'en dépend ; la politique `NON_NEGATIVE` est la même pour tous.
- Un trigger du schéma v3 interdit toute modification du type.
- La justification de DM-14 (« le type détermine des règles ») décrit donc une intention d'ADR-072, pas le comportement actuel.

## Options
| Option | Effet | Coût |
|---|---|---|
| (a) Interdit | Archiver (solde nul), puis recréer ; l'historique est réparti sur deux portefeuilles | Nul |
| (b) Autorisé et tracé | Même modèle que le renommage v8 : table d'historique immuable, trigger refusant un changement non tracé | Une migration, un service, un écran, des tests |
| (c) Autorisé sans trace | Contraire aux règles de traçabilité | Écartée |

## Risques de (b)
- Aucun risque comptable aujourd'hui : ni solde ni écriture ne dépend du type.
- Si une version future rattache des règles au type (découvert bancaire, par exemple), un changement devra vérifier la compatibilité.

## Recommandation
Garder (a) pour l'instant, comme DM-14. Si le besoin se présente pendant l'observation, (b) est sûr et peu coûteux **tant qu'aucune règle ne dépend du type**.
