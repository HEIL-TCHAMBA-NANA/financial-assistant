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

## Procédure de mise à jour des scanners et des actions (ADR-061, 6 décembre 2026)
Fréquence : une fois par mois, et immédiatement lors d'un avis de sécurité visant un scanner, une action ou leur image.
1. **Repérer les versions** : notes de publication officielles (github.com/gitleaks/gitleaks/releases, github.com/google/osv-scanner/releases, pages des actions GitHub utilisées). Lire le journal des modifications, en particulier les changements de comportement, de format de sortie et de code de sortie.
2. **Obtenir le digest** depuis le registre officiel uniquement : `docker buildx imagetools inspect <image>:<version>` (index multi-architecture). Pour une action GitHub : SHA du commit pointé par l'étiquette de version, relevé sur le dépôt officiel (`git ls-remote https://github.com/<owner>/<action> refs/tags/<version>`).
3. **Mettre à jour** `mobile/tool/security_scan.sh` (digest et version en commentaire) ou `.github/workflows/mobile.yml` (SHA et version en commentaire), sur une branche dédiée.
4. **Prouver que la détection fonctionne encore** :
   - Gitleaks : un faux jeton dans un dépôt jetable doit être détecté ;
   - OSV : un fichier de verrouillage de démonstration contenant une version connue comme vulnérable (par exemple `org.bouncycastle:bcprov-jdk18on:1.79`) doit produire une alerte ;
   - le scan normal du dépôt doit rester vert, ou ses écarts doivent être expliqués.
5. **Fail closed** : vérifier qu'un échec réseau fait toujours échouer le scan (par exemple, conteneur lancé avec `--network none`).
6. **Tracer** : PR avec ancienne et nouvelle version, digest, résultats des étapes 4 et 5 ; mention dans PROGRESS.
Mise à jour automatique (Dependabot pour les actions) : possible plus tard, gratuite, mais chaque PR suivrait la même vérification ; non activée sans accord.

## Étude : couverture Gradle/AndroidX et SBOM (6 décembre 2026)
### Capacités des outils existants (mesurées)
- OSV-Scanner 2.7.1, image déjà épinglée, lit nativement `gradle.lockfile` et `gradle/verification-metadata.xml` (Maven), et produit des SBOM CycloneDX 1.4 à 1.7 et SPDX 2.3 (`--format`, `--all-packages`). Aucun nouvel outil n'est nécessaire.
- Gradle (déjà présent) sait produire, sans greffon :
  - `--write-verification-metadata sha256` : liste et somme SHA-256 de **toutes** les dépendances résolues, outillage de build compris ;
  - le verrouillage des dépendances (`dependencyLocking`, fichier `gradle.lockfile`) pour une configuration choisie, par exemple `releaseRuntimeClasspath`.

### Essai sur une copie du projet (dépôt non modifié)
- Métadonnées de vérification : 441 composants Maven.
- Analyse OSV (Dart + Maven) : **24 paquets affectés, 95 alertes, toutes dans l'outillage de compilation**. Exemples : netty, bouncycastle, commons-lang3, httpclient, jose4j, jdom2 (dépendances de l'Android Gradle Plugin et de ses outils de test), et `kotlin-gradle-plugin`.
- Classpath d'exécution release (`:app:dependencies --configuration releaseRuntimeClasspath`) : 79 composants (AndroidX, Kotlin stdlib, artefacts du moteur Flutter, modules jni) ; **aucun n'est concerné par une alerte**.
- SBOM CycloneDX 1.6 : 545 composants (441 Maven, 104 pub), avec purl. Limites : pas de distinction build/exécution, pas de licences, bibliothèques natives absentes.

