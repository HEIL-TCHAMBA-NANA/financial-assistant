# Schéma comptable SQLite — version 2 (V0.1)

Statut : implémenté en V0.1 (US-009 à US-014), soumis à validation du propriétaire.
Source exécutable : `mobile/lib/core/database/schema/accounting_v2.drift`. Instantané vérifié par test : `mobile/test/core/schema/schema_v2.sql`.
Décisions : ADR-063 (bornes), ADR-064 (familles et fonctions), ADR-065 (UUID), ADR-066 (défense SQL), ADR-067 (contre-passation), ADR-068 (idempotence), ADR-069 (agrégations).

## 1. Principes
- Partie double : toute écriture validée est équilibrée, en une seule devise, sur des comptes d'un seul propriétaire.
- Historique immuable : une écriture validée n'est jamais modifiée, supprimée ni complétée ; une correction passe par une contre-passation.
- Soldes dérivés : aucun solde stocké ; un solde est la somme des lignes des écritures validées.
- Deux lignes de défense : validations métier dans le service (`lib/features/accounting`), puis contraintes et triggers SQL qui refusent les mêmes violations même par SQL direct.
- Tables `STRICT` : un montant est toujours un `INTEGER` 64 bits, jamais `REAL`. SQLite embarqué par le paquet `sqlite3` (3.54), et non celui du système.
- Identifiants : UUID v4 textuels (36 caractères), générés par source cryptographique (ADR-065).
- Dates : millisecondes UTC depuis l'époque Unix (`INTEGER`).

## 2. Tables

### account_functions (référence)
| Colonne | Type | Contraintes |
|---|---|---|
| code | TEXT | PK |
| family | TEXT | `ASSET`, `LIABILITY`, `EQUITY`, `INCOME`, `EXPENSE` |
| is_singleton | INTEGER | 0/1 : au plus un compte par propriétaire et devise |
| is_bounded | INTEGER | 0/1 : solde opérationnel borné à 10^15 |
UNIQUE (code, family). Contenu figé par migration :

| code | famille | singleton | borné |
|---|---|---|---|
| WALLET | ASSET | non | oui |
| GENERAL_INCOME | INCOME | oui | non |
| GENERAL_EXPENSE | EXPENSE | oui | non |
| FEES | EXPENSE | oui | non |
| OPENING_EQUITY | EQUITY | oui | non |
| RECONCILIATION_GAIN | INCOME | oui | non |
| RECONCILIATION_LOSS | EXPENSE | oui | non |

La famille LIABILITY existe sans fonction : aucune dette n'est gérée avant son jalon.

### transaction_kinds (référence)
`code` TEXT PK, `requires_entry` 0/1. Contenu : `JOURNAL_ENTRY` (1), `REVERSAL` (1). Les types budgétaires sans écriture (`requires_entry = 0`) seront ajoutés par migration à leur jalon.

### users
`id` TEXT PK (36 caractères), `created_at` INTEGER. V0.1 : un propriétaire local par appareil.

### accounts
| Colonne | Type | Contraintes |
|---|---|---|
| id | TEXT | PK, 36 caractères |
| owner_id | TEXT | FK → users.id |
| family | TEXT | FK composite (function, family) → account_functions (code, family) |
| function | TEXT | idem |
| currency | TEXT | 3 lettres majuscules |
| created_at | INTEGER | non nul |
| archived_at | INTEGER | nul tant que le compte est actif |
UNIQUE (id, owner_id, currency), cible des clés composites des lignes. Index `idx_accounts_owner (owner_id, family, function)`. Index unique partiel `uq_accounts_generic (owner_id, function, currency)` pour les six fonctions génériques.

