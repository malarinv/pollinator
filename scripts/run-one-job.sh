#!/usr/bin/env bash
# Starts one ephemeral Forgejo runner and executes exactly one job.
# Invoked by .github/workflows/forgejo-runner.yml.
set -euo pipefail

: "${FORGEJO_URL:?FORGEJO_URL is required}"
: "${UUID:?UUID is required}"
: "${TOKEN:?TOKEN is required}"
: "${LABELS_JSON:?LABELS_JSON is required}"
: "${CONFIG_B64:?CONFIG_B64 is required}"

TOKEN_FILE="${TOKEN_FILE:-/tmp/runner-token}"
CONFIG_FILE="${CONFIG_FILE:-/tmp/runner-config.yml}"
JOB_TIMEOUT="${JOB_TIMEOUT:-340m}"

printf '%s' "$TOKEN" > "$TOKEN_FILE"
printf '%s' "$CONFIG_B64" | base64 -d > "$CONFIG_FILE"
echo "::add-mask::${TOKEN}"

args=()
while IFS=$'\t' read -r name image host; do
  if [ "$host" = "true" ]; then
    args+=(--label "${name}:host")
  else
    args+=(--label "${name}:docker://${image}")
  fi
done < <(jq -r '.[] | [.name, .image, (.host // false)] | @tsv' <<< "$LABELS_JSON")

exec timeout --signal=TERM "$JOB_TIMEOUT" forgejo-runner -c "$CONFIG_FILE" one-job \
  --url "$FORGEJO_URL" \
  --uuid "$UUID" \
  --token-url "file:${TOKEN_FILE}" \
  --wait \
  "${args[@]}"
