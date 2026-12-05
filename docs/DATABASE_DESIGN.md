# Modèle relationnel proposé
UUID, owner_id sur données privées, FK activées, contraintes uniques et transactions SQLite. Montants INTEGER signés pour mouvements, positifs pour lignes débit/crédit; devise explicite. Dates UTC et date métier locale. Schéma créé par version, pas toutes les tables au départ.
| Table | Champs principaux |
|---|---|
| users | id |
| user_preferences | user_id, currency, cycle_start, timezone, coach_settings |
| accounts | id, owner_id, type, currency, archived_at |
| wallets | id, owner_id, account_id UNIQUE, name, type, archived_at |
| transactions | id, owner_id, kind, status, idempotency_key, occurred_at, recorded_at, posted_at, reversal_of |
| journal_entries | id, transaction_id, currency |
| postings | id, entry_id, account_id, side, amount_minor |
| categories | id, owner_id, name, kind |
| reconciliations | id, wallet_id, observed, expected, difference, reason |
| envelopes | id, owner_id, parent_id, name, protection, rollover |
| budget_entries | id, transaction_id, wallet_id, envelope_id nullable (non affecté), cycle_id nullable, signed_amount |
| allocation_policies | id, owner_id, version, effective_at |
| allocation_rules | policy_id, envelope_id, basis_points, stable_order |
| budget_cycles | id, owner_id, start_date, end_exclusive, status |
| budget_closures | id, cycle_id, version, snapshot, operation_id |
| financial_goals | id, envelope_id, target, deadline, priority, status |
| income_sources | id, owner_id, recurrence, seasonal_window |
| expected_incomes | id, source_id, amount, due_date, status, transaction_id nullable |
| recurring_expenses | id, owner_id, amount, recurrence |
| debts / receivables | id, owner_id, account_id, initial_amount, due_date, status |
| purchase_intents | id, owner_id, amount, reason, status, review_after |
| budget_overrides | id, transaction_id, reason, policy_version |
| financial_reviews / discipline_assessments | id, owner_id, period, evidence, result |
| audit_logs | id, owner_id, operation_id, action, timestamp, sanitized_metadata |
Unique(owner_id,idempotency_key), unique(cycle_id,version), unique(policy_id,envelope_id). Foreign keys must not permit cross-owner links. No direct update/delete of posted amounts. Accounting and budget commit together. Balance projections rebuildable. Opening: debit assets, credit liabilities and balancing opening equity; not income. V0.1 before budget module: all liquidity implicitly unallocated; migration V0.2 materializes positions from verified opening balances and history without reallocation/dîme. Physical cash locations configurable. Goal funds derive from exclusive reserved positions, no duplicated contributions. Full SQL migrations and correction semantics remain implementation deliverables.

## PostgreSQL distant
Même sémantique métier et UUID que SQLite; migrations Django distinctes, fixtures contractuelles communes, BIGINT pour montants avec limites explicites compatibles Dart/SQLite; owner_id issu de l’identité authentifiée. Contraintes cross-owner et opérations atomiques, verrouillage des agrégats concernés et idempotence unique par propriétaire. Ajouts au jalon sync : operation_receipts(owner_id, operation_id, payload_hash, result, server_sequence), device_registry, sync cursors; refus de réutilisation d’une clé avec contenu différent. pgvector et tables de fragments documentaires ajoutés uniquement au jalon RAG; propriétaire et provenance obligatoires. Mapping de pseudonymes en mémoire par défaut, pas de table obligatoire; persistance exceptionnelle selon PRIVACY_GATEWAY. Aucun accès DB depuis React/Flutter ou fournisseur IA.

## Décisions revue du 5 décembre 2026
- `accounts.type` inclura au minimum : ASSET (portefeuille), EQUITY (ouverture), INCOME (générique), EXPENSES (générique), RECONCILIATION_ADJUSTMENT; créances/dettes à leur jalon (ADR-050). `categories` reste une table de métadonnées référencée par `transactions`, sans lien avec `postings`.
- `amount_minor` : INTEGER SQLite, contrainte CHECK de borne 10^15 (ADR-052). Aucune colonne REAL pour l'argent.
- V0.0 crée uniquement l'infrastructure de base (connexion, base en mémoire pour les tests); aucune table métier avant V0.1.
