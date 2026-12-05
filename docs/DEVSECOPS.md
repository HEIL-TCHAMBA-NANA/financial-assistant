# Développement sécurisé
GitHub Flow : main stable, feature/fix/refactor/docs/security/spike branches, Conventional Commits, tags versions. CI : format, analyze, unit/integration, scans dépendances et secrets (OSV-Scanner/Gitleaks candidats), build Android. Vérifier versions/outils et permissions CI; aucun secret dans artefacts. DoR : besoin, règles, critères, dépendances, erreurs, sécurité, décisions, périmètre, données fictives, aucune ambiguïté critique. DoD : critères satisfaits, architecture, tests exécutés, invariants, erreurs, analyse statique, aucune vulnérabilité critique non acceptée, secrets absents, docs, migrations, régression, vérification Android, commit et validation humaine. Risques majeurs : surarchitecture, erreurs comptables, perte/fuite, coûts, temps, abandon, SMS, IA, sync, dépendances, UX et score injuste. Revue humaine et preuve des tests à chaque story.

Au jalon distant : lint/tests Python et TypeScript, contrôle OpenAPI et fixtures comptables Dart/Python, scan images et dépendances, tests d’autorisation, pseudonymisation et sauvegarde distante. Aucun accès à une API réelle en CI par défaut; mocks. Déploiement via approbation humaine et secrets CI protégés; voir DEPLOYMENT.md.

V0.0 (5 décembre 2026) : `mobile/tool/check.sh` est la vérification locale de référence. Gitleaks et OSV-Scanner ne sont pas installés; un détecteur minimal `mobile/tool/scan_secrets.sh` (avec auto-test) les remplace provisoirement, sans prouver l'absence de secret. Installation d'un scanner dédié soumise à accord. Workflow `.github/workflows/mobile.yml` préparé, non exécuté.

Clôture V0.0 (5 décembre 2026) : Gitleaks et OSV-Scanner exécutés via `mobile/tool/security_scan.sh` (conteneurs épinglés, ADR-061), aussi appelé par la CI. Actions GitHub épinglées par SHA, `persist-credentials: false`, `permissions: contents: read`. Contrôle de l'APK release à chaque jalon : `aapt2 dump badging app-release.apk` (permissions) et `aapt2 dump xmltree --file AndroidManifest.xml` (allowBackup, composants exportés) — ADR-062.

### Definition of Done — évaluation V0.0
| Critère DoD | État | Preuve |
|---|---|---|
| Critères d'acceptation | Satisfaits (AC-001 à 006) | tests, PROGRESS |
| Architecture | Respectée | test des règles de dépendance |
| Tests exécutés | Oui, automatisés | `tool/check.sh` |
| Invariants financiers | Sans objet (aucun moteur en V0.0) | — |
| Gestion des erreurs | Environnement inconnu refusé, rollback vérifié, journal fail-safe | tests core |
| Analyse statique | 0 problème (infos et avertissements bloquants) | `flutter analyze` |
| Vulnérabilités critiques | Aucune connue | OSV-Scanner |
| Secrets absents | Oui | Gitleaks + scan maison |
| Documentation | À jour | ADR-050–062, PROGRESS |
| Migrations | Sans objet (schéma v1 vide) | — |
| Régression | Suite complète verte | `tool/check.sh` |
| Vérification Android | **Manuelle, par l'utilisateur, sur téléphone réel** | ACCEPTANCE_CRITERIA |
| Commit | Oui, branche `feature/v0.0-fondations` | git log |
| Validation humaine | En attente (clôture et fusion) | — |
Écart restant : CI exécutée avec succès sur la PR #1; protection de la branche `main` (CI obligatoire avant fusion) non configurée.
