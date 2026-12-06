# Architecture
Flutter/Dart, Riverpod, GoRouter, SQLite/Drift, Android Kotlin si nécessaire. Monolithe modulaire, Clean Architecture pragmatique : presentation -> application -> domain; infrastructure implémente ports nécessaires. lib/app, lib/core/{money,database,security,events}, lib/features/{accounting,wallets,envelopes,budget,goals,debts,analytics,discipline,assistant,knowledge,settings}. Pas de bus externe, microservices ni Event Sourcing intégral. Écritures et budget atomiques, notifications post-commit. SQLite source opérationnelle locale. Cloud facultatif : sauvegarde chiffrée avant sync mono-appareil; Django REST Framework + PostgreSQL auto-hébergés sur VPS Contabo. Sync par opérations UUID/idempotence, jamais last-write-wins sur soldes; serveur valide invariants et propriétaire, conflits explicites. Multi-appareil différé. Développement local gratuit visé; VPS payant lors du déploiement autorisé; API IA gratuite uniquement, quotas à vérifier. Dépendances et versions à vérifier lors du bootstrap. Chiffrement à expérimenter avant données réelles.
Commandes : CreateWallet, InitializeWalletBalance, RecordIncome, RecordExpense, TransferFunds, AllocateFunds, ReallocateFunds, ReverseTransaction, CloseBudgetCycle, CreateFinancialGoal, FundGoal, RecordReceivable, RepayReceivable, RecordDebt, RepayDebt, ReconcileWallet, CreatePurchaseIntent, ApproveProposedAction, RecordBudgetOverride. Queries : GetFinancialOverview, GetWalletBalance, GetEnvelopeBalance, GetAvailableSpendingMoney, GetTransactionHistory, GetBudgetSummary, GetGoalProgress, GetFinancialRunway, GetNetWorth, GetDisciplineAssessment, GetFinancialForecast.

## Architecture distante retenue
- Monolithe Django REST Framework (Python), PostgreSQL, extension pgvector à l’étape RAG; frontend React + TypeScript à terme, servi statiquement derrière Traefik; Docker Compose sur Ubuntu Server LTS. Aucun Kubernetes, broker externe ni LLM génératif auto-hébergé.
- Flutter fonctionne seul avec SQLite/Drift; Django valide de nouveau les commandes et invariants, PostgreSQL est la référence distante pour les opérations acceptées. Ne jamais synchroniser des soldes calculés. Contrat partagé et fixtures JSON communs Dart/Python pour éviter la divergence métier. Web en ligne initialement, mêmes API et règles, pas d’accès direct SQL.
- AI Gateway serveur + Privacy Gateway obligatoire; Pydantic pour schémas sortants/entrants, API gratuite externe uniquement; GroqCloud candidat, pas de fournisseur définitif avant validation. RAG local au backend, recherche texte puis pgvector, embeddings légers à mesurer.
- Déploiement cible Contabo 4 vCPU partagés/8 Go (hypothèse de dimensionnement, offre à vérifier). Voir DEPLOYMENT.md. Aucune garantie de charge ni de coût.
```mermaid
flowchart LR
 M[Flutter] <--> L[(SQLite)]
 L <--> S[Sync client]
 S <-->|HTTPS| T[Traefik]
 W[React Web] <-->|HTTPS| T
 T --> B[Django REST]
 B --> P[(PostgreSQL / pgvector)]
 B --> G[AI Gateway + Privacy Gateway]
 G --> E[API externe gratuite]
 P --> K[Sauvegarde chiffrée hors VPS]
```
Structure cible : mobile/, backend/, web/, infra/, contracts/, docs/. Créer uniquement les dossiers nécessaires au jalon courant. Le projet Flutter initial peut rester à la racine jusqu’au jalon distant; toute migration de structure doit être approuvée.

## Organisation du dépôt (ADR-056, 5 décembre 2026)
Monorepo : `CLAUDE.md`, `README.md`, `docs/` à la racine; Flutter dans `mobile/`; scénarios dans `contracts/`. Remplace la possibilité de garder Flutter à la racine. `backend/`, `web/`, `infra/` créés seulement à leur jalon. Dans `mobile/lib/` : `app/` (bootstrap, routage), `core/` (transverse); `features/<module>/` créé uniquement par la story qui en a besoin.


## Module comptable (V0.1, 6 décembre 2026)
`lib/features/accounting/` : `domain` (familles et fonctions, commandes, charge canonique, erreurs ; Dart pur), `application` (port `AccountingLedger`), `infrastructure` (`SqliteAccountingLedger`, Drift). Schéma dans `lib/core/database/schema/accounting_v2.drift` ; identifiants dans `lib/core/ids`. Aucune interface utilisateur en V0.1.
