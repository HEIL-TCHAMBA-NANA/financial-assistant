-- index idx_accounts_owner
CREATE INDEX idx_accounts_owner ON accounts (owner_id, family, function);

-- index idx_budget_lines_envelope
CREATE INDEX idx_budget_lines_envelope ON budget_lines (owner_id, envelope_id);

-- index idx_budget_lines_position
CREATE INDEX idx_budget_lines_position ON budget_lines (owner_id, wallet_id, envelope_id);

-- index idx_civil_dates_owner
CREATE INDEX idx_civil_dates_owner ON transaction_civil_dates (owner_id, occurred_on);

-- index idx_details_category
CREATE INDEX idx_details_category ON transaction_details (category_id);

-- index idx_details_refund_of
CREATE INDEX idx_details_refund_of ON transaction_details (refund_of);

-- index idx_expected_incomes_owner
CREATE INDEX idx_expected_incomes_owner ON expected_incomes (owner_id, expected_on);

-- index idx_fee_refunds_refund_of
CREATE INDEX idx_fee_refunds_refund_of ON fee_refunds (refund_of);

-- index idx_goals_envelope
CREATE INDEX idx_goals_envelope ON goals (envelope_id);

-- index idx_instruments_wallet
CREATE INDEX idx_instruments_wallet ON access_instruments (wallet_id, status);

-- index idx_metadata_changes_tx
CREATE INDEX idx_metadata_changes_tx ON transaction_metadata_changes (transaction_id, id);

-- index idx_obligation_operations
CREATE INDEX idx_obligation_operations ON obligation_operations (obligation_id);

-- index idx_obligations_owner
CREATE INDEX idx_obligations_owner ON obligations (owner_id, created_at);

-- index idx_postings_account
CREATE INDEX idx_postings_account ON postings (account_id, entry_id);

-- index idx_reconciliations_wallet
CREATE INDEX idx_reconciliations_wallet ON reconciliations (wallet_id, checked_at);

-- index idx_recurrences_owner
CREATE INDEX idx_recurrences_owner ON recurrences (owner_id, created_at);

-- index idx_transactions_history
CREATE INDEX idx_transactions_history ON transactions (owner_id, occurred_at DESC, recorded_at DESC, id DESC);

-- index idx_transactions_owner
CREATE INDEX idx_transactions_owner ON transactions (owner_id, status, occurred_at);

-- index idx_wallet_events
CREATE INDEX idx_wallet_events ON wallet_status_events (wallet_id, occurred_at);

-- index idx_wallet_label_changes
CREATE INDEX idx_wallet_label_changes ON wallet_label_changes (wallet_id, changed_at);

-- index idx_wallets_owner
CREATE INDEX idx_wallets_owner ON wallets (owner_id, created_at);

-- index uq_accounts_generic
CREATE UNIQUE INDEX uq_accounts_generic ON accounts (owner_id, function, currency) WHERE function IN ('GENERAL_INCOME', 'GENERAL_EXPENSE', 'FEES', 'OPENING_EQUITY', 'RECONCILIATION_GAIN', 'RECONCILIATION_LOSS');

-- index uq_accounts_wallet_ref
CREATE UNIQUE INDEX uq_accounts_wallet_ref ON accounts (id, owner_id, currency, function);

-- index uq_categories_active_label
CREATE UNIQUE INDEX uq_categories_active_label ON categories (owner_id, kind, label_search) WHERE archived_at IS NULL;

-- index uq_commitments_active
CREATE UNIQUE INDEX uq_commitments_active ON commitments (owner_id, kind) WHERE ended_at IS NULL;

-- index uq_envelopes_main_code
CREATE UNIQUE INDEX uq_envelopes_main_code ON envelopes (owner_id, code) WHERE code <> 'SAVINGS_SUB';

-- index uq_income_sources_active_label
CREATE UNIQUE INDEX uq_income_sources_active_label ON income_sources (owner_id, label_search) WHERE archived_at IS NULL;

-- index uq_obligation_origin
CREATE UNIQUE INDEX uq_obligation_origin ON obligation_operations (obligation_id) WHERE role = 'ORIGIN';

-- index uq_plan_lines_category
CREATE UNIQUE INDEX uq_plan_lines_category ON cycle_plan_lines (plan_id, envelope_id, category_id) WHERE category_id IS NOT NULL;

-- index uq_plan_lines_envelope
CREATE UNIQUE INDEX uq_plan_lines_envelope ON cycle_plan_lines (plan_id, envelope_id) WHERE category_id IS NULL;

-- index uq_policies_active
CREATE UNIQUE INDEX uq_policies_active ON allocation_policies (owner_id) WHERE superseded_at IS NULL;

-- index uq_recovery_keys_active
CREATE UNIQUE INDEX uq_recovery_keys_active ON recovery_keys (retired_at IS NULL) WHERE retired_at IS NULL;

-- table access_instruments
CREATE TABLE "access_instruments" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "owner_id" TEXT NOT NULL, "wallet_id" TEXT NOT NULL, "kind" TEXT NOT NULL CHECK (kind IN ('DEBIT_CARD', 'PREPAID_LINKED_CARD', 'VIRTUAL_CARD', 'OTHER')), "label" TEXT NOT NULL CHECK (length(trim(label)) >= 1 AND length(label) <= 60), "status" TEXT NOT NULL CHECK (status IN ('ACTIVE', 'DEACTIVATED')), "created_at" INTEGER NOT NULL, "deactivated_at" INTEGER, CHECK((status = 'DEACTIVATED')=(deactivated_at IS NOT NULL)), FOREIGN KEY(wallet_id, owner_id)REFERENCES wallets(id, owner_id)) STRICT;

-- table account_functions
CREATE TABLE "account_functions" ("code" TEXT NOT NULL PRIMARY KEY, "family" TEXT NOT NULL CHECK (family IN ('ASSET', 'LIABILITY', 'EQUITY', 'INCOME', 'EXPENSE')), "is_singleton" INTEGER NOT NULL CHECK (is_singleton IN (0, 1)), "is_bounded" INTEGER NOT NULL CHECK (is_bounded IN (0, 1)), UNIQUE(code, family)) STRICT;

-- table accounts
CREATE TABLE "accounts" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "owner_id" TEXT NOT NULL REFERENCES users(id), "family" TEXT NOT NULL, "function" TEXT NOT NULL, "currency" TEXT NOT NULL CHECK (length(currency) = 3 AND currency GLOB '[A-Z][A-Z][A-Z]'), "created_at" INTEGER NOT NULL, "archived_at" INTEGER, UNIQUE(id, owner_id, currency), FOREIGN KEY(function, family)REFERENCES account_functions(code, family)) STRICT;

-- table alert_reads
CREATE TABLE "alert_reads" ("owner_id" TEXT NOT NULL REFERENCES users(id), "alert_key" TEXT NOT NULL CHECK (length(alert_key) BETWEEN 1 AND 400), "read_at" INTEGER NOT NULL, PRIMARY KEY(owner_id, alert_key)) STRICT;

-- table alert_rule_settings
CREATE TABLE "alert_rule_settings" ("owner_id" TEXT NOT NULL REFERENCES users(id), "rule" TEXT NOT NULL CHECK (length(rule) BETWEEN 1 AND 40), "enabled" INTEGER NOT NULL CHECK (enabled IN (0, 1)), "updated_at" INTEGER NOT NULL, PRIMARY KEY(owner_id, rule)) STRICT;

-- table alert_thresholds
CREATE TABLE "alert_thresholds" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "owner_id" TEXT NOT NULL REFERENCES users(id), "warning_percent" INTEGER NOT NULL CHECK (warning_percent BETWEEN 1 AND 99), "limit_percent" INTEGER NOT NULL CHECK (limit_percent BETWEEN 2 AND 100), "created_at" INTEGER NOT NULL, CHECK(warning_percent < limit_percent)) STRICT;

-- table allocation_alternatives
CREATE TABLE "allocation_alternatives" ("movement_id" TEXT NOT NULL PRIMARY KEY, "owner_id" TEXT NOT NULL, "income_movement_id" TEXT NOT NULL UNIQUE, FOREIGN KEY(movement_id, owner_id)REFERENCES budget_movements(id, owner_id), FOREIGN KEY(income_movement_id, owner_id)REFERENCES budget_movements(id, owner_id)) STRICT;

-- table allocation_policies
CREATE TABLE "allocation_policies" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "owner_id" TEXT NOT NULL REFERENCES users(id), "version" INTEGER NOT NULL CHECK (version >= 1), "rounding" TEXT NOT NULL CHECK (rounding IN ('LARGEST_REMAINDER', 'CARRY_REMAINDERS')), "created_at" INTEGER NOT NULL, "superseded_at" INTEGER, UNIQUE(owner_id, version), UNIQUE(id, owner_id)) STRICT;

-- table allocation_residuals
CREATE TABLE "allocation_residuals" ("movement_id" TEXT NOT NULL, "owner_id" TEXT NOT NULL, "envelope_id" TEXT NOT NULL, "residual" INTEGER NOT NULL CHECK (residual > -10000 AND residual < 10000), PRIMARY KEY(movement_id, envelope_id), FOREIGN KEY(movement_id, owner_id)REFERENCES budget_movements(id, owner_id), FOREIGN KEY(envelope_id, owner_id)REFERENCES envelopes(id, owner_id)) STRICT;

-- table allocation_rules
CREATE TABLE "allocation_rules" ("policy_id" TEXT NOT NULL, "owner_id" TEXT NOT NULL, "envelope_id" TEXT NOT NULL, "sort_rank" INTEGER NOT NULL CHECK (sort_rank BETWEEN 1 AND 5), "basis_points" INTEGER NOT NULL CHECK (basis_points BETWEEN 0 AND 10000), PRIMARY KEY(policy_id, envelope_id), UNIQUE(policy_id, sort_rank), FOREIGN KEY(policy_id, owner_id)REFERENCES allocation_policies(id, owner_id), FOREIGN KEY(envelope_id, owner_id)REFERENCES envelopes(id, owner_id)) STRICT;

-- table app_settings
CREATE TABLE "app_settings" ("name" TEXT NOT NULL PRIMARY KEY CHECK (name IN ('lock_timeout_seconds')), "value" TEXT NOT NULL CHECK (length(value) BETWEEN 1 AND 64), "updated_at" INTEGER NOT NULL) STRICT;

-- table backup_events
CREATE TABLE "backup_events" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "created_at" INTEGER NOT NULL, "schema_version" INTEGER NOT NULL CHECK (schema_version >= 8)) STRICT;

-- table budget_lines
CREATE TABLE "budget_lines" ("movement_id" TEXT NOT NULL, "line_no" INTEGER NOT NULL CHECK (line_no BETWEEN 1 AND 100), "owner_id" TEXT NOT NULL, "wallet_id" TEXT NOT NULL, "envelope_id" TEXT, "amount_minor" INTEGER NOT NULL CHECK (amount_minor <> 0 AND amount_minor BETWEEN -1000000000000000 AND 1000000000000000), PRIMARY KEY(movement_id, line_no), FOREIGN KEY(movement_id, owner_id)REFERENCES budget_movements(id, owner_id), FOREIGN KEY(wallet_id, owner_id)REFERENCES wallets(id, owner_id), FOREIGN KEY(envelope_id, owner_id)REFERENCES envelopes(id, owner_id)) STRICT;

-- table budget_movements
CREATE TABLE "budget_movements" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "owner_id" TEXT NOT NULL REFERENCES users(id), "transaction_id" TEXT UNIQUE, "kind" TEXT NOT NULL CHECK (kind IN ('UNASSIGNED', 'ENVELOPE', 'POLICY_ALLOCATION', 'TRANSFER', 'REFUND', 'REVERSAL', 'REALLOCATION', 'MIGRATION_INIT')), "policy_id" TEXT, "reversal_of" TEXT UNIQUE, "note" TEXT CHECK (note IS NULL OR length(note) <= 280), "created_at" INTEGER NOT NULL, UNIQUE(id, owner_id), FOREIGN KEY(transaction_id, owner_id)REFERENCES transactions(id, owner_id), FOREIGN KEY(policy_id, owner_id)REFERENCES allocation_policies(id, owner_id), FOREIGN KEY(reversal_of, owner_id)REFERENCES budget_movements(id, owner_id), CHECK((kind = 'POLICY_ALLOCATION')=(policy_id IS NOT NULL)), CHECK((kind IN ('REALLOCATION', 'MIGRATION_INIT'))=(transaction_id IS NULL))) STRICT;

