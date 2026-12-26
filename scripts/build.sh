#!/usr/bin/env bash
# Build with buildah (rootless). Usage: build.sh <version>
. "$(dirname "$0")/lib.sh"
version=${1:?version}
buildah build \
  --layers=false \
  --build-arg "IMAGE_VERSION=${version}" \
  --build-arg "IMAGE_REPO=${IMAGE_REPO}" \
  --build-arg "VCS_REF=${GITHUB_SHA:-$(git -C "$ROOT" rev-parse HEAD 2>/dev/null || echo unknown)}" \
  --tag "${IMAGE_REPO}:${version}" \
  --file "$ROOT/Containerfile" "$ROOT"
