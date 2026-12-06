# Point de reprise de l'exécution (ADR-082)

Mis à jour : 6 décembre 2026. À lire en premier pour reprendre le travail.

## Mission en cours
Mission globale POR (ADR-082) : autonomie encadrée jusqu'à **V0.2.1** ; arrêt à ce jalon, sans V0.3.
Ordre : A clôture du lot 4 → B V0.1 lot 5 (sécurité) → C clôture technique V0.1 → D V0.2 lot 1 (enveloppes, répartition) → E V0.2 lot 2 (cycle financier) → F V0.2 lot 3 (sauvegarde, restauration, tableau de bord) → G V0.2.1 (stabilisation, dossier POR).

## État
| Étape | État |
|---|---|
| A. Lot 4 | **Terminé** : PR #4 fusionnée (merge 71325f5), CI de `main` lancée (run 47690623821) |
| B. Lot 5 | **En cours** sur `feature/v0.1-security` (non poussée) |
| C à G | Non commencées |

### Lot 5 : réalisé (implémenté et testé automatiquement, pas encore validé par la CI)
- Dépendances figées : `flutter_secure_storage` 11.2.0, `local_auth` 3.0.2, `path_provider` direct ; `drift_flutter` retiré ; `sqlite3` en `source: sqlite3mc`.
- Chiffrement ChaCha20-Poly1305 (`core/database/encrypted_database.dart`) : portier `DatabaseGate`, conversion dev, refus en prod.
- Clé de base (`core/security/database_key.dart`, `key_vault.dart`), authentification (`authenticator.dart`), délais (`lock_policy.dart`), clé de récupération (`recovery_key.dart`), stockage (`security_store.dart`).
- Schéma v5 (`schema/security_v5.drift`) : `app_settings`, `recovery_keys` ; migration et instantané.
- Session (`app/session_controller.dart`), racine sécurisée (`app/secure_root.dart`), écran verrouillé, réglages et clé de récupération (`features/security/`), entrée « Réglages » dans la navigation.
- Android : variantes `dev` (`.dev`, icône DEV) et `prod`, `FlutterFragmentActivity`, FLAG_SECURE hors dev, extinction d'écran → verrouillage, `dataExtractionRules`, verrou Gradle des deux variantes.
- Scénarios `recovery_key/RECOVERY-001..004` (vecteurs calculés en Python).
- Scripts : `check.sh` (APK `--flavor dev`, arrêt du démon Gradle), `security_scan.sh` (deux variantes), CI (artefact `app-dev-debug.apk`).

### Lot 5 : restant
1. Résultat de `tool/check.sh` (en cours), puis `tool/security_scan.sh`.
2. APK release prod : permissions (`aapt2`), FLAG_SECURE, taille ; arrêter le démon Gradle ensuite.
3. Documentation : SECURITY, DEVSECOPS (commandes par variante), DATABASE_DESIGN et ACCOUNTING_SCHEMA (v5), REAL_DATA_READINESS (S2, S3, S10, S11, S12 : automatisé ; matériel à faire), recette `MANUAL_TESTS_V0.1.md` (partie D précise, B1 révisé), TRACEABILITY, PROGRESS, CHANGELOG, BACKLOG, README, plan du lot 5 (statut).
4. Commit, push, PR, CI, fusion si toutes les conditions d'ADR-082 sont réunies.
5. Signature release (US-145) : procédure seulement ; **la création de la clé de production revient au propriétaire**.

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

## Prochaine action précise
Lire le journal de `tool/check.sh` (scratchpad `check-lot5.log`), corriger, puis scans et documentation, puis PR du lot 5.
