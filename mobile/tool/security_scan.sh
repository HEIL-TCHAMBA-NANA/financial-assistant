#!/usr/bin/env bash
# Scans de sécurité (US-126, US-127, ADR-061, ADR-071), dans des conteneurs
# Docker éphémères : rien n'est installé sur la machine.
#  1. Gitleaks : secrets dans tout l'historique Git.
#  2. Composants DISTRIBUÉS (APK) — bloquant pour toute vulnérabilité :
#     paquets Dart hors dépendances de développement et dépendances Gradle
#     verrouillées de devReleaseRuntimeClasspath et prodReleaseRuntimeClasspath
#     (android/app/gradle.lockfile).
#  3. Environnement de COMPILATION (ADR-087) — bloquant pour une vulnérabilité
#     critique (CVSS >= 9.0) sans exception valide
#     (tool/security/build-vuln-exceptions.json), sur l'outillage Dart et les
#     composants Gradle résolus par une compilation réelle ; rapport complet
#     de tout ce que Gradle peut résoudre, pour information.
#  4. SBOM CycloneDX 1.6 des deux périmètres.
# OSV-Scanner envoie à api.osv.dev les seuls noms et versions des paquets.
# Sorties : mobile/build/security/. Images épinglées par digest
# (gitleaks v8.30.1, osv-scanner v2.7.1). Fail closed à chaque étape.
set -euo pipefail

ROOT="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
MOBILE="$ROOT/mobile"
OUT="$MOBILE/build/security"
GITLEAKS='zricethezav/gitleaks@sha256:c00b6bd0aeb3071cbcb79009cb16a60dd9e0a7c60e2be9ab65d25e6bc8abbb7f'
OSV='ghcr.io/google/osv-scanner@sha256:a70ffffc2bfd33482953e5d6b64c6fcdb30239717a07b0f0d3ab2859ce3e4cde'
METADATA="$MOBILE/android/gradle/verification-metadata.xml"

osv() { docker run --rm --network host -v "$ROOT":/repo:ro "$OSV" "$@"; }

# Échec réseau ou d'extraction : OSV peut conclure à tort « 0 vulnérabilité ».
check_osv_errors() {
  if grep -q 'Error during extraction' "$1"; then
    echo "Échec : OSV-Scanner n'a pas pu analyser ou interroger la base."
    cat "$1"; exit 1
  fi
}

rm -rf "$OUT" && mkdir -p "$OUT"

echo "=== 1. Gitleaks (historique Git)"
docker run --rm -v "$ROOT":/repo:ro "$GITLEAKS" \
  git /repo --no-banner --redact --no-color

echo "=== 2. Composants distribués (bloquant)"
(cd "$MOBILE" && dart pub deps --no-dev --style=list > "$OUT/deps-no-dev.txt")
(cd "$MOBILE" && dart run tool/security/supply_chain.dart distributed-lock \
  pubspec.lock "$OUT/deps-no-dev.txt" "$OUT/dart-distributed/pubspec.lock")
# Le verrou doit correspondre à la résolution actuelle (sinon Gradle échoue).
for conf in prodReleaseRuntimeClasspath devReleaseRuntimeClasspath; do
  (cd "$MOBILE/android" && ./gradlew -q :app:dependencies \
    --configuration "$conf" > /dev/null)
done
DIST=(-L /repo/mobile/build/security/dart-distributed/pubspec.lock
      -L /repo/mobile/android/app/gradle.lockfile)
osv scan source "${DIST[@]}" > "$OUT/osv-distributed.txt" 2>&1 || {
  cat "$OUT/osv-distributed.txt"
  echo "Échec : vulnérabilité ou erreur sur un composant distribué."; exit 1; }
check_osv_errors "$OUT/osv-distributed.txt"
grep -v '^Starting\|^End status' "$OUT/osv-distributed.txt"
grep -q '^No issues found' "$OUT/osv-distributed.txt" || {
  echo "Échec : résultat OSV inattendu."; exit 1; }