### transactions
| Colonne | Type | Contraintes |
|---|---|---|
| id | TEXT | PK, 36 caractères |
| owner_id | TEXT | FK → users.id |
| kind | TEXT | FK → transaction_kinds.code |
| status | TEXT | `DRAFT`, `PENDING_CONFIRMATION`, `POSTED`, `REJECTED`, `CANCELLED`, `REVERSED` |
| idempotency_key | TEXT | 8 à 128 caractères |
| payload_hash | TEXT | 64 caractères hexadécimaux minuscules (SHA-256) |
| occurred_at | INTEGER | date métier |
| recorded_at | INTEGER | date d'enregistrement |
| posted_at | INTEGER | non nul si et seulement si POSTED ou REVERSED |
| reversed_at | INTEGER | non nul si et seulement si REVERSED |
| reversal_of | TEXT | FK composite (reversal_of, owner_id) → transactions (id, owner_id) |
Contraintes : UNIQUE (owner_id, idempotency_key) ; UNIQUE (id, owner_id) ; UNIQUE (reversal_of), qui interdit une seconde contre-passation ; `kind = 'REVERSAL'` si et seulement si `reversal_of` est renseigné ; `reversal_of <> id`. Index `idx_transactions_owner (owner_id, status, occurred_at)`.

### journal_entries
`id` TEXT PK ; `transaction_id` TEXT UNIQUE ; `owner_id` ; `currency`. FK composite (transaction_id, owner_id) → transactions (id, owner_id). UNIQUE (id, owner_id, currency).

### postings
| Colonne | Type | Contraintes |
|---|---|---|
| id | TEXT | PK |
| entry_id, owner_id, currency | TEXT | FK composite → journal_entries (id, owner_id, currency) |
| account_id | TEXT | FK composite (account_id, owner_id, currency) → accounts (id, owner_id, currency) |
| line_no | INTEGER | 1 à 100, UNIQUE (entry_id, line_no) |
| side | TEXT | `DEBIT`, `CREDIT` |
| amount_minor | INTEGER | 1 à 10^15 |
Index `idx_postings_account (account_id, entry_id)`.

Les deux clés composites imposent, au niveau SQL, que chaque ligne ait le propriétaire et la devise de son écriture **et** de son compte : mélanger propriétaires ou devises est impossible, même par SQL direct.

## 3. Cardinalités
- users 1 — 0..n accounts ; users 1 — 0..n transactions.
- transactions 1 — 0..1 journal_entries (une transaction budgétaire future pourra n'en porter aucune).
- journal_entries 1 — 2..100 postings une fois POSTED (le minimum est vérifié au passage à POSTED).
- accounts 1 — 0..n postings.
- transactions 1 — 0..1 contre-passation (UNIQUE reversal_of) ; une contre-passation n'est pas elle-même contre-passable.

## 4. Triggers (seconde ligne de défense)
| Trigger | Règle | Code |
|---|---|---|
| trg_account_functions_no_update/no_delete, trg_transaction_kinds_no_update/no_delete | données de référence figées | REFERENCE_DATA_IMMUTABLE |
| trg_users_no_update_id | identifiant figé | USER_ID_IMMUTABLE |
| trg_accounts_identity_immutable | id et propriétaire figés | ACCOUNT_IDENTITY_IMMUTABLE |
| trg_accounts_used_structure_immutable | famille, fonction, devise figées dès qu'une ligne référence le compte | ACCOUNT_IN_USE |
| trg_accounts_used_no_delete | compte utilisé non supprimable (archivage permis) | ACCOUNT_IN_USE |
| trg_transactions_insert_draft | toute transaction naît DRAFT | TRANSACTION_MUST_START_AS_DRAFT |
| trg_transactions_immutable_columns | id, propriétaire, type, clé, empreinte, dates, cible, posted_at une fois posé | TRANSACTION_IMMUTABLE |
| trg_transactions_status_transition | graphe du §5 | INVALID_STATUS_TRANSITION |
| trg_transactions_post_check | au passage à POSTED : écriture présente si exigée, au moins 2 lignes, équilibre | ENTRY_REQUIRED, ENTRY_TOO_FEW_POSTINGS, ENTRY_UNBALANCED |
| trg_transactions_reversal_check | contre-passation : cible POSTED et non REVERSAL ; lignes exactement inverses (même numéro, compte et montant, sens opposé, même nombre) | REVERSAL_TARGET_INVALID, REVERSAL_MISMATCH |
| trg_transactions_reversed_check | POSTED → REVERSED seulement si la contre-passation est POSTED | REVERSAL_NOT_POSTED |
| trg_transactions_no_delete | suppression seulement en DRAFT | TRANSACTION_NOT_DRAFT |
| trg_entries_insert_draft_only, trg_entries_delete_draft_only, trg_postings_insert_draft_only, trg_postings_delete_draft_only | aucune insertion tardive ni suppression hors DRAFT | TRANSACTION_NOT_DRAFT |
| trg_entries_no_update, trg_postings_no_update | aucune modification | ENTRY_IMMUTABLE, POSTING_IMMUTABLE |

Les sommes de contrôle portent sur au plus 100 lignes de 10^15 : aucun dépassement 64 bits n'est possible.

## 5. Transitions d'état
| Depuis | Vers autorisé |
|---|---|
| DRAFT | PENDING_CONFIRMATION, POSTED, CANCELLED |
| PENDING_CONFIRMATION | POSTED, REJECTED, CANCELLED |
| POSTED | REVERSED (contre-passation POSTED requise) |
| REJECTED, CANCELLED, REVERSED | aucun (états terminaux) |

Une transaction REVERSED garde ses lignes dans tous les calculs. V0.1 n'utilise que DRAFT → POSTED (dans la même transaction SQLite : un DRAFT n'est jamais visible hors de la commande) et POSTED → REVERSED.

