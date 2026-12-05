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
