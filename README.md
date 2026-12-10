# pollinator

Internal GitHub-side plumbing for `forgejo-gha-bridge` (Forgejo org `tools`). Each queued Forgejo job triggers one workflow run here; the run starts an ephemeral `forgejo-runner one-job`, which pulls the task from Forgejo, executes it, and streams logs/status back.

This repository holds **no secrets**. The runner token arrives per dispatch and is invalid after one job.

## Layout

- `.github/workflows/forgejo-runner.yml` - dispatch workflow (`workflow_dispatch` only).
- `scripts/run-one-job.sh` - installs the token/config and runs exactly one job.
- `scripts/mirror-images.sh` - optional post-job mirror of images to ghcr.

## Contract

- Never dispatch manually; the bridge calls `workflow_dispatch`.
- Never add secrets, long-lived tokens, or unrelated workflows.
- Inputs are visible in run metadata: keep the repository private.
- The workflow pins forgejo-runner by version and sha256; bump both together with the cache key.