-- table categories
CREATE TABLE "categories" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "owner_id" TEXT NOT NULL REFERENCES users(id), "kind" TEXT NOT NULL CHECK (kind IN ('INCOME', 'EXPENSE')), "label" TEXT NOT NULL CHECK (length(trim(label)) >= 1 AND length(label) <= 60), "label_search" TEXT NOT NULL, "is_default" INTEGER NOT NULL CHECK (is_default IN (0, 1)), "created_at" INTEGER NOT NULL, "archived_at" INTEGER, UNIQUE(id, owner_id, kind)) STRICT;

-- table category_essentials
CREATE TABLE "category_essentials" ("category_id" TEXT NOT NULL PRIMARY KEY, "owner_id" TEXT NOT NULL, "category_kind" TEXT NOT NULL CHECK (category_kind = 'EXPENSE'), "essential" INTEGER NOT NULL CHECK (essential IN (0, 1)), "updated_at" INTEGER NOT NULL, FOREIGN KEY(category_id, owner_id, category_kind)REFERENCES categories(id, owner_id, kind)) STRICT;

-- table closure_movements
CREATE TABLE "closure_movements" ("closure_id" TEXT NOT NULL, "movement_id" TEXT NOT NULL PRIMARY KEY, "owner_id" TEXT NOT NULL, FOREIGN KEY(closure_id, owner_id)REFERENCES cycle_closures(id, owner_id), FOREIGN KEY(movement_id, owner_id)REFERENCES budget_movements(id, owner_id)) STRICT;

-- table coach_levels
CREATE TABLE "coach_levels" ("owner_id" TEXT NOT NULL PRIMARY KEY REFERENCES users(id), "level" TEXT NOT NULL CHECK (level IN ('ADAPTIVE', 'DISCREET', 'BALANCED', 'DEMANDING')), "updated_at" INTEGER NOT NULL) STRICT;

-- table coach_preferences
CREATE TABLE "coach_preferences" ("owner_id" TEXT NOT NULL PRIMARY KEY REFERENCES users(id), "spiritual_enabled" INTEGER NOT NULL CHECK (spiritual_enabled IN (0, 1)), "updated_at" INTEGER NOT NULL) STRICT;

-- table command_receipts
CREATE TABLE "command_receipts" ("owner_id" TEXT NOT NULL REFERENCES users(id), "idempotency_key" TEXT NOT NULL CHECK (length(idempotency_key) BETWEEN 8 AND 128), "command" TEXT NOT NULL, "payload_hash" TEXT NOT NULL CHECK (length(payload_hash) = 64 AND payload_hash NOT GLOB '*[^0-9a-f]*'), "result_id" TEXT NOT NULL, "recorded_at" INTEGER NOT NULL, PRIMARY KEY(owner_id, idempotency_key)) STRICT;

-- table commitments
CREATE TABLE "commitments" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "owner_id" TEXT NOT NULL REFERENCES users(id), "kind" TEXT NOT NULL CHECK (kind IN ('ENTRY', 'RECONCILIATION', 'CAPS', 'SAVINGS', 'GOALS', 'PURCHASES')), "started_at" INTEGER NOT NULL, "ended_at" INTEGER CHECK (ended_at IS NULL OR ended_at >= started_at)) STRICT;

-- table counterparties
CREATE TABLE "counterparties" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "owner_id" TEXT NOT NULL REFERENCES users(id), "label" TEXT NOT NULL CHECK (length(trim(label)) >= 1 AND length(label) <= 60), "label_search" TEXT NOT NULL, "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, UNIQUE(id, owner_id), UNIQUE(owner_id, label_search)) STRICT;

-- table cycle_closure_lines
CREATE TABLE "cycle_closure_lines" ("closure_id" TEXT NOT NULL, "line_no" INTEGER NOT NULL CHECK (line_no BETWEEN 1 AND 1000), "owner_id" TEXT NOT NULL, "envelope_id" TEXT, "opening" TEXT NOT NULL CHECK (opening GLOB '[0-9-]*' AND length(opening) BETWEEN 1 AND 41), "inflows" TEXT NOT NULL CHECK (inflows GLOB '[0-9]*' AND length(inflows) BETWEEN 1 AND 40), "outflows" TEXT NOT NULL CHECK (outflows GLOB '[0-9]*' AND length(outflows) BETWEEN 1 AND 40), "closing" TEXT NOT NULL CHECK (closing GLOB '[0-9-]*' AND length(closing) BETWEEN 1 AND 41), "to_savings" TEXT NOT NULL CHECK (to_savings GLOB '[0-9]*' AND length(to_savings) BETWEEN 1 AND 40), "retained" TEXT NOT NULL CHECK (retained GLOB '[0-9]*' AND length(retained) BETWEEN 1 AND 40), "overrun_cause" TEXT CHECK (overrun_cause IN ('URGENCY', 'INSUFFICIENT_BUDGET')), PRIMARY KEY(closure_id, line_no), FOREIGN KEY(closure_id, owner_id)REFERENCES cycle_closures(id, owner_id), FOREIGN KEY(envelope_id, owner_id)REFERENCES envelopes(id, owner_id)) STRICT;

-- table cycle_closures
CREATE TABLE "cycle_closures" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "owner_id" TEXT NOT NULL REFERENCES users(id), "cycle_start" TEXT NOT NULL CHECK (cycle_start GLOB '[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]'), "cycle_end" TEXT NOT NULL CHECK (cycle_end GLOB '[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]'), "closed_at" INTEGER NOT NULL, UNIQUE(owner_id, cycle_start), UNIQUE(id, owner_id), CHECK(cycle_end >= cycle_start)) STRICT;

-- table cycle_plan_lines
CREATE TABLE "cycle_plan_lines" ("plan_id" TEXT NOT NULL, "line_no" INTEGER NOT NULL CHECK (line_no BETWEEN 1 AND 1000), "owner_id" TEXT NOT NULL, "envelope_id" TEXT NOT NULL, "category_id" TEXT, "category_kind" TEXT, "planned_minor" INTEGER NOT NULL CHECK (planned_minor BETWEEN 0 AND 1000000000000000), "cap_minor" INTEGER CHECK (cap_minor IS NULL OR cap_minor BETWEEN 1 AND 1000000000000000), PRIMARY KEY(plan_id, line_no), CHECK((category_id IS NULL)=(category_kind IS NULL)), CHECK(category_kind IS NULL OR category_kind = 'EXPENSE'), FOREIGN KEY(plan_id, owner_id)REFERENCES cycle_plans(id, owner_id), FOREIGN KEY(envelope_id, owner_id)REFERENCES envelopes(id, owner_id), FOREIGN KEY(category_id, owner_id, category_kind)REFERENCES categories(id, owner_id, kind)) STRICT;

-- table cycle_plans
CREATE TABLE "cycle_plans" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "owner_id" TEXT NOT NULL REFERENCES users(id), "cycle_start" TEXT NOT NULL CHECK (cycle_start GLOB '[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]'), "version" INTEGER NOT NULL CHECK (version >= 1), "created_at" INTEGER NOT NULL, UNIQUE(owner_id, cycle_start, version), UNIQUE(id, owner_id)) STRICT;

-- table cycle_settings
CREATE TABLE "cycle_settings" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "owner_id" TEXT NOT NULL REFERENCES users(id), "start_day" INTEGER NOT NULL CHECK (start_day BETWEEN 1 AND 28), "effective_from" TEXT NOT NULL CHECK (effective_from GLOB '[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]'), "created_at" INTEGER NOT NULL, UNIQUE(owner_id, effective_from)) STRICT;

-- table derogations
CREATE TABLE "derogations" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "owner_id" TEXT NOT NULL REFERENCES users(id), "movement_id" TEXT NOT NULL UNIQUE, "amount_minor" INTEGER NOT NULL CHECK (amount_minor BETWEEN 1 AND 1000000000000000), "reason" TEXT NOT NULL CHECK (length(trim(reason)) >= 1 AND length(reason) <= 280), "created_at" INTEGER NOT NULL, FOREIGN KEY(movement_id, owner_id)REFERENCES budget_movements(id, owner_id)) STRICT;

-- table display_settings
CREATE TABLE "display_settings" ("name" TEXT NOT NULL PRIMARY KEY CHECK (name IN ('amounts_hidden')), "value" INTEGER NOT NULL CHECK (value IN (0, 1)), "updated_at" INTEGER NOT NULL) STRICT;

-- table envelope_carry_rules
CREATE TABLE "envelope_carry_rules" ("envelope_id" TEXT NOT NULL PRIMARY KEY, "owner_id" TEXT NOT NULL, "rule" TEXT NOT NULL CHECK (rule IN ('ACCUMULATE', 'TO_SAVINGS', 'UNTIL_PAID')), FOREIGN KEY(envelope_id, owner_id)REFERENCES envelopes(id, owner_id)) STRICT;

-- table envelopes
CREATE TABLE "envelopes" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "owner_id" TEXT NOT NULL REFERENCES users(id), "code" TEXT NOT NULL CHECK (code IN ('SAVINGS', 'PERSONAL_USAGE', 'PERSONAL_HELP', 'HELP', 'TITHE', 'SAVINGS_SUB')), "parent_id" TEXT, "label" TEXT NOT NULL CHECK (length(trim(label)) >= 1 AND length(label) <= 60), "sort_order" INTEGER NOT NULL, "created_at" INTEGER NOT NULL, "archived_at" INTEGER, UNIQUE(id, owner_id), FOREIGN KEY(parent_id, owner_id)REFERENCES envelopes(id, owner_id), CHECK((code = 'SAVINGS_SUB')=(parent_id IS NOT NULL))) STRICT;

-- table expected_incomes
CREATE TABLE "expected_incomes" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "owner_id" TEXT NOT NULL, "source_id" TEXT NOT NULL, "amount_minor" INTEGER NOT NULL CHECK (amount_minor BETWEEN 1 AND 1000000000000000), "expected_on" TEXT NOT NULL CHECK (expected_on GLOB '[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]'), "created_at" INTEGER NOT NULL, "cancelled_at" INTEGER, "received_transaction_id" TEXT UNIQUE, CHECK(cancelled_at IS NULL OR received_transaction_id IS NULL), FOREIGN KEY(source_id, owner_id)REFERENCES income_sources(id, owner_id), FOREIGN KEY(received_transaction_id, owner_id)REFERENCES transactions(id, owner_id)) STRICT;

-- table fee_refunds
CREATE TABLE "fee_refunds" ("transaction_id" TEXT NOT NULL PRIMARY KEY, "owner_id" TEXT NOT NULL, "refund_of" TEXT NOT NULL, CHECK(refund_of <> transaction_id), FOREIGN KEY(transaction_id, owner_id)REFERENCES transactions(id, owner_id), FOREIGN KEY(refund_of, owner_id)REFERENCES transactions(id, owner_id)) STRICT;

-- table financial_reviews
CREATE TABLE "financial_reviews" ("owner_id" TEXT NOT NULL REFERENCES users(id), "kind" TEXT NOT NULL CHECK (kind IN ('DAY', 'WEEK', 'CYCLE')), "period_start" TEXT NOT NULL CHECK (period_start GLOB '[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]'), "note" TEXT CHECK (note IS NULL OR(length(trim(note)) >= 1 AND length(note) <= 280)), "reviewed_at" INTEGER NOT NULL, PRIMARY KEY(owner_id, kind, period_start)) STRICT;

