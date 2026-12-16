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


## Décisions du 6 décembre 2026 — schéma comptable v2 (V0.1)
- Schéma exact, contraintes, index, cardinalités, transitions et triggers : voir ACCOUNTING_SCHEMA.md (ADR-064 à ADR-069). Il remplace, pour les tables comptables, la liste indicative ci-dessus.
- `accounts.type` est remplacé par le couple famille + fonction (ADR-064) : ASSET, LIABILITY, EQUITY, INCOME, EXPENSE ; fonctions WALLET, GENERAL_INCOME, GENERAL_EXPENSE, FEES, OPENING_EQUITY, RECONCILIATION_GAIN, RECONCILIATION_LOSS.
- Une ligne (posting) a le propriétaire et la devise de son écriture et de son compte, ce qu'imposent des clés étrangères composites.
- `amount_minor` : `INTEGER` en table `STRICT`, de 1 à 10^15, le sens portant le signe. Les soldes ne sont pas stockés et sont calculés exactement au-delà de 2^63 (ADR-069).
- `transactions.payload_hash` (SHA-256 de la charge canonique) et UNIQUE(reversal_of) ajoutés ; une transaction porte 0 ou 1 écriture.

## Décisions du 6 décembre 2026 — schéma v5 et chiffrement (V0.1 lot 5)
- Base SQLite entièrement chiffrée par SQLite3 Multiple Ciphers (ChaCha20-Poly1305), clé de 256 bits hors base (Android Keystore via `flutter_secure_storage`), ADR-081.
- Un fichier par environnement : `financial_assistant_dev.sqlite`, `financial_assistant_prod.sqlite`, dans le bac à sable de la variante Android.
- Tables `app_settings` et `recovery_keys` (détail : ACCOUNTING_SCHEMA, version 5).

## Décisions du 6 décembre 2026 — schéma v6 (V0.2 lot 1)
- Le registre budgétaire est distinct du journal comptable et il est écrit dans la même transaction (ADR-083, INV-014). Les positions d'enveloppes sont des projections, jamais des soldes stockés.
- Détail des tables : ACCOUNTING_SCHEMA, version 6.
- `AppDatabase.transaction` rejoue l'ouverture d'une transaction refusée par un verrou (SQLITE_BUSY), parce que la bibliothèque sqlite3mc précompilée n'honore pas `busy_timeout`. Seule l'ouverture est rejouée ; aucune instruction n'a encore été exécutée à ce moment.

## Décisions du 7 décembre 2026 — schéma v7 (V0.2 lot 2)
- Le bilan d'un cycle est une projection du registre budgétaire ; seul le bilan figé d'une clôture est stocké, immuable (ADR-084, INV-026).
- Les versements de clôture et les dérogations sont écrits dans la même transaction que leur mouvement.
- Détail des tables : ACCOUNTING_SCHEMA, version 7.

## Précision du 15 décembre 2026 (plan V1.0, C-9)
Les tables `debts` et `receivables` (V0.4-1) reposeront sur des comptes du registre comptable, pas sur une colonne indépendante. Il faudra ajouter à ADR-064 deux fonctions de compte : **DEBT** (famille LIABILITY) et **RECEIVABLE** (famille ASSET, non liquide). Réalisé en V0.4 lot 1 par une seule table `obligations` (ADR-093).

Règles déjà fixées :
- la trésorerie reste la somme des seuls comptes WALLET ;
- une créance est exclue de la trésorerie et du disponible (INV-011) ;
- un emprunt n'est pas un revenu (INV-005) ;
- le remboursement d'une créance n'est pas un revenu (INV-022).