### Options
| Option | Provenance | Couverture | Coût de maintenance | Recommandation |
|---|---|---|---|---|
| A. Verrouillage Gradle de `releaseRuntimeClasspath` + OSV existant, **bloquant** | Gradle et OSV (déjà utilisés) | ce qui est réellement embarqué dans l'APK | régénérer le verrou (`--write-locks`) à chaque mise à jour de Flutter, AGP ou greffon ; petit fichier versionné | **oui, étape 1** |
| B. Métadonnées de vérification Gradle + OSV, **en rapport non bloquant** | idem | tout l'outillage de build (441 composants) | régénération à chaque mise à jour ; fichier d'environ 200 Ko ; alertes de build à trier | oui, étape 2, en rapport seulement |
| B'. Les mêmes métadonnées **versionnées et appliquées** par Gradle | idem | intégrité : chaque artefact téléchargé est vérifié par SHA-256 | échecs de build à chaque mise à jour tant que le fichier n'est pas régénéré | plus tard, décision séparée |
| C. SBOM CycloneDX par OSV (`security_scan.sh --sbom`), artefact de CI | OSV existant | pub + Maven | quasi nul | **oui**, avec la portée exacte indiquée dans le SBOM |
| D. Greffon CycloneDX Gradle (OWASP, Apache-2.0) | nouveau greffon de build | SBOM Gradle avec portées et licences | nouvelle dépendance de build à épingler et suivre | non pour l'instant (accord requis) |
| E. Trivy (Aqua Security, Apache-2.0) ou Syft/Grype (Anchore, Apache-2.0), en conteneur | nouvelles images | second avis (autres bases), SBOM | une image de plus à épingler et mettre à jour | non : redondant avec OSV à ce stade |
| F. OWASP Dependency-Check | nouvel outil | Maven via NVD | lourd, lent, clé d'API NVD recommandée | non |
| G. Alertes Dependabot de GitHub | service GitHub, gratuit | pub et Gradle (fichiers de build) | alertes à trier ; envoie la liste des dépendances à GitHub, qui héberge déjà le code | possible, accord requis |

Tous ces outils sont gratuits ; aucun service payant n'est nécessaire.

### Non couverts par toutes ces options
- `libsqlite3.so` (SQLite 3.54.1) et `libflutter.so` (moteur Flutter) : veille manuelle sur les notes de version et avis de sécurité de SQLite et de Flutter, versions consignées à chaque jalon.
- JDK et SDK Android de la machine de build.

