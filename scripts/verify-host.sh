#!/usr/bin/env bash
# Check an image the way a host does (containers/image policy, not cosign). Usage: verify-host.sh <repo@sha256:digest>
# Copies the image onto itself: the policy is enforced on the source and no layers are transferred.
. "$(dirname "$0")/lib.sh"
ref=${1:?image ref with digest}
repo=${ref%@*}
repo=${repo,,}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# Same policy as build_files/00-base.sh writes on the host, rejecting everything else.
cat > "$tmp/policy.json" <<EOF
{"default": [{"type": "reject"}],
 "transports": {"docker": {"$repo": [
   {"type": "sigstoreSigned", "keyPath": "$ROOT/keys/cosign.pub", "signedIdentity": {"type": "matchRepository"}}]}}}
EOF
mkdir "$tmp/registries.d"
printf 'docker:\n  %s:\n    use-sigstore-attachments: true\n' "$repo" > "$tmp/registries.d/host.yaml"

skopeo --policy "$tmp/policy.json" --registries.d "$tmp/registries.d" \
  copy --preserve-digests --remove-signatures "docker://${repo}@${ref#*@}" "docker://${repo}@${ref#*@}"