echo "=== 3. Environnement de compilation (rapport ; critique bloquant)"
if [ -e "$METADATA" ]; then
  echo "Échec : $METADATA existe déjà (non versionné par décision, ADR-071)."
  exit 1
fi
trap 'rm -f "$METADATA"; (cd "$MOBILE/android" && ./gradlew --stop -q) || true' EXIT
# Périmètre bloquant (ADR-087) : composants résolus par une compilation
# réelle, mesurés à chaque passage. Avant la génération des métadonnées,
# dont la présence activerait la vérification pendant la compilation.
mkdir -p "$OUT/build-used"
USED="$OUT/build-used/gradle.lockfile"
(cd "$MOBILE/android" && FA_RESOLVED_OUT="$USED.raw" ./gradlew -q \
  -I ../tool/security/record-resolved.init.gradle.kts \
  buildEnvironment :app:assembleDevDebug :app:assembleProdRelease > /dev/null)
sort -u "$USED.raw" > "$USED"
# Relevé vide ou partiel : échec, jamais « 0 vulnérabilité ».
if [ "$(wc -l < "$USED")" -lt 200 ] ||
   ! grep -q '^com.android.tools.build:gradle:' "$USED"; then
  echo "Échec : relevé des composants de compilation incomplet."; exit 1
fi
(cd "$MOBILE/android" && ./gradlew -q --write-verification-metadata sha256 \
  buildEnvironment :app:dependencies > /dev/null)
BUILD=(-L /repo/mobile/pubspec.lock
       -L /repo/mobile/android/gradle/verification-metadata.xml)
USED_SCAN=(-L /repo/mobile/pubspec.lock
           -L /repo/mobile/build/security/build-used/gradle.lockfile)

# $1 : nom du rapport ; suite : arguments OSV.
osv_json() {
  local name="$1" status=0; shift
  osv scan source --format json "$@" > "$OUT/$name.json" \
    2> "$OUT/$name.log" || status=$?
  # 0 : aucune vulnérabilité ; 1 : vulnérabilités trouvées ; autre : erreur.
  if [ "$status" -gt 1 ]; then
    cat "$OUT/$name.log"; echo "Échec : OSV-Scanner (code $status)."; exit 1
  fi
  check_osv_errors "$OUT/$name.log"
}
osv_json osv-build "${USED_SCAN[@]}"
osv_json osv-build-full "${BUILD[@]}"
echo "--- Utilisé par la compilation (bloquant)"
(cd "$MOBILE" && dart run tool/security/supply_chain.dart build-policy \
  "$OUT/osv-build.json" tool/security/build-vuln-exceptions.json \
  "$OUT/build-vulnerabilities.md")
echo "--- Tout ce que Gradle peut résoudre (information, non bloquant)"
(cd "$MOBILE" && dart run tool/security/supply_chain.dart build-policy \
  "$OUT/osv-build-full.json" tool/security/build-vuln-exceptions.json \
  "$OUT/build-vulnerabilities-full.md") || true
[ -s "$OUT/build-vulnerabilities-full.md" ] || {
  echo "Échec : rapport complet absent."; exit 1; }

echo "=== 4. SBOM CycloneDX 1.6"
osv scan source --all-packages --format cyclonedx-1-6 "${DIST[@]}" \
  > "$OUT/sbom-distributed.cdx.json" 2> "$OUT/sbom.log" || true
osv scan source --all-packages --format cyclonedx-1-6 "${BUILD[@]}" \
  > "$OUT/sbom-build.cdx.json" 2>> "$OUT/sbom.log" || true
check_osv_errors "$OUT/sbom.log"
for f in sbom-distributed sbom-build; do
  grep -q '"bomFormat": *"CycloneDX"' "$OUT/$f.cdx.json" || {
    echo "Échec : SBOM $f invalide."; exit 1; }
done
echo "SBOM : $(grep -o '"purl"' "$OUT/sbom-distributed.cdx.json" | wc -l) composants distribués," \
  "$(grep -o '"purl"' "$OUT/sbom-build.cdx.json" | wc -l) composants de compilation."
echo "Scans de sécurité : OK (rapports dans mobile/build/security/)"
