#!/usr/bin/env bash
# Sign (key + keyless) and verify an image by digest. Usage: sign.sh <repo@sha256:digest>
. "$(dirname "$0")/lib.sh"
ref=${1:?image ref with digest}
: "${COSIGN_PRIVATE_KEY_B64:?}" "${COSIGN_PASSWORD:?}"
COSIGN_PRIVATE_KEY=$(printf '%s' "$COSIGN_PRIVATE_KEY_B64" | base64 -d)
export COSIGN_PRIVATE_KEY
export COSIGN_YES=true

cosign sign --key env://COSIGN_PRIVATE_KEY "$ref"
cosign verify --key "$ROOT/keys/cosign.pub" "$ref" >/dev/null

# Keyless: uses the GitHub Actions OIDC token (needs `id-token: write`).
cosign sign "$ref"
cosign verify \
  --certificate-oidc-issuer "https://token.actions.githubusercontent.com" \
  --certificate-identity-regexp "^https://github\\.com/${GITHUB_REPOSITORY:-BigGold1310/operating-systems}/\\.github/workflows/build\\.yml@refs/(heads/main|tags/.*)$" \
  "$ref" >/dev/null
echo "signed and verified: $ref"
