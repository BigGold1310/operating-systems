#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
dnf5 clean all
rm -rf /tmp/* /run/* /var/log/* /var/tmp/* /var/cache/* /var/lib/dnf/repos 2>/dev/null || true
