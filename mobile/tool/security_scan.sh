#!/usr/bin/env bash
# Scans de sécurité dédiés (US-126, US-127), exécutés dans des conteneurs
# Docker éphémères : rien n'est installé sur la machine.
#  - Gitleaks : secrets dans tout l'historique Git.
#  - OSV-Scanner : vulnérabilités connues des paquets de pubspec.lock.
#    Envoie à api.osv.dev les seuls noms et versions des paquets.
# Images épinglées par digest (gitleaks v8.30.1, osv-scanner v2.7.1).
set -euo pipefail

ROOT="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
GITLEAKS='zricethezav/gitleaks@sha256:c00b6bd0aeb3071cbcb79009cb16a60dd9e0a7c60e2be9ab65d25e6bc8abbb7f'
OSV='ghcr.io/google/osv-scanner@sha256:a70ffffc2bfd33482953e5d6b64c6fcdb30239717a07b0f0d3ab2859ce3e4cde'

echo "=== Gitleaks (historique Git)"
docker run --rm -v "$ROOT":/repo:ro "$GITLEAKS" \
  git /repo --no-banner --redact --no-color

echo "=== OSV-Scanner (mobile/pubspec.lock)"
# Réseau de l'hôte : sans résolution DNS, l'outil conclut à tort
# « 0 vulnérabilité ». On exige donc la ligne de résultat explicite.
out="$(docker run --rm --network host -v "$ROOT":/repo:ro "$OSV" \
  scan source -L /repo/mobile/pubspec.lock 2>&1)" || { echo "$out"; exit 1; }
echo "$out" | grep -v '^Starting\|^End status'
if echo "$out" | grep -q 'Error during extraction'; then
  echo "Échec : OSV-Scanner n'a pas pu interroger la base."; exit 1
fi
echo "$out" | grep -q '^No issues found' || { echo "Échec : résultat OSV inattendu."; exit 1; }
echo "Scans de sécurité : OK"
