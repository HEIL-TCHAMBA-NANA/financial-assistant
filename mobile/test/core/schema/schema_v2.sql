-- index idx_accounts_owner
CREATE INDEX idx_accounts_owner ON accounts (owner_id, family, function);

-- index idx_postings_account
CREATE INDEX idx_postings_account ON postings (account_id, entry_id);

-- index idx_transactions_owner
CREATE INDEX idx_transactions_owner ON transactions (owner_id, status, occurred_at);

-- index uq_accounts_generic
CREATE UNIQUE INDEX uq_accounts_generic ON accounts (owner_id, function, currency) WHERE function IN ('GENERAL_INCOME', 'GENERAL_EXPENSE', 'FEES', 'OPENING_EQUITY', 'RECONCILIATION_GAIN', 'RECONCILIATION_LOSS');

-- table account_functions
CREATE TABLE "account_functions" ("code" TEXT NOT NULL PRIMARY KEY, "family" TEXT NOT NULL CHECK (family IN ('ASSET', 'LIABILITY', 'EQUITY', 'INCOME', 'EXPENSE')), "is_singleton" INTEGER NOT NULL CHECK (is_singleton IN (0, 1)), "is_bounded" INTEGER NOT NULL CHECK (is_bounded IN (0, 1)), UNIQUE(code, family)) STRICT;

-- table accounts
CREATE TABLE "accounts" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "owner_id" TEXT NOT NULL REFERENCES users(id), "family" TEXT NOT NULL, "function" TEXT NOT NULL, "currency" TEXT NOT NULL CHECK (length(currency) = 3 AND currency GLOB '[A-Z][A-Z][A-Z]'), "created_at" INTEGER NOT NULL, "archived_at" INTEGER, UNIQUE(id, owner_id, currency), FOREIGN KEY(function, family)REFERENCES account_functions(code, family)) STRICT;

-- table journal_entries
CREATE TABLE "journal_entries" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "transaction_id" TEXT NOT NULL UNIQUE, "owner_id" TEXT NOT NULL, "currency" TEXT NOT NULL CHECK (length(currency) = 3 AND currency GLOB '[A-Z][A-Z][A-Z]'), UNIQUE(id, owner_id, currency), FOREIGN KEY(transaction_id, owner_id)REFERENCES transactions(id, owner_id)) STRICT;

-- table postings
CREATE TABLE "postings" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "entry_id" TEXT NOT NULL, "owner_id" TEXT NOT NULL, "currency" TEXT NOT NULL, "account_id" TEXT NOT NULL, "line_no" INTEGER NOT NULL CHECK (line_no BETWEEN 1 AND 100), "side" TEXT NOT NULL CHECK (side IN ('DEBIT', 'CREDIT')), "amount_minor" INTEGER NOT NULL CHECK (amount_minor > 0 AND amount_minor <= 1000000000000000), UNIQUE(entry_id, line_no), FOREIGN KEY(entry_id, owner_id, currency)REFERENCES journal_entries(id, owner_id, currency), FOREIGN KEY(account_id, owner_id, currency)REFERENCES accounts(id, owner_id, currency)) STRICT;

-- table transaction_kinds
CREATE TABLE "transaction_kinds" ("code" TEXT NOT NULL PRIMARY KEY, "requires_entry" INTEGER NOT NULL CHECK (requires_entry IN (0, 1))) STRICT;

-- table transactions
CREATE TABLE "transactions" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "owner_id" TEXT NOT NULL REFERENCES users(id), "kind" TEXT NOT NULL REFERENCES transaction_kinds(code), "status" TEXT NOT NULL CHECK (status IN ('DRAFT', 'PENDING_CONFIRMATION', 'POSTED', 'REJECTED', 'CANCELLED', 'REVERSED')), "idempotency_key" TEXT NOT NULL CHECK (length(idempotency_key) BETWEEN 8 AND 128), "payload_hash" TEXT NOT NULL CHECK (length(payload_hash) = 64 AND payload_hash NOT GLOB '*[^0-9a-f]*'), "occurred_at" INTEGER NOT NULL, "recorded_at" INTEGER NOT NULL, "posted_at" INTEGER, "reversed_at" INTEGER, "reversal_of" TEXT, UNIQUE(owner_id, idempotency_key), UNIQUE(id, owner_id), UNIQUE(reversal_of), FOREIGN KEY(reversal_of, owner_id)REFERENCES transactions(id, owner_id), CHECK((kind = 'REVERSAL')=(reversal_of IS NOT NULL)), CHECK(reversal_of IS NULL OR reversal_of <> id), CHECK((status IN ('POSTED', 'REVERSED'))=(posted_at IS NOT NULL)), CHECK((status = 'REVERSED')=(reversed_at IS NOT NULL))) STRICT;

