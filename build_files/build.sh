#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
for s in 00-base 10-vscode 20-proton-pass 99-cleanup; do
  echo "::: $s"
  bash "./$s.sh"
done
