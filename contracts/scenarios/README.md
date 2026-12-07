# Scénarios financiers de référence (ADR-057)

Fichiers JSON indépendants du langage, exécutés par le moteur Dart (mobile) puis par le moteur Python (backend, jalon V1.1). Une divergence entre implémentations est un défaut.

## Format (`format_version: 1`)

| Champ | Contenu |
|---|---|
| `format_version` | Entier, version du format. |
| `id` | Identifiant unique `PREFIXE-NNN`, identique au nom du fichier. |
| `kind` | `money_add`, `allocation` (d'autres types — transfert, écriture, contrepassation — sont ajoutés par leur story V0.1). |
| `description` | Phrase courte. |
| `references` | Exigences, critères, tests ou ADR couverts. |
| `input` | Entrées propres au `kind`. |
| `expected` | Résultat attendu, ou `{"error": "CODE"}`. |

Règles :
- Tout champ `amount` est une **chaîne décimale entière** (`"537"`, `"-1000"`), jamais un nombre JSON; valeur absolue ≤ 10^15 (ADR-052). Un dépassement attendu s'exprime par un résultat `error`, l'entrée restant dans la borne.
- `allocation` : `rules` dans l'ordre stable de référence, `basis_points` totalisant 10000; la somme attendue égale le montant d'entrée.
- Codes d'erreur : `CURRENCY_MISMATCH`, `AMOUNT_OUT_OF_RANGE`, `INVALID_AMOUNT_FORMAT`, `INVALID_CURRENCY`, `INVALID_BASIS_POINTS`, `NEGATIVE_AMOUNT` (liste complétée par les stories).
- Données fictives uniquement.

## État
- V0.0 : format et validation structurelle (`mobile/test/contracts/scenario_format_test.dart`).
- V0.1 : `money_add` et `allocation` exécutés par le moteur Dart (`mobile/test/contracts/scenario_runner_test.dart`). Un `kind` sans exécuteur fait échouer le test : aucun scénario n'est ignoré silencieusement.

## Ajouts V0.1, lot 2 (6 décembre 2026)
- `money_sum` : `input.values` (montants bornés, devise par défaut `input.currency`) ; `expected.total`, chaîne décimale **non bornée** (agrégat, ADR-063).
- `ledger` : `input.accounts` (`ref`, `function`), `input.commands` (`op` `post` avec `lines` [`account`, `side`, `amount`, `currency` facultative] ou `reverse` avec `target` = clé de la commande visée), toujours avec une `key`. `expected.results` : un résultat par commande (`POSTED`, `REPLAYED` ou code d'erreur) ; `expected.balances` : solde final de chaque compte, dans le sens normal de sa famille, chaîne décimale non bornée. Chaque scénario part d'une base vide.
- `canonical_hash` : `input.payload` ; `expected.canonical` (JSON canonique, ADR-068) et `expected.sha256`. Les valeurs attendues ont été calculées par Python (`json.dumps(..., sort_keys=True, separators=(",", ":"), ensure_ascii=True)` puis `hashlib.sha256`).
- Les champs `amount` restent bornés à 10^15 ; `total` et `balances` sont exacts, au plus 40 chiffres.

## Texte libre (ADR-070, 6 décembre 2026)
- `canonical_hash` accepte `input.text_keys` : les clés listées portent du texte libre Unicode, conservé sans normalisation et échappé comme `json.dumps(..., ensure_ascii=True)`. Toute autre chaîne est technique, donc ASCII imprimable strict.
- Erreur partagée : `NON_CANONICAL_VALUE` (non-ASCII dans un champ technique, nombre JSON, substitut UTF-16 isolé). L'implémentation Python doit refuser explicitement le substitut isolé, que `json.dumps` accepterait.
- Les fichiers de scénarios contenant un substitut isolé sont écrits en ASCII (`\ud800`).

## Portefeuilles (`wallet_ops`, V0.1 lot 3)
- `input.commands` : suite d'opérations sur une base neuve, chacune avec une `key` :
  - `create_wallet` (`ref`, `label`, `type`, `opening` facultatif) ;
  - `transfer` (`from`, `to`, `amount`, `fee`, `fee_mode` `ADDED_AT_SOURCE` | `DEDUCTED_AT_DESTINATION`, `confirm_negative`) ;
  - `fee` (`wallet`, `fee`, `confirm_negative`) ;
  - `record_opening`, `reverse_opening` ;
  - `check` (`wallet`, `observed`, `ref`) ;
  - `adjust` (`check`, `reason`, `cause_reviewed`, `confirmed`, `note`) ;
  - `archive`, `reactivate` ;
  - `add_instrument` (`wallet`, `kind`, `label`).
- `expected.results` : `OK`, le statut d'un contrôle (`MATCHED`, `DIFFERENCE`) ou un code d'erreur.
- `expected.balances` : solde final de chaque portefeuille créé.
- `expected.treasury` : somme des portefeuilles actifs.
- `expected.alerts` : portefeuilles actifs à solde négatif.

## Opérations (`operations`, V0.1 lot 4)
- `input.commands` :
  - `create_wallet` ;
  - `income`, `expense` (`wallet`, `amount`, `fee`, `occurred_at_ms`, `category` facultative, `confirm_negative`) ;
  - `refund` (`expense` = référence de la dépense) ;
  - `correct` (`target`) ;
  - `cancel` (`target`).
  Chaque opération porte une `ref` et une `key`.
- `input.check_dates` : références dont on vérifie la date civile.
- `expected.results` : `OK` ou un code d'erreur.
- `expected.balances` : portefeuilles.
- `expected.income_total`, `expense_total`, `fees_total` : soldes des comptes génériques, chaînes décimales exactes.
- `expected.occurred_on` : date civile (AAAA-MM-JJ, Africa/Douala).

## Enveloppes (`envelopes`, V0.2 lot 1, ADR-083)
- Une enveloppe se désigne par son code (`SAVINGS`, `PERSONAL_USAGE`, `PERSONAL_HELP`, `HELP`, `TITHE`) ou, pour une sous-enveloppe de Savings, par `SAVINGS/<libellé>`.
- `input.commands` (toutes avec une `key`) :
  - `create_wallet` ;
  - `income` (`earmarked` facultatif : revenu affecté à une enveloppe, sinon réparti par la politique) ;
  - `expense` (`envelope` facultative, Personal Usage par défaut ; `fee`) ;
  - `refund`, `cancel`, `correct` (`envelope` facultative) ;
  - `transfer` (`envelope`, `fee_envelope`) ;
  - `fee` (`envelope`) ;
  - `reallocate` (`wallet`, `from`, `to` ; `null` = position non affectée) ;
  - `change_policy` (`rules` : code → points de base).
- `expected.positions` : par portefeuille, positions **non nulles** (`UNASSIGNED` pour la position non affectée) ; `expected.savings_total` : Savings et sous-enveloppes ; `expected.consistent` : somme des positions = solde de chaque portefeuille.
- Les règles d'affectation H-1 à H-5 sont des hypothèses en attente de validation du propriétaire (plan V0.2 lot 1) : un changement de décision modifiera ces scénarios.
- `derogation` (facultatif) sur `expense`, `correct`, `transfer`, `fee` et `reallocate` : justification d'une sortie de Savings (V0.2 lot 2, D-4). Sans elle, une telle sortie est refusée avec `DEROGATION_REQUIRED`.

## Cycle financier (`cycles`, V0.2 lot 2, ADR-084)
- Mêmes commandes que `envelopes`, plus :
  - `set_now` (`date`, sans `key`) : horloge du moteur (date civile, 10 h UTC) ;
  - `date` facultative sur toute commande datée : date réelle de l'opération (à défaut, l'horloge) ;
  - `close_cycle` (`start`, `sweeps` : liste `{wallet, envelope, amount}` validée par le propriétaire, `causes` facultatives : code → `URGENCY` | `INSUFFICIENT_BUDGET`) ;
  - `change_start_day` (`day`).
- Codes d'erreur : `CYCLE_NOT_CLOSABLE`, `INVALID_CLOSURE`, `INVALID_START_DAY`, `CYCLE_CHANGE_PENDING`, `DEROGATION_REQUIRED`.
- `expected.closures` : bilans figés (`cycle` = `début..fin`), par enveloppe : `opening`, `inflows`, `outflows` (valeur absolue), `closing`, et si non nuls `to_savings`, `retained`, `cause`.
- `expected.current` : cycle en cours (`rows` : même forme), nombre d'opérations tardives, rappel de dîme ; `expected.closable` : premier cycle terminé non clôturé ou `null` ; `expected.derogations` : sorties de Savings justifiées.
- Les décisions D-1 à D-4 (BUSINESS_RULES) fondent les valeurs attendues ; elles ont été calculées à la main, indépendamment du moteur.
