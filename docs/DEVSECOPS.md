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


## Audit des dépendances — V0.1, 6 décembre 2026
### Mise à jour du 5 décembre (commit 6575444)
`flutter pub upgrade` dans les contraintes semver existantes, sans changer aucune contrainte de `pubspec.yaml`. Motif : `flutter pub outdated` signalait 8 dépendances indirectes verrouillées sur des versions antérieures, avant la création de la première table. Aucune vulnérabilité connue ne motivait la mise à jour.
| Paquet | Avant → après | Rôle | Justification |
|---|---|---|---|
| sqlite3 | 3.5.2 → 3.9.2 | liaison Dart et bibliothèque SQLite native | Moteur SQLite 3.54 (3.7.1) ; corrections de sûreté mémoire (3.8.0) ; plantage des finaliseurs natifs à l'arrêt d'un isolate (3.9.2) ; requêtes contenant un caractère NUL qui ne rendaient jamais la main (3.9.2) |
| code_assets | 1.2.1 → 2.2.0 | hooks de compilation native (outillage) | requis par sqlite3 3.9 |
| hooks | 2.0.2 → 2.2.0 | idem | idem |
| native_toolchain_c | 0.19.2 → 0.19.6 | compilation C (outillage) | correctifs |
| record_use | 0.6.0 → 1.1.1 | outillage des hooks | requis par hooks 2.2 |
| process | nouveau, 5.0.6 | outillage (lancement de processus à la compilation) | requis par la chaîne des hooks |
| objective_c | 9.5.0 → 9.6.4 | interop iOS/macOS, inutilisée sur Android | correctifs |
| meta | 1.18.3 → 1.19.0 | annotations | correctifs |
| vector_math | 2.4.0 → 2.4.4 | dépendance de Flutter | correctifs |
Vérification après la mise à jour : 33 tests verts, analyse propre.

### Ajouts du 6 décembre
- `uuid` 4.6.0 et `crypto` 3.0.8 passent de dépendances indirectes à directes ; aucun nouveau téléchargement (provenance : ADR-065).

### Contrôles exécutés le 6 décembre 2026 (commit 28a7d09)
- Gitleaks v8.30.1 (image épinglée) : 8 commits analysés, aucune fuite.
- OSV-Scanner v2.7.1 : 104 paquets de `pubspec.lock`, aucune vulnérabilité connue.
- Détecteur maison `scan_secrets.sh` : aucun secret.
- APK release (`aapt2 dump badging`) : aucune permission réseau. Seule permission déclarée : `com.cloudnana.financialassistant.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`, interne à l'application et ajoutée par AndroidX (ADR-062 respecté).
- SQLite embarqué : 3.54.1 (`libsqlite3.so` dans l'APK, téléchargé par le hook de `sqlite3` avec vérification SHA-256 de chaque fichier).

### Couverture effective et limites
- OSV couvre les 104 paquets Dart et Flutter de `pubspec.lock` (versions exactes).
- **Non couverts** : la bibliothèque C SQLite embarquée (`libsqlite3.so` ; une alerte SQLite n'apparaîtrait que via l'avis du paquet `sqlite3`), le moteur Flutter (`libflutter.so`), les dépendances Gradle et AndroidX de l'APK, le JDK et le SDK Android. Ces composants demandent une veille manuelle (notes de version de SQLite, Flutter et AndroidX) ou un scanner Gradle à ajouter (proposition : OSV sur un export des dépendances Gradle, à décider).
- Gitleaks ne voit que l'historique Git, pas les fichiers non suivis ; `scan_secrets.sh` couvre l'arbre de travail.
- **L'absence de vulnérabilité détectée ne prouve pas l'absence de vulnérabilité** : elle signifie seulement qu'aucun avis public ne correspond aux versions exactes analysées, à la date du scan.
