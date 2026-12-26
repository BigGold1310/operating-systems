#!/usr/bin/env bash
# Stamp the image version (<fedora>.<date>.<n>) into os-release and trust our registry.
. "$(dirname "$0")/lib.sh"
: "${IMAGE_VERSION:?}" "${IMAGE_REPO:?}"

# shellcheck disable=SC1091
. /usr/lib/os-release
case "$IMAGE_VERSION" in
  "${VERSION_ID}."*) ;;
  *) echo "IMAGE_VERSION '$IMAGE_VERSION' must start with Fedora release ${VERSION_ID}." >&2; exit 1 ;;
esac

sed -i -E "s/^VERSION=\"[^ \"]+/VERSION=\"${IMAGE_VERSION}/; s/^OSTREE_VERSION=.*/OSTREE_VERSION='${IMAGE_VERSION}'/" /usr/lib/os-release
grep -q '^IMAGE_VERSION=' /usr/lib/os-release || echo "IMAGE_VERSION=\"${IMAGE_VERSION}\"" >> /usr/lib/os-release

# Add a sigstoreSigned policy entry for our registry (key shipped in the image).
python3 - "$IMAGE_REPO" <<'PY'
import json, sys
repo = sys.argv[1]
p = "/etc/containers/policy.json"
d = json.load(open(p))
d["transports"]["docker"][repo] = [{
    "type": "sigstoreSigned",
    "keyPath": "/etc/pki/containers/biggold1310.pub",
    "signedIdentity": {"type": "matchRepository"},
}]
json.dump(d, open(p, "w"), indent=2)
PY
cat > /etc/containers/registries.d/biggold1310.yaml <<EOF
docker:
  ${IMAGE_REPO}:
    use-sigstore-attachments: true
EOF
