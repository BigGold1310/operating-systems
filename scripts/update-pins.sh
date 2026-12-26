#!/usr/bin/env bash
# Recompute checksum pins in the Containerfile from the current *_VERSION args.
# Run locally or by Renovate (postUpgradeTasks). Review the resulting diff!
. "$(dirname "$0")/lib.sh"
cf="$ROOT/Containerfile"
arg() { sed -nE "s/^ARG $1=(.*)/\1/p" "$cf"; }
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT

pv=$(arg PROTON_PASS_VERSION)
curl --proto '=https' -fsSL "https://proton.me/download/pass/linux/proton-pass-${pv}-1.x86_64.rpm" -o "$tmp/p.rpm"
sed -i -E "s|^(ARG PROTON_PASS_SHA512=).*|\1$(sha512sum "$tmp/p.rpm" | cut -d' ' -f1)|" "$cf"

git -C "$ROOT" diff --stat -- Containerfile || true
