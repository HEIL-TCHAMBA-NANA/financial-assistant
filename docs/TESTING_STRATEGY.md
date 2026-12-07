# Tests spécifiés, non exécutés
Unitaires, intégration SQLite, property-based, end-to-end Android, sécurité, sync, restauration, régression. Générer montants et politiques valides; vérifier conservation, équilibre, idempotence et atomicité. Tester cas limites zéro, valeurs maximales, overflow, arrondis, années bissextiles.
- TEST-001: 60000 répartition exacte
- TEST-002: 537 conservation
- TEST-003: 1 FCFA déterministe
- TEST-004: Transfert sans frais total constant
- TEST-005: Transfert avec frais seul frais diminue total
- TEST-006: Réaffectation total constant
- TEST-007: Remboursement créance non revenu
- TEST-008: Attendu sans trésorerie
- TEST-009: Correction historique préservé
- TEST-010: SMS répété doublon
- TEST-011: Clôture répétée sans double transfert
- TEST-012: Dépense hors budget visible
- TEST-013: Retrait Savings dérogation
- TEST-014: Parent circulaire refusé
- TEST-015: IA sans effet avant confirmation
- TEST-016: Sync répétée sans doublon
- TEST-017: Interruption rollback
- TEST-018: Devises incompatibles refusées
- TEST-019: Politique historique intacte
- TEST-020: Isolation utilisateur
- TEST-021: Dépense réelle hors budget conservée
- TEST-022: Notification en échec ne détruit pas transaction
## Validation audit
- VAL-001: Invariants après opération
- VAL-002: Montants extrêmes
- VAL-003: Arrondis cumulés
- VAL-004: Concurrence
- VAL-005: Interruption écriture
- VAL-006: Correction cycle clôturé
- VAL-007: Revenu retardé ou annulé
- VAL-008: Dépenses réelles hors budget
- VAL-009: Restauration appareil neuf
- VAL-010: Mode avion
- VAL-011: IA indisponible
- VAL-012: Duplication
- VAL-013: Migrations
- VAL-014: Sauvegarde corrompue
- VAL-015: Injection documentaire

## Tests supplémentaires v1.1 (à exécuter au jalon concerné)
- TEST-023: Le backend valide une opération équilibrée et refuse une opération invalide ou cross-owner sans mutation.
- TEST-024: Deux push identiques produisent une seule écriture; payload différent avec même clé est rejeté; reprise après timeout sans doublon.
- TEST-025: Seuls HTTPS/HTTP et SSH restreint accessibles; DB privée; restauration hors VPS testée sur environnement vierge.
- TEST-026: Web authentifié lit les mêmes soldes que mobile après sync; aucune écriture avant validation concurrence.
- TEST-027: Mock fournisseur ne reçoit que champs autorisés, alias temporaires et données nécessaires; secrets et SMS bruts absents.
- TEST-028: Alias valide réintégré uniquement localement; alias inconnu, expiré ou cross-user refusé.
- TEST-029: Texte libre non filtrable, injection RAG, résultats outils sensibles ou consentement absent ne déclenchent aucun appel externe.
- TEST-030: Fournisseur non approuvé, modèle payant ou quota épuisé bloque appel; 429 produit fallback local sans bascule payante.
- TEST-031: Recherche retourne fragments autorisés et références; aucun document entier ou fragment privé non filtré ne sort.
- TEST-032: Activation bloquée sans fiche politique, disponibilité, quotas et ZDR vérifiés; aucun prompt brut dans logs.
- TEST-033: Fixtures Dart/Python concordantes; rapport RAM/CPU/latence et restauration produit avant mise en production.
Compléter par tests PRIV-001–013 et cas limites de SYNC_API; mocks pour toutes sorties IA. Aucun test applicatif exécuté.

## Décisions revue du 5 décembre 2026
- Générateur de propriétés maison à graine reproductible, cas limites explicites, graine affichée en cas d'échec (ADR-054).
- Scénarios JSON de référence indépendants du langage dans `contracts/scenarios/`, montants en chaînes décimales (ADR-057).
- Vérification locale reproductible : `mobile/tool/check.sh` (format, analyse, tests, recherche de secrets, APK debug).


## Décisions du 6 décembre 2026 (V0.1, lot 2)
- Défense SQL testée par SQL direct, sans le service (`test/features/accounting/sql_constraints_test.dart`, 53 cas).
- Atomicité : interruption injectée (`onStep`) à chaque étape d'une commande ; la base doit rester inchangée et la clé réutilisable.
- Concurrence : demandes simultanées sur une connexion, et deux connexions sur un même fichier, chacune dans son isolate (comme en production avec drift_flutter).
- Migrations : base v1 → v2, schéma migré = schéma neuf, instantané versionné du schéma, interruption au milieu de l'étape, objet homonyme, base d'une version future.
- Agrégations : test au-delà de 2^63 avec preuve du dépassement d'une somme SQLite naïve.
- Vérification par mutation (exécutée) : solde sans les écritures REVERSED (12 échecs), empreinte ignorée (3 échecs), contre-écriture non inversée (16 échecs).