-- table users
CREATE TABLE "users" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36), "created_at" INTEGER NOT NULL) STRICT;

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

-- trigger trg_entries_delete_draft_only
CREATE TRIGGER trg_entries_delete_draft_only BEFORE DELETE ON journal_entries WHEN (SELECT status FROM transactions WHERE id = OLD.transaction_id) IS NOT 'DRAFT' BEGIN SELECT RAISE (ABORT, 'TRANSACTION_NOT_DRAFT');END;

-- trigger trg_entries_insert_draft_only
CREATE TRIGGER trg_entries_insert_draft_only BEFORE INSERT ON journal_entries WHEN (SELECT status FROM transactions WHERE id = NEW.transaction_id) IS NOT 'DRAFT' BEGIN SELECT RAISE (ABORT, 'TRANSACTION_NOT_DRAFT');END;

-- trigger trg_entries_no_update
CREATE TRIGGER trg_entries_no_update BEFORE UPDATE ON journal_entries BEGIN SELECT RAISE (ABORT, 'ENTRY_IMMUTABLE');END;

-- trigger trg_postings_delete_draft_only
CREATE TRIGGER trg_postings_delete_draft_only BEFORE DELETE ON postings WHEN (SELECT t.status FROM journal_entries AS e JOIN transactions AS t ON t.id = e.transaction_id WHERE e.id = OLD.entry_id) IS NOT 'DRAFT' BEGIN SELECT RAISE (ABORT, 'TRANSACTION_NOT_DRAFT');END;

-- trigger trg_postings_insert_draft_only
CREATE TRIGGER trg_postings_insert_draft_only BEFORE INSERT ON postings WHEN (SELECT t.status FROM journal_entries AS e JOIN transactions AS t ON t.id = e.transaction_id WHERE e.id = NEW.entry_id) IS NOT 'DRAFT' BEGIN SELECT RAISE (ABORT, 'TRANSACTION_NOT_DRAFT');END;

-- trigger trg_postings_no_update
CREATE TRIGGER trg_postings_no_update BEFORE UPDATE ON postings BEGIN SELECT RAISE (ABORT, 'POSTING_IMMUTABLE');END;

-- trigger trg_transaction_kinds_no_delete
CREATE TRIGGER trg_transaction_kinds_no_delete BEFORE DELETE ON transaction_kinds BEGIN SELECT RAISE (ABORT, 'REFERENCE_DATA_IMMUTABLE');END;

-- trigger trg_transaction_kinds_no_update
CREATE TRIGGER trg_transaction_kinds_no_update BEFORE UPDATE ON transaction_kinds BEGIN SELECT RAISE (ABORT, 'REFERENCE_DATA_IMMUTABLE');END;

-- trigger trg_transactions_immutable_columns
CREATE TRIGGER trg_transactions_immutable_columns BEFORE UPDATE ON transactions WHEN NEW.id IS NOT OLD.id OR NEW.owner_id IS NOT OLD.owner_id OR NEW.kind IS NOT OLD.kind OR NEW.idempotency_key IS NOT OLD.idempotency_key OR NEW.payload_hash IS NOT OLD.payload_hash OR NEW.occurred_at IS NOT OLD.occurred_at OR NEW.recorded_at IS NOT OLD.recorded_at OR NEW.reversal_of IS NOT OLD.reversal_of OR(OLD.posted_at IS NOT NULL AND NEW.posted_at IS NOT OLD.posted_at)BEGIN SELECT RAISE (ABORT, 'TRANSACTION_IMMUTABLE');END;

-- trigger trg_transactions_insert_draft
CREATE TRIGGER trg_transactions_insert_draft BEFORE INSERT ON transactions WHEN NEW.status <> 'DRAFT' BEGIN SELECT RAISE (ABORT, 'TRANSACTION_MUST_START_AS_DRAFT');END;