-- table goal_versions
CREATE TABLE "goal_versions" ("goal_id" TEXT NOT NULL, "owner_id" TEXT NOT NULL, "version" INTEGER NOT NULL CHECK (version >= 1), "status" TEXT NOT NULL CHECK (status IN ('ACTIVE', 'SUSPENDED', 'CLOSED')), "label" TEXT NOT NULL CHECK (length(trim(label)) >= 1 AND length(label) <= 60), "target_minor" INTEGER CHECK (target_minor IS NULL OR target_minor BETWEEN 1 AND 1000000000000000), "months" INTEGER CHECK (months IS NULL OR months BETWEEN 1 AND 24), "monthly_minor" INTEGER CHECK (monthly_minor IS NULL OR monthly_minor BETWEEN 1 AND 1000000000000000), "due_on" TEXT CHECK (due_on IS NULL OR due_on GLOB '[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]'), "priority" INTEGER NOT NULL CHECK (priority BETWEEN 1 AND 3), "reserved_minor" TEXT NOT NULL, "created_at" INTEGER NOT NULL, PRIMARY KEY(goal_id, version), CHECK(months IS NULL OR target_minor IS NULL), CHECK(monthly_minor IS NULL OR months IS NOT NULL), FOREIGN KEY(goal_id, owner_id)REFERENCES goals(id, owner_id)) STRICT;

-- table goals
CREATE TABLE "goals" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "owner_id" TEXT NOT NULL REFERENCES users(id), "envelope_id" TEXT NOT NULL, "kind" TEXT NOT NULL CHECK (kind IN ('GOAL', 'EMERGENCY')), "created_at" INTEGER NOT NULL, UNIQUE(id, owner_id), FOREIGN KEY(envelope_id, owner_id)REFERENCES envelopes(id, owner_id)) STRICT;

-- table income_sources
CREATE TABLE "income_sources" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "owner_id" TEXT NOT NULL REFERENCES users(id), "label" TEXT NOT NULL CHECK (length(trim(label)) >= 1 AND length(label) <= 60), "label_search" TEXT NOT NULL, "nature" TEXT NOT NULL CHECK (nature IN ('REGULAR', 'SEASONAL', 'OCCASIONAL')), "season_from" INTEGER CHECK (season_from IS NULL OR season_from BETWEEN 1 AND 12), "season_to" INTEGER CHECK (season_to IS NULL OR season_to BETWEEN 1 AND 12), "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "archived_at" INTEGER, UNIQUE(id, owner_id), CHECK((nature = 'SEASONAL')=(season_from IS NOT NULL)), CHECK((season_from IS NULL)=(season_to IS NULL))) STRICT;

-- table income_transaction_sources
CREATE TABLE "income_transaction_sources" ("transaction_id" TEXT NOT NULL PRIMARY KEY, "owner_id" TEXT NOT NULL, "source_id" TEXT, "updated_at" INTEGER NOT NULL, FOREIGN KEY(transaction_id, owner_id)REFERENCES transactions(id, owner_id), FOREIGN KEY(source_id, owner_id)REFERENCES income_sources(id, owner_id)) STRICT;

-- table journal_entries
CREATE TABLE "journal_entries" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "transaction_id" TEXT NOT NULL UNIQUE, "owner_id" TEXT NOT NULL, "currency" TEXT NOT NULL CHECK (length(currency) = 3 AND currency GLOB '[A-Z][A-Z][A-Z]'), UNIQUE(id, owner_id, currency), FOREIGN KEY(transaction_id, owner_id)REFERENCES transactions(id, owner_id)) STRICT;

-- table obligation_operations
CREATE TABLE "obligation_operations" ("transaction_id" TEXT NOT NULL PRIMARY KEY, "owner_id" TEXT NOT NULL, "obligation_id" TEXT NOT NULL, "role" TEXT NOT NULL CHECK (role IN ('ORIGIN', 'PAYMENT', 'WRITE_OFF')), FOREIGN KEY(transaction_id, owner_id)REFERENCES transactions(id, owner_id), FOREIGN KEY(obligation_id, owner_id)REFERENCES obligations(id, owner_id)) STRICT;

-- table obligations
CREATE TABLE "obligations" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "owner_id" TEXT NOT NULL, "kind" TEXT NOT NULL CHECK (kind IN ('DEBT', 'RECEIVABLE')), "counterparty_id" TEXT NOT NULL, "account_id" TEXT NOT NULL UNIQUE, "currency" TEXT NOT NULL, "note" TEXT CHECK (note IS NULL OR length(note) <= 280), "due_on" TEXT CHECK (due_on IS NULL OR due_on GLOB '[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]'), "created_at" INTEGER NOT NULL, UNIQUE(id, owner_id), FOREIGN KEY(counterparty_id, owner_id)REFERENCES counterparties(id, owner_id), FOREIGN KEY(account_id, owner_id, currency, kind)REFERENCES accounts(id, owner_id, currency, function)) STRICT;

-- table owner_profiles
CREATE TABLE "owner_profiles" ("owner_id" TEXT NOT NULL PRIMARY KEY REFERENCES users(id), "display_name" TEXT NOT NULL CHECK (length(trim(display_name)) >= 1 AND length(display_name) <= 60), "currency" TEXT NOT NULL CHECK (currency = 'XAF'), "updated_at" INTEGER NOT NULL) STRICT;

-- table postings
CREATE TABLE "postings" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "entry_id" TEXT NOT NULL, "owner_id" TEXT NOT NULL, "currency" TEXT NOT NULL, "account_id" TEXT NOT NULL, "line_no" INTEGER NOT NULL CHECK (line_no BETWEEN 1 AND 100), "side" TEXT NOT NULL CHECK (side IN ('DEBIT', 'CREDIT')), "amount_minor" INTEGER NOT NULL CHECK (amount_minor > 0 AND amount_minor <= 1000000000000000), UNIQUE(entry_id, line_no), FOREIGN KEY(entry_id, owner_id, currency)REFERENCES journal_entries(id, owner_id, currency), FOREIGN KEY(account_id, owner_id, currency)REFERENCES accounts(id, owner_id, currency)) STRICT;

-- table purchase_intents
CREATE TABLE "purchase_intents" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "owner_id" TEXT NOT NULL REFERENCES users(id), "created_at" INTEGER NOT NULL, UNIQUE(id, owner_id)) STRICT;

-- table purchase_versions
CREATE TABLE "purchase_versions" ("intent_id" TEXT NOT NULL, "owner_id" TEXT NOT NULL, "version" INTEGER NOT NULL CHECK (version >= 1), "status" TEXT NOT NULL CHECK (status IN ('OPEN', 'POSTPONED', 'CONFIRMED', 'ABANDONED')), "label" TEXT NOT NULL CHECK (length(trim(label)) >= 1 AND length(label) <= 60), "amount_minor" INTEGER NOT NULL CHECK (amount_minor BETWEEN 1 AND 1000000000000000), "envelope_id" TEXT NOT NULL, "category_id" TEXT REFERENCES categories(id), "priority" INTEGER NOT NULL CHECK (priority BETWEEN 1 AND 3), "urgent" INTEGER NOT NULL CHECK (urgent IN (0, 1)), "wait_until" INTEGER, "remind_on" TEXT CHECK (remind_on IS NULL OR remind_on GLOB '[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]'), "created_at" INTEGER NOT NULL, PRIMARY KEY(intent_id, version), CHECK((status = 'POSTPONED')=(remind_on IS NOT NULL)), FOREIGN KEY(intent_id, owner_id)REFERENCES purchase_intents(id, owner_id), FOREIGN KEY(envelope_id, owner_id)REFERENCES envelopes(id, owner_id)) STRICT;

-- table reconciliations
CREATE TABLE "reconciliations" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "owner_id" TEXT NOT NULL, "wallet_id" TEXT NOT NULL, "observed_minor" INTEGER NOT NULL CHECK (observed_minor >= 0 AND observed_minor <= 1000000000000000), "expected_minor" INTEGER NOT NULL CHECK (expected_minor BETWEEN -1000000000000000 AND 1000000000000000), "ledger_marker" INTEGER NOT NULL CHECK (ledger_marker >= 0), "checked_at" INTEGER NOT NULL, "status" TEXT NOT NULL CHECK (status IN ('MATCHED', 'DIFFERENCE', 'ADJUSTED')), "reason" TEXT CHECK (reason IN ('UNIDENTIFIED_OMISSION', 'COUNTING_ERROR', 'UNDETAILED_FEES', 'OTHER')), "note" TEXT CHECK (note IS NULL OR length(note) <= 280), "adjustment_transaction_id" TEXT UNIQUE, "adjusted_at" INTEGER, CHECK((status = 'MATCHED')=(observed_minor = expected_minor)), CHECK((status = 'ADJUSTED')=(adjustment_transaction_id IS NOT NULL)), CHECK((status = 'ADJUSTED')=(reason IS NOT NULL)), CHECK((status = 'ADJUSTED')=(adjusted_at IS NOT NULL)), CHECK(status = 'ADJUSTED' OR note IS NULL), FOREIGN KEY(wallet_id, owner_id)REFERENCES wallets(id, owner_id), FOREIGN KEY(adjustment_transaction_id, owner_id)REFERENCES transactions(id, owner_id)) STRICT;

-- table recovery_keys
CREATE TABLE "recovery_keys" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "key_material" BLOB NOT NULL CHECK (length(key_material) = 32), "fingerprint" TEXT NOT NULL CHECK (length(fingerprint) = 16), "created_at" INTEGER NOT NULL, "confirmed_at" INTEGER, "retired_at" INTEGER) STRICT;

-- table recurrence_occurrences
CREATE TABLE "recurrence_occurrences" ("recurrence_id" TEXT NOT NULL, "owner_id" TEXT NOT NULL, "due_on" TEXT NOT NULL CHECK (due_on GLOB '[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]'), "expected_minor" INTEGER NOT NULL CHECK (expected_minor BETWEEN 1 AND 1000000000000000), "transaction_id" TEXT UNIQUE, "skipped_at" INTEGER, "updated_at" INTEGER NOT NULL, PRIMARY KEY(recurrence_id, due_on), CHECK(transaction_id IS NULL OR skipped_at IS NULL), FOREIGN KEY(recurrence_id, owner_id)REFERENCES recurrences(id, owner_id), FOREIGN KEY(transaction_id, owner_id)REFERENCES transactions(id, owner_id)) STRICT;

-- table recurrences
CREATE TABLE "recurrences" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "owner_id" TEXT NOT NULL REFERENCES users(id), "kind" TEXT NOT NULL CHECK (kind IN ('INCOME', 'EXPENSE')), "label" TEXT NOT NULL CHECK (length(trim(label)) >= 1 AND length(label) <= 60), "amount_minor" INTEGER NOT NULL CHECK (amount_minor BETWEEN 1 AND 1000000000000000), "unit" TEXT NOT NULL CHECK (unit IN ('WEEK', 'MONTH')), "every" INTEGER NOT NULL CHECK (every BETWEEN 1 AND 12), "first_on" TEXT NOT NULL CHECK (first_on GLOB '[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]'), "ends_on" TEXT CHECK (ends_on IS NULL OR ends_on GLOB '[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]'), "category_id" TEXT, "envelope_id" TEXT, "wallet_id" TEXT, "source_id" TEXT, "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, UNIQUE(id, owner_id), CHECK(source_id IS NULL OR kind = 'INCOME'), FOREIGN KEY(category_id, owner_id, kind)REFERENCES categories(id, owner_id, kind), FOREIGN KEY(envelope_id, owner_id)REFERENCES envelopes(id, owner_id), FOREIGN KEY(wallet_id, owner_id)REFERENCES wallets(id, owner_id), FOREIGN KEY(source_id, owner_id)REFERENCES income_sources(id, owner_id)) STRICT;

-- table reflection_delays
CREATE TABLE "reflection_delays" ("owner_id" TEXT NOT NULL PRIMARY KEY REFERENCES users(id), "from_1" INTEGER NOT NULL CHECK (from_1 >= 1), "hours_1" INTEGER NOT NULL CHECK (hours_1 BETWEEN 0 AND 720), "from_2" INTEGER NOT NULL CHECK (from_2 > from_1), "hours_2" INTEGER NOT NULL CHECK (hours_2 BETWEEN hours_1 AND 720), "from_3" INTEGER NOT NULL CHECK (from_3 > from_2), "hours_3" INTEGER NOT NULL CHECK (hours_3 BETWEEN hours_2 AND 720), "updated_at" INTEGER NOT NULL) STRICT;