## Vérifications complémentaires du 6 décembre 2026 (registre comptable)
| Exigence | Test |
|---|---|
| Contre-passations simultanées, même clé | `ledger_test.dart` : « contre-passations concurrentes, même clé : une seule contre-écriture, les autres rejouées » (nouveau) |
| Contre-passations simultanées, clés différentes | `ledger_test.dart` : « contre-passations concurrentes : une seule réussit » (existant) |
| Rejeu d'une contre-passation validée | `ledger_test.dart` : « clé d'une contre-passation rejouée après succès » (existant) ; `persistence_test.dart` (après réouverture, nouveau) ; scénario LEDGER-004 |
| Agrégation par paquets avec écriture concurrente | `aggregation_test.dart` : « lecture pendant une écriture concurrente… » (nouveau) |
| Agrégations avec débits et crédits | `aggregation_test.dart` : paquets de 1 à 9 000 lignes contre une somme ligne par ligne (nouveau) ; `ledger_test.dart` AC-011-01 et `ledger_property_test.dart` (existants) |
| Canonicalisation Unicode | `canonical_payload_test.dart`, groupe « Unicode : refusé plutôt que normalisé » (nouveau) ; CANON-004 |
| Canonicalisation des dates et montants | `canonical_payload_test.dart`, groupe « dates et montants sérialisés », dont l'égalité avec le vecteur Python CANON-001 (nouveau) ; CANON-005 |
| Résultats conservés après réouverture | `persistence_test.dart` (nouveau) ; `schema_migration_test.dart`, migration puis réouverture (existant) |
| Limite de 40 chiffres = entrée seulement | `money_test.dart` : « 40 chiffres : limite de lecture seulement, pas de calcul » (nouveau) |

## V0.2 lot 1 — enveloppes (6 décembre 2026)
- `test/features/budget/budget_test.dart` :
  - répartition AC-044-01 et plus forts restes ;
  - affectation de chaque type d'opération ;
  - atomicité par échec injecté du registre ;
  - rejeu et conflit ;
  - immuabilité ;
  - non-rétroactivité de la politique ;
  - compensation cumulative sur 200 revenus ;
  - propriété « positions = soldes » sur des suites aléatoires ;
  - migration v5 → v6 sur fichier.
- `test/features/budget/budget_ui_test.dart` : onglet Enveloppes, réaffectation, revenu standard ou affecté, dépense sur enveloppe, politique, sous-enveloppes.
- Scénarios partagés `contracts/scenarios/envelopes/ENV-001` à `004`, avec des attendus calculés à la main.
- Concurrence : `test/core/app_database_test.dart` (« Transactions et verrous »). Le test à deux connexions de `ledger_test.dart` échouait sous charge (13 sur 18). Après correction, 0 échec sur 24 exécutions en parallèle.

## V0.2 lot 2 — cycle financier (7 décembre 2026)
- `test/features/budget/cycle_test.dart` :
  - calendrier : cycle 9 → 8 et changement d'année ; propriété « contigus, sans chevauchement » sur plusieurs années et jours 1 à 28 ; changement du jour de début ;
  - clôture : AC-059-01, part conservée, montant excessif refusé, ordre imposé, idempotence, trésorerie inchangée ;
  - opérations tardives : bilan figé intact, bilan révisé exact ;
  - dérogations : refus sans justification, acceptation avec, mouvements internes à Savings exemptés ;
  - règles de report, rappel de dîme ; migration v6 → v7 avec données.
- `test/features/budget/cycle_ui_test.dart` : clôture depuis l'onglet Enveloppes (montant ajusté, déficit qualifié) ; justification demandée pour une réaffectation hors de Savings.
- `schema_migration_test.dart` : instantané v7, migration v6 → v7 interrompue.
- Scénarios partagés `contracts/scenarios/cycles/CYC-001` à `003`, attendus calculés à la main.

## V0.2 lot 3 — sauvegarde, restauration, tableau de bord (7 décembre 2026)
- `test/core/backup/backup_archive_test.dart` : sur de vrais fichiers chiffrés par sqlite3mc :
  - aller-retour avec une nouvelle clé d'appareil ;
  - mauvaise clé ; fichier altéré et tronqué ;
  - variante ; base de travail ; schéma plus récent ; incohérence comptable ;
  - schéma plus ancien migré ; ancienne base conservée.
- `test/core/backup/restore_test.dart` : portier (Keystore effacé, mauvaise clé, coffre illisible jamais écrasé) et service (clé non confirmée, annulation, fichier temporaire supprimé).
- `test/app/restore_flow_test.dart` : écran verrouillé (fichier, clé contrôlée, authentification, refus, annulation) ; Réglages (sauvegarde, restauration qui verrouille d'abord).
- `test/features/budget/dashboard_ui_test.dart` : disponible courant (D-5) et trésorerie concordant avec les registres (AC-082-01).
- Non automatisable : sélecteur de documents Android, réinstallation, autre appareil (test général de V0.2.1).
