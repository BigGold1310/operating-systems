#!/usr/bin/env bash
# Proton Pass: the upstream RPM is unsigned, so integrity relies on the pinned sha512
# (reviewed in the Renovate PR) plus TLS.
. "$(dirname "$0")/lib.sh"
: "${PROTON_PASS_VERSION:?}" "${PROTON_PASS_SHA512:?}"

f=/tmp/proton-pass.rpm
download "https://proton.me/download/pass/linux/proton-pass-${PROTON_PASS_VERSION}-1.x86_64.rpm" "$f"
verify_sha sha512 "$PROTON_PASS_SHA512" "$f"
dnf5 install -y --setopt=localpkg_gpgcheck=0 "$f"
rm -f "$f"
rpm -q proton-pass