-- table transaction_civil_dates
CREATE TABLE "transaction_civil_dates" ("transaction_id" TEXT NOT NULL PRIMARY KEY, "owner_id" TEXT NOT NULL, "occurred_on" TEXT NOT NULL CHECK (occurred_on GLOB '[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]'), "time_zone" TEXT NOT NULL CHECK (length(time_zone) BETWEEN 1 AND 64), "source" TEXT NOT NULL CHECK (source IN ('ENTRY', 'MIGRATION')), FOREIGN KEY(transaction_id, owner_id)REFERENCES transactions(id, owner_id)) STRICT;

-- table transaction_details
CREATE TABLE "transaction_details" ("transaction_id" TEXT NOT NULL PRIMARY KEY, "owner_id" TEXT NOT NULL, "category_id" TEXT, "category_kind" TEXT, "note" TEXT CHECK (note IS NULL OR length(note) <= 280), "note_search" TEXT, "refund_of" TEXT, "corrects" TEXT UNIQUE, CHECK((category_id IS NULL)=(category_kind IS NULL)), CHECK((note IS NULL)=(note_search IS NULL)), FOREIGN KEY(transaction_id, owner_id)REFERENCES transactions(id, owner_id), FOREIGN KEY(category_id, owner_id, category_kind)REFERENCES categories(id, owner_id, kind), FOREIGN KEY(refund_of, owner_id)REFERENCES transactions(id, owner_id), FOREIGN KEY(corrects, owner_id)REFERENCES transactions(id, owner_id)) STRICT;

-- table transaction_kinds
CREATE TABLE "transaction_kinds" ("code" TEXT NOT NULL PRIMARY KEY, "requires_entry" INTEGER NOT NULL CHECK (requires_entry IN (0, 1))) STRICT;

-- table transaction_metadata_changes
CREATE TABLE "transaction_metadata_changes" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "owner_id" TEXT NOT NULL, "transaction_id" TEXT NOT NULL, "field" TEXT NOT NULL CHECK (field IN ('CATEGORY', 'NOTE')), "old_value" TEXT, "new_value" TEXT, "changed_at" INTEGER NOT NULL, FOREIGN KEY(transaction_id, owner_id)REFERENCES transactions(id, owner_id)) STRICT;

-- table transactions
CREATE TABLE "transactions" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "owner_id" TEXT NOT NULL REFERENCES users(id), "kind" TEXT NOT NULL REFERENCES transaction_kinds(code), "status" TEXT NOT NULL CHECK (status IN ('DRAFT', 'PENDING_CONFIRMATION', 'POSTED', 'REJECTED', 'CANCELLED', 'REVERSED')), "idempotency_key" TEXT NOT NULL CHECK (length(idempotency_key) BETWEEN 8 AND 128), "payload_hash" TEXT NOT NULL CHECK (length(payload_hash) = 64 AND payload_hash NOT GLOB '*[^0-9a-f]*'), "occurred_at" INTEGER NOT NULL, "recorded_at" INTEGER NOT NULL, "posted_at" INTEGER, "reversed_at" INTEGER, "reversal_of" TEXT, UNIQUE(owner_id, idempotency_key), UNIQUE(id, owner_id), UNIQUE(reversal_of), FOREIGN KEY(reversal_of, owner_id)REFERENCES transactions(id, owner_id), CHECK((kind = 'REVERSAL')=(reversal_of IS NOT NULL)), CHECK(reversal_of IS NULL OR reversal_of <> id), CHECK((status IN ('POSTED', 'REVERSED'))=(posted_at IS NOT NULL)), CHECK((status = 'REVERSED')=(reversed_at IS NOT NULL))) STRICT;

-- table users
CREATE TABLE "users" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "created_at" INTEGER NOT NULL) STRICT;

-- table wallet_label_changes
CREATE TABLE "wallet_label_changes" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "owner_id" TEXT NOT NULL, "wallet_id" TEXT NOT NULL, "old_label" TEXT NOT NULL CHECK (length(trim(old_label)) >= 1 AND length(old_label) <= 60), "new_label" TEXT NOT NULL CHECK (length(trim(new_label)) >= 1 AND length(new_label) <= 60), "changed_at" INTEGER NOT NULL, CHECK(new_label <> old_label), FOREIGN KEY(wallet_id, owner_id)REFERENCES wallets(id, owner_id)) STRICT;

-- table wallet_status_events
CREATE TABLE "wallet_status_events" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "owner_id" TEXT NOT NULL, "wallet_id" TEXT NOT NULL, "event" TEXT NOT NULL CHECK (event IN ('ARCHIVED', 'REACTIVATED')), "occurred_at" INTEGER NOT NULL, FOREIGN KEY(wallet_id, owner_id)REFERENCES wallets(id, owner_id)) STRICT;

-- table wallets
CREATE TABLE "wallets" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "owner_id" TEXT NOT NULL REFERENCES users(id), "account_id" TEXT NOT NULL UNIQUE, "currency" TEXT NOT NULL, "account_function" TEXT NOT NULL CHECK (account_function = 'WALLET'), "type" TEXT NOT NULL CHECK (type IN ('CASH', 'MOBILE_MONEY', 'PREPAID_CARD', 'BANK_ACCOUNT', 'OTHER')), "balance_policy" TEXT NOT NULL CHECK (balance_policy = 'NON_NEGATIVE'), "label" TEXT NOT NULL CHECK (length(trim(label)) >= 1 AND length(label) <= 60), "created_at" INTEGER NOT NULL, UNIQUE(id, owner_id), FOREIGN KEY(account_id, owner_id, currency, account_function)REFERENCES accounts(id, owner_id, currency, function)) STRICT;

-- trigger trg_account_functions_no_delete
CREATE TRIGGER trg_account_functions_no_delete BEFORE DELETE ON account_functions BEGIN SELECT RAISE (ABORT, 'REFERENCE_DATA_IMMUTABLE');END;

-- trigger trg_account_functions_no_update
CREATE TRIGGER trg_account_functions_no_update BEFORE UPDATE ON account_functions BEGIN SELECT RAISE (ABORT, 'REFERENCE_DATA_IMMUTABLE');END;

-- trigger trg_accounts_identity_immutable
CREATE TRIGGER trg_accounts_identity_immutable BEFORE UPDATE OF id, owner_id ON accounts WHEN NEW.id IS NOT OLD.id OR NEW.owner_id IS NOT OLD.owner_id BEGIN SELECT RAISE (ABORT, 'ACCOUNT_IDENTITY_IMMUTABLE');END;

-- trigger trg_accounts_used_no_delete
CREATE TRIGGER trg_accounts_used_no_delete BEFORE DELETE ON accounts WHEN EXISTS (SELECT 1 FROM postings WHERE account_id = OLD.id) BEGIN SELECT RAISE (ABORT, 'ACCOUNT_IN_USE');END;

-- trigger trg_accounts_used_structure_immutable
CREATE TRIGGER trg_accounts_used_structure_immutable BEFORE UPDATE OF family, function, currency ON accounts WHEN(NEW.family IS NOT OLD.family OR NEW.function IS NOT OLD.function OR NEW.currency IS NOT OLD.currency)AND EXISTS (SELECT 1 FROM postings WHERE account_id = OLD.id) BEGIN SELECT RAISE (ABORT, 'ACCOUNT_IN_USE');END;

-- trigger trg_accounts_wallet_archive_zero
CREATE TRIGGER trg_accounts_wallet_archive_zero BEFORE UPDATE OF archived_at ON accounts WHEN NEW.archived_at IS NOT NULL AND OLD.archived_at IS NULL AND OLD.function = 'WALLET' AND (SELECT coalesce(sum(CASE p.side WHEN 'DEBIT' THEN p.amount_minor END), 0) - coalesce(sum(CASE p.side WHEN 'CREDIT' THEN p.amount_minor END), 0) FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id JOIN transactions AS t ON t.id = e.transaction_id WHERE p.account_id = OLD.id AND t.status IN ('POSTED', 'REVERSED')) <> 0 BEGIN SELECT RAISE (ABORT, 'BALANCE_NOT_ZERO');END;

-- trigger trg_alert_thresholds_no_delete
CREATE TRIGGER trg_alert_thresholds_no_delete BEFORE DELETE ON alert_thresholds BEGIN SELECT RAISE (ABORT, 'EVENT_IMMUTABLE');END;

-- trigger trg_alert_thresholds_no_update
CREATE TRIGGER trg_alert_thresholds_no_update BEFORE UPDATE ON alert_thresholds BEGIN SELECT RAISE (ABORT, 'EVENT_IMMUTABLE');END;

-- trigger trg_alternatives_insert
CREATE TRIGGER trg_alternatives_insert BEFORE INSERT ON allocation_alternatives WHEN (SELECT kind FROM budget_movements WHERE id = NEW.movement_id) IS NOT 'REALLOCATION' OR (SELECT kind FROM budget_movements WHERE id = NEW.income_movement_id) IS NOT 'POLICY_ALLOCATION' OR EXISTS (SELECT 1 FROM budget_movements WHERE reversal_of = NEW.income_movement_id) BEGIN SELECT RAISE (ABORT, 'ALTERNATIVE_INVALID');END;

-- trigger trg_alternatives_no_delete
CREATE TRIGGER trg_alternatives_no_delete BEFORE DELETE ON allocation_alternatives BEGIN SELECT RAISE (ABORT, 'BUDGET_IMMUTABLE');END;

-- trigger trg_alternatives_no_update
CREATE TRIGGER trg_alternatives_no_update BEFORE UPDATE ON allocation_alternatives BEGIN SELECT RAISE (ABORT, 'BUDGET_IMMUTABLE');END;

-- trigger trg_backup_events_no_delete
CREATE TRIGGER trg_backup_events_no_delete BEFORE DELETE ON backup_events BEGIN SELECT RAISE (ABORT, 'EVENT_IMMUTABLE');END;

-- trigger trg_backup_events_no_update
CREATE TRIGGER trg_backup_events_no_update BEFORE UPDATE ON backup_events BEGIN SELECT RAISE (ABORT, 'EVENT_IMMUTABLE');END;

-- trigger trg_carry_rules_immutable
CREATE TRIGGER trg_carry_rules_immutable BEFORE UPDATE ON envelope_carry_rules BEGIN SELECT RAISE (ABORT, 'CYCLE_IMMUTABLE');END;

-- trigger trg_carry_rules_no_delete
CREATE TRIGGER trg_carry_rules_no_delete BEFORE DELETE ON envelope_carry_rules BEGIN SELECT RAISE (ABORT, 'CYCLE_IMMUTABLE');END;

-- trigger trg_categories_immutable
CREATE TRIGGER trg_categories_immutable BEFORE UPDATE ON categories WHEN NEW.id IS NOT OLD.id OR NEW.owner_id IS NOT OLD.owner_id OR NEW.kind IS NOT OLD.kind OR NEW.is_default IS NOT OLD.is_default OR NEW.created_at IS NOT OLD.created_at BEGIN SELECT RAISE (ABORT, 'CATEGORY_IMMUTABLE');END;

-- trigger trg_categories_no_delete
CREATE TRIGGER trg_categories_no_delete BEFORE DELETE ON categories BEGIN SELECT RAISE (ABORT, 'CATEGORY_IMMUTABLE');END;

-- trigger trg_category_essentials_identity
CREATE TRIGGER trg_category_essentials_identity BEFORE UPDATE ON category_essentials WHEN NEW.category_id IS NOT OLD.category_id OR NEW.owner_id IS NOT OLD.owner_id BEGIN SELECT RAISE (ABORT, 'CATEGORY_IMMUTABLE');END;

-- trigger trg_category_essentials_no_delete
CREATE TRIGGER trg_category_essentials_no_delete BEFORE DELETE ON category_essentials BEGIN SELECT RAISE (ABORT, 'CATEGORY_IMMUTABLE');END;

-- trigger trg_civil_dates_no_delete
CREATE TRIGGER trg_civil_dates_no_delete BEFORE DELETE ON transaction_civil_dates WHEN (SELECT status FROM transactions WHERE id = OLD.transaction_id) IS NOT 'DRAFT' BEGIN SELECT RAISE (ABORT, 'CIVIL_DATE_IMMUTABLE');END;

-- trigger trg_civil_dates_no_update
CREATE TRIGGER trg_civil_dates_no_update BEFORE UPDATE ON transaction_civil_dates BEGIN SELECT RAISE (ABORT, 'CIVIL_DATE_IMMUTABLE');END;

