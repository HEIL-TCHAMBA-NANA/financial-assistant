# Historique documentaire
## 1.1 — 2 décembre 2026
- Remplace Supabase par Django REST/PostgreSQL sur VPS Contabo; web React/TypeScript en perspective.
- Conservation du mobile offline-first et des règles financières v1.0; synchronisation facultative par opérations.
- API IA externe gratuite uniquement; GroqCloud candidat, aucun LLM génératif auto-hébergé; pseudonymisation + minimisation, ZDR privilégié, refus par défaut et fallback local.
- Ajout des spécifications PRIVACY_GATEWAY, SYNC_API et DEPLOYMENT, ADR-038–049, EPIC-029, EF-126–136, ENF-025–029, US-131–141 et TEST-023–033; critères et liens associés.
- ADR-018/025 remplacés pour les décisions concernées; historiques conservés. Version logicielle non modifiée; aucune implémentation.
- Décisions complémentaires proposées : web lecture avant écritures, TTL mapping 15 min à valider, contrats communs Dart/Python, acquisition VPS différée. Les critères existants restent initiaux; audit exhaustif et tests réels non effectués.
## 1.0
Référentiel de conception initial (61 fichiers), conservé séparément.

## 1.1.1 — 5 décembre 2026
- Revue en lecture seule du dossier v1.1 et décisions du propriétaire : ADR-050 à 057 (comptes génériques, soldes négatifs, précision monétaire, données fictives et étude chiffrement, générateur de propriétés, identifiants Android, monorepo, scénarios JSON).
- Ajout US-142, US-143 et critères associés. Aucune décision antérieure supprimée.

## 1.1.2 — 6 décembre 2026
- Décisions du propriétaire : ADR-063 révisé (Money borné, agrégats exacts non bornés), ADR-064 (familles et fonctions de comptes, Fees en EXPENSE, gain et perte de rapprochement), ADR-065 (UUID v4, paquet uuid), ADR-067 (contre-passation), ADR-068 (idempotence et charge canonique) ; ADR-051 (Mobile Money et cartes prépayées), ADR-055 (conservé provisoirement), ADR-058 à 060 validés.
- Ajout ACCOUNTING_SCHEMA.md, ADR-066 (schéma et défense SQL), ADR-069 (agrégations exactes), US-144 et AC-144-01.

## 1.1.3 — 6 décembre 2026
- ADR-061, 062, 066 et 069 validés par le propriétaire ; ADR-062 précisé (pas de garantie absolue) ; ADR-063 et 068 précisés (limite de lecture de 40 chiffres ; Unicode refusé, dates et montants canoniques).
- DEVSECOPS : procédure de mise à jour des scanners ; étude de couverture Gradle/AndroidX et SBOM ; constat sur la protection de branche.
- Plan du lot 3 de V0.1 (portefeuilles).

## 1.1.4 — 6 décembre 2026
- ADR-070 (canonicalisation du texte libre) et ADR-071 (verrouillage, rapport de compilation, SBOM) ; analyse `security/BUILD_VULNERABILITIES.md`.

## 1.1.5 — 6 décembre 2026
- V0.1 lot 3 : ADR-072 à ADR-075 (portefeuilles, instruments, transferts, rapprochements, schéma v3) ; section v3 d'ACCOUNTING_SCHEMA ; protocole de tests manuels ; captures d'écran.

## 1.1.6 — 6 décembre 2026
- ADR-076 Personal Operational Release ; REAL_DATA_READINESS ; ROADMAP et BACKLOG repriorisés (US-145 à 148) ; étude US-142 préliminaire ; plan du lot 4.

## 1.2.0 — 6 décembre 2026 (V0.1 lot 5)
- ADR-081 accepté, avec addendum d'implémentation ; ADR-082 (autonomie encadrée jusqu'à la POR).
- Base chiffrée, verrouillage, clé de récupération, variantes dev/prod ; schéma v5 ; `EXECUTION_CHECKPOINT.md`.