## 6. Commandes et atomicité
Chaque commande du service est une seule transaction SQLite (`BEGIN IMMEDIATE` avec Drift natif). Ordre d'une écriture :
1. validation pure (clé, 2 à 100 lignes, montants positifs, devise unique, équilibre) ;
2. propriétaire existant ;
3. réservation de la clé : `INSERT … ON CONFLICT (owner_id, idempotency_key) DO NOTHING` de la transaction DRAFT ;
4. comptes : existants, du propriétaire, actifs, dans la devise ;
5. écriture puis lignes ;
6. bornes des soldes opérationnels (comptes `is_bounded`) ;
7. passage à POSTED (les triggers revérifient).

Contre-passation : rejeu éventuel, cible (existante, du propriétaire, POSTED, non REVERSAL), réservation de la clé, lignes inversées, bornes, POSTED, puis original → REVERSED. Toute erreur à n'importe quelle étape annule l'ensemble ; c'est vérifié par injection d'interruption à chaque étape.

## 7. Idempotence (ADR-068)
- Même propriétaire, même clé, même empreinte : le résultat original est renvoyé (`replayed = true`), rien n'est écrit.
- Même clé, empreinte différente, y compris pour un autre type de commande : `IDEMPOTENCY_CONFLICT`.
- Une commande en échec ne consomme pas sa clé (rollback).
- Charge canonique : JSON compact, clés triées, uniquement objets, listes et chaînes ASCII imprimables, montants et dates en chaînes décimales. Empreinte : SHA-256 hexadécimal. Équivalent Python : `json.dumps(v, sort_keys=True, separators=(",", ":"), ensure_ascii=True)`. Les vecteurs croisés sont dans `contracts/scenarios/canonical/`.
- Écriture : `{command: "post_journal_entry", version: "1", owner_id, kind, occurred_at_ms, currency, lines: [{account_id, side, amount}]}`. L'ordre des lignes est significatif. La clé elle-même et les identifiants générés sont exclus.
- Contre-passation : `{command: "reverse_transaction", version: "1", owner_id, transaction_id, occurred_at_ms}`.

## 8. Soldes et agrégations (ADR-063, ADR-069)
- Solde dans le sens normal du compte : débits − crédits pour ASSET et EXPENSE, crédits − débits sinon. Lignes des transactions POSTED et REVERSED uniquement.
- Calcul exact : sommes SQLite par paquets de 9 000 lignes (`GROUP BY rowid / 9000`, chaque somme partielle ≤ 9·10^18 < 2^63), puis addition en BigInt côté Dart. Aucun `total()` ni flottant. Testé au-delà de 2^63 (9 300 lignes de 10^15 ; une somme SQLite naïve y déclenche « integer overflow »).
- Solde opérationnel des comptes bornés (portefeuilles) : refus de toute écriture ou contre-passation qui le ferait sortir de ±10^15 (`BALANCE_OUT_OF_RANGE`). Les comptes de produits, charges et capitaux ne sont pas bornés.

