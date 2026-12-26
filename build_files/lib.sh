# shellcheck shell=bash
# Shared helpers for build scripts.
set -euo pipefail

verify_sha() { # <algo: sha256|sha512> <expected> <file>
  echo "$2  $3" | "${1}sum" --check --strict -
}

download() { # <url> <dest>
  curl --proto '=https' --tlsv1.2 --fail --silent --show-error --location --retry 3 --output "$2" "$1"
}
