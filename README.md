# operating-systems

Personal image layered on [wayblue hyprland](https://github.com/wayblueorg/wayblue) (Fedora Atomic), adding
VS Code and Proton Pass. Built and signed in GitHub Actions, kept current by Renovate.

Image: `ghcr.io/biggold1310/operating-systems`

## Versions

`<fedora>.<YYYYMMDD>.<n>`, e.g. `44.20261122.0` (same scheme as wayblue; `n` is a per-day counter).
Aliases on `main`: `latest` and the Fedora major (`44`). PR/branch builds are tagged
`44.20261122.0-pr<PR_NUMBER>.<RUN_NUMBER>` and never get `latest`. The version is visible in
`rpm-ostree status` and `/etc/os-release`.

## Install

```sh
# first hop is unverified (the trust policy and key ship inside the image)
rpm-ostree rebase ostree-unverified-registry:ghcr.io/biggold1310/operating-systems:latest
systemctl reboot
rpm-ostree rebase ostree-image-signed:docker://ghcr.io/biggold1310/operating-systems:latest
systemctl reboot
```

## Pipeline

- Renovate (run from a separate repo, configured by `renovate.json`) bumps the base digest, tool images and the app pins.
  Base-digest MRs automerge when the pipeline is green; app bumps (with recomputed checksums via
  `scripts/update-pins.sh`) need a human review of the hashes.
- Merge to `main` → verify base signature → build (buildah, rootless) → scan → sign → release aliases.
- Signing is dual: a cosign key (enforced on the host by `policy.json`) and keyless GitHub OIDC (audit via Rekor).
  The key signature is written in both the legacy format (read by the host) and the cosign bundle format;
  `scripts/verify-host.sh` fails the release if the host policy would reject the image.

Verify manually:

```sh
cosign verify --key keys/cosign.pub ghcr.io/biggold1310/operating-systems:latest
cosign verify --certificate-oidc-issuer https://token.actions.githubusercontent.com \
  --certificate-identity "https://github.com/BigGold1310/operating-systems/.github/workflows/build.yml@refs/heads/main" \
  ghcr.io/biggold1310/operating-systems:latest
```

## Setup (one-time)

1. `mise install`, then `export COSIGN_PASSWORD=…; task keys:generate`; commit `keys/cosign.pub`.
2. Repository secrets (Settings → Secrets and variables → Actions): `COSIGN_PRIVATE_KEY_B64` (output of `base64 -w0 cosign.key`), `COSIGN_PASSWORD`.
   Then delete `cosign.key` locally (keep an offline backup).
3. Packages: make the ghcr.io package public so `rpm-ostree` can pull without credentials, and prune old `-pr` versions periodically.

## Trust notes

| Component | Source | Integrity |
|-----------|--------|-----------|
| Base | wayblue (ghcr.io) | digest-pinned, cosign key verified in CI |
| VS Code | Microsoft yum repo | RPM GPG, key fingerprint pinned in `10-vscode.sh`, version pinned |
| Proton Pass | proton.me RPM | **unsigned upstream**: sha512 pinned, reviewed in PR |

Cocogitto is used only for conventional-commit linting (`cog check`); versioning is date-based.