## 9. Migrations
- Version 1 (V0.0) : aucune table. Version 2 : ce schéma et ses données de référence.
- Une base neuve suit le même chemin que la migration depuis la version 1 : schéma neuf et schéma migré sont identiques (testé).
- Chaque étape s'exécute dans une transaction SQLite, `PRAGMA user_version` compris ; une interruption laisse la version précédente intacte (testé). Un objet homonyme préexistant fait échouer l'étape (Drift crée avec `IF NOT EXISTS`) ; une base d'une version future est refusée.
- Toute modification du schéma exige une nouvelle version, une étape de migration et la mise à jour de l'instantané ; le test d'instantané échoue sinon. À partir de la version 3, utiliser les instantanés `drift_dev` pour reconstruire les états intermédiaires.

## 10. Codes d'erreur du service
OWNER_NOT_FOUND, ACCOUNT_NOT_FOUND, ACCOUNT_ARCHIVED, OWNER_MISMATCH, CURRENCY_MISMATCH, INVALID_POSTING_AMOUNT, ENTRY_TOO_FEW_POSTINGS, ENTRY_TOO_MANY_POSTINGS, ENTRY_UNBALANCED, BALANCE_OUT_OF_RANGE, INVALID_IDEMPOTENCY_KEY, IDEMPOTENCY_CONFLICT, TRANSACTION_NOT_FOUND, NOT_REVERSIBLE, ALREADY_REVERSED. Les erreurs SQLite résiduelles deviennent INTEGRITY_VIOLATION (contrainte ou trigger), STORAGE_BUSY ou STORAGE_ERROR. Aucun message ne contient de valeur.

## 11. Limites connues
- Pas encore de portefeuilles (table `wallets`), de catégories ni de rapprochements : seules les fonctions de compte existent.
- Un seul propriétaire local ; isolation multi-utilisateurs vérifiée par les clés composites, pas encore par une authentification.
- Les états PENDING_CONFIRMATION, REJECTED et CANCELLED existent dans le schéma mais aucune commande ne les utilise.
- Pas de chiffrement de la base (US-142) : données fictives uniquement.


## Version 3 — portefeuilles (V0.1 lot 3, 6 décembre 2026)
Source : `mobile/lib/core/database/schema/wallets_v3.drift`. Instantané : `mobile/test/core/schema/schema_v3.sql`. L'instantané v2 est conservé pour fabriquer des bases v2 de test.

| Table | Rôle | Contraintes principales |
|---|---|---|
| wallets | emplacement réel, 1–1 avec un compte WALLET | `account_id` UNIQUE ; clé `(account_id, owner_id, currency, account_function)` → index unique `uq_accounts_wallet_ref` ; type parmi 5 ; politique `NON_NEGATIVE` ; libellé de 1 à 60 caractères ; aucun solde |
| access_instruments | carte liée à un portefeuille | clé `(wallet_id, owner_id)` ; état ACTIVE ou DEACTIVATED (avec date) ; aucun numéro ni secret |
| wallet_status_events | trace ARCHIVED et REACTIVATED | en ajout seulement |
| reconciliations | contrôle et ajustement | observé de 0 à 10^15 ; attendu dans ±10^15 ; marqueur d'activité ; MATCHED si et seulement si observé = attendu ; ADJUSTED si et seulement si ajustement, motif et date sont présents ; note seulement si ajusté |
| command_receipts | idempotence des commandes du module | PK `(owner_id, idempotency_key)`, empreinte SHA-256 ; en ajout seulement |

Cardinalités : portefeuille 1–1 compte ; portefeuille 1–n instruments, contrôles et événements ; contrôle 0..1 ajustement (UNIQUE).

Nouveaux types de transaction : OPENING_BALANCE, TRANSFER, FEE, RECONCILIATION_ADJUSTMENT.

Triggers :
- `trg_postings_account_active` : aucune ligne sur un compte archivé ;
- `trg_accounts_wallet_archive_zero` : archivage d'un compte WALLET à solde nul seulement ;
- `trg_transactions_opening_check` : ouverture = exactement débit WALLET et crédit OPENING_EQUITY, une seule active ;
- immutabilités : structure des portefeuilles, instruments (seule transition ACTIVE → DEACTIVATED), contrôles (seule transition DIFFERENCE → ADJUSTED, vers un ajustement POSTED), événements, reçus ;
- aucune suppression.