### Politique proposée pour les alertes de build
Les 95 alertes portent sur des outils exécutés à la compilation, pas sur l'application livrée. Proposition :
- les rapporter (option B) sans bloquer ;
- les réduire en suivant les mises à jour de Flutter et AGP ;
- ne jamais les ignorer sans exception documentée (identifiant, motif, date d'expiration).

### Protection de la branche `main`
Mesuré le 6 décembre 2026 : l'API GitHub refuse la protection de branche et les rulesets sur ce dépôt privé (HTTP 403 : « Upgrade to GitHub Pro or make this repository public »). Options :
1. GitHub Pro, payant : exiger les vérifications « mobile » réussies et une PR avant fusion. Accord requis.
2. Rendre le dépôt public : non recommandé (données de conception privées).
3. Sans coût : discipline actuelle (fusion uniquement par PR après CI verte et accord explicite) et vérification avant fusion de l'état des checks (`gh pr checks`). Un hook local ne protège pas côté serveur.


## Mise en œuvre du 6 décembre 2026 (ADR-071)
- `tool/security_scan.sh` :
  1. Gitleaks ;
  2. composants distribués, bloquant (71 paquets Dart et 49 composants Gradle) ;
  3. compilation : rapport, et blocage des alertes critiques sans exception (depuis ADR-087, sur les composants réellement résolus : 11 alertes, 8 avis, aucun critique, aucune exception au 15 décembre 2026) ;
  4. deux SBOM CycloneDX (120 composants distribués, 652 de compilation).
  Sorties dans `mobile/build/security/`, publiées par la CI (`security-reports`, 30 jours).
- Analyse des alertes : `security/BUILD_VULNERABILITIES.md`.
- Procédure de mise à jour (complément) : après toute mise à jour de Flutter ou d'AGP, régénérer `android/app/gradle.lockfile`, relancer le scan, revoir les exceptions. Une exception ne se prolonge qu'avec une nouvelle analyse datée.
- Protection de `main` : GitHub gratuit conservé (décision du 6 décembre). Règles : branches dédiées, PR obligatoire, CI réussie sur le dernier commit, validation humaine avant fusion, aucun force push sur `main`, dépôt privé.

## Procédure de réévaluation des exceptions de sécurité (6 décembre 2026)
Une exception n'est **pas** une résolution : elle accepte un risque analysé, pour une durée limitée. Fichier : `mobile/tool/security/build-vuln-exceptions.json`.

**Contenu obligatoire**, vérifié par `tool/security/supply_chain.dart`. Une exception incomplète, expirée ou couvrant d'autres versions fait échouer la CI.
- avis (`id`) et versions exactes des paquets (`packages`, `nom@version`) ;
- périmètre (`scope`) ;
- `justification`, analyse d'exploitabilité (`exploitability`), mesures compensatoires (`compensating_measures`) ;
- correction attendue (`fix`) ;
- date de réévaluation (`reevaluate_by`, au plus un mois).

**Déclencheurs** :
- chaque mois (avec la mise à jour des scanners) ;
- toute mise à jour de Flutter, AGP, Kotlin, Gradle ou d'un greffon Android ;
- l'introduction de tests instrumentés, de Jetifier, d'un cache de build distant ou d'un nouveau mode de signature ;
- un nouvel avis ou une hausse de gravité sur un composant couvert.

**Étapes** :
1. Relancer `tool/security_scan.sh` et lire `build/security/build-vulnerabilities.md`.
2. Pour chaque exception, vérifier qu'une correction est disponible. Si oui, appliquer la mise à jour (AGP, Flutter), régénérer `android/app/gradle.lockfile` et retirer l'exception.
3. Sinon, refaire l'analyse : exposition (le composant est-il exécuté ?), exploitabilité, mesures compensatoires toujours en place.
4. Retirer les exceptions devenues sans objet (signalées par le rapport).
5. Mettre à jour `security/BUILD_VULNERABILITIES.md` (date, constats).
6. Une nouvelle date de réévaluation n'est fixée qu'après cette analyse, **jamais par prolongation automatique**. Elle est soumise à la validation du propriétaire dans une PR.

Les contrôles et la génération des SBOM restent actifs à chaque CI.


### Definition of Done — évaluation V0.1 lot 3 (6 décembre 2026)
| Critère DoD | État | Preuve |
|---|---|---|
| Critères d'acceptation | AC-023-01 à AC-031-01 satisfaits par tests automatisés | ACCEPTANCE_CRITERIA, section lot 3 |
| Architecture | Respectée : module Wallet sans réimplémentation du registre ; dépendances entre modules par le domaine ; câblage dans `app` | test des règles de dépendance |
| Tests exécutés | 354 réussis, 1 ignoré (captures à la demande) : unitaires, SQL, intégration, propriétés, contrats, interface | `tool/check.sh` |
| Invariants financiers | INV-001, 004, 005, 006, 009, 010, 025, 026, 029, 031, 033, 034, 040 vérifiés | tests et scénarios WALLET |
| Gestion des erreurs | Codes stables, messages français sans valeur, rollback complet testé par interruption | tests wallets |
| Analyse statique | 0 problème | `flutter analyze --fatal-infos` |
| Vulnérabilités | Distribuées : aucune connue (71 Dart, 49 Gradle). Compilation : 3 avis critiques sous exception documentée jusqu'au 6 janvier 2027 | `tool/security_scan.sh` |
| Secrets absents | Oui (20 commits) | Gitleaks et scan maison |
| Documentation | À jour | ADR-072 à 075, ACCOUNTING_SCHEMA v3, PROGRESS, matrice |
| Migrations | v2 → v3 testée avec données, interruption, schéma identique à une base neuve | `schema_migration_test.dart` |
| Régression | Suite complète verte | `tool/check.sh` |
| Android | APK debug et release compilés ; release sans permission réseau, `allowBackup=false`, composants exportés inchangés | `aapt2` |
| Vérification sur téléphone | **À faire par le propriétaire** (protocole fourni) | MANUAL_TESTS_V0.1_LOT3 |
| CI distante | Non exécutée : push non encore autorisé pour ce lot | — |
| Validation humaine | En attente | — |


## Précision du 6 décembre 2026 : « 5 critiques » et « 3 critiques »
Les deux chiffres portent sur les mêmes données :
- **3 avis critiques distincts** (GHSA-574f, GHSA-9pwp, GHSA-c4c3), ce que couvrent les 3 exceptions ;
- **5 occurrences critiques**, une occurrence étant un avis sur une version de paquet : GHSA-574f sur bcprov 1.79 ; GHSA-9pwp sur bcprov 1.79 et 1.80.2 ; GHSA-c4c3 sur netty-handler 4.1.93 et 4.1.110.
Le résumé du scan affiche désormais « 5 occurrences critiques (3 avis critiques) ». Les dates d'expiration restent fixées au 6 janvier 2027, **sans aucun renouvellement automatique**.

## Personal Operational Release : DevSecOps
- Les tests de la suite complète seront exécutés contre la build chiffrée (sqlite3mc) dès le lot 5.
- Signature release (US-145) : clé hors dépôt, sauvegardée ; `apksigner verify` en recette.
- Recette POR (US-147) : protocole manuel complet, exercice de restauration, revue de REAL_DATA_READINESS.

### Definition of Done — lot 3 : mise à jour du 6 décembre 2026
- Vérification sur téléphone : **réussie, confirmée par l'utilisateur** (tests manuels).
- CI distante : verte sur 0d8771d (PR #3) ; CI de `main` après fusion : voir PROGRESS.
- Validation humaine : obtenue ; fusion autorisée et réalisée.

### Mise à jour sqlite3 3.9.2 → 3.9.3 (6 décembre 2026, commit distinct)
- Disponibilité officielle vérifiée sur pub.dev : publication le 6 décembre 2026 à 14 h 13 UTC ; SHA-256 de l'archive (8efa54b1…) identique à celui annoncé par pub.dev et à celui de `pubspec.lock`.
- Notes de version :
  - *control flow guards* appliqués aux bibliothèques précompilées de toutes les cibles (Android et Linux l'avaient déjà) ;
  - fonctions inutilisées retirées des binaires (surface réduite) ;
  - SQLCipher 4.21.0 ;
  - corrections (abonnements à la fermeture, décodeur `jsonb`).
- Justification : durcissement et corrections, sans changement d'API.
- Mise à jour limitée à `sqlite3` (`flutter pub upgrade sqlite3`) : une seule dépendance modifiée.
- Non-régression : `tool/check.sh --no-apk`, 361 tests réussis, analyse propre.


### Definition of Done — évaluation V0.1 lot 4 (6 décembre 2026)
| Critère DoD | État | Preuve |
|---|---|---|
| Critères d'acceptation | AC-032-01 à AC-040-01 satisfaits par tests ; AC-041-01 automatique ; manuel en attente | ACCEPTANCE_CRITERIA, section lot 4 |
| Architecture | Respectée : opérations sans import non-domaine d'un autre module (OwnerSession, WalletLookup, DataRevision) ; registre et Wallet réutilisés | test des règles de dépendance, qui a bloqué puis validé |
| Tests exécutés | 401 réussis, 2 ignorés (captures) : unitaires, SQL, intégration, propriétés, contrats (TXN-001 à 004), interface | `tool/check.sh` |
| Invariants | INV-001, 004, 009, 010, 022, 026, 031, 034, 042 vérifiés | tests |
| Gestion des erreurs | Codes stables, messages français ; correction atomique testée par interruption | tests |
| Analyse statique | 0 problème | `flutter analyze --fatal-infos` |
| Vulnérabilités | Distribuées : aucune connue (71 Dart, 49 Gradle). Compilation : 5 occurrences (3 avis) sous exception jusqu'au 6 janvier 2027 | `tool/security_scan.sh` |
| Secrets absents | Oui (31 commits) | Gitleaks |
| Documentation | À jour | ADR-077 à 079, schéma v4, protocole, plan du lot 5 |
| Migrations | v3 → v4 avec données, interruption, dates civiles MIGRATION ; chaîne v1 → v4 | `schema_migration_test.dart` |
| Android | APK debug et release ; release sans permission réseau ; 2 composants exportés (lanceur et récepteur AndroidX protégé par DUMP) | `aapt2` |
| Vérification sur téléphone | **À faire par le propriétaire** | MANUAL_TESTS_V0.1_LOT4 |
| CI distante | Non exécutée : push non autorisé | — |
| Validation humaine | En attente | — |


## Definition of Done révisée (6 décembre 2026, ADR-080)
**Niveau 1 — Validation technique du lot** (obligatoire, bloquante pour la fusion) :
- critères d'acceptation couverts par des tests automatisés exécutés ;
- architecture respectée (test des règles de dépendance) ;
- invariants financiers ;
- analyse statique sans problème ;
- migrations testées avec données ;
- scans de sécurité verts (exceptions valides et non expirées) ;
- CI verte sur le dernier commit ;
- documentation et ADR à jour ;
- autorisation explicite de fusion.
Les vérifications matérielles indispensables à la sécurité sont faites pendant le lot quand la technique l'exige.

**Niveau 2 — Validation manuelle de la version** (une fois par version, par exemple en fin de V0.1) : recette consolidée sur téléphone réel, exécutée et confirmée par le propriétaire. Un test manuel n'est jamais déclaré réussi sans exécution réelle.

**Niveau 3 — Autorisation de mise en service réelle** : tous les critères de REAL_DATA_READINESS satisfaits et signés (POR).

Application au lot 4 :
- niveau 1 : tests, migrations et scans verts en local ; CI de la PR en cours ;
- niveau 2 : reporté à la recette V0.1 (`MANUAL_TESTS_V0.1.md`) ;
- niveau 3 : sans objet.

## V0.1, lot 5 (6 décembre 2026)
- Deux variantes Android : `dev` et `prod`. `tool/check.sh` compile `--flavor dev` ; le verrou Gradle couvre `devReleaseRuntimeClasspath` et `prodReleaseRuntimeClasspath` (identiques), tous deux vérifiés par `tool/security_scan.sh`.
- Le démon Gradle est arrêté à la fin de `check.sh` et de `security_scan.sh` (aucun processus résiduel).
- Contrôle de l'APK release prod à chaque jalon : `aapt2 dump badging app-prod-release.apk` (permissions attendues, toutes normales ou internes : `USE_BIOMETRIC` et `USE_FINGERPRINT` ajoutées par androidx.biometric, `…DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` interne à androidx ; **aucune permission réseau** — vérifié le 6 décembre 2026 sur `app-prod-release.apk`, 63,3 Mo) ; `dataExtractionRules` et `allowBackup=false` dans le manifeste fusionné.
- Nouvelles dépendances distribuées : `flutter_secure_storage` 11.2.0, `local_auth` 3.0.2 (versions figées) et leurs composants Android (androidx.biometric, Tink…), analysés par OSV dans le périmètre bloquant.

## Livraison en production (15 décembre 2026)
- La Definition of Done d'une version livrée sur le téléphone de production ajoute les points suivants (`RELEASE_PROCEDURE.md` §1) :
  - test de migration depuis le schéma installé ;
  - tag Git sur le commit compilé ;
  - vérification de l'empreinte de signature ;
  - sauvegarde préalable par le propriétaire ;
  - installation sans désinstallation.
- Reproductibilité : l'APK 0.2.1+2 recompilé dans le même dossier est identique octet pour octet. Le chemin de compilation est inscrit dans `libapp.so` : il faut compiler depuis le même dossier pour comparer les sha256.
- CI : les échecs de téléchargement Gradle (erreur 429) sont relancés, jamais ignorés. Une CI n'est considérée verte qu'après une exécution complète réussie.
