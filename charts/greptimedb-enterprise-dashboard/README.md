# greptimedb-enterprise-dashboard

The Helm chart for deploying GreptimeDB Enterprise Dashboard.

![Version: 0.2.0](https://img.shields.io/badge/Version-0.2.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: 0.1.0](https://img.shields.io/badge/AppVersion-0.1.0-informational?style=flat-square)

## Overview

The GreptimeDB Enterprise Dashboard is a web-based dashboard for managing GreptimeDB instances.

## Console logs

Use a Dashboard Apiserver image that writes console logs. The chart enables collection by default.
The first provisioned instance supplies the Monitor DB HTTP endpoint via
`settings.monitoring.greptimedb.url` (legacy `monitoring.greptimedb.url` also works).
Without an endpoint the application writes files only. Set `consoleLogs.monitorUrl`
to override the destination. Use the same Monitor DB for queries and ingestion.

A separate Job creates `public._gt_console_logs` with a 190-day TTL and registers
`dashboard-console-logs` if missing. It runs independently of the Dashboard Deployment.
Existing tables and pipelines are preserved. Changing `ttlDays` does not alter an existing table.
Wait for the Job to complete before testing ingestion. For a preconfigured Monitor DB
set `consoleLogs.bootstrap.enabled=false` and grant Vector write access only.
Use an existing Kubernetes Secret with keys `username` and `password` for Basic authentication.
Restrict access to the table separately for readers of the monitoring SQL endpoint.

Each pod uses an emptyDir for logs and Vector checkpoints unless you specify a dedicated
writable PVC. An emptyDir does not survive pod replacement. A single replica with an existing
claim uses the Recreate strategy to avoid concurrent writers. Size the volume for rotated
logs and the 512 MiB disk buffer.

For non-root deployments, run the apiserver and Vector with the same UID. The apiserver
creates new log files with mode `0600`, so a shared `fsGroup` alone cannot grant another
UID read access. Set the UID at pod level and avoid overriding it in `securityContext.runAsUser`.
Choose IDs allowed by your cluster and storage provider.

On an existing PVC, check that the chosen UID can write to the `logs/` and `vector/`
subdirectories and read existing log files. Vector mounts `logs/` read-only at
`/console-logs` and writes checkpoints and buffers to `/vector-data`. If the storage
driver does not apply `fsGroup`, pre-provision the directories with suitable ownership.

```yaml
podSecurityContext:
  runAsNonRoot: true
  runAsUser: 10001
  runAsGroup: 10001
  fsGroup: 20001

consoleLogs:
  monitorUrl: https://monitor.example.com
  existingSecret: dashboard-monitor
  existingClaim: dashboard-logs
```

To stop recording and collection set `consoleLogs.enabled=false`. An explicit
`consoleLog.enabled: false` inside the apiserver config also disables collection.
Neither setting removes existing logs or hides the Console Logs tab.

## Requirements

Kubernetes: `>=1.18.0-0`

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| affinity | object | `{}` |  |
| args[0] | string | `"--config=/etc/dashboard-apiserver/config.yaml"` |  |
| config | string | `"servicePort: 19095\nlogLevel: info\nprovisionedInstances:\n- name: mycluster\n  namespace: default\n  type: cluster\n  settings:\n    basic:\n      url: http://mycluster-frontend.default.svc.cluster.local:4000\n    monitoring:\n      greptimedb:\n        url: http://mycluster-monitor-standalone.default.svc.cluster.local:4000\n"` |  |
| consoleLogs.bootstrap.enabled | bool | `true` | Create the table and missing pipeline. Disable if the Monitor DB is provisioned separately. |
| consoleLogs.bootstrap.image | string | `"curlimages/curl:8.12.1"` |  |
| consoleLogs.enabled | bool | `true` | Collect operation logs by default. Set false to stop logging and collection. |
| consoleLogs.existingClaim | string | `""` | Dedicated writable PVC for logs and checkpoints. Requires one replica. Defaults to per-pod emptyDir. |
| consoleLogs.existingSecret | string | `""` | Existing Basic auth Secret with username and password keys, used only by the Job and Vector. |
| consoleLogs.monitorUrl | string | `""` | Override the first provisioned instance's monitoring.greptimedb.url. |
| consoleLogs.ttlDays | int | `190` | Time to retain console events when creating a new table. |
| consoleLogs.vector.image | string | `"timberio/vector:0.46.1-debian"` |  |
| consoleLogs.vector.resources | object | `{}` |  |
| fullnameOverride | string | `""` |  |
| image.pullPolicy | string | `"IfNotPresent"` |  |
| image.repository | string | `"Please set the image repository"` |  |
| image.tag | string | `"Please set the image repository"` |  |
| imagePullSecrets | list | `[]` |  |
| nameOverride | string | `""` |  |
| nodeSelector | object | `{}` |  |
| podAnnotations | object | `{}` |  |
| podSecurityContext | object | `{}` |  |
| replicaCount | int | `1` |  |
| resources | object | `{}` |  |
| securityContext | object | `{}` |  |
| service.annotations | object | `{}` |  |
| service.port | int | `19095` |  |
| service.type | string | `"ClusterIP"` |  |
| serviceAccount.annotations | object | `{}` |  |
| serviceAccount.create | bool | `true` |  |
| serviceAccount.name | string | `""` |  |
| servicePort | int | `19095` |  |
| tolerations | list | `[]` |  |