Migration v2 → v3 testée sur une base v2 réelle, fabriquée depuis l'instantané v2, avec écritures et contre-passation fictives : données conservées, schéma identique à une base neuve, interruption sans effet.


## Version 4 — opérations (V0.1 lot 4, 6 décembre 2026)
Source : `mobile/lib/core/database/schema/transactions_v4.drift`. Instantané : `test/core/schema/schema_v4.sql` (v3 conservé pour la migration).

| Table | Rôle | Contraintes principales |
|---|---|---|
| transaction_civil_dates | date civile figée de **chaque** transaction | PK transaction ; AAAA-MM-JJ ; fuseau ; source ENTRY ou MIGRATION ; ni modification ni suppression (sauf DRAFT) |
| categories | catégories personnalisables | nature INCOME ou EXPENSE ; libellé 1 à 60 caractères ; `label_search` normalisé ; unicité du libellé normalisé parmi les actives ; nature figée ; aucune suppression |
| transaction_details | catégorie, note, remboursement, correction | catégorie de même nature que l'opération (clé composite avec la nature) ; note de 280 caractères au plus et `note_search` ; `refund_of` réservé à EXPENSE_REFUND et visant une dépense POSTED, dans la limite du remboursable ; `corrects` UNIQUE ; écrit une fois puis figé |

Index :
- `idx_transactions_history (owner_id, occurred_at DESC, recorded_at DESC, id DESC)` ;
- `idx_civil_dates_owner` ;
- `idx_details_category` ;
- `idx_details_refund_of`.

Trigger : `trg_transactions_refunded_not_reversible` (une dépense avec remboursements actifs ne passe pas à REVERSED).

Nouveaux types : INCOME, EXPENSE, EXPENSE_REFUND.

Migration v3 → v4 testée sur une base v3 réelle (portefeuille, ouverture contre-passée) : données conservées, dates civiles calculées et marquées MIGRATION, interruption sans effet.

Complément v4 (6 décembre 2026, avant fusion, aucun appareil en v4) : table `transaction_metadata_changes` (ajout seulement, alimentée par triggers à chaque changement de catégorie ou de note : ancienne et nouvelle valeur, date) ; `transaction_details` modifiable pour la catégorie et la note seulement, sur une opération POSTED, avec liens figés et nature de catégorie vérifiée.

## Version 5 — sécurité (V0.1 lot 5, 6 décembre 2026)
Fichier `mobile/lib/core/database/schema/security_v5.drift` ; instantané `mobile/test/core/schema/schema_v5.sql`. Aucune table comptable modifiée.
- `app_settings (name, value, updated_at)` : réglages de l'appareil ; seul `lock_timeout_seconds` est accepté (CHECK). Une valeur inconnue est lue comme le délai par défaut (1 min), jamais plus long.
- `recovery_keys (id, key_material BLOB 32 octets, fingerprint 16 hex, created_at, confirmed_at, retired_at)` : une seule clé active (index unique partiel) ; matériel et empreinte immuables ; confirmation et retrait écrits une seule fois ; aucune suppression (`RECOVERY_KEY_IMMUTABLE`).
- Toute la base est chiffrée (ADR-081) : ces tables ne sont jamais lisibles sans la clé de base.
- Migration v4 → v5 testée sur instantané, avec données (base dev en clair convertie puis migrée) et interrompue (base v4 intacte).

## Version 6 — registre budgétaire (V0.2 lot 1, 6 décembre 2026)
- Fichier : `mobile/lib/core/database/schema/budget_v6.drift`. Instantané : `mobile/test/core/schema/schema_v6.sql`.
- Aucune table comptable n'est modifiée. Décision : ADR-083.

Tables :
- `envelopes` :
  - code fixe : SAVINGS, PERSONAL_USAGE, PERSONAL_HELP, HELP, TITHE, ou SAVINGS_SUB ;
  - libellé modifiable et rang d'affichage ;
  - parent obligatoire pour une sous-enveloppe, et ce parent est Savings (trigger) ;
  - archivage daté.
