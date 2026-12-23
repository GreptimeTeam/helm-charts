# greptimedb-standalone

A Helm chart for deploying standalone greptimedb

![Version: 1.3.6](https://img.shields.io/badge/Version-1.3.6-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: 1.3.3](https://img.shields.io/badge/AppVersion-1.3.3-informational?style=flat-square)

## Source Code
- https://github.com/GreptimeTeam/greptimedb

## Compatibility Matrix

The `greptimedb-standalone` chart version follows the GreptimeDB image version.
For example, when the GreptimeDB image version is `v1.3.0`, the chart version
should be `>= 1.3.0`.

Each row in the following matrix represents a version combination, indicating the required GreptimeDB image version when installing `greptimedb-standalone` chart.

| `greptimedb-standalone` Chart Version | GreptimeDB Image Version |
|---------------------------------------|--------------------------|
| `0.4.16` - `0.4.18`                   | ≥ `v1.2.1`, < `v1.3.0`   |
| = `0.4.19`                            | = `v1.3.0`               |
| ≥ `1.3.0`                             | ≥ `v1.3.0`               |

## How to install

```console
# Add charts repo.
helm repo add greptime https://greptimeteam.github.io/helm-charts/
helm repo update

# Install greptimedb standalone in default namespace.
helm upgrade --install greptimedb-standalone greptime/greptimedb-standalone -n default
```

**Use AWS S3 as backend storage**
```console
helm upgrade --install greptimedb-standalone greptime/greptimedb-standalone \
  --set objectStorage.credentials.accessKeyId="your-access-key-id" \
  --set objectStorage.credentials.secretAccessKey="your-secret-access-key" \
  --set objectStorage.s3.bucket="your-bucket-name" \
  --set objectStorage.s3.region="region-of-bucket" \
  --set objectStorage.s3.endpoint="s3-endpoint" \
  --set objectStorage.s3.root="root-directory-of-data" \
  -n default
```

## Connection

```console
# You can use the MySQL client to connect the greptimedb, for example: 'mysql -h 127.0.0.1 -P 4002'.
kubectl port-forward -n default svc/greptimedb-standalone 4002:4002

# You can use the PostgreSQL client to connect the greptimedb, for example: 'psql -h 127.0.0.1 -p 4003 -d public'.
kubectl port-forward -n default svc/greptimedb-standalone 4003:4003
```

## How to uninstall

```console
helm uninstall greptimedb-standalone -n default
```

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| additionalLabels | object | `{}` | additional labels to add to all resources |
| affinity | object | `{}` | Affinity configuration for pod |
| annotations | object | `{}` | The annotations |
| args | list | `[]` | The container args |
| auth | object | `{"enabled":false,"existingSecretName":"","fileName":"passwd","mountPath":"/etc/greptimedb/auth","useBuiltIn":false,"users":[{"password":"admin","permission":"readwrite","username":"admin"},{"password":"grafana_pwd","permission":"readonly","username":"grafana"},{"password":"telegraf_pwd","permission":"writeonly","username":"telegraf"}]}` | The static auth for greptimedb, only support one user now(https://docs.greptime.com/user-guide/deployments-administration/authentication/static). |
| auth.enabled | bool | `false` | Enable static auth |
| auth.existingSecretName | string | `""` | The name of an existing Secret containing the auth file. If set, the `users-auth-secret.yaml` will not be created and the existing Secret will be used instead. |
| auth.fileName | string | `"passwd"` | The auth file name, the full path is `${mountPath}/${fileName}` |
| auth.mountPath | string | `"/etc/greptimedb/auth"` | The auth file path to store the auth info |
| auth.useBuiltIn | bool | `false` | Whether to use GreptimeDB built-in auth provider for user file. |
| auth.users | list | `[{"password":"admin","permission":"readwrite","username":"admin"},{"password":"grafana_pwd","permission":"readonly","username":"grafana"},{"password":"telegraf_pwd","permission":"writeonly","username":"telegraf"}]` | The users to be created in the auth file. Each user can have an optional `permission` field with values: `readwrite`, `readonly`, or `writeonly`. |
| auth.users[0].permission | string | `"readwrite"` | The permission for the user. Optional. Valid values: `readwrite`, `readonly`, `writeonly`. |
| command | list | `[]` | The container command |
| configToml | string | `"mode = 'standalone'\n"` | The extra configuration for greptimedb |
| dataHome | string | `"/data/greptimedb/"` | Storage root directory |
| env | object | `{}` | Environment variables |
| extraVolumeMounts | list | `[]` | Volume mounts to add to the pods |
| extraVolumes | list | `[]` | Volumes to add to the pods |
| fullnameOverride | string | `""` | Provide a name to substitute for the full names of resources |
| grpcServicePort | int | `4001` | GreptimeDB grpc service port |
| hostNetwork | bool | `false` | Enable hostNetwork for the pod |
| httpApiServerPort | int | `4006` | GreptimeDB http api server port |
| httpServicePort | int | `4000` | GreptimeDB http service port |
| image.pullPolicy | string | `"IfNotPresent"` | The image pull policy for the controller |
| image.pullSecrets | list | `[]` | The image pull secrets. |
| image.registry | string | `"docker.io"` | The image registry |
| image.repository | string | `"greptime/greptimedb"` | The image repository |
| image.tag | string | `"v1.3.3"` | The image tag |
| logging | object | `{"format":"text","level":"info","logsDir":"/data/greptimedb/logs","maxLogDirSize":"0B","maxLogFiles":720,"onlyLogToStdout":false}` | Logging configuration for greptimedb |
| logging.format | string | `"text"` | The log format for greptimedb, only support "json" and "text" |
| logging.level | string | `"info"` | The log level for greptimedb, only support "debug", "info", "warn" |
| logging.logsDir | string | `"/data/greptimedb/logs"` | The logs directory for greptimedb. It will be ignored if `onlyLogToStdout` is `true`. |
| logging.maxLogDirSize | string | `"0B"` | The maximum total size of managed log files. Set to `0B` to disable. |
| logging.maxLogFiles | int | `720` | The maximum number of log files to retain. |
| logging.onlyLogToStdout | bool | `false` | Whether to log to stdout only. If `true`, it will ignore the `logsDir` options. |
| monitoring.annotations | object | `{}` | PodMonitor annotations |
| monitoring.enabled | bool | `false` | Enable prometheus podmonitor |
| monitoring.interval | string | `"30s"` | PodMonitor scrape interval |
| monitoring.labels | object | `{}` | PodMonitor labels |
| mysqlServicePort | int | `4002` | GreptimeDB mysql service port |
| nameOverride | string | `""` | Overrides the chart's name |
| nodeSelector | object | `{}` | NodeSelector to apply pod |
| objectStorage | object | `{"azblob":{},"gcs":{},"oss":{},"s3":{}}` | Configure to object storage |
| persistence.annotations | object | `{}` | Annotations for persistent disk |
| persistence.enableStatefulSetAutoDeletePVC | bool | `false` | Enable StatefulSetAutoDeletePVC feature |
| persistence.enabled | bool | `true` | Enable persistent disk |
| persistence.labels | object | `{}` | Labels for persistent disk |
| persistence.mountPath | string | `"/data/greptimedb"` | Mount path of persistent disk. |
| persistence.selector | string | `nil` | Selector for persistent disk |
| persistence.size | string | `"20Gi"` | Size of persistent disk |
| persistence.storageClass | string | `nil` | Storage class name |
| persistentVolumeClaimRetentionPolicy | object | `{"whenDeleted":"Retain","whenScaled":"Retain"}` | PersistentVolumeClaimRetentionPolicyType is a string enumeration of the policies that will determine, when volumes from the VolumeClaimTemplates will be deleted when the controlling StatefulSet is deleted or scaled down. |
| podAnnotations | object | `{}` | Extra pod annotations to add |
| podLabels | object | `{}` | Extra pod labels to add |
| podSecurityContext | object | `{}` | Security context to apply to the pod |
| postgresServicePort | int | `4003` | GreptimeDB postgres service port |
| probes | object | `{"liveness":{"enabled":true,"failureThreshold":10,"initialDelaySeconds":0,"path":"/health","periodSeconds":5,"successThreshold":1,"timeoutSeconds":1},"readiness":{"enabled":true,"failureThreshold":10,"initialDelaySeconds":0,"path":"/health","periodSeconds":5,"successThreshold":1,"timeoutSeconds":1},"startup":{"enabled":true,"failureThreshold":60,"initialDelaySeconds":0,"path":"/health","periodSeconds":5,"successThreshold":1,"timeoutSeconds":1}}` | Startup, liveness, and readiness probes for the GreptimeDB container. The probes use the HTTP `/health` endpoint on `httpServicePort`. |
| probes.liveness | object | `{"enabled":true,"failureThreshold":10,"initialDelaySeconds":0,"path":"/health","periodSeconds":5,"successThreshold":1,"timeoutSeconds":1}` | Liveness probe configuration. If it fails, the container is restarted. |
| probes.liveness.enabled | bool | `true` | Enable the liveness probe |
| probes.liveness.failureThreshold | int | `10` | Minimum consecutive failures for the probe to be considered failed |
| probes.liveness.initialDelaySeconds | int | `0` | Number of seconds after the container has started before the probe is initiated |
| probes.liveness.path | string | `"/health"` | The HTTP path to probe |
| probes.liveness.periodSeconds | int | `5` | How often (in seconds) to perform the probe |
| probes.liveness.successThreshold | int | `1` | Minimum consecutive successes for the probe to be considered successful |
| probes.liveness.timeoutSeconds | int | `1` | Number of seconds after which the probe times out |
| probes.readiness | object | `{"enabled":true,"failureThreshold":10,"initialDelaySeconds":0,"path":"/health","periodSeconds":5,"successThreshold":1,"timeoutSeconds":1}` | Readiness probe configuration. If it fails, the container is removed from service endpoints. |
| probes.readiness.enabled | bool | `true` | Enable the readiness probe |
| probes.readiness.failureThreshold | int | `10` | Minimum consecutive failures for the probe to be considered failed |
| probes.readiness.initialDelaySeconds | int | `0` | Number of seconds after the container has started before the probe is initiated |
| probes.readiness.path | string | `"/health"` | The HTTP path to probe |
| probes.readiness.periodSeconds | int | `5` | How often (in seconds) to perform the probe |
| probes.readiness.successThreshold | int | `1` | Minimum consecutive successes for the probe to be considered successful |
| probes.readiness.timeoutSeconds | int | `1` | Number of seconds after which the probe times out |
| probes.startup | object | `{"enabled":true,"failureThreshold":60,"initialDelaySeconds":0,"path":"/health","periodSeconds":5,"successThreshold":1,"timeoutSeconds":1}` | Startup probe configuration. The liveness and readiness probes are not started until it succeeds. |
| probes.startup.enabled | bool | `true` | Enable the startup probe |
| probes.startup.failureThreshold | int | `60` | Minimum consecutive failures for the probe to be considered failed. The startup probe can try up to `periodSeconds × failureThreshold` seconds (60 × 5 = 300s by default). A standalone instance with a large WAL may need a larger value. |
| probes.startup.initialDelaySeconds | int | `0` | Number of seconds after the container has started before the probe is initiated |
| probes.startup.path | string | `"/health"` | The HTTP path to probe |
| probes.startup.periodSeconds | int | `5` | How often (in seconds) to perform the probe |
| probes.startup.successThreshold | int | `1` | Minimum consecutive successes for the probe to be considered successful |
| probes.startup.timeoutSeconds | int | `1` | Number of seconds after which the probe times out |
| resources | object | `{}` | Resource requests and limits for the container |
| securityContext | object | `{}` | Security context to apply to the container |
| service.annotations | object | `{}` | Annotations for service |
| service.type | string | `"ClusterIP"` | Service type |
| serviceAccount.annotations | object | `{}` | Annotations to add to the service account |
| serviceAccount.create | bool | `true` | Specifies whether a service account should be created |
| serviceAccount.name | string | `""` | Service account name |
| terminationGracePeriodSeconds | int | `30` | Grace period to allow the single binary to shut down before it is killed |
| tolerations | object | `{}` | Tolerations to apply pod |
| tracing | object | `{"enabled":false,"endpoint":"http://service.default:4000/v1/otlp/v1/traces","exportProtocol":"http","sampleRatio":"1.0"}` | The tracing configuration for greptimedb |
| tracing.enabled | bool | `false` | Enable tracing. |
| tracing.endpoint | string | `"http://service.default:4000/v1/otlp/v1/traces"` | The OTLP tracing endpoint. |
| tracing.exportProtocol | string | `"http"` | The OTLP tracing export protocol, only support "http" and "grpc". |
| tracing.sampleRatio | string | `"1.0"` | SampleRatio is the percentage of tracing will be sampled and exported. Valid range `[0, 1]`, 1 means all traces are sampled, 0 means all traces are not sampled, the default value is 1. |
