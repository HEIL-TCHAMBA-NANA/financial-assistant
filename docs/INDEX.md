# Index documentaire
- [ACCEPTANCE_CRITERIA](ACCEPTANCE_CRITERIA.md)
- [AI_INTEGRATION](AI_INTEGRATION.md)
- [ARCHITECTURE](ARCHITECTURE.md)
- [BACKLOG](BACKLOG.md)
- [BUSINESS_RULES](BUSINESS_RULES.md)
- [DATABASE_DESIGN](DATABASE_DESIGN.md)
- [DEVSECOPS](DEVSECOPS.md)
- [DOMAIN_EVENTS](DOMAIN_EVENTS.md)
- [DOMAIN_MODEL](DOMAIN_MODEL.md)
- [FINANCIAL_ALGORITHMS](FINANCIAL_ALGORITHMS.md)
- [FINANCIAL_METHODOLOGY](FINANCIAL_METHODOLOGY.md)
- [KNOWLEDGE_MANAGEMENT](KNOWLEDGE_MANAGEMENT.md)
- [PRODUCT_VISION](PRODUCT_VISION.md)
- [PROGRESS](PROGRESS.md)
- [REQUIREMENTS](REQUIREMENTS.md)
- [ROADMAP](ROADMAP.md)
- [SECURITY](SECURITY.md)
- [TESTING_STRATEGY](TESTING_STRATEGY.md)
- [TRACEABILITY_MATRIX](TRACEABILITY_MATRIX.md)
- [UI_UX](UI_UX.md)
- [ADR](adr/)
Priorité en cas de contradiction : corrections audit reprises dans DOMAIN_MODEL, FINANCIAL_ALGORITHMS, SECURITY et ROADMAP; signaler conflit au propriétaire avant changement.

## Additions v1.1
- [CHANGELOG](CHANGELOG.md)
- [PRIVACY_GATEWAY](PRIVACY_GATEWAY.md)
- [SYNC_API](SYNC_API.md)
- [DEPLOYMENT](DEPLOYMENT.md)
Les ADR-038–049 remplacent les anciennes orientations cloud/IA contradictoires.

## Additions du 5 décembre 2026
ADR-050–057 (décisions de revue), ADR-058–062 (décisions techniques V0.0), ADR-063 à 075 (V0.1), ADR-076 (Personal Operational Release), ADR-077 à 079 (lot 4), ADR-080 (validation), ADR-081 (sécurité locale), ADR-082 (autonomie encadrée jusqu'à la POR), ADR-083 (registre budgétaire, enveloppes), ADR-084 (cycle financier), ADR-085 (sauvegarde, restauration, tableau de bord). Scénarios de référence : `../contracts/scenarios/`.

- ACCOUNTING_SCHEMA.md : schéma comptable SQLite v2 exact (V0.1, ADR-064 à 069).
- plans/V0.1-LOT3-WALLETS.md : plan du lot 3 de V0.1 (portefeuilles, US-023 à 031), proposition non implémentée.
- security/BUILD_VULNERABILITIES.md : analyse des vulnérabilités de l'environnement de compilation (ADR-071).
- MANUAL_TESTS_V0.1_LOT3.md : protocole de tests manuels sur téléphone (lot 3).
- screenshots/v0.1-lot3/ : captures des écrans du lot 3 (données fictives).
- REAL_DATA_READINESS.md : critères de mise en service avec des données réelles (POR).
- studies/US-142-ENCRYPTION-STUDY.md : étude chiffrement, clés, sauvegarde.
- plans/V0.1-LOT4-TRANSACTIONS.md : plan du lot 4 (non implémenté).
- MANUAL_TESTS_V0.1_LOT4.md : protocole de tests manuels du lot 4.
- plans/V0.1-LOT5-SECURITY.md : plan du lot 5 (sécurité), non implémenté.
- screenshots/v0.1-lot4/ : captures du lot 4 (rendu automatisé).
- MANUAL_TESTS_V0.1.md : recette consolidée de V0.1 (lots 3 à 5).
- MANUAL_TESTS_V0.2.1.md : recette générale de la POR et ses résultats (7 décembre 2026).
- V0.2.1_DELIVERY.md : dossier de livraison de la V0.2.1 (24 points).
- V0.2.1_FINAL_REPORT.md : bilan final de la V0.2.1, référence officielle (15 décembre 2026).
- USER_GUIDE.md : guide d'utilisation de la version 0.2.1.
- KNOWN_ISSUES.md : limitations connues et signalements de l'usage réel.
- MAINTENANCE.md : protection des données de production, classification P0 à P4, phase d'observation.
- RELEASE_PROCEDURE.md : livraison des mises à jour et procédure de retour arrière.
- plans/V1.4-GLOBAL-PLAN.md : plan global V1.1 à V1.4, **proposition à valider** (Mission 016).
- plans/V1.0-GLOBAL-PLAN.md : plan global jusqu'à V1.0, validé (Missions 014 et 015, ADR-086).
- DECISIONS_PENDING.md : décisions métier ouvertes DM-02 à DM-20, regroupées par lot.
- adr/ADR-087.md : périmètre bloquant du scan de compilation.
- adr/ADR-088.md : copies de récupération (consultation, suppression unitaire).
- studies/MNT-003-WALLET-TYPE-STUDY.md : étude du changement de type d'un portefeuille.
- studies/MNT-006-KEY-AUTH-STUDY.md : étude du lien entre clé de chiffrement et authentification.
- adr/ADR-089.md : plans de cycle, plafonds et alertes.
- adr/ADR-090.md : rééquilibrage, répartition alternative et profil.
- adr/ADR-091.md : sources, revenus attendus et estimation de fin de cycle.
- adr/ADR-092.md : statistiques et rapports par cycle.
- adr/ADR-093.md : dettes et créances.
- adr/ADR-094.md : récurrences et échéancier.
- adr/ADR-095.md : objectifs et fonds d'urgence.
- adr/ADR-096.md : autonomie, périodes sans revenu et patrimoine net.
- adr/ADR-097.md : moteur de règles et centre d'alertes.
- adr/ADR-098.md : achats envisagés et délais de réflexion.
- adr/ADR-099.md : habitudes, engagements, niveau du coach et bilans.
- adr/ADR-100.md : navigation à cinq onglets, accueil et premiers pas.
- adr/ADR-101.md : remboursement de frais, masquage des montants, vue d'audit et export.
- adr/ADR-102.md : performance avec trois ans de données et revue de sécurité.
- MANUAL_TESTS_V1.0.md : recette consolidée V1.0 et mesures sur téléphone.
- V1.0_DELIVERY.md : dossier de livraison V1.0.