- `allocation_policies`, `allocation_rules` :
  - les versions sont numérotées, avec une seule version active (non remplacée) ;
  - les règles sont en points de base, pour les 5 enveloppes principales seulement, avec un total de 10 000 ;
  - les règles sont gelées dès qu'un mouvement a utilisé la version.
- `budget_movements` :
  - un mouvement par transaction comptable au plus (UNIQUE) ;
  - type : UNASSIGNED, ENVELOPE, POLICY_ALLOCATION, TRANSFER, REFUND, REVERSAL, REALLOCATION, MIGRATION_INIT ;
  - version de politique appliquée ;
  - immuable.
- `budget_lines` :
  - (mouvement, portefeuille, enveloppe ou NULL = non affecté, montant signé non nul) ;
  - immuable.
- `allocation_residuals` : restes de la compensation cumulative, par mouvement et enveloppe. Ils ne servent qu'en mode CARRY_REMAINDERS, qui n'est pas activé.

Invariants :
- Pour chaque portefeuille, la somme des lignes d'un mouvement lié à une transaction est égale à la variation du compte WALLET dans cette transaction. Le service le vérifie avant insertion.
- Une réaffectation a des lignes de somme nulle par portefeuille.

Migration v5 → v6 :
- Chaque portefeuille à solde non nul (écritures POSTED et REVERSED) reçoit un mouvement MIGRATION_INIT vers sa position non affectée.
- La migration est testée sur instantané, sur une base v5 avec données, et en cas d'interruption (la base v5 reste intacte).

## Version 7 — cycle financier (V0.2 lot 2, 7 décembre 2026)
- Fichier : `mobile/lib/core/database/schema/cycle_v7.drift`. Instantané : `mobile/test/core/schema/schema_v7.sql`.
- Aucune table existante n'est modifiée. Décision : ADR-084 (D-1 à D-4).

