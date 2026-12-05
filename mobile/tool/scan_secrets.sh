#!/usr/bin/env bash
# Détection minimale de secrets et de fichiers sensibles (US-004, US-127).
# Défense complémentaire en attendant un outil dédié (Gitleaks candidat,
# DEVSECOPS) : ne prouve pas l'absence de secret.
#
# Usage : tool/scan_secrets.sh [--self-test]
set -euo pipefail

ROOT="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"

# Contenus interdits (expressions étendues).
PATTERNS=(
  '-----BEGIN [A-Z ]*PRIVATE KEY-----'
  'AKIA[0-9A-Z]{16}'
  'gsk_[A-Za-z0-9]{20,}'
  'AIza[0-9A-Za-z_-]{35}'
  'gh[pousr]_[A-Za-z0-9]{36}'
  'sk-[A-Za-z0-9_-]{20,}'
  '(api[_-]?key|secret|password|passwd|token)["'"'"']?[[:space:]]*[:=][[:space:]]*["'"'"'][^"'"'"']{12,}["'"'"']'
)

# Noms de fichiers interdits dans le dépôt.
FORBIDDEN_FILES='(^|/)(\.env(\..*)?|key\.properties|[^/]*\.(jks|keystore|p12|pem|db|sqlite3?))$'

# $1 : répertoire; $2... : fichiers relatifs à analyser.
scan() {
  local dir="$1"; shift
  local found=0 file pattern
  for file in "$@"; do
    if [[ "$file" =~ $FORBIDDEN_FILES ]]; then
      echo "FICHIER INTERDIT : $file"; found=1
    fi
    [[ -f "$dir/$file" ]] || continue
    grep -Iq . "$dir/$file" 2>/dev/null || continue   # binaire ou vide
    for pattern in "${PATTERNS[@]}"; do
      # Seuls le fichier et la ligne sont affichés, jamais la valeur.
      if grep -nIE -- "$pattern" "$dir/$file" | cut -d: -f1 \
          | sed "s|^|SECRET POTENTIEL : $file:|" | grep .; then
        found=1
      fi
    done
  done
  return "$found"
}

if [[ "${1:-}" == "--self-test" ]]; then
  tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
  # Faux secrets construits à l'exécution, jamais écrits dans le dépôt.
  printf 'GROQ=%s%s\n' 'gsk_' 'FAKEFAKEFAKEFAKEFAKEFAKE1234' > "$tmp/leak.txt"
  printf 'x\n' > "$tmp/clean.txt"
  : > "$tmp/release.jks"
  if scan "$tmp" leak.txt >/dev/null; then echo "auto-test : clé non détectée"; exit 1; fi
  if scan "$tmp" release.jks >/dev/null; then echo "auto-test : keystore non détecté"; exit 1; fi
  if ! scan "$tmp" clean.txt >/dev/null; then echo "auto-test : faux positif"; exit 1; fi
  echo "auto-test du détecteur : OK"
  exit 0
fi

# Fichiers suivis et nouveaux fichiers non ignorés.
mapfile -t FILES < <(git -C "$ROOT" ls-files --cached --others --exclude-standard)
if scan "$ROOT" "${FILES[@]}"; then
  echo "Aucun secret détecté (${#FILES[@]} fichiers)."
else
  echo "Échec : secret ou fichier sensible détecté."; exit 1
fi
