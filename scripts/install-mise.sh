#!/usr/bin/env bash
# Install a pinned, checksum-verified mise binary (used by CI on a plain Fedora image).
set -euo pipefail
# renovate: datasource=github-releases depName=jdx/mise
MISE_VERSION=v2026.11.12
MISE_SHA256=4b029e19afc575875a4962dfe5d5e31cc93ab0317242768d0234adec219d3e14 # mise-${MISE_VERSION}-linux-x64.tar.gz

tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
curl --proto '=https' --tlsv1.2 -fsSL --retry 3 \
  "https://github.com/jdx/mise/releases/download/${MISE_VERSION}/mise-${MISE_VERSION}-linux-x64.tar.gz" -o "$tmp/mise.tgz"
echo "${MISE_SHA256}  $tmp/mise.tgz" | sha256sum --check --strict -
tar -xzf "$tmp/mise.tgz" -C "$tmp"
install -m 0755 "$tmp/mise/bin/mise" /usr/local/bin/mise
mise --version
