#!/usr/bin/env bash
# Vérification locale complète (US-003, US-125, DoD).
# Usage : tool/check.sh [--no-apk]
# S'arrête au premier échec; code de sortie non nul en cas d'échec.
set -euo pipefail
cd "$(dirname "$0")/.."

step() { printf '\n=== %s\n' "$1"; }

step "Versions"
flutter --version --suppress-analytics | grep -E '^(Flutter|Tools)'

step "Secrets"
tool/scan_secrets.sh --self-test
tool/scan_secrets.sh

step "Format"
dart format --output=none --set-exit-if-changed lib test

step "Analyse statique (avertissements et infos bloquants)"
flutter analyze --suppress-analytics --fatal-infos --fatal-warnings

step "Tests"
flutter test --suppress-analytics --reporter=expanded

if [[ "${1:-}" != "--no-apk" ]]; then
  step "APK debug (variante dev)"
  flutter build apk --debug --flavor dev --suppress-analytics
  # Aucun démon Gradle laissé en mémoire après la vérification.
  (cd android && ./gradlew --stop -q) || true
fi

printf '\nToutes les vérifications ont réussi.\n'
