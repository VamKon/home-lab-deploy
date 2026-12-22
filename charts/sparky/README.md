# sparky chart

Deploys sparky (natural gas / weather data recorders + Streamlit dashboard) into namespace `sparky`. The source lives in the local `energy-desk` project (`~/personaldev/energy-desk`, Python package `energy_desk`).

## What it deploys

| Resource | Name | Notes |
|---|---|---|
| PVC | `sparky-data` | 10Gi, local-path, `/data/desk.duckdb` + daily backups. Kept on Argo prune / chart removal. |
| Deployment | `sparky-dashboard` | `streamlit run dashboard/app.py` on 8501, probes on `/_stcore/health`, Recreate. |
| Service + Ingress | `sparky` | `https://sparky.kondas.org` (Traefik websecure, Let's Encrypt). Twingate/LAN only, no auth layer. |
| CronJobs | `sparky-<job>` | One per entry in `values.yaml` `jobs:`. Schedules are `America/New_York`. |

Namespace, `sparky-secrets` (`EIA_API_KEY`, `SLACK_WEBHOOK_URL`) and the `ghcr` pull secret come from OpenTofu (`home-lab-infrastructure/modules/sparky`).

All pods run as UID 1000 with a read-only root FS, all capabilities dropped and seccomp RuntimeDefault. Writable paths are `/data` (PVC) and `/tmp` (emptyDir, 2Gi limit for jobs).

## Values

- `image.tag`: pin the pushed tag. Argo only rolls pods and job templates when this changes.
- `paused`: `true` sets the dashboard to 0 replicas and suspends every CronJob.
- `env`: plain env vars (`HOME`, `DESK_DB_PATH`, `TZ`, also baked into the image).
- `storage.size`: see the sizing note in `values.yaml`. local-path can't expand a PVC.
- `jobDefaults`: timeZone, deadlines, history limits, TTL, default resources.
- `jobs`: `{name, schedule, command, weekdaysOnly?, resources?, activeDeadlineSeconds?, startingDeadlineSeconds?}`.
  The list mirrors `energy_desk/schedule.py`. Regenerate it with
  `uv run python scripts/export_k8s_jobs.py` in the `energy-desk` project whenever the schedule changes.
  The chart fails to render if `weekdaysOnly: true` and the schedule doesn't end in `1-5`.

## Pause / unpause

Set `paused: true` in `values.yaml` and commit. Argo self-heal reverts `kubectl scale` and `kubectl patch`, so pausing has to go through git. Use it for DB copies and restores: run a helper pod on the PVC while nothing else has the DuckDB file open, then set `paused: false`.

When you unpause, any job whose last scheduled time falls within `startingDeadlineSeconds` (1h) runs straight away.

## Run a job manually

```sh
kubectl -n sparky create job --from=cronjob/sparky-<name> manual-$(date +%s)
# e.g. sparky-weather-gfs, sparky-backup
kubectl -n sparky logs -f job/manual-<timestamp>
```

This works while the CronJob is suspended. Manual jobs are cleaned up by `ttlSecondsAfterFinished` (2 days).

## Check

```sh
kubectl -n sparky get cronjobs
kubectl -n sparky get jobs --sort-by=.metadata.creationTimestamp
```