Tables :
- `cycle_settings (start_day 1–28, effective_from)` : jour de début versionné, non rétroactif ; UNIQUE (propriétaire, date d'effet).
- `envelope_carry_rules (envelope_id, rule)` : ACCUMULATE, TO_SAVINGS ou UNTIL_PAID, par enveloppe principale.
- `cycle_closures (cycle_start, cycle_end, closed_at)` : une clôture par cycle (UNIQUE) ; ordre imposé par trigger (`CLOSURE_OUT_OF_ORDER`).
- `cycle_closure_lines` : bilan figé par enveloppe (`envelope_id` NULL = non affecté) ; montants en texte décimal (ADR-069) : début, entrées, sorties, versé à Savings, conservé ; cause de dépassement URGENCY ou INSUFFICIENT_BUDGET.
- `closure_movements` : versements de clôture (mouvements REALLOCATION) reliés à leur clôture.
- `derogations (movement_id UNIQUE, amount_minor 1..10^15, reason 1–280)` : sorties de Savings justifiées.
- Toutes ces tables sont en ajout seul (triggers d'immuabilité).

Migration v6 → v7 : création seule ; réglage par défaut (jour 9) et règles de report créés au démarrage. Testée sur instantané, sur base v6 avec données et en cas d'interruption (base v6 intacte).

## Version 8 — maintenance (V0.2.2, 15 décembre 2026)
- Fichier : `mobile/lib/core/database/schema/maintenance_v8.drift`. Instantané : `mobile/test/core/schema/schema_v8.sql`.
- Aucune table existante n'est modifiée ; aucune donnée existante n'est réécrite.

Tables :
- `wallet_label_changes (wallet_id, old_label, new_label, changed_at)` : historique des libellés (MNT-002), en ajout seul. À l'insertion, `old_label` doit être le libellé courant (`WALLET_LABEL_INVALID`) ; `new_label` doit différer.
- `backup_events (created_at, schema_version ≥ 8)` : sauvegardes réussies (MNT-005), sans chemin ni nom de fichier, en ajout seul.
- Trigger `trg_wallets_label_tracked` : un changement de `wallets.label` est refusé s'il ne correspond pas au dernier changement tracé (`WALLET_LABEL_UNTRACKED`). Le libellé n'a aucun effet comptable.

Migration v7 → v8 : création seule. Testée sur instantané, depuis une base v7 réelle obtenue par migration d'une base v3 avec données (libellé conservé), et en cas d'interruption (base v7 intacte, identique à l'instantané v7).

Service : `renameWallet` (commande `rename_wallet` v1, idempotente) ; erreur `LABEL_UNCHANGED` si le nom est identique ; refus d'un portefeuille archivé.

## Version 9 — planification (V0.3 lot 1, ADR-089)
- Fichier : `mobile/lib/core/database/schema/planning_v9.drift`. Instantané : `mobile/test/core/schema/schema_v9.sql`.
- Aucune table existante n'est modifiée. Aucune de ces tables n'entre dans un solde.

Tables :
- `category_essentials (category_id, essential)` : dépense essentielle ou non, modifiable ; sans ligne, non essentielle.
- `cycle_plans (cycle_start, version)` et `cycle_plan_lines (envelope_id, category_id?, planned_minor, cap_minor?)` : plans versionnés, figés (`PLAN_IMMUTABLE`).
- `alert_thresholds (warning_percent, limit_percent)` : seuils versionnés, en ajout seul ; sans ligne, 80 et 100.

Migration v8 → v9 : création, puis marquage des catégories de dépense d'origine portant encore un des cinq noms prévus. Testée sur instantané, après interruption (base v8 intacte), et par mise à jour et restauration de bases et sauvegardes v7 et v8 chiffrées.

## Version 10 — répartition alternative et profil (V0.3 lot 1, ADR-090)
- Fichier : `mobile/lib/core/database/schema/profile_v10.drift`. Instantané : `mobile/test/core/schema/schema_v10.sql`.
- `allocation_alternatives (movement_id, income_movement_id UNIQUE)` : relie une réaffectation au revenu réparti autrement ; en ajout seul ; refusée si le revenu est annulé ou n'a pas suivi la politique (`ALTERNATIVE_INVALID`).
- `owner_profiles (display_name, currency = 'XAF')` : modifiable.
- Contre-passation d'un revenu : lignes opposées à sa répartition **et** à sa répartition alternative.

Migration v9 → v10 : création seule. Testée sur instantané, après interruption, et depuis des bases et sauvegardes chiffrées v7 et v8.

## Version 11 — sources et revenus attendus (V0.3 lot 2, ADR-091)
- Fichier : `mobile/lib/core/database/schema/income_v11.drift`. Instantané : `mobile/test/core/schema/schema_v11.sql`.
- Aucune table existante n'est modifiée. Aucune de ces tables n'entre dans un solde.

Tables :
- `income_sources (label, nature, season_from?, season_to?, archived_at?)` : nom unique parmi les sources actives ; saison exigée si et seulement si la nature est `SEASONAL`.
- `expected_incomes (source_id, amount_minor, expected_on, cancelled_at?, received_transaction_id? UNIQUE)` : montant et date figés ; réalisée seulement par un revenu `INCOME` validé (`EXPECTED_INCOME_INVALID`).
- `income_transaction_sources (transaction_id, source_id?)` : source d'un revenu réel, modifiable.

Migration v10 → v11 : création seule. Testée sur instantané, après interruption, et depuis des bases et sauvegardes chiffrées v7 et v8.

## Version 12 — dettes et créances (V0.4 lot 1, ADR-093)
- Fichier : `mobile/lib/core/database/schema/obligations_v12.drift`. Instantané : `mobile/test/core/schema/schema_v12.sql`.
- Aucune table existante n'est modifiée. Données de référence ajoutées : fonctions `DEBT` et `RECEIVABLE` ; types `BORROWING`, `DEBT_REPAYMENT`, `LENDING`, `LOAN_COLLECTION`, `RECEIVABLE_WRITE_OFF`, `OBLIGATION_OPENING`.

Tables :
- `counterparties (label, label_search UNIQUE)` : personne ou organisme, renommable, jamais supprimé.
- `obligations (kind, counterparty_id, account_id UNIQUE, note?, due_on?)` : seule l'échéance est modifiable. Le restant dû est le solde du compte, il n'a pas de colonne.
- `obligation_operations (transaction_id, obligation_id, role)` : `ORIGIN` (une seule), `PAYMENT`, `WRITE_OFF` ; en ajout seul ; type de transaction et compte vérifiés (`OBLIGATION_OPERATION_INVALID`).

Trigger `trg_transactions_obligation_balance` : le solde d'un compte DEBT ou RECEIVABLE n'est jamais négatif (`OBLIGATION_OVERPAID`).

Migration v11 → v12 : création et insertions de référence. Testée sur instantané, après interruption, et depuis des bases et sauvegardes chiffrées v7 et v8.

## Version 13 — récurrences (V0.4 lot 2, ADR-094)
- Fichier : `mobile/lib/core/database/schema/recurrences_v13.drift`. Instantané : `mobile/test/core/schema/schema_v13.sql`.
- Aucune table existante ni donnée de référence n'est modifiée. Aucune de ces tables n'entre dans un solde.

Tables :
- `recurrences (kind, label, amount_minor, unit, every, first_on, ends_on?, category_id?, envelope_id?, wallet_id?, source_id?)` : nature, rythme et première date immuables ; jamais supprimée (`RECURRENCE_IMMUTABLE`).
- `recurrence_occurrences (recurrence_id, due_on, expected_minor, transaction_id? UNIQUE, skipped_at?)` : échéances traitées seulement, les autres se calculent. Une opération reliée est validée et de même nature (`RECURRENCE_OPERATION_INVALID`).

Migration v12 → v13 : création de tables vides. Testée sur instantané, après interruption, et depuis des bases et sauvegardes chiffrées v7 et v8.

## Version 14 — objectifs (V0.4 lot 3, ADR-095)
- Fichier : `mobile/lib/core/database/schema/goals_v14.drift`. Instantané : `mobile/test/core/schema/schema_v14.sql`.
- Aucune table existante n'est modifiée. Un trigger s'ajoute sur `envelopes` : la sous-enveloppe d'un objectif en cours ne s'archive pas (`GOAL_OPEN`).

Tables, en ajout seul (`GOAL_IMMUTABLE`) :
- `goals (envelope_id, kind)` : sous-enveloppe de Savings active, un objectif en cours par sous-enveloppe, un fonds d'urgence en cours (`GOAL_INVALID`).
- `goal_versions (goal_id, version, status, label, target_minor?, months?, monthly_minor?, due_on?, priority, reserved_minor)` : la dernière version fait foi, plus aucune après la clôture. `reserved_minor` sert à l'historique ; l'argent réservé en cours est la position de la sous-enveloppe.

Migration v13 → v14 : création d'objets vides. Testée sur instantané, après interruption, et depuis des bases et sauvegardes chiffrées v7 et v8.

## Version 15 (V0.5 lot 1, ADR-097)
Ajouts seulement, sans effet sur la comptabilité ni le budget :
- `coach_preferences` : dimension spirituelle affichée ou non ;
- `alert_rule_settings` : règles d'alerte désactivées ;
- `alert_reads` : clés des alertes lues.

Les alertes sont calculées à la lecture, jamais stockées.

## Version 16 (V0.5 lot 2, ADR-098)
Ajouts seulement, sans effet sur la comptabilité ni le budget :
- `purchase_intents`, `purchase_versions` : achats envisagés, en ajout seul ; plus aucune version après « acheté » ou « abandonné » ;
- `reflection_delays` : délais de réflexion choisis.

## Version 17 (V0.5 lot 3, ADR-099)
Ajouts seulement, sans effet sur la comptabilité ni le budget :
- `coach_levels` : niveau du coach choisi ;
- `commitments` : engagements, arrêtés mais jamais supprimés ;
- `financial_reviews` : bilans faits, immuables. Un bilan du jour n'est pas une opération.

## Version 18 (V1.0 lot 2, ADR-101)
Ajouts seulement ; aucune écriture existante n'est modifiée :
- type de transaction `FEE_REFUND` : débit WALLET, crédit FEES ;
- `fee_refunds` : lien immuable vers l'opération d'origine (`EXPENSE`, `FEE` ou `TRANSFER`, active). Un trigger plafonne au montant des frais d'origine ; un autre interdit d'annuler l'origine tant qu'un remboursement est actif ;
- `display_settings` : masquage des montants, sans effet comptable.
