# syntax=docker/dockerfile:1@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183
# Base image is pinned by digest and bumped by Renovate. Its signature is
# verified in CI (scripts/verify-base.sh) before every build.
FROM ghcr.io/wayblueorg/hyprland:latest@sha256:c5ee5261612a4f1d8b24f04fe1101f6933ca37ee9a9a7ae779ff3396b4e55d3f

ARG IMAGE_VERSION=0.0.0-dev
ARG IMAGE_REPO=ghcr.io/biggold1310/operating-systems
ARG VCS_REF=unknown

# renovate: datasource=github-tags depName=microsoft/vscode
ARG VSCODE_VERSION=1.147.0
# renovate: datasource=custom.proton-pass depName=proton-pass
ARG PROTON_PASS_VERSION=1.44.0
ARG PROTON_PASS_SHA512=3e65dc781931a35520e3cf6e73499e3e2f21b295d4c9c89559005f7952a857890099bfa4f822058dba6cedcbefb437b10e354a81693de35845def8a4cb2f6070

LABEL org.opencontainers.image.title="operating-systems" \
      org.opencontainers.image.version="${IMAGE_VERSION}" \
      org.opencontainers.image.revision="${VCS_REF}" \
      org.opencontainers.image.source="https://github.com/BigGold1310/operating-systems" \
      containers.bootc="1" \
      ostree.bootable="1"

COPY keys/cosign.pub /etc/pki/containers/biggold1310.pub
COPY keys/microsoft.asc /tmp/microsoft.asc
COPY build_files/ /tmp/build_files/

RUN IMAGE_VERSION="${IMAGE_VERSION}" IMAGE_REPO="${IMAGE_REPO}" \
    VSCODE_VERSION="${VSCODE_VERSION}" \
    PROTON_PASS_VERSION="${PROTON_PASS_VERSION}" PROTON_PASS_SHA512="${PROTON_PASS_SHA512}" \
    bash /tmp/build_files/build.sh && \
    bootc container lint
