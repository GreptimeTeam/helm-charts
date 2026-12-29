# greptimedb-enterprise-dashboard

The Helm chart for deploying GreptimeDB Enterprise Dashboard.

![Version: 0.2.0](https://img.shields.io/badge/Version-0.2.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: 0.1.0](https://img.shields.io/badge/AppVersion-0.1.0-informational?style=flat-square)

## Overview

The GreptimeDB Enterprise Dashboard is a web-based dashboard for managing GreptimeDB instances.

## Console logs

Use Dashboard Apiserver `v0.7.0-rc.1` or a later image that supports console logs.
Recording and collection are enabled by default. Set `consoleLogs.enabled=false` to
disable both. An explicit `consoleLog.enabled: false` in the apiserver config also
disables collection. Neither setting removes stored events or hides the Console Logs tab.

### Monitor DB and retention

Set the HTTP base URL of the Monitor DB in the first provisioned instance, as shown
below. When upgrading, keep your other instance settings in the `config` string.
The apiserver reads the instance endpoint from `settings.basic.url`.

```yaml
config: |
  servicePort: 19095
  consoleLog:
    logDir: /data/dashboard/console-logs
    maxLogFiles: 30
  provisionedInstances:
    - name: mycluster
      namespace: default
      type: cluster
      settings:
        basic:
          url: http://mycluster-frontend.default.svc.cluster.local:4000
        monitoring:
          greptimedb:
            url: http://mycluster-monitor-standalone.default.svc.cluster.local:4000
```

The Job and Vector use that monitoring URL as `MONITOR_URL`. An explicit
`consoleLogs.monitorUrl` takes precedence for both. It does not change the Dashboard
query endpoint. Point both at the same Monitor DB. Without an endpoint the apiserver
writes local files only.

On each Helm install or upgrade, a separate Job creates `public._gt_console_logs`
and registers the `dashboard-console-logs` pipeline if missing. The default
`consoleLogs.ttlDays: 190` covers six calendar months. Set a positive number of days
before table creation. The Job preserves existing tables and pipelines. Apply changes
to existing TTLs, schemas and pipelines separately on the Monitor DB.

Use `helm upgrade --install` with `--wait --wait-for-jobs` to check initialization.
The Job name includes the Helm revision. GitOps tools rendering a fixed revision
may need an explicit Job rerun after configuration changes. For a preconfigured
Monitor DB, set `consoleLogs.bootstrap.enabled=false` and grant Vector write access only.

### Credentials

Leave `consoleLogs.existingSecret` empty for unauthenticated ingestion. For Basic auth,
reference a Secret in the Dashboard namespace. To create one from local files
containing the exact values without trailing newlines, run

```sh
kubectl -n default create secret generic dashboard-monitor \
  --from-file=username=./username --from-file=password=./password
```

Set `consoleLogs.existingSecret: dashboard-monitor`. Only the Job and Vector use these
credentials. Configure Dashboard monitoring queries and read permissions separately.

### Local storage

The apiserver writes `console.log` under `consoleLog.logDir` in the config above.
Change this absolute directory in the apiserver config to move its mount.
The containers share one volume with these paths.

| Container | Mount | Volume subdirectory | Access |
| --- | --- | --- | --- |
| Apiserver | `/data/dashboard/console-logs` by default | `logs/` | Write log files |
| Vector | `/console-logs` | `logs/` | Read `console*.log` only |
| Vector | `/vector-data` | `vector/` | Write checkpoints and disk buffer |

Files rotate at 50 MiB. The default `consoleLog.maxLogFiles` retains 30 uncompressed
backups plus the active file, independent of time and table TTL. Vector buffers up to
512 MiB on disk during delivery delays. When full, it stops reading until space
is available. A long outage can rotate unread logs out of retention.

By default, each pod uses an `emptyDir` and the Deployment uses rolling updates.
Pod replacement discards any unsent data and checkpoints. To preserve them, create
a dedicated writable PVC in the Dashboard namespace and set `consoleLogs.existingClaim`.
The chart requires one replica and uses `Recreate` with a claim. The example allows
5 GiB for approximately 2 GiB of log files and buffer plus checkpoints and headroom.
Adjust for your rotation settings and storage class.

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: dashboard-logs
spec:
  accessModes: [ReadWriteOnce]
  resources:
    requests:
      storage: 5Gi
```

### Container permissions and resources

For non-root deployments, run the apiserver and Vector with the same UID. The apiserver
creates new log files with mode `0600`, so a shared `fsGroup` alone cannot grant another
UID read access. Avoid overriding the pod UID in either container. Check ownership of
existing files and ensure the chosen UID can write to both PVC subdirectories.
If the driver does not apply `fsGroup`, provision suitable ownership before deployment.

The following optional values reference the PVC and Secret above. Choose IDs and
resource limits for your environment. The Job has its own security context. When
its root filesystem is read-only, the chart mounts a writable `emptyDir` at `/tmp`
for the pipeline lookup.

```yaml
podSecurityContext:
  runAsNonRoot: true
  runAsUser: 10001
  runAsGroup: 10001
  fsGroup: 20001

consoleLogs:
  monitorUrl: http://mycluster-monitor-standalone.default.svc.cluster.local:4000
  existingSecret: dashboard-monitor
  existingClaim: dashboard-logs
  bootstrap:
    resources:
      requests:
        cpu: 10m
        memory: 16Mi
    securityContext:
      allowPrivilegeEscalation: false
      readOnlyRootFilesystem: true
  vector:
    securityContext:
      allowPrivilegeEscalation: false
```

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
| consoleLogs.bootstrap.resources | object | `{}` | Resource requests and limits for the initialization Job. |
| consoleLogs.bootstrap.securityContext | object | `{}` | Container security context for the initialization Job. |
| consoleLogs.enabled | bool | `true` | Collect operation logs by default. Set false to stop logging and collection. |
| consoleLogs.existingClaim | string | `""` | Dedicated writable PVC for logs and checkpoints. Requires one replica. Defaults to per-pod emptyDir. |
| consoleLogs.existingSecret | string | `""` | Existing Basic auth Secret with username and password keys, used only by the Job and Vector. |
| consoleLogs.monitorUrl | string | `""` | Override the first provisioned instance's monitoring.greptimedb.url. |
| consoleLogs.ttlDays | int | `190` | Time to retain console events when creating a new table. |
| consoleLogs.vector.image | string | `"timberio/vector:0.46.1-debian"` |  |
| consoleLogs.vector.resources | object | `{}` | Resource requests and limits for the Vector sidecar. |
| consoleLogs.vector.securityContext | object | `{}` | Container security context for Vector. Use the same UID as the apiserver for non-root operation. |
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
