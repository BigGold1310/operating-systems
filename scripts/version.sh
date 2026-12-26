#!/usr/bin/env bash
# Print the image version: <fedora>.<YYYYMMDD>.<n>
#   main/tag builds: n = next free per-day counter in the registry.
#   other builds:    <fedora>.<YYYYMMDD>.0-pr<PR_NUMBER>.<RUN_NUMBER> (or -<branch>.<RUN_NUMBER>).
. "$(dirname "$0")/lib.sh"
base_ver=$(skopeo inspect --no-tags --format '{{index .Labels "org.opencontainers.image.version"}}' "docker://$(base_ref)")
fedora=${base_ver%%.*}
[[ $fedora =~ ^[0-9]+$ ]] || { echo "cannot derive Fedora release from '$base_ver'" >&2; exit 1; }
day=$(date -u +%Y%m%d)
prefix="${fedora}.${day}"

if [ "${GITHUB_EVENT_NAME:-}" != "pull_request" ] && { [ "${GITHUB_REF:-refs/heads/main}" = "refs/heads/main" ] || [ -z "${GITHUB_RUN_NUMBER:-}" ]; }; then
  tags=$(skopeo list-tags "docker://${IMAGE_REPO}" 2>/dev/null | sed -nE "s/.*\"(${prefix}\.[0-9]+)\".*/\1/p" || true)
  n=0
  for t in $tags; do c=${t##*.}; [ "$c" -ge "$n" ] && n=$((c + 1)); done
  echo "${prefix}.${n}"
else
  pr=""
  [[ ${GITHUB_REF:-} =~ ^refs/pull/([0-9]+)/ ]] && pr="pr${BASH_REMATCH[1]}"
  id=${pr:-$(printf '%s' "${GITHUB_REF_NAME:-local}" | tr -c 'A-Za-z0-9\n' '-' | cut -c1-30)}
  echo "${prefix}.0-${id}.${GITHUB_RUN_NUMBER:-0}"
fi
