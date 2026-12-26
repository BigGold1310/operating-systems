# shellcheck shell=bash
set -euo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
IMAGE_REPO="${IMAGE_REPO:-ghcr.io/${GITHUB_REPOSITORY:-BigGold1310/operating-systems}}"
IMAGE_REPO="${IMAGE_REPO,,}" # registries require lowercase
# FROM repo:tag@sha256:… -> repo@sha256:… (skopeo rejects tag+digest; the digest is what counts)
base_ref() { sed -nE 's/^FROM +(\S+).*/\1/p' "$ROOT/Containerfile" | head -n1 | sed -E 's/:[^:@\/]+@/@/'; }