-- trigger trg_closure_lines_immutable
CREATE TRIGGER trg_closure_lines_immutable BEFORE UPDATE ON cycle_closure_lines BEGIN SELECT RAISE (ABORT, 'CLOSURE_IMMUTABLE');END;

-- trigger trg_closure_lines_no_delete
CREATE TRIGGER trg_closure_lines_no_delete BEFORE DELETE ON cycle_closure_lines BEGIN SELECT RAISE (ABORT, 'CLOSURE_IMMUTABLE');END;

-- trigger trg_closure_movements_immutable
CREATE TRIGGER trg_closure_movements_immutable BEFORE UPDATE ON closure_movements BEGIN SELECT RAISE (ABORT, 'CLOSURE_IMMUTABLE');END;

-- trigger trg_closure_movements_no_delete
CREATE TRIGGER trg_closure_movements_no_delete BEFORE DELETE ON closure_movements BEGIN SELECT RAISE (ABORT, 'CLOSURE_IMMUTABLE');END;

-- trigger trg_closures_immutable
CREATE TRIGGER trg_closures_immutable BEFORE UPDATE ON cycle_closures BEGIN SELECT RAISE (ABORT, 'CLOSURE_IMMUTABLE');END;

-- trigger trg_closures_in_order
CREATE TRIGGER trg_closures_in_order BEFORE INSERT ON cycle_closures BEGIN SELECT RAISE (ABORT, 'CLOSURE_OUT_OF_ORDER') WHERE EXISTS (SELECT 1 FROM cycle_closures AS c WHERE c.owner_id = NEW.owner_id AND c.cycle_end >= NEW.cycle_start);END;

-- trigger trg_closures_no_delete
CREATE TRIGGER trg_closures_no_delete BEFORE DELETE ON cycle_closures BEGIN SELECT RAISE (ABORT, 'CLOSURE_IMMUTABLE');END;

-- trigger trg_commitments_no_delete
CREATE TRIGGER trg_commitments_no_delete BEFORE DELETE ON commitments BEGIN SELECT RAISE (ABORT, 'COMMITMENT_IMMUTABLE');END;

-- trigger trg_commitments_update
CREATE TRIGGER trg_commitments_update BEFORE UPDATE ON commitments WHEN OLD.ended_at IS NOT NULL OR NEW.ended_at IS NULL OR NEW.id IS NOT OLD.id OR NEW.owner_id IS NOT OLD.owner_id OR NEW.kind IS NOT OLD.kind OR NEW.started_at IS NOT OLD.started_at BEGIN SELECT RAISE (ABORT, 'COMMITMENT_IMMUTABLE');END;

-- trigger trg_counterparties_identity
CREATE TRIGGER trg_counterparties_identity BEFORE UPDATE ON counterparties WHEN NEW.id IS NOT OLD.id OR NEW.owner_id IS NOT OLD.owner_id OR NEW.created_at IS NOT OLD.created_at BEGIN SELECT RAISE (ABORT, 'COUNTERPARTY_IMMUTABLE');END;

-- trigger trg_counterparties_no_delete
CREATE TRIGGER trg_counterparties_no_delete BEFORE DELETE ON counterparties BEGIN SELECT RAISE (ABORT, 'COUNTERPARTY_IMMUTABLE');END;

-- trigger trg_cycle_plans_no_delete
CREATE TRIGGER trg_cycle_plans_no_delete BEFORE DELETE ON cycle_plans BEGIN SELECT RAISE (ABORT, 'PLAN_IMMUTABLE');END;

-- trigger trg_cycle_plans_no_update
CREATE TRIGGER trg_cycle_plans_no_update BEFORE UPDATE ON cycle_plans BEGIN SELECT RAISE (ABORT, 'PLAN_IMMUTABLE');END;

-- trigger trg_cycle_settings_immutable
CREATE TRIGGER trg_cycle_settings_immutable BEFORE UPDATE ON cycle_settings BEGIN SELECT RAISE (ABORT, 'CYCLE_IMMUTABLE');END;

-- trigger trg_cycle_settings_no_delete
CREATE TRIGGER trg_cycle_settings_no_delete BEFORE DELETE ON cycle_settings BEGIN SELECT RAISE (ABORT, 'CYCLE_IMMUTABLE');END;

-- trigger trg_derogations_immutable
CREATE TRIGGER trg_derogations_immutable BEFORE UPDATE ON derogations BEGIN SELECT RAISE (ABORT, 'DEROGATION_IMMUTABLE');END;

-- trigger trg_derogations_no_delete
CREATE TRIGGER trg_derogations_no_delete BEFORE DELETE ON derogations BEGIN SELECT RAISE (ABORT, 'DEROGATION_IMMUTABLE');END;

-- trigger trg_details_audit_category
CREATE TRIGGER trg_details_audit_category AFTER UPDATE OF category_id ON transaction_details WHEN NEW.category_id IS NOT OLD.category_id BEGIN INSERT INTO transaction_metadata_changes (owner_id, transaction_id, field, old_value, new_value, changed_at) VALUES (NEW.owner_id, NEW.transaction_id, 'CATEGORY', OLD.category_id, NEW.category_id, unixepoch() * 1000);END;

-- trigger trg_details_audit_note
CREATE TRIGGER trg_details_audit_note AFTER UPDATE OF note ON transaction_details WHEN NEW.note IS NOT OLD.note BEGIN INSERT INTO transaction_metadata_changes (owner_id, transaction_id, field, old_value, new_value, changed_at) VALUES (NEW.owner_id, NEW.transaction_id, 'NOTE', OLD.note, NEW.note, unixepoch() * 1000);END;

-- trigger trg_details_insert_check
CREATE TRIGGER trg_details_insert_check BEFORE INSERT ON transaction_details BEGIN SELECT RAISE (ABORT, 'DETAILS_INVALID') WHERE (SELECT status FROM transactions WHERE id = NEW.transaction_id) NOT IN ('POSTED') OR(NEW.category_kind = 'INCOME' AND (SELECT kind FROM transactions WHERE id = NEW.transaction_id) <> 'INCOME')OR(NEW.category_kind = 'EXPENSE' AND (SELECT kind FROM transactions WHERE id = NEW.transaction_id) NOT IN ('EXPENSE', 'EXPENSE_REFUND'))OR((NEW.refund_of IS NOT NULL)<>((SELECT kind FROM transactions WHERE id = NEW.transaction_id) = 'EXPENSE_REFUND'));SELECT RAISE (ABORT, 'REFUND_TARGET_INVALID') WHERE NEW.refund_of IS NOT NULL AND NOT EXISTS (SELECT 1 FROM transactions AS t WHERE t.id = NEW.refund_of AND t.kind = 'EXPENSE' AND t.status = 'POSTED');SELECT RAISE (ABORT, 'REFUND_EXCEEDS_REMAINING') WHERE NEW.refund_of IS NOT NULL AND((SELECT coalesce(sum(p.amount_minor), 0) FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id JOIN transactions AS t ON t.id = e.transaction_id JOIN accounts AS a ON a.id = p.account_id WHERE a.function = 'GENERAL_EXPENSE' AND p.side = 'CREDIT' AND t.status = 'POSTED' AND t.kind = 'EXPENSE_REFUND' AND(t.id = NEW.transaction_id OR t.id IN (SELECT d.transaction_id FROM transaction_details AS d WHERE d.refund_of = NEW.refund_of))) > (SELECT coalesce(sum(p.amount_minor), 0) FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id JOIN accounts AS a ON a.id = p.account_id WHERE e.transaction_id = NEW.refund_of AND a.function = 'GENERAL_EXPENSE' AND p.side = 'DEBIT'));END;

-- trigger trg_details_no_delete
CREATE TRIGGER trg_details_no_delete BEFORE DELETE ON transaction_details BEGIN SELECT RAISE (ABORT, 'DETAILS_IMMUTABLE');END;

-- trigger trg_details_update_check
CREATE TRIGGER trg_details_update_check BEFORE UPDATE ON transaction_details WHEN NEW.transaction_id IS NOT OLD.transaction_id OR NEW.owner_id IS NOT OLD.owner_id OR NEW.refund_of IS NOT OLD.refund_of OR NEW.corrects IS NOT OLD.corrects OR (SELECT status FROM transactions WHERE id = OLD.transaction_id) <> 'POSTED' OR(NEW.category_kind = 'INCOME' AND (SELECT kind FROM transactions WHERE id = NEW.transaction_id) <> 'INCOME')OR(NEW.category_kind = 'EXPENSE' AND (SELECT kind FROM transactions WHERE id = NEW.transaction_id) NOT IN ('EXPENSE', 'EXPENSE_REFUND'))BEGIN SELECT RAISE (ABORT, 'DETAILS_IMMUTABLE');END;

-- trigger trg_entries_delete_draft_only
CREATE TRIGGER trg_entries_delete_draft_only BEFORE DELETE ON journal_entries WHEN (SELECT status FROM transactions WHERE id = OLD.transaction_id) IS NOT 'DRAFT' BEGIN SELECT RAISE (ABORT, 'TRANSACTION_NOT_DRAFT');END;

-- trigger trg_entries_insert_draft_only
CREATE TRIGGER trg_entries_insert_draft_only BEFORE INSERT ON journal_entries WHEN (SELECT status FROM transactions WHERE id = NEW.transaction_id) IS NOT 'DRAFT' BEGIN SELECT RAISE (ABORT, 'TRANSACTION_NOT_DRAFT');END;

-- trigger trg_entries_no_update
CREATE TRIGGER trg_entries_no_update BEFORE UPDATE ON journal_entries BEGIN SELECT RAISE (ABORT, 'ENTRY_IMMUTABLE');END;

-- trigger trg_envelopes_no_delete
CREATE TRIGGER trg_envelopes_no_delete BEFORE DELETE ON envelopes BEGIN SELECT RAISE (ABORT, 'ENVELOPE_IMMUTABLE');END;

-- trigger trg_envelopes_open_goal
CREATE TRIGGER trg_envelopes_open_goal BEFORE UPDATE OF archived_at ON envelopes WHEN NEW.archived_at IS NOT NULL AND OLD.archived_at IS NULL AND EXISTS (SELECT 1 FROM goals AS g WHERE g.envelope_id = NEW.id AND NOT EXISTS (SELECT 1 FROM goal_versions AS v WHERE v.goal_id = g.id AND v.status = 'CLOSED')) BEGIN SELECT RAISE (ABORT, 'GOAL_OPEN');END;

-- trigger trg_envelopes_parent_savings
CREATE TRIGGER trg_envelopes_parent_savings BEFORE INSERT ON envelopes WHEN NEW.parent_id IS NOT NULL BEGIN SELECT RAISE (ABORT, 'ENVELOPE_PARENT_INVALID') WHERE NOT EXISTS (SELECT 1 FROM envelopes AS p WHERE p.id = NEW.parent_id AND p.owner_id = NEW.owner_id AND p.code = 'SAVINGS');END;

-- trigger trg_envelopes_update
CREATE TRIGGER trg_envelopes_update BEFORE UPDATE ON envelopes BEGIN SELECT RAISE (ABORT, 'ENVELOPE_IMMUTABLE') WHERE NEW.id IS NOT OLD.id OR NEW.owner_id IS NOT OLD.owner_id OR NEW.code IS NOT OLD.code OR NEW.parent_id IS NOT OLD.parent_id OR NEW.created_at IS NOT OLD.created_at OR(OLD.code <> 'SAVINGS_SUB' AND NEW.archived_at IS NOT NULL);END;

-- trigger trg_expected_incomes_insert
CREATE TRIGGER trg_expected_incomes_insert BEFORE INSERT ON expected_incomes WHEN NEW.cancelled_at IS NOT NULL OR NEW.received_transaction_id IS NOT NULL BEGIN SELECT RAISE (ABORT, 'EXPECTED_INCOME_INVALID');END;

-- trigger trg_expected_incomes_no_delete
CREATE TRIGGER trg_expected_incomes_no_delete BEFORE DELETE ON expected_incomes BEGIN SELECT RAISE (ABORT, 'EXPECTED_INCOME_IMMUTABLE');END;

