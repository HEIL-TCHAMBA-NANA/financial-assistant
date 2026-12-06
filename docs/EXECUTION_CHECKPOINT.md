# Point de reprise de l'exécution (ADR-082)

Mis à jour : 6 décembre 2026 (V0.2 lot 1). À lire en premier pour reprendre le travail.

## Mission en cours
Mission globale POR (ADR-082) : autonomie encadrée jusqu'à **V0.2.1** ; arrêt à ce jalon, sans V0.3.
Ordre : A clôture du lot 4 → B V0.1 lot 5 (sécurité) → C clôture technique V0.1 → D V0.2 lot 1 (enveloppes, répartition) → E V0.2 lot 2 (cycle financier) → F V0.2 lot 3 (sauvegarde, restauration, tableau de bord) → G V0.2.1 (stabilisation, dossier POR).

## État
| Étape | État |
|---|---|
| A. Lot 4 | **Terminé** : PR #4 fusionnée (merge 71325f5) |
| B. Lot 5 | **Terminé** : PR #5 fusionnée (merge 5a205f8). CI de `main` : un échec du test à deux connexions, relance verte ; cause corrigée dans D (commit d178b82). |
| C. Clôture technique V0.1 | À faire après la fusion de D (consolidation : suite complète, scans, APK des deux variantes, documentation, recette consolidée prête) |
| D. V0.2 lot 1 | **Code et documentation terminés** sur `feature/v0.2-envelopes` (commits 72b25b9, d178b82, 2e7ea54 et documentation). Restent : push, PR, CI, fusion. |
| E à G | Non commencées |

### V0.2 lot 1 : réalisé
- Schéma v6 (`schema/budget_v6.drift`), migration avec données, instantané `schema_v6.sql`.
- `features/budget` :
  - domaine : enveloppes, règles d'affectation, port `BudgetRegister` ;
  - application : `BudgetService` ;
  - infrastructure : `SqliteBudgetStore` ;
  - présentation : onglet Enveloppes, détail, réaffectation, politique.
- Formulaires : enveloppe pour la dépense, la correction, le transfert et les frais ; revenu « Répartition standard » ou « Fonds affectés ».
- Scénarios `envelopes/ENV-001..004` ; ADR-083.
- Correction des verrous SQLite (`AppDatabase.transaction`).
- 509 tests réussis (2 ignorés), analyse propre.

## Décisions prises pendant le lot 5
- Clé de base enveloppée en RSA-OAEP (TEE), non liée à la biométrie, `resetOnError: false` (ADR-081, addendum).
- Colonne `name` (et non `key`, ignorée par le parseur Drift) dans `app_settings`.
- La variante dev porte un nouvel identifiant : l'installation du lot 3 (`com.cloudnana.financialassistant`, debug) n'est pas mise à jour par la variante dev ; à désinstaller avant la prod (données fictives).

## Tests matériels (non exécutés)
M1 à M7 du plan du lot 5 : **aucun n'a été exécuté** ; le téléphone n'était pas détecté par adb.
Décision du propriétaire (6 décembre 2026) : **toutes les vérifications sur téléphone (M1 à M7 et recette fonctionnelle) sont regroupées dans un test général à la fin de V0.2.1**, téléphone branché. Jusque-là, elles restent « non exécutées ».

## Risques ouverts
- Exceptions de sécurité de compilation : échéance **6 janvier 2027** ; toute prolongation exige le propriétaire.
- Clé non liée à l'authentification : un attaquant avec accès root à un téléphone déverrouillé pourrait lire la clé (risque résiduel).
- Restauration (V0.2 lot 3) non encore réalisée : tant qu'elle ne l'est pas, perdre le Keystore rend la base illisible.
- sqlite3mc précompilé : `busy_timeout` inopérant. L'ouverture de transaction est désormais rejouée. À surveiller si une seconde connexion est un jour ouverte, par exemple pour la sauvegarde (lot 3).
- Hypothèses d'affectation H-1 à H-5 non validées : un changement de décision modifierait les règles, les scénarios ENV et les tests, mais pas les mouvements déjà écrits.

## Décisions à demander au propriétaire (recette POR)
H-1 à H-5 (ADR-083) ; compensation cumulative des arrondis (AC-144-01) ; création de la clé de signature de production (US-145).

## Prochaine action précise
Pousser `feature/v0.2-envelopes`, ouvrir la PR, attendre la CI, fusionner si toutes les conditions d'ADR-082 sont réunies, puis étape C (clôture technique V0.1), puis V0.2 lot 2 (plan à rédiger : cycle 9 → 8).
