#!/usr/bin/env bash
# Verify the pinned base image against wayblue's cosign public key.
. "$(dirname "$0")/lib.sh"
ref=$(base_ref)
echo "Verifying $ref"
cosign verify --key "$ROOT/keys/wayblue.pub" "$ref" >/dev/null
echo "OK"