-- trigger trg_expected_incomes_received
CREATE TRIGGER trg_expected_incomes_received BEFORE UPDATE OF received_transaction_id ON expected_incomes WHEN NEW.received_transaction_id IS NOT NULL AND NEW.received_transaction_id IS NOT OLD.received_transaction_id AND NOT EXISTS (SELECT 1 FROM transactions WHERE id = NEW.received_transaction_id AND kind = 'INCOME' AND status = 'POSTED') BEGIN SELECT RAISE (ABORT, 'EXPECTED_INCOME_INVALID');END;

-- trigger trg_expected_incomes_update
CREATE TRIGGER trg_expected_incomes_update BEFORE UPDATE ON expected_incomes WHEN NEW.id IS NOT OLD.id OR NEW.owner_id IS NOT OLD.owner_id OR NEW.source_id IS NOT OLD.source_id OR NEW.amount_minor IS NOT OLD.amount_minor OR NEW.expected_on IS NOT OLD.expected_on OR NEW.created_at IS NOT OLD.created_at OR OLD.cancelled_at IS NOT NULL BEGIN SELECT RAISE (ABORT, 'EXPECTED_INCOME_IMMUTABLE');END;

-- trigger trg_fee_refunds_insert
CREATE TRIGGER trg_fee_refunds_insert BEFORE INSERT ON fee_refunds BEGIN SELECT RAISE (ABORT, 'FEE_REFUND_INVALID') WHERE NOT EXISTS (SELECT 1 FROM transactions AS t WHERE t.id = NEW.transaction_id AND t.kind = 'FEE_REFUND' AND t.status = 'POSTED');SELECT RAISE (ABORT, 'REFUND_TARGET_INVALID') WHERE NOT EXISTS (SELECT 1 FROM transactions AS t WHERE t.id = NEW.refund_of AND t.kind IN ('EXPENSE', 'FEE', 'TRANSFER') AND t.status = 'POSTED');SELECT RAISE (ABORT, 'REFUND_EXCEEDS_REMAINING') WHERE (SELECT coalesce(sum(p.amount_minor), 0) FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id JOIN transactions AS t ON t.id = e.transaction_id JOIN accounts AS a ON a.id = p.account_id WHERE a.function = 'FEES' AND p.side = 'CREDIT' AND t.status = 'POSTED' AND(t.id = NEW.transaction_id OR t.id IN (SELECT f.transaction_id FROM fee_refunds AS f WHERE f.refund_of = NEW.refund_of))) > (SELECT coalesce(sum(p.amount_minor), 0) FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id JOIN accounts AS a ON a.id = p.account_id WHERE e.transaction_id = NEW.refund_of AND a.function = 'FEES' AND p.side = 'DEBIT');END;

-- trigger trg_fee_refunds_no_delete
CREATE TRIGGER trg_fee_refunds_no_delete BEFORE DELETE ON fee_refunds BEGIN SELECT RAISE (ABORT, 'EVENT_IMMUTABLE');END;

-- trigger trg_fee_refunds_no_update
CREATE TRIGGER trg_fee_refunds_no_update BEFORE UPDATE ON fee_refunds BEGIN SELECT RAISE (ABORT, 'EVENT_IMMUTABLE');END;

-- trigger trg_goal_versions_insert
CREATE TRIGGER trg_goal_versions_insert BEFORE INSERT ON goal_versions WHEN NEW.version IS NOT (SELECT coalesce(max(version), 0) + 1 FROM goal_versions WHERE goal_id = NEW.goal_id) OR EXISTS (SELECT 1 FROM goal_versions WHERE goal_id = NEW.goal_id AND status = 'CLOSED') OR(NEW.months IS NOT NULL)IS NOT (SELECT kind = 'EMERGENCY' FROM goals WHERE id = NEW.goal_id) BEGIN SELECT RAISE (ABORT, 'GOAL_INVALID');END;

-- trigger trg_goal_versions_no_delete
CREATE TRIGGER trg_goal_versions_no_delete BEFORE DELETE ON goal_versions BEGIN SELECT RAISE (ABORT, 'GOAL_IMMUTABLE');END;

-- trigger trg_goal_versions_no_update
CREATE TRIGGER trg_goal_versions_no_update BEFORE UPDATE ON goal_versions BEGIN SELECT RAISE (ABORT, 'GOAL_IMMUTABLE');END;

-- trigger trg_goals_insert
CREATE TRIGGER trg_goals_insert BEFORE INSERT ON goals WHEN NOT EXISTS (SELECT 1 FROM envelopes AS e WHERE e.id = NEW.envelope_id AND e.code = 'SAVINGS_SUB' AND e.archived_at IS NULL) OR EXISTS (SELECT 1 FROM goals AS g WHERE g.owner_id = NEW.owner_id AND(g.envelope_id = NEW.envelope_id OR(g.kind = 'EMERGENCY' AND NEW.kind = 'EMERGENCY'))AND NOT EXISTS (SELECT 1 FROM goal_versions AS v WHERE v.goal_id = g.id AND v.status = 'CLOSED')) BEGIN SELECT RAISE (ABORT, 'GOAL_INVALID');END;

-- trigger trg_goals_no_delete
CREATE TRIGGER trg_goals_no_delete BEFORE DELETE ON goals BEGIN SELECT RAISE (ABORT, 'GOAL_IMMUTABLE');END;

-- trigger trg_goals_no_update
CREATE TRIGGER trg_goals_no_update BEFORE UPDATE ON goals BEGIN SELECT RAISE (ABORT, 'GOAL_IMMUTABLE');END;

-- trigger trg_income_sources_identity
CREATE TRIGGER trg_income_sources_identity BEFORE UPDATE ON income_sources WHEN NEW.id IS NOT OLD.id OR NEW.owner_id IS NOT OLD.owner_id OR NEW.created_at IS NOT OLD.created_at BEGIN SELECT RAISE (ABORT, 'INCOME_SOURCE_IMMUTABLE');END;

-- trigger trg_income_sources_no_delete
CREATE TRIGGER trg_income_sources_no_delete BEFORE DELETE ON income_sources BEGIN SELECT RAISE (ABORT, 'INCOME_SOURCE_IMMUTABLE');END;

-- trigger trg_income_tx_sources_identity
CREATE TRIGGER trg_income_tx_sources_identity BEFORE UPDATE ON income_transaction_sources WHEN NEW.transaction_id IS NOT OLD.transaction_id OR NEW.owner_id IS NOT OLD.owner_id BEGIN SELECT RAISE (ABORT, 'INCOME_SOURCE_IMMUTABLE');END;

-- trigger trg_income_tx_sources_insert
CREATE TRIGGER trg_income_tx_sources_insert BEFORE INSERT ON income_transaction_sources WHEN (SELECT kind FROM transactions WHERE id = NEW.transaction_id) IS NOT 'INCOME' BEGIN SELECT RAISE (ABORT, 'INCOME_SOURCE_INVALID');END;

-- trigger trg_income_tx_sources_no_delete
CREATE TRIGGER trg_income_tx_sources_no_delete BEFORE DELETE ON income_transaction_sources BEGIN SELECT RAISE (ABORT, 'INCOME_SOURCE_IMMUTABLE');END;

-- trigger trg_instruments_insert_active
CREATE TRIGGER trg_instruments_insert_active BEFORE INSERT ON access_instruments WHEN NEW.status <> 'ACTIVE' OR (SELECT a.archived_at FROM wallets AS w JOIN accounts AS a ON a.id = w.account_id WHERE w.id = NEW.wallet_id) IS NOT NULL BEGIN SELECT RAISE (ABORT, 'INSTRUMENT_INVALID');END;

-- trigger trg_instruments_no_delete
CREATE TRIGGER trg_instruments_no_delete BEFORE DELETE ON access_instruments BEGIN SELECT RAISE (ABORT, 'INSTRUMENT_IMMUTABLE');END;

-- trigger trg_instruments_update
CREATE TRIGGER trg_instruments_update BEFORE UPDATE ON access_instruments WHEN NEW.id IS NOT OLD.id OR NEW.owner_id IS NOT OLD.owner_id OR NEW.wallet_id IS NOT OLD.wallet_id OR NEW.kind IS NOT OLD.kind OR NEW.label IS NOT OLD.label OR NEW.created_at IS NOT OLD.created_at OR NOT(OLD.status = 'ACTIVE' AND NEW.status = 'DEACTIVATED')BEGIN SELECT RAISE (ABORT, 'INSTRUMENT_IMMUTABLE');END;

-- trigger trg_lines_no_delete
CREATE TRIGGER trg_lines_no_delete BEFORE DELETE ON budget_lines BEGIN SELECT RAISE (ABORT, 'BUDGET_IMMUTABLE');END;

-- trigger trg_lines_no_update
CREATE TRIGGER trg_lines_no_update BEFORE UPDATE ON budget_lines BEGIN SELECT RAISE (ABORT, 'BUDGET_IMMUTABLE');END;

-- trigger trg_metadata_changes_no_delete
CREATE TRIGGER trg_metadata_changes_no_delete BEFORE DELETE ON transaction_metadata_changes BEGIN SELECT RAISE (ABORT, 'METADATA_HISTORY_IMMUTABLE');END;

-- trigger trg_metadata_changes_no_update
CREATE TRIGGER trg_metadata_changes_no_update BEFORE UPDATE ON transaction_metadata_changes BEGIN SELECT RAISE (ABORT, 'METADATA_HISTORY_IMMUTABLE');END;

-- trigger trg_movements_no_delete
CREATE TRIGGER trg_movements_no_delete BEFORE DELETE ON budget_movements BEGIN SELECT RAISE (ABORT, 'BUDGET_IMMUTABLE');END;

-- trigger trg_movements_no_update
CREATE TRIGGER trg_movements_no_update BEFORE UPDATE ON budget_movements BEGIN SELECT RAISE (ABORT, 'BUDGET_IMMUTABLE');END;

-- trigger trg_movements_policy_check
CREATE TRIGGER trg_movements_policy_check BEFORE INSERT ON budget_movements WHEN NEW.policy_id IS NOT NULL BEGIN SELECT RAISE (ABORT, 'POLICY_INCOMPLETE') WHERE (SELECT coalesce(sum(basis_points), 0) FROM allocation_rules WHERE policy_id = NEW.policy_id) <> 10000;SELECT RAISE (ABORT, 'POLICY_SUPERSEDED') WHERE EXISTS (SELECT 1 FROM allocation_policies WHERE id = NEW.policy_id AND superseded_at IS NOT NULL);END;

-- trigger trg_obligation_operations_insert
CREATE TRIGGER trg_obligation_operations_insert BEFORE INSERT ON obligation_operations WHEN NOT EXISTS (SELECT 1 FROM obligations AS o JOIN transactions AS t ON t.id = NEW.transaction_id JOIN journal_entries AS e ON e.transaction_id = t.id JOIN postings AS p ON p.entry_id = e.id AND p.account_id = o.account_id WHERE o.id = NEW.obligation_id AND t.status = 'POSTED' AND (o.kind, NEW.role, t.kind) IN (VALUES ('DEBT', 'ORIGIN', 'BORROWING'), ('DEBT', 'ORIGIN', 'OBLIGATION_OPENING'), ('DEBT', 'PAYMENT', 'DEBT_REPAYMENT'), ('RECEIVABLE', 'ORIGIN', 'LENDING'), ('RECEIVABLE', 'ORIGIN', 'OBLIGATION_OPENING'), ('RECEIVABLE', 'PAYMENT', 'LOAN_COLLECTION'), ('RECEIVABLE', 'WRITE_OFF', 'RECEIVABLE_WRITE_OFF'))) BEGIN SELECT RAISE (ABORT, 'OBLIGATION_OPERATION_INVALID');END;

-- trigger trg_obligation_operations_no_delete
CREATE TRIGGER trg_obligation_operations_no_delete BEFORE DELETE ON obligation_operations BEGIN SELECT RAISE (ABORT, 'OBLIGATION_IMMUTABLE');END;

-- trigger trg_obligation_operations_no_update
CREATE TRIGGER trg_obligation_operations_no_update BEFORE UPDATE ON obligation_operations BEGIN SELECT RAISE (ABORT, 'OBLIGATION_IMMUTABLE');END;

