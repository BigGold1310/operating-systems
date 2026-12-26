#!/usr/bin/env bash
# VS Code from Microsoft's repo: GPG-checked, version-pinned, repo disabled afterwards.
. "$(dirname "$0")/lib.sh"
: "${VSCODE_VERSION:?}"

EXPECTED_FPR="BC528686B50D79E339D3721CEB3E94ADBE1229CF"
actual=$(GNUPGHOME=$(mktemp -d) gpg --show-keys --with-colons /tmp/microsoft.asc | awk -F: '/^fpr/{print $10; exit}')
[ "$actual" = "$EXPECTED_FPR" ] || { echo "Microsoft key fingerprint mismatch: $actual" >&2; exit 1; }
rpm --import /tmp/microsoft.asc

cat > /etc/yum.repos.d/vscode.repo <<'EOF'
[code]
name=Visual Studio Code
baseurl=https://packages.microsoft.com/yumrepos/vscode
enabled=1
gpgcheck=1
repo_gpgcheck=0
gpgkey=file:///tmp/microsoft.asc
EOF
dnf5 install -y "code-${VSCODE_VERSION}"
rm -f /etc/yum.repos.d/vscode.repo
rpm -q code
