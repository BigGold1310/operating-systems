#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
dnf5 clean all
# Intentional: empties runtime and cache directories in the image build, never on a live host.
# shellcheck disable=SC2114
rm -rf /tmp/* /run/* /var/log/* /var/tmp/* /var/cache/* /var/lib/dnf/repos 2>/dev/null || true