-- trigger trg_obligations_identity
CREATE TRIGGER trg_obligations_identity BEFORE UPDATE ON obligations WHEN NEW.id IS NOT OLD.id OR NEW.owner_id IS NOT OLD.owner_id OR NEW.kind IS NOT OLD.kind OR NEW.counterparty_id IS NOT OLD.counterparty_id OR NEW.account_id IS NOT OLD.account_id OR NEW.currency IS NOT OLD.currency OR NEW.note IS NOT OLD.note OR NEW.created_at IS NOT OLD.created_at BEGIN SELECT RAISE (ABORT, 'OBLIGATION_IMMUTABLE');END;

-- trigger trg_obligations_no_delete
CREATE TRIGGER trg_obligations_no_delete BEFORE DELETE ON obligations BEGIN SELECT RAISE (ABORT, 'OBLIGATION_IMMUTABLE');END;

-- trigger trg_plan_lines_no_delete
CREATE TRIGGER trg_plan_lines_no_delete BEFORE DELETE ON cycle_plan_lines BEGIN SELECT RAISE (ABORT, 'PLAN_IMMUTABLE');END;

-- trigger trg_plan_lines_no_update
CREATE TRIGGER trg_plan_lines_no_update BEFORE UPDATE ON cycle_plan_lines BEGIN SELECT RAISE (ABORT, 'PLAN_IMMUTABLE');END;

-- trigger trg_policies_no_delete
CREATE TRIGGER trg_policies_no_delete BEFORE DELETE ON allocation_policies BEGIN SELECT RAISE (ABORT, 'POLICY_IMMUTABLE');END;

-- trigger trg_policies_update
CREATE TRIGGER trg_policies_update BEFORE UPDATE ON allocation_policies BEGIN SELECT RAISE (ABORT, 'POLICY_IMMUTABLE') WHERE NEW.id IS NOT OLD.id OR NEW.owner_id IS NOT OLD.owner_id OR NEW.version IS NOT OLD.version OR NEW.rounding IS NOT OLD.rounding OR NEW.created_at IS NOT OLD.created_at OR OLD.superseded_at IS NOT NULL;END;

-- trigger trg_postings_account_active
CREATE TRIGGER trg_postings_account_active BEFORE INSERT ON postings WHEN (SELECT archived_at FROM accounts WHERE id = NEW.account_id) IS NOT NULL BEGIN SELECT RAISE (ABORT, 'ACCOUNT_ARCHIVED');END;

-- trigger trg_postings_delete_draft_only
CREATE TRIGGER trg_postings_delete_draft_only BEFORE DELETE ON postings WHEN (SELECT t.status FROM journal_entries AS e JOIN transactions AS t ON t.id = e.transaction_id WHERE e.id = OLD.entry_id) IS NOT 'DRAFT' BEGIN SELECT RAISE (ABORT, 'TRANSACTION_NOT_DRAFT');END;

-- trigger trg_postings_insert_draft_only
CREATE TRIGGER trg_postings_insert_draft_only BEFORE INSERT ON postings WHEN (SELECT t.status FROM journal_entries AS e JOIN transactions AS t ON t.id = e.transaction_id WHERE e.id = NEW.entry_id) IS NOT 'DRAFT' BEGIN SELECT RAISE (ABORT, 'TRANSACTION_NOT_DRAFT');END;

-- trigger trg_postings_no_update
CREATE TRIGGER trg_postings_no_update BEFORE UPDATE ON postings BEGIN SELECT RAISE (ABORT, 'POSTING_IMMUTABLE');END;

-- trigger trg_purchase_intents_no_delete
CREATE TRIGGER trg_purchase_intents_no_delete BEFORE DELETE ON purchase_intents BEGIN SELECT RAISE (ABORT, 'PURCHASE_IMMUTABLE');END;

-- trigger trg_purchase_intents_no_update
CREATE TRIGGER trg_purchase_intents_no_update BEFORE UPDATE ON purchase_intents BEGIN SELECT RAISE (ABORT, 'PURCHASE_IMMUTABLE');END;

-- trigger trg_purchase_versions_insert
CREATE TRIGGER trg_purchase_versions_insert BEFORE INSERT ON purchase_versions WHEN NEW.version IS NOT (SELECT coalesce(max(version), 0) + 1 FROM purchase_versions WHERE intent_id = NEW.intent_id) OR EXISTS (SELECT 1 FROM purchase_versions WHERE intent_id = NEW.intent_id AND status IN ('CONFIRMED', 'ABANDONED')) BEGIN SELECT RAISE (ABORT, 'PURCHASE_INVALID');END;

-- trigger trg_purchase_versions_no_delete
CREATE TRIGGER trg_purchase_versions_no_delete BEFORE DELETE ON purchase_versions BEGIN SELECT RAISE (ABORT, 'PURCHASE_IMMUTABLE');END;

-- trigger trg_purchase_versions_no_update
CREATE TRIGGER trg_purchase_versions_no_update BEFORE UPDATE ON purchase_versions BEGIN SELECT RAISE (ABORT, 'PURCHASE_IMMUTABLE');END;

-- trigger trg_receipts_no_delete
CREATE TRIGGER trg_receipts_no_delete BEFORE DELETE ON command_receipts BEGIN SELECT RAISE (ABORT, 'RECEIPT_IMMUTABLE');END;

-- trigger trg_receipts_no_update
CREATE TRIGGER trg_receipts_no_update BEFORE UPDATE ON command_receipts BEGIN SELECT RAISE (ABORT, 'RECEIPT_IMMUTABLE');END;

-- trigger trg_reconciliations_insert
CREATE TRIGGER trg_reconciliations_insert BEFORE INSERT ON reconciliations WHEN NEW.status = 'ADJUSTED' BEGIN SELECT RAISE (ABORT, 'RECONCILIATION_INVALID');END;

-- trigger trg_reconciliations_no_delete
CREATE TRIGGER trg_reconciliations_no_delete BEFORE DELETE ON reconciliations BEGIN SELECT RAISE (ABORT, 'RECONCILIATION_IMMUTABLE');END;

-- trigger trg_reconciliations_update
CREATE TRIGGER trg_reconciliations_update BEFORE UPDATE ON reconciliations WHEN NOT(OLD.status = 'DIFFERENCE' AND NEW.status = 'ADJUSTED')OR NEW.id IS NOT OLD.id OR NEW.owner_id IS NOT OLD.owner_id OR NEW.wallet_id IS NOT OLD.wallet_id OR NEW.observed_minor IS NOT OLD.observed_minor OR NEW.expected_minor IS NOT OLD.expected_minor OR NEW.ledger_marker IS NOT OLD.ledger_marker OR NEW.checked_at IS NOT OLD.checked_at OR NOT EXISTS (SELECT 1 FROM transactions AS t WHERE t.id = NEW.adjustment_transaction_id AND t.kind = 'RECONCILIATION_ADJUSTMENT' AND t.status = 'POSTED') BEGIN SELECT RAISE (ABORT, 'RECONCILIATION_IMMUTABLE');END;

-- trigger trg_recovery_keys_no_delete
CREATE TRIGGER trg_recovery_keys_no_delete BEFORE DELETE ON recovery_keys BEGIN SELECT RAISE (ABORT, 'RECOVERY_KEY_IMMUTABLE');END;

-- trigger trg_recovery_keys_update
CREATE TRIGGER trg_recovery_keys_update BEFORE UPDATE ON recovery_keys BEGIN SELECT RAISE (ABORT, 'RECOVERY_KEY_IMMUTABLE') WHERE NEW.id IS NOT OLD.id OR NEW.key_material IS NOT OLD.key_material OR NEW.fingerprint IS NOT OLD.fingerprint OR NEW.created_at IS NOT OLD.created_at OR(OLD.confirmed_at IS NOT NULL AND NEW.confirmed_at IS NOT OLD.confirmed_at)OR(OLD.retired_at IS NOT NULL AND NEW.retired_at IS NOT OLD.retired_at);END;

-- trigger trg_recurrence_occurrences_identity
CREATE TRIGGER trg_recurrence_occurrences_identity BEFORE UPDATE ON recurrence_occurrences WHEN NEW.recurrence_id IS NOT OLD.recurrence_id OR NEW.owner_id IS NOT OLD.owner_id OR NEW.due_on IS NOT OLD.due_on BEGIN SELECT RAISE (ABORT, 'RECURRENCE_IMMUTABLE');END;

-- trigger trg_recurrence_occurrences_insert
CREATE TRIGGER trg_recurrence_occurrences_insert BEFORE INSERT ON recurrence_occurrences WHEN NEW.transaction_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM transactions AS t JOIN recurrences AS r ON r.id = NEW.recurrence_id WHERE t.id = NEW.transaction_id AND t.status = 'POSTED' AND t.kind = r.kind) BEGIN SELECT RAISE (ABORT, 'RECURRENCE_OPERATION_INVALID');END;

-- trigger trg_recurrence_occurrences_link
CREATE TRIGGER trg_recurrence_occurrences_link BEFORE UPDATE OF transaction_id ON recurrence_occurrences WHEN NEW.transaction_id IS NOT NULL AND NEW.transaction_id IS NOT OLD.transaction_id AND NOT EXISTS (SELECT 1 FROM transactions AS t JOIN recurrences AS r ON r.id = NEW.recurrence_id WHERE t.id = NEW.transaction_id AND t.status = 'POSTED' AND t.kind = r.kind) BEGIN SELECT RAISE (ABORT, 'RECURRENCE_OPERATION_INVALID');END;

-- trigger trg_recurrence_occurrences_no_delete
CREATE TRIGGER trg_recurrence_occurrences_no_delete BEFORE DELETE ON recurrence_occurrences BEGIN SELECT RAISE (ABORT, 'RECURRENCE_IMMUTABLE');END;

-- trigger trg_recurrences_identity
CREATE TRIGGER trg_recurrences_identity BEFORE UPDATE ON recurrences WHEN NEW.id IS NOT OLD.id OR NEW.owner_id IS NOT OLD.owner_id OR NEW.kind IS NOT OLD.kind OR NEW.unit IS NOT OLD.unit OR NEW.every IS NOT OLD.every OR NEW.first_on IS NOT OLD.first_on OR NEW.created_at IS NOT OLD.created_at BEGIN SELECT RAISE (ABORT, 'RECURRENCE_IMMUTABLE');END;

-- trigger trg_recurrences_no_delete
CREATE TRIGGER trg_recurrences_no_delete BEFORE DELETE ON recurrences BEGIN SELECT RAISE (ABORT, 'RECURRENCE_IMMUTABLE');END;

-- trigger trg_residuals_no_delete
CREATE TRIGGER trg_residuals_no_delete BEFORE DELETE ON allocation_residuals BEGIN SELECT RAISE (ABORT, 'BUDGET_IMMUTABLE');END;

-- trigger trg_residuals_no_update
CREATE TRIGGER trg_residuals_no_update BEFORE UPDATE ON allocation_residuals BEGIN SELECT RAISE (ABORT, 'BUDGET_IMMUTABLE');END;

-- trigger trg_reviews_no_delete
CREATE TRIGGER trg_reviews_no_delete BEFORE DELETE ON financial_reviews BEGIN SELECT RAISE (ABORT, 'REVIEW_IMMUTABLE');END;

-- trigger trg_reviews_no_update
CREATE TRIGGER trg_reviews_no_update BEFORE UPDATE ON financial_reviews BEGIN SELECT RAISE (ABORT, 'REVIEW_IMMUTABLE');END;

-- trigger trg_rules_insert
CREATE TRIGGER trg_rules_insert BEFORE INSERT ON allocation_rules BEGIN SELECT RAISE (ABORT, 'POLICY_IMMUTABLE') WHERE EXISTS (SELECT 1 FROM budget_movements WHERE policy_id = NEW.policy_id);SELECT RAISE (ABORT, 'POLICY_RULE_INVALID') WHERE NOT EXISTS (SELECT 1 FROM envelopes AS e WHERE e.id = NEW.envelope_id AND e.code <> 'SAVINGS_SUB');END;

-- trigger trg_rules_no_delete
CREATE TRIGGER trg_rules_no_delete BEFORE DELETE ON allocation_rules BEGIN SELECT RAISE (ABORT, 'POLICY_IMMUTABLE');END;

-- trigger trg_rules_no_update
CREATE TRIGGER trg_rules_no_update BEFORE UPDATE ON allocation_rules BEGIN SELECT RAISE (ABORT, 'POLICY_IMMUTABLE');END;