-- trigger trg_transactions_no_delete
CREATE TRIGGER trg_transactions_no_delete BEFORE DELETE ON transactions WHEN OLD.status <> 'DRAFT' BEGIN SELECT RAISE (ABORT, 'TRANSACTION_NOT_DRAFT');END;

-- trigger trg_transactions_post_check
CREATE TRIGGER trg_transactions_post_check BEFORE UPDATE OF status ON transactions WHEN NEW.status = 'POSTED' AND OLD.status <> 'POSTED' BEGIN SELECT RAISE (ABORT, 'ENTRY_REQUIRED') WHERE (SELECT requires_entry FROM transaction_kinds WHERE code = NEW.kind) = 1 AND NOT EXISTS (SELECT 1 FROM journal_entries WHERE transaction_id = NEW.id);SELECT RAISE (ABORT, 'ENTRY_TOO_FEW_POSTINGS') WHERE EXISTS (SELECT 1 FROM journal_entries WHERE transaction_id = NEW.id) AND (SELECT count(*) FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id WHERE e.transaction_id = NEW.id) < 2;SELECT RAISE (ABORT, 'ENTRY_UNBALANCED') WHERE (SELECT coalesce(sum(CASE p.side WHEN 'DEBIT' THEN p.amount_minor ELSE -p.amount_minor END), 0) FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id WHERE e.transaction_id = NEW.id) <> 0;END;

-- trigger trg_transactions_reversal_check
CREATE TRIGGER trg_transactions_reversal_check BEFORE UPDATE OF status ON transactions WHEN NEW.status = 'POSTED' AND OLD.status <> 'POSTED' AND NEW.kind = 'REVERSAL' BEGIN SELECT RAISE (ABORT, 'REVERSAL_TARGET_INVALID') WHERE NOT EXISTS (SELECT 1 FROM transactions AS o WHERE o.id = NEW.reversal_of AND o.status = 'POSTED' AND o.kind <> 'REVERSAL');SELECT RAISE (ABORT, 'REVERSAL_MISMATCH') WHERE (SELECT count(*) FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id WHERE e.transaction_id = NEW.reversal_of) <> (SELECT count(*) FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id WHERE e.transaction_id = NEW.id) OR EXISTS (SELECT 1 FROM postings AS op JOIN journal_entries AS oe ON oe.id = op.entry_id WHERE oe.transaction_id = NEW.reversal_of AND NOT EXISTS (SELECT 1 FROM postings AS rp JOIN journal_entries AS re ON re.id = rp.entry_id WHERE re.transaction_id = NEW.id AND rp.line_no = op.line_no AND rp.account_id = op.account_id AND rp.amount_minor = op.amount_minor AND rp.side <> op.side));END;

-- trigger trg_transactions_reversed_check
CREATE TRIGGER trg_transactions_reversed_check BEFORE UPDATE OF status ON transactions WHEN NEW.status = 'REVERSED' AND OLD.status <> 'REVERSED' BEGIN SELECT RAISE (ABORT, 'REVERSAL_NOT_POSTED') WHERE NOT EXISTS (SELECT 1 FROM transactions AS r WHERE r.reversal_of = OLD.id AND r.status = 'POSTED');END;

-- trigger trg_transactions_status_transition
CREATE TRIGGER trg_transactions_status_transition BEFORE UPDATE OF status ON transactions WHEN NEW.status IS NOT OLD.status AND NOT((OLD.status = 'DRAFT' AND NEW.status IN ('PENDING_CONFIRMATION', 'POSTED', 'CANCELLED'))OR(OLD.status = 'PENDING_CONFIRMATION' AND NEW.status IN ('POSTED', 'REJECTED', 'CANCELLED'))OR(OLD.status = 'POSTED' AND NEW.status = 'REVERSED'))BEGIN SELECT RAISE (ABORT, 'INVALID_STATUS_TRANSITION');END;

-- trigger trg_users_no_update_id
CREATE TRIGGER trg_users_no_update_id BEFORE UPDATE OF id ON users BEGIN SELECT RAISE (ABORT, 'USER_ID_IMMUTABLE');END;
