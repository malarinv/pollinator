#!/usr/bin/env bash
# Mirrors images from the Forgejo registry to GitHub Container Registry.
# Invoked by the mirror job in .github/workflows/forgejo-runner.yml.
set -euo pipefail

: "${MIRROR_IMAGES:?MIRROR_IMAGES is required}"
: "${FORGEJO_REGISTRY:?FORGEJO_REGISTRY is required}"
: "${FORGEJO_USER:?FORGEJO_USER is required}"
: "${FORGEJO_READ_TOKEN:?FORGEJO_READ_TOKEN is required}"
: "${GHCR_USER:?GHCR_USER is required}"
: "${GHCR_TOKEN:?GHCR_TOKEN is required}"

echo "$FORGEJO_READ_TOKEN" | crane auth login "$FORGEJO_REGISTRY" -u "$FORGEJO_USER" --password-stdin
echo "$GHCR_TOKEN" | crane auth login ghcr.io -u "$GHCR_USER" --password-stdin

for pair in ${MIRROR_IMAGES//,/ }; do
  src="${pair%%=*}"
  dst="${pair#*=}"
  if [ "$src" = "$pair" ] || [ -z "$dst" ]; then
    echo "::error::invalid mirror pair (want src=dst): $pair"
    exit 1
  fi
  crane copy "$src" "$dst"
done
