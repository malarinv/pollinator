# pollinator

Internal GitHub-side plumbing for `forgejo-gha-bridge` (Forgejo org `platform`). Each queued Forgejo job triggers one workflow run here; the run starts an ephemeral `forgejo-runner one-job`, which pulls the task from Forgejo, executes it, and streams logs/status back.

This repository holds **no secrets**. The runner token arrives per dispatch and is invalid after one job.

## Layout

- `.github/workflows/forgejo-runner.yml` - dispatch workflow (`workflow_dispatch` only).
- `scripts/run-one-job.sh` - installs the token/config and runs exactly one job.
- `scripts/mirror-images.sh` - optional post-job mirror of images to ghcr.

## Job container images

`forgejo-runner` pulls the profile's container image on this runner before the job starts. The `run` job logs in to `ghcr.io` with `GITHUB_TOKEN` (`packages: read`), but the package must also grant this repository read access (package settings, *Manage Actions access*) or be public. Otherwise a private image fails with `denied`. Details: `docs/ghcr-access.md` in the `forgejo-gha-bridge` repository.

## Contract

- Never dispatch manually; the bridge calls `workflow_dispatch`.
- Never add secrets, long-lived tokens, or unrelated workflows.
- Inputs are visible in run metadata: keep the repository private.
- The workflow pins forgejo-runner by version and sha256; bump both together with the cache key.