## 1.2.0 — 6 décembre 2026 (V0.2 lot 1)
- Ajout d'ADR-083 (registre budgétaire, enveloppes, politique versionnée), de la version 6 du schéma et des scénarios `envelopes` ENV-001 à 004.
- Correction de l'ouverture de transaction lors d'un conflit de verrou (sqlite3mc n'honore pas `busy_timeout`).

## 1.3.0 — 7 décembre 2026 (V0.2 lot 2)
- Décisions du propriétaire D-1 à D-4 (BUSINESS_RULES) ; ADR-084 (cycle financier, clôture, opérations tardives, dérogations Savings) ; schéma v7 ; scénarios `cycles` CYC-001 à 003 ; clôture technique de V0.1 (`V0.1_TECHNICAL_CLOSURE.md`).

## 1.4.0 — 7 décembre 2026 (V0.2 lot 3)
- Décision du propriétaire D-5 (disponible courant) ; ADR-085 (sauvegarde chiffrée portable, restauration, tableau de bord minimal) ; REAL_DATA_READINESS S5 à S8 mis à jour.

## 1.5.0 — 7 décembre 2026 (V0.2.1, Personal Operational Release)
- Recette générale exécutée sur le téléphone du propriétaire (`MANUAL_TESTS_V0.2.1.md`, résultats).
- Défauts R-1 à R-3 corrigés : sens des transferts dans l'historique, interface Material en français, libellé de l'aperçu des frais.
- Test de lecture concurrente stabilisé (SQLITE_BUSY rejoué).
- Dossier de livraison `V0.2.1_DELIVERY.md` ; évaluation de REAL_DATA_READINESS : données réelles **non autorisées**.
- Décisions du propriétaire D-6 à D-9 : H-1 à H-5 validées, arrondis simples, transition de cycle confirmée, écran neutre hors premier plan (L-1).

## 1.6.0 — 15 décembre 2026 (clôture de la Mission 011)
- V0.2.1 validée par le propriétaire ; données réelles autorisées (0.2.1+2, PR #12) et mises en service.
- Tag `v0.2.1` (`6dbea9f`) ; correspondance avec l'APK de production prouvée par recompilation identique.
- Ajout de `V0.2.1_FINAL_REPORT.md`, `USER_GUIDE.md`, `KNOWN_ISSUES.md`, `MAINTENANCE.md` et `RELEASE_PROCEDURE.md`.
- Règles de protection des données de production ; classification P0 à P4 ; phase d'observation ; procédure de mise à jour sans désinstallation.

## 1.6.1 — 15 décembre 2026
- Passage officiel en maintenance et observation (jusqu'au 8 février 2027).
- Backlog de maintenance MNT-001 à MNT-007 ; KI-011 (lien authentification et clé).
- Réévaluation des exceptions de sécurité programmée au 2 janvier 2027, sans renouvellement automatique.

## 1.7.0 — 15 décembre 2026 (V0.2.2, candidate)
- MNT-007 : BouncyCastle 1.87 et Netty 4.1.142.Final imposés dans l'outillage de compilation ; APK inchangé (mêmes entrées, même signature v2). Exceptions resserrées (1.81 et netty 4.1.93 retirés), échéance inchangée ; aucune exception ajoutée ni renouvelée.
- MNT-001 : bandeau « données fictives » masqué en production, gardé en dev.
- MNT-002 : renommage tracé d'un portefeuille (schéma v8, `wallet_label_changes`) ; historique comptable intact.
- MNT-005 : rappel de sauvegarde sur l'accueil après 7 jours (schéma v8, `backup_events`) ; ni notification, ni permission, ni réseau.
- Version 0.2.2+3 ; non installée en production (autorisation explicite requise).
- ADR-087 : scan bloquant limité aux composants réellement résolus par la compilation ; rapport complet pour information. Correction d'un oubli de MNT-007 (bcprov 1.79 encore résolu par des configurations détachées d'AGP) ; les trois exceptions sont retirées.
- **Installée en production le 15 décembre 2026**, par-dessus la 0.2.1, avec l'autorisation du propriétaire ; vérifiée par lui. Tag `v0.2.2` (`0646a3e`).

## 1.8.0 — 15 décembre 2026 (V0.2.3)
- MNT-004 : écran « Copies de récupération » et suppression unitaire protégée (ADR-088, DM-13 validée). Pas de migration ; `sqlite3` 3.9.3, déjà embarqué, devient une dépendance directe.
- Études MNT-003 (type de portefeuille) et MNT-006 (clé et authentification), sans implémentation.
- KI-012 : une copie de récupération ne peut pas encore être restaurée depuis l'application.
- Version 0.2.3+4 ; non installée en production.

## 1.9.0 — 15 décembre 2026 (V0.3 lot 1, partie A)
- DM-02 à DM-05 décidées. ADR-089 : budget prévu, plafonds, suivi, alertes, catégories essentielles ; schéma v9.
- Non installé en production.

## 1.9.1 — 15 décembre 2026 (V0.3 lot 1, partie B)
- ADR-090 : rééquilibrage, répartition alternative d'un revenu, profil et préférences ; schéma v10. Lot V0.3-1 complet.
- Non installé en production.

## 1.9.2 — 15 décembre 2026 (V0.3 lot 2)
- ADR-091 : sources de revenus et saisonnalité, revenus attendus, estimation de fin de cycle ; schéma v11.
- Non installé en production.

## 1.9.3 — 15 décembre 2026 (V0.3 lot 3)
- ADR-092 : statistiques, rapport et comparaison de cycles. Pas de migration. Version 0.3.0+5.
- Export du rapport reporté à DM-20 (V1.0-2).
- Non installé en production.

## 1.10.0 — 16 décembre 2026 (V0.4 lot 1)
- DM-06, DM-07, DM-10 et DM-11 décidées. ADR-093 : dettes, créances, contreparties ; schéma v12.
- Non installé en production.

## 1.11.0 — 16 décembre 2026 (V0.4 lot 2)
- ADR-094 : récurrences et échéancier unique ; schéma v13. Les revenus récurrents entrent dans l'estimation de fin de cycle.
- Non installé en production.

## 1.12.0 — 16 décembre 2026 (V0.4 lot 3)
- ADR-095 : objectifs et fonds d'urgence ; schéma v14.
- Non installé en production.

## 1.13.0 — 16 décembre 2026 (V0.4 lot 4)
- ADR-096 : autonomie, périodes sans revenu, scénarios et patrimoine net. Aucune migration.
- ADR-095 précisé : la contribution à un objectif ignore les cycles connus sans revenu (AC-066-01).
- DM-21 ajoutée : réserves mobilisables, à valider.

## 1.14.0 — 16 décembre 2026 (V0.5 lot 1)
- ADR-097 : moteur de règles et centre d'alertes ; schéma v15 ; cas de référence `contracts/coach/alerts.json`.
- DM-08, DM-17, DM-18, DM-19 et DM-21 validées par le propriétaire.

## 1.15.0 — 16 décembre 2026 (V0.5 lot 2)
- ADR-098 : achats envisagés, capacité, conseil et délais de réflexion (DM-17) ; schéma v16.
- Catalogue d'alertes en version 2 : `PURCHASE_READY`.

## 1.16.0 — 16 décembre 2026 (V0.5 lot 3)
- ADR-099 : indicateurs séparés (DM-18), engagements, signaux potentiels, niveau adaptatif, bilans et versets facultatifs (DM-19) ; schéma v17.
- Catalogue d'alertes en version 3 : `COMMITMENT`, `HABIT_SIGNAL`, `WEEKLY_REVIEW`, `MONTHLY_REVIEW`.
- Corrigé : un retrait de Savings annulé ne compte plus dans l'alerte `SAVINGS_WITHDRAWN`.

## 1.17.0 — 16 décembre 2026 (V1.0 lot 1)
- ADR-100 : cinq onglets (DM-12), action prioritaire, premiers pas, portefeuille proposé à la saisie.
- DM-12 et DM-20 validées par le propriétaire.
- Corrigé : avec de grands caractères, le bandeau de sauvegarde pouvait déborder de l'accueil.

## 1.18.0 — 16 décembre 2026 (V1.0 lot 2)
- ADR-101 : remboursement de frais (US-149), masquage des montants (US-113), historique des modifications (US-115), export (US-120, DM-20) ; schéma v18.
- ADR-079 : la restriction sur le remboursement des frais est levée. ADR-092 : le rapport s'exporte (AC-089-01).

## 1.19.0 — 16 décembre 2026 (V1.0 lot 3)
- ADR-102 : performance avec 20 000 opérations fictives, revue de sécurité. Aucune migration.

## 1.20.0 — 16 décembre 2026 (V1.0 lot 4)
- Version 1.0.0+6. Recette sur téléphone (`MANUAL_TESTS_V1.0.md`), dossier de livraison (`V1.0_DELIVERY.md`), captures V1.0.
- DM-16 décidée : ADR-081 conservé.
- Corrigé pendant la recette : ordre de chargement de l'accueil, portefeuille proposé pour un remboursement, bandeau de masquage pour les lecteurs d'écran, deux libellés.
- Tests ajoutés : migration v7 → v18 interrompue à chaque étape, restauration de chaque version intermédiaire.

## 1.20.1 — 16 décembre 2026
- Mise en service de la 1.0.0+6 (tag `v1.0.0`) consignée. Aucune modification du code.

## 1.20.2 — 16 décembre 2026 (clôture de la Mission 015)
- V1.0 validée par le propriétaire ; deux vérifications restent à confirmer (sauvegarde après migration, contrôle détaillé des soldes).
- DM-09 validée. Limites de la protection de la clé (DM-16) et parcours testés seulement automatiquement détaillés dans `KNOWN_ISSUES.md`.
- Aucune modification du code.

## 1.21.0 — 16 décembre 2026 (Mission 016)
- `plans/V1.4-GLOBAL-PLAN.md` : audit de V1.0, architecture proposée, lots, coûts et décisions DV-01 à DV-21. Proposition à valider ; aucun code, aucun déploiement.