-- trigger trg_transaction_kinds_no_delete
CREATE TRIGGER trg_transaction_kinds_no_delete BEFORE DELETE ON transaction_kinds BEGIN SELECT RAISE (ABORT, 'REFERENCE_DATA_IMMUTABLE');END;

-- trigger trg_transaction_kinds_no_update
CREATE TRIGGER trg_transaction_kinds_no_update BEFORE UPDATE ON transaction_kinds BEGIN SELECT RAISE (ABORT, 'REFERENCE_DATA_IMMUTABLE');END;

-- trigger trg_transactions_fee_refunded_not_reversible
CREATE TRIGGER trg_transactions_fee_refunded_not_reversible BEFORE UPDATE OF status ON transactions WHEN NEW.status = 'REVERSED' AND EXISTS (SELECT 1 FROM fee_refunds AS f JOIN transactions AS r ON r.id = f.transaction_id WHERE f.refund_of = OLD.id AND r.status = 'POSTED') BEGIN SELECT RAISE (ABORT, 'HAS_ACTIVE_REFUNDS');END;

-- trigger trg_transactions_immutable_columns
CREATE TRIGGER trg_transactions_immutable_columns BEFORE UPDATE ON transactions WHEN NEW.id IS NOT OLD.id OR NEW.owner_id IS NOT OLD.owner_id OR NEW.kind IS NOT OLD.kind OR NEW.idempotency_key IS NOT OLD.idempotency_key OR NEW.payload_hash IS NOT OLD.payload_hash OR NEW.occurred_at IS NOT OLD.occurred_at OR NEW.recorded_at IS NOT OLD.recorded_at OR NEW.reversal_of IS NOT OLD.reversal_of OR(OLD.posted_at IS NOT NULL AND NEW.posted_at IS NOT OLD.posted_at)BEGIN SELECT RAISE (ABORT, 'TRANSACTION_IMMUTABLE');END;

-- trigger trg_transactions_insert_draft
CREATE TRIGGER trg_transactions_insert_draft BEFORE INSERT ON transactions WHEN NEW.status <> 'DRAFT' BEGIN SELECT RAISE (ABORT, 'TRANSACTION_MUST_START_AS_DRAFT');END;

-- trigger trg_transactions_no_delete
CREATE TRIGGER trg_transactions_no_delete BEFORE DELETE ON transactions WHEN OLD.status <> 'DRAFT' BEGIN SELECT RAISE (ABORT, 'TRANSACTION_NOT_DRAFT');END;

-- trigger trg_transactions_obligation_balance
CREATE TRIGGER trg_transactions_obligation_balance BEFORE UPDATE OF status ON transactions WHEN NEW.status = 'POSTED' AND OLD.status <> 'POSTED' BEGIN SELECT RAISE (ABORT, 'OBLIGATION_OVERPAID') WHERE EXISTS (SELECT 1 FROM journal_entries AS e JOIN postings AS p ON p.entry_id = e.id JOIN accounts AS a ON a.id = p.account_id WHERE e.transaction_id = NEW.id AND a.function IN ('DEBT', 'RECEIVABLE') AND (SELECT sum(CASE WHEN(p2.side = 'DEBIT')=(a.family = 'ASSET')THEN p2.amount_minor ELSE -p2.amount_minor END) FROM postings AS p2 JOIN journal_entries AS e2 ON e2.id = p2.entry_id JOIN transactions AS t2 ON t2.id = e2.transaction_id WHERE p2.account_id = a.id AND(t2.id = NEW.id OR t2.status IN ('POSTED', 'REVERSED'))) < 0);END;

-- trigger trg_transactions_opening_check
CREATE TRIGGER trg_transactions_opening_check BEFORE UPDATE OF status ON transactions WHEN NEW.status = 'POSTED' AND OLD.status <> 'POSTED' AND NEW.kind = 'OPENING_BALANCE' BEGIN SELECT RAISE (ABORT, 'OPENING_INVALID') WHERE (SELECT count(*) FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id WHERE e.transaction_id = NEW.id) <> 2 OR NOT EXISTS (SELECT 1 FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id JOIN accounts AS a ON a.id = p.account_id WHERE e.transaction_id = NEW.id AND p.side = 'DEBIT' AND a.function = 'WALLET') OR NOT EXISTS (SELECT 1 FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id JOIN accounts AS a ON a.id = p.account_id WHERE e.transaction_id = NEW.id AND p.side = 'CREDIT' AND a.function = 'OPENING_EQUITY');SELECT RAISE (ABORT, 'OPENING_ALREADY_EXISTS') WHERE EXISTS (SELECT 1 FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id JOIN accounts AS a ON a.id = p.account_id WHERE e.transaction_id = NEW.id AND a.function = 'WALLET' AND EXISTS (SELECT 1 FROM postings AS p2 JOIN journal_entries AS e2 ON e2.id = p2.entry_id JOIN transactions AS t2 ON t2.id = e2.transaction_id WHERE p2.account_id = p.account_id AND t2.kind = 'OPENING_BALANCE' AND t2.status = 'POSTED' AND t2.id <> NEW.id));END;

-- trigger trg_transactions_post_check
CREATE TRIGGER trg_transactions_post_check BEFORE UPDATE OF status ON transactions WHEN NEW.status = 'POSTED' AND OLD.status <> 'POSTED' BEGIN SELECT RAISE (ABORT, 'ENTRY_REQUIRED') WHERE (SELECT requires_entry FROM transaction_kinds WHERE code = NEW.kind) = 1 AND NOT EXISTS (SELECT 1 FROM journal_entries WHERE transaction_id = NEW.id);SELECT RAISE (ABORT, 'ENTRY_TOO_FEW_POSTINGS') WHERE EXISTS (SELECT 1 FROM journal_entries WHERE transaction_id = NEW.id) AND (SELECT count(*) FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id WHERE e.transaction_id = NEW.id) < 2;SELECT RAISE (ABORT, 'ENTRY_UNBALANCED') WHERE (SELECT coalesce(sum(CASE p.side WHEN 'DEBIT' THEN p.amount_minor ELSE -p.amount_minor END), 0) FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id WHERE e.transaction_id = NEW.id) <> 0;END;

-- trigger trg_transactions_refunded_not_reversible
CREATE TRIGGER trg_transactions_refunded_not_reversible BEFORE UPDATE OF status ON transactions WHEN NEW.status = 'REVERSED' AND OLD.kind = 'EXPENSE' AND EXISTS (SELECT 1 FROM transaction_details AS d JOIN transactions AS r ON r.id = d.transaction_id WHERE d.refund_of = OLD.id AND r.status = 'POSTED') BEGIN SELECT RAISE (ABORT, 'HAS_ACTIVE_REFUNDS');END;

-- trigger trg_transactions_reversal_check
CREATE TRIGGER trg_transactions_reversal_check BEFORE UPDATE OF status ON transactions WHEN NEW.status = 'POSTED' AND OLD.status <> 'POSTED' AND NEW.kind = 'REVERSAL' BEGIN SELECT RAISE (ABORT, 'REVERSAL_TARGET_INVALID') WHERE NOT EXISTS (SELECT 1 FROM transactions AS o WHERE o.id = NEW.reversal_of AND o.status = 'POSTED' AND o.kind <> 'REVERSAL');SELECT RAISE (ABORT, 'REVERSAL_MISMATCH') WHERE (SELECT count(*) FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id WHERE e.transaction_id = NEW.reversal_of) <> (SELECT count(*) FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id WHERE e.transaction_id = NEW.id) OR EXISTS (SELECT 1 FROM postings AS op JOIN journal_entries AS oe ON oe.id = op.entry_id WHERE oe.transaction_id = NEW.reversal_of AND NOT EXISTS (SELECT 1 FROM postings AS rp JOIN journal_entries AS re ON re.id = rp.entry_id WHERE re.transaction_id = NEW.id AND rp.line_no = op.line_no AND rp.account_id = op.account_id AND rp.amount_minor = op.amount_minor AND rp.side <> op.side));END;

-- trigger trg_transactions_reversed_check
CREATE TRIGGER trg_transactions_reversed_check BEFORE UPDATE OF status ON transactions WHEN NEW.status = 'REVERSED' AND OLD.status <> 'REVERSED' BEGIN SELECT RAISE (ABORT, 'REVERSAL_NOT_POSTED') WHERE NOT EXISTS (SELECT 1 FROM transactions AS r WHERE r.reversal_of = OLD.id AND r.status = 'POSTED');END;

-- trigger trg_transactions_status_transition
CREATE TRIGGER trg_transactions_status_transition BEFORE UPDATE OF status ON transactions WHEN NEW.status IS NOT OLD.status AND NOT((OLD.status = 'DRAFT' AND NEW.status IN ('PENDING_CONFIRMATION', 'POSTED', 'CANCELLED'))OR(OLD.status = 'PENDING_CONFIRMATION' AND NEW.status IN ('POSTED', 'REJECTED', 'CANCELLED'))OR(OLD.status = 'POSTED' AND NEW.status = 'REVERSED'))BEGIN SELECT RAISE (ABORT, 'INVALID_STATUS_TRANSITION');END;

-- trigger trg_users_no_update_id
CREATE TRIGGER trg_users_no_update_id BEFORE UPDATE OF id ON users BEGIN SELECT RAISE (ABORT, 'USER_ID_IMMUTABLE');END;

-- trigger trg_wallet_events_no_delete
CREATE TRIGGER trg_wallet_events_no_delete BEFORE DELETE ON wallet_status_events BEGIN SELECT RAISE (ABORT, 'EVENT_IMMUTABLE');END;

-- trigger trg_wallet_events_no_update
CREATE TRIGGER trg_wallet_events_no_update BEFORE UPDATE ON wallet_status_events BEGIN SELECT RAISE (ABORT, 'EVENT_IMMUTABLE');END;

-- trigger trg_wallet_label_changes_insert
CREATE TRIGGER trg_wallet_label_changes_insert BEFORE INSERT ON wallet_label_changes WHEN NEW.old_label IS NOT (SELECT w.label FROM wallets AS w WHERE w.id = NEW.wallet_id AND w.owner_id = NEW.owner_id) BEGIN SELECT RAISE (ABORT, 'WALLET_LABEL_INVALID');END;

-- trigger trg_wallet_label_changes_no_delete
CREATE TRIGGER trg_wallet_label_changes_no_delete BEFORE DELETE ON wallet_label_changes BEGIN SELECT RAISE (ABORT, 'EVENT_IMMUTABLE');END;

-- trigger trg_wallet_label_changes_no_update
CREATE TRIGGER trg_wallet_label_changes_no_update BEFORE UPDATE ON wallet_label_changes BEGIN SELECT RAISE (ABORT, 'EVENT_IMMUTABLE');END;

-- trigger trg_wallets_label_tracked
CREATE TRIGGER trg_wallets_label_tracked BEFORE UPDATE OF label ON wallets WHEN NEW.label IS NOT OLD.label AND NOT EXISTS (SELECT 1 FROM wallet_label_changes AS c WHERE c.wallet_id = NEW.id AND c.old_label = OLD.label AND c.new_label = NEW.label AND c."rowid" = (SELECT max("rowid") FROM wallet_label_changes WHERE wallet_id = NEW.id)) BEGIN SELECT RAISE (ABORT, 'WALLET_LABEL_UNTRACKED');END;

-- trigger trg_wallets_no_delete
CREATE TRIGGER trg_wallets_no_delete BEFORE DELETE ON wallets BEGIN SELECT RAISE (ABORT, 'WALLET_IMMUTABLE');END;

-- trigger trg_wallets_structure_immutable
CREATE TRIGGER trg_wallets_structure_immutable BEFORE UPDATE ON wallets WHEN NEW.id IS NOT OLD.id OR NEW.owner_id IS NOT OLD.owner_id OR NEW.account_id IS NOT OLD.account_id OR NEW.currency IS NOT OLD.currency OR NEW.account_function IS NOT OLD.account_function OR NEW.type IS NOT OLD.type OR NEW.balance_policy IS NOT OLD.balance_policy OR NEW.created_at IS NOT OLD.created_at BEGIN SELECT RAISE (ABORT, 'WALLET_IMMUTABLE');END;
