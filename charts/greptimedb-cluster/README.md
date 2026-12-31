# greptimedb-cluster

A Helm chart for deploying GreptimeDB cluster in Kubernetes.

![Version: 1.3.15](https://img.shields.io/badge/Version-1.3.15-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: 1.3.3](https://img.shields.io/badge/AppVersion-1.3.3-informational?style=flat-square)

## Source Code

- https://github.com/GreptimeTeam/greptimedb

## Compatibility Matrix

The `greptimedb-cluster` chart version follows the GreptimeDB image version.
For example, when the GreptimeDB image version is `v1.3.0`, the chart version
should be `>= 1.3.0`.

Each row in the following matrix represents a version combination, indicating the required `greptimedb-operator` chart version when installing `greptimedb-cluster` chart.

| `greptimedb-cluster` Chart Version | `greptimedb-operator` Chart Version |
|------------------------------------|--------------------------------------------------------------------------|
| < `0.4.0`                          | < `0.3.0` with GreptimeDB Operator Tag < `v0.3.0`                        |
| ≥ `0.4.0`, < `0.6.38`              | ≥ `0.3.0`, < `0.5.3` with GreptimeDB Operator Tag ≥ `v0.3.0`, < `v0.5.2` |
| ≥ `0.6.38`, < `0.9.0`              | ≥ `0.5.3`, < `0.7.0` with GreptimeDB Operator Tag ≥ `v0.5.2`, < `v0.7.0` |
| ≥ `0.9.0`, < `1.3.0`               | ≥ `0.7.0`, < `1.3.0` with GreptimeDB Operator Tag ≥ `v0.7.0`, < `v1.3.0` |
| ≥ `1.3.0`                          | ≥ `1.3.0` with GreptimeDB Operator Tag ≥ `v1.3.0`                        |

## How to install

### Prerequisites

1. Install the [greptimedb-operator](../greptimedb-operator/README.md) and pay attention to the version compatibility in the above matrix.

2. Install the etcd cluster:

   ```console
   helm upgrade \
    --install etcd oci://registry-1.docker.io/bitnamicharts/etcd \
    --set replicaCount=3 \
    --set auth.rbac.create=false \
    --set auth.rbac.token.enabled=false \
    --create-namespace \
    --version 12.0.8 \
    --set global.security.allowInsecureImages=true \
    --set image.registry=docker.io \
    --set image.repository=greptime/etcd \
    --set image.tag=3.6.1-debian-12-r3 \
    -n etcd-cluster
   ```

### Default installation

The default installation will use the local storage:

```console
helm upgrade \
  --install mycluster \
  --set 'meta.backendStorage.etcd.endpoints[0]=etcd.etcd-cluster.svc.cluster.local:2379' \
  greptime/greptimedb-cluster \
  -n default
```

### Use AWS S3 as backend storage

Before installation, you must create the AWS S3 bucket, and the cluster will use the bucket as backend storage:

```console
helm upgrade \
  --install mycluster \
  --set 'meta.backendStorage.etcd.endpoints[0]=etcd.etcd-cluster.svc.cluster.local:2379' \
  --set objectStorage.s3.bucket="your-bucket" \
  --set objectStorage.s3.region="region-of-bucket" \
  --set objectStorage.s3.root="root-directory-of-data" \
  --set objectStorage.credentials.accessKeyId="your-access-key-id" \
  --set objectStorage.credentials.secretAccessKey="your-secret-access-key" \
  greptime/greptimedb-cluster \
  -n default
```

If you set `storage.s3.root` as `mycluser`, then the data layout will be:

```
<your-bucket>
├── mycluser
│   ├── data/
```

## How to uninstall

```console
helm uninstall mycluster -n default
```

## Requirements

| Repository | Name | Version |
|------------|------|---------|
| https://grafana.github.io/helm-charts | grafana | 8.5.8 |
| https://greptimeteam.github.io/helm-charts | greptimedb-enterprise-dashboard | 0.1.0 |
| https://greptimeteam.github.io/helm-charts | greptimedb-remote-compaction | 0.1.1 |
| https://raw.githubusercontent.com/hansehe/jaeger-all-in-one/master/helm/charts | jaeger-all-in-one | 0.1.12 |

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| additionalLabels | object | `{}` | additional labels to add to all resources |
| annotations | object | `{}` | The greptimedb cluster annotations |
| auditLog | object | `{"classes":"ddl,admin","commands":"all","dir":"/data/greptimedb/audit-logs","enabled":false,"maxLogFiles":30,"objectTypes":"all","sources":"all"}` | Audit logging configuration This configuration use for GreptimeDB Enterprise, please do not enable it in OSS versions. Audit logs record operations executed on the database, helping monitor user activity, detect suspicious operations, and ensure compliance. see https://docs.greptime.com/enterprise/deployments-administration/monitoring/audit-logging/ |
| auditLog.classes | string | `"ddl,admin"` | Allowed statement classes for auditing. This option acts as a filter. Multiple classes are separated by commas (","). Available classes: "read", "write", "admin", "ddl", "misc". A special value "all" means all classes. Default: "ddl,admin". |
| auditLog.commands | string | `"all"` | Allowed statement commands for auditing. This option acts as a filter. Multiple commands are separated by commas (","). Available commands: "promql", "select", "copy", "insert", "delete", "create", "alter", "truncate", "drop", "admin", "misc". A special value "all" (default) means all commands. |
| auditLog.dir | string | `"/data/greptimedb/audit-logs"` | Directory to store audit log files. |
| auditLog.enabled | bool | `false` | Enable the audit log plugin. Default: false. |
| auditLog.maxLogFiles | int | `30` | Maximum number of audit log files to retain. Default: 30. |
| auditLog.objectTypes | string | `"all"` | Allowed object types for auditing. This option acts as a filter. Multiple object types are separated by commas (","). Available object types: "database", "table", "view", "flow", "index", "misc", "trigger". A special value "all" (default) means all object types. |
| auditLog.sources | string | `"all"` | Allowed sources for auditing. This option acts as a filter. Multiple sources are separated by commas (","). Available sources: "unknown", "http", "grpc", "mysql", "postgres". A special value "all" (default) means all sources. |
| auth | object | `{"enabled":false,"existingSecretName":"","fileName":"passwd","mountPath":"/etc/greptimedb/auth","useBuiltIn":false,"users":[{"password":"admin","permission":"readwrite","username":"admin"},{"password":"grafana_pwd","permission":"readonly","username":"grafana"},{"password":"telegraf_pwd","permission":"writeonly","username":"telegraf"}]}` | The static auth for greptimedb, only support one user now(https://docs.greptime.com/user-guide/deployments-administration/authentication/static). |
| auth.enabled | bool | `false` | Enable static auth |
| auth.existingSecretName | string | `""` | The name of an existing Secret containing the auth file. If set, the `users-auth-secret.yaml` will not be created and the existing Secret will be used instead. |
| auth.fileName | string | `"passwd"` | The auth file name, the full path is `${mountPath}/${fileName}` |
| auth.mountPath | string | `"/etc/greptimedb/auth"` | The auth file path to store the auth info |
| auth.useBuiltIn | bool | `false` | Whether to use GreptimeDB built-in auth provider for user file. |
| auth.users | list | `[{"password":"admin","permission":"readwrite","username":"admin"},{"password":"grafana_pwd","permission":"readonly","username":"grafana"},{"password":"telegraf_pwd","permission":"writeonly","username":"telegraf"}]` | The users to be created in the auth file. Each user can have an optional `permission` field with values: `readwrite`, `readonly`, or `writeonly`. |
| auth.users[0].permission | string | `"readwrite"` | The permission for the user. Optional. Valid values: `readwrite`, `readonly`, `writeonly`. |
| base.podTemplate | object | `{"affinity":{},"annotations":{},"hostNetwork":false,"labels":{},"main":{"args":[],"command":[],"env":[],"envFrom":[],"extraArgs":[],"livenessProbe":{},"readinessProbe":{},"resources":{},"securityContext":{},"startupProbe":{}},"nodeSelector":{},"securityContext":{},"serviceAccountName":"","terminationGracePeriodSeconds":30,"tolerations":[]}` | The pod template for base |
| base.podTemplate.affinity | object | `{}` | The pod affinity |
| base.podTemplate.annotations | object | `{}` | The annotations to be created to the pod. |
| base.podTemplate.hostNetwork | bool | `false` | Enable hostNetwork for the pod |
| base.podTemplate.labels | object | `{}` | The labels to be created to the pod. |
| base.podTemplate.main | object | `{"args":[],"command":[],"env":[],"envFrom":[],"extraArgs":[],"livenessProbe":{},"readinessProbe":{},"resources":{},"securityContext":{},"startupProbe":{}}` | The base spec of main container |
| base.podTemplate.main.args | list | `[]` | The arguments to be passed to the command |
| base.podTemplate.main.command | list | `[]` | The command to be executed in the container |
| base.podTemplate.main.env | list | `[]` | The environment variables for the container |
| base.podTemplate.main.envFrom | list | `[]` | Environment variables from secrets or configmaps to add to the pod |
| base.podTemplate.main.extraArgs | list | `[]` | The ExtraArgs specifies additional command-line arguments for the container entrypoint |
| base.podTemplate.main.livenessProbe | object | `{}` | The config for liveness probe of the main container |
| base.podTemplate.main.readinessProbe | object | `{}` | The config for readiness probe of the main container |
| base.podTemplate.main.securityContext | object | `{}` | The configurations for security context of main container. |
| base.podTemplate.main.startupProbe | object | `{}` | The config for startup probe of the main container |
| base.podTemplate.nodeSelector | object | `{}` | The pod node selector |
| base.podTemplate.securityContext | object | `{}` | The configurations for pod security context. |
| base.podTemplate.serviceAccountName | string | `""` | The global service account |
| base.podTemplate.terminationGracePeriodSeconds | int | `30` | The termination grace period seconds |
| base.podTemplate.tolerations | list | `[]` | The pod tolerations |
| cacheServer | object | `{"availabilityZone":"","configData":"","configFile":"","enabled":false,"heartbeatInterval":"5s","httpPort":4000,"limits":{},"podTemplate":{"affinity":{},"annotations":{},"hostNetwork":false,"labels":{},"main":{"args":[],"command":[],"env":[],"envFrom":[],"extraArgs":[],"image":"","livenessProbe":{},"readinessProbe":{},"resources":{},"securityContext":{},"startupProbe":{},"volumeMounts":[]},"nodeSelector":{},"securityContext":{},"serviceAccountName":"","terminationGracePeriodSeconds":30,"tolerations":[],"volumes":[]},"replicas":1,"rpcPort":4001,"storage":{"fs":{"annotations":{},"labels":{},"mountPath":"/data/greptimedb","name":"data","storageClassName":null,"storageRetainPolicy":"Retain","storageSize":"64Gi","useEmptyDir":false}},"weight":1}` | Enterprise Cache Server configure. Disabled by default. Requires objectStorage to be configured and a GreptimeDB Enterprise image containing the `cache-server` subcommand. |
| cacheServer.availabilityZone | string | `""` | Availability zone used for Cache Server registration and routing. |
| cacheServer.configData | string | `""` | Extra raw toml config data of cache server. Skip if the `configFile` is used. |
| cacheServer.configFile | string | `""` | Extra toml file of cache server. |
| cacheServer.enabled | bool | `false` | Enable Cache Server component. |
| cacheServer.heartbeatInterval | string | `"5s"` | Initial heartbeat interval to metasrv. |
| cacheServer.httpPort | int | `4000` | Cache Server HTTP port. |
| cacheServer.limits | object | `{}` | Cache Server storage/limits configuration. Defaults are applied by the operator when omitted. |
| cacheServer.podTemplate | object | `{"affinity":{},"annotations":{},"hostNetwork":false,"labels":{},"main":{"args":[],"command":[],"env":[],"envFrom":[],"extraArgs":[],"image":"","livenessProbe":{},"readinessProbe":{},"resources":{},"securityContext":{},"startupProbe":{},"volumeMounts":[]},"nodeSelector":{},"securityContext":{},"serviceAccountName":"","terminationGracePeriodSeconds":30,"tolerations":[],"volumes":[]}` | The pod template for Cache Server. |
| cacheServer.podTemplate.main | object | `{"args":[],"command":[],"env":[],"envFrom":[],"extraArgs":[],"image":"","livenessProbe":{},"readinessProbe":{},"resources":{},"securityContext":{},"startupProbe":{},"volumeMounts":[]}` | The spec of main container. |
| cacheServer.podTemplate.main.image | string | `""` | The Cache Server image. It must be an Enterprise image containing the cache-server subcommand. |
| cacheServer.replicas | int | `1` | Cache Server replicas. |
| cacheServer.rpcPort | int | `4001` | Cache Server gRPC port. |
| cacheServer.storage.fs.annotations | object | `{}` | The annotations for the PVC. |
| cacheServer.storage.fs.labels | object | `{}` | The labels for the PVC. |
| cacheServer.storage.fs.mountPath | string | `"/data/greptimedb"` | The mount path, also used as storage.root. |
| cacheServer.storage.fs.name | string | `"data"` | The name of the Cache Server PVC claim template. |
| cacheServer.storage.fs.storageClassName | string | `nil` | The storage class name. Null uses the default StorageClass. |
| cacheServer.storage.fs.storageRetainPolicy | string | `"Retain"` | Storage retain policy for the Cache Server PVC. |
| cacheServer.storage.fs.storageSize | string | `"64Gi"` | The storage size of the Cache Server PVC. |
| cacheServer.storage.fs.useEmptyDir | bool | `false` | Use an emptyDir instead of a PVC (for development/testing only). |
| cacheServer.weight | int | `1` | Relative routing weight registered to metasrv. |
| configMergeStrategy | string | `"ConfigMergeStrategyInjectedDataFirst"` | ConfigMergeStrategy is the strategy for merging the input config with the config that generated by the operator. Valid values: ConfigMergeStrategyOperatorFirst or ConfigMergeStrategyInjectedDataFirst. ConfigMergeStrategyOperatorFirst means the config that generated by the operator has higher priority than the input config. If the input config has the same key as the config that generated by the operator, the value of the input config will be ignored. ConfigMergeStrategyInjectedDataFirst means the input config has higher priority than the config that generated by the operator. If the input config has the same key as the config that generated by the operator, the value of the input config will be used. It should be used carefully because it may lead to some conflicts with the other components. It's the default strategy. |
| customImageRegistry | object | `{"enabled":false,"password":"","registry":"","secretName":"greptimedb-custom-image-pull-secret","username":""}` | Custom image registry |
| customImageRegistry.enabled | bool | `false` | Whether to enable custom image registry and generate a pull secret in the release namespace |
| customImageRegistry.password | string | `""` | The password of the custom image |
| customImageRegistry.registry | string | `""` | The registry of the custom image |
| customImageRegistry.secretName | string | `"greptimedb-custom-image-pull-secret"` | The name of the pull secret. You can use the name in `image.pullSecrets`. |
| customImageRegistry.username | string | `""` | The username of the custom image |
| dashboards | object | `{"annotations":{},"enabled":false,"extraLabels":{},"label":"grafana_dashboard","labelValue":"1","namespace":""}` | Deploy grafana dashboards for the grafana dashboard sidecar. https://github.com/grafana/helm-charts/tree/main/charts/grafana#sidecar-for-dashboards |
| dashboards.annotations | object | `{}` | Additional annotation for the configmap |
| dashboards.enabled | bool | `false` | Enable the grafana dashboards sidecar. |
| dashboards.extraLabels | object | `{}` | Extra labels for the configmap |
| dashboards.label | string | `"grafana_dashboard"` | The label as defined in the grafana helmchart. https://github.com/grafana/helm-charts/tree/main/charts/grafana#sidecar-for-dashboards |
| dashboards.labelValue | string | `"1"` | The label value as defined in the grafana helmchart. https://github.com/grafana/helm-charts/tree/main/charts/grafana#sidecar-for-dashboards |
| dashboards.namespace | string | `""` | The namespace in which the grafana dashboard configmaps are installed |
| datanode | object | `{"configData":"","configFile":"","enabled":true,"logging":{},"podTemplate":{"affinity":{},"annotations":{},"hostNetwork":false,"labels":{},"main":{"args":[],"command":[],"env":[],"envFrom":[],"extraArgs":[],"image":"","livenessProbe":{},"readinessProbe":{},"resources":{},"securityContext":{},"startupProbe":{},"volumeMounts":[]},"nodeSelector":{},"securityContext":{},"serviceAccount":{"annotations":{},"create":false},"tolerations":[],"volumes":[]},"remoteCache":{},"replicas":1,"storage":{"annotations":{},"dataHome":"/data/greptimedb","labels":{},"mountPath":"/data/greptimedb","storageClassName":null,"storageRetainPolicy":"Retain","storageSize":"20Gi","useEmptyDir":false},"tracing":{"enabled":false,"endpoint":"http://mycluster-monitor-standalone.default:4000/v1/otlp/v1/traces","exportProtocol":"http","sampleRatio":"1.0"}}` | Datanode configure |
| datanode.configData | string | `""` | Extra raw toml config data of datanode. Skip if the `configFile` is used. |
| datanode.configFile | string | `""` | Extra toml file of datanode. |
| datanode.logging | object | `{}` | Logging configuration for datanode, if not set, it will use the global logging configuration. |
| datanode.podTemplate | object | `{"affinity":{},"annotations":{},"hostNetwork":false,"labels":{},"main":{"args":[],"command":[],"env":[],"envFrom":[],"extraArgs":[],"image":"","livenessProbe":{},"readinessProbe":{},"resources":{},"securityContext":{},"startupProbe":{},"volumeMounts":[]},"nodeSelector":{},"securityContext":{},"serviceAccount":{"annotations":{},"create":false},"tolerations":[],"volumes":[]}` | The pod template for datanode |
| datanode.podTemplate.affinity | object | `{}` | The pod affinity |
| datanode.podTemplate.annotations | object | `{}` | The annotations to be created to the pod. |
| datanode.podTemplate.hostNetwork | bool | `false` | Enable hostNetwork for the pod |
| datanode.podTemplate.labels | object | `{}` | The labels to be created to the pod. |
| datanode.podTemplate.main | object | `{"args":[],"command":[],"env":[],"envFrom":[],"extraArgs":[],"image":"","livenessProbe":{},"readinessProbe":{},"resources":{},"securityContext":{},"startupProbe":{},"volumeMounts":[]}` | The spec of main container |
| datanode.podTemplate.main.args | list | `[]` | The arguments to be passed to the command |
| datanode.podTemplate.main.command | list | `[]` | The command to be executed in the container |
| datanode.podTemplate.main.env | list | `[]` | The environment variables for the container |
| datanode.podTemplate.main.envFrom | list | `[]` | Environment variables from secrets or configmaps to add to the pod |
| datanode.podTemplate.main.extraArgs | list | `[]` | The ExtraArgs specifies additional command-line arguments for the container entrypoint |
| datanode.podTemplate.main.image | string | `""` | The datanode image. |
| datanode.podTemplate.main.livenessProbe | object | `{}` | The config for liveness probe of the main container |
| datanode.podTemplate.main.readinessProbe | object | `{}` | The config for readiness probe of the main container |
| datanode.podTemplate.main.securityContext | object | `{}` | The configurations for datanode security context. |
| datanode.podTemplate.main.startupProbe | object | `{}` | The config for startup probe of the main container |
| datanode.podTemplate.main.volumeMounts | list | `[]` | The pod volumeMounts |
| datanode.podTemplate.nodeSelector | object | `{}` | The pod node selector |
| datanode.podTemplate.securityContext | object | `{}` | The configurations for datanode security context. |
| datanode.podTemplate.serviceAccount.annotations | object | `{}` | The annotations for datanode serviceaccount |
| datanode.podTemplate.serviceAccount.create | bool | `false` | Create a service account |
| datanode.podTemplate.tolerations | list | `[]` | The pod tolerations |
| datanode.podTemplate.volumes | list | `[]` | The pod volumes |
| datanode.remoteCache | object | `{}` | Enterprise remote cache client configuration for datanode (`experimental_remote_cache` plugin). Empty by default; the operator enables it automatically when cacheServer is enabled. |
| datanode.replicas | int | `1` | Datanode replicas |
| datanode.storage.annotations | object | `{}` | The annotations for the PVC that will be created |
| datanode.storage.dataHome | string | `"/data/greptimedb"` | The dataHome directory, default is "/data/greptimedb/" |
| datanode.storage.labels | object | `{}` | The labels for the PVC that will be created |
| datanode.storage.mountPath | string | `"/data/greptimedb"` | The data directory of the storage, default is "/data/greptimedb" |
| datanode.storage.storageClassName | string | `nil` | Storage class for datanode persistent volume |
| datanode.storage.storageRetainPolicy | string | `"Retain"` | Storage retain policy for datanode persistent volume |
| datanode.storage.storageSize | string | `"20Gi"` | Storage size for datanode persistent volume |
| datanode.storage.useEmptyDir | bool | `false` | The useEmptyDir is a flag to indicate whether to use an empty dir. If true, the PVC will not be created and the whole storage of datanode will be cleaned up when the datanode restarts. |
| datanode.tracing | object | `{"enabled":false,"endpoint":"http://mycluster-monitor-standalone.default:4000/v1/otlp/v1/traces","exportProtocol":"http","sampleRatio":"1.0"}` | Tracing configuration for datanode, if not set, it will use the global tracing configuration. |
| datanode.tracing.enabled | bool | `false` | Enable tracing. |
| datanode.tracing.endpoint | string | `"http://mycluster-monitor-standalone.default:4000/v1/otlp/v1/traces"` | The OTLP tracing endpoint. |
| datanode.tracing.exportProtocol | string | `"http"` | The OTLP tracing export protocol, only support "http" and "grpc". |
| datanode.tracing.sampleRatio | string | `"1.0"` | SampleRatio is the percentage of tracing will be sampled and exported. Valid range `[0, 1]`, 1 means all traces are sampled, 0 means all traces are not sampled, the default value is 1. |
| datanodeGroups | list | `[]` | datanode instance groups configure, 'spec.datanode' and 'spec.datanodeGroups' cannot be set at the same time. |
| debugPod | object | `{"enabled":false,"image":{"registry":"docker.io","repository":"greptime/greptime-tool","tag":"20250606-04e3c7d"}}` | Configure to the debug pod |
| debugPod.enabled | bool | `false` | Enable debug pod, for more information see: "../../docker/debug-pod/README.md". |
| debugPod.image | object | `{"registry":"docker.io","repository":"greptime/greptime-tool","tag":"20250606-04e3c7d"}` | The debug pod image |
| dedicatedWAL | object | `{"enabled":false,"raftEngine":{"fs":{"annotations":{},"labels":{},"mountPath":"/wal","name":"wal","storageClassName":null,"storageSize":"20Gi"}}}` | Configure to dedicated wal |
| dedicatedWAL.enabled | bool | `false` | Enable dedicated wal |
| dedicatedWAL.raftEngine | object | `{"fs":{"annotations":{},"labels":{},"mountPath":"/wal","name":"wal","storageClassName":null,"storageSize":"20Gi"}}` | Configure to raft engine |
| dedicatedWAL.raftEngine.fs | object | `{"annotations":{},"labels":{},"mountPath":"/wal","name":"wal","storageClassName":null,"storageSize":"20Gi"}` | Configure to fs |
| dedicatedWAL.raftEngine.fs.annotations | object | `{}` | The annotations for the PVC that will be created |
| dedicatedWAL.raftEngine.fs.labels | object | `{}` | The labels for the PVC that will be created |
| dedicatedWAL.raftEngine.fs.mountPath | string | `"/wal"` | The mount path |
| dedicatedWAL.raftEngine.fs.name | string | `"wal"` | The name of the wal |
| dedicatedWAL.raftEngine.fs.storageClassName | string | `nil` | The storage class name |
| dedicatedWAL.raftEngine.fs.storageSize | string | `"20Gi"` | The storage size |
| flownode | object | `{"configData":"","configFile":"","enabled":true,"logging":{},"podTemplate":{"affinity":{},"annotations":{},"hostNetwork":false,"labels":{},"main":{"args":[],"command":[],"env":[],"envFrom":[],"extraArgs":[],"image":"","livenessProbe":{},"readinessProbe":{},"resources":{},"securityContext":{},"startupProbe":{},"volumeMounts":[]},"nodeSelector":{},"securityContext":{},"serviceAccount":{"annotations":{},"create":false},"tolerations":[],"volumes":[]},"replicas":1,"tracing":{"enabled":false,"endpoint":"http://mycluster-monitor-standalone.default:4000/v1/otlp/v1/traces","exportProtocol":"http","sampleRatio":"1.0"}}` | Flownode configure. |
| flownode.configData | string | `""` | Extra raw toml config data of flownode. Skip if the `configFile` is used. |
| flownode.configFile | string | `""` | Extra toml file of flownode. |
| flownode.enabled | bool | `true` | Enable flownode |
| flownode.logging | object | `{}` | Logging configuration for flownode, if not set, it will use the global logging configuration. |
| flownode.podTemplate | object | `{"affinity":{},"annotations":{},"hostNetwork":false,"labels":{},"main":{"args":[],"command":[],"env":[],"envFrom":[],"extraArgs":[],"image":"","livenessProbe":{},"readinessProbe":{},"resources":{},"securityContext":{},"startupProbe":{},"volumeMounts":[]},"nodeSelector":{},"securityContext":{},"serviceAccount":{"annotations":{},"create":false},"tolerations":[],"volumes":[]}` | The pod template for frontend |
| flownode.podTemplate.affinity | object | `{}` | The pod affinity |
| flownode.podTemplate.annotations | object | `{}` | The annotations to be created to the pod. |
| flownode.podTemplate.hostNetwork | bool | `false` | Enable hostNetwork for the pod |
| flownode.podTemplate.labels | object | `{}` | The labels to be created to the pod. |
| flownode.podTemplate.main | object | `{"args":[],"command":[],"env":[],"envFrom":[],"extraArgs":[],"image":"","livenessProbe":{},"readinessProbe":{},"resources":{},"securityContext":{},"startupProbe":{},"volumeMounts":[]}` | The spec of main container |
| flownode.podTemplate.main.args | list | `[]` | The arguments to be passed to the command |
| flownode.podTemplate.main.command | list | `[]` | The command to be executed in the container |
| flownode.podTemplate.main.env | list | `[]` | The environment variables for the container |
| flownode.podTemplate.main.envFrom | list | `[]` | Environment variables from secrets or configmaps to add to the pod |
| flownode.podTemplate.main.extraArgs | list | `[]` | The ExtraArgs specifies additional command-line arguments for the container entrypoint |
| flownode.podTemplate.main.image | string | `""` | The flownode image. |
| flownode.podTemplate.main.livenessProbe | object | `{}` | The config for liveness probe of the main container |
| flownode.podTemplate.main.readinessProbe | object | `{}` | The config for readiness probe of the main container |
| flownode.podTemplate.main.securityContext | object | `{}` | The configurations for flownode security context. |
| flownode.podTemplate.main.startupProbe | object | `{}` | The config for startup probe of the main container |
| flownode.podTemplate.main.volumeMounts | list | `[]` | The pod volumeMounts |
| flownode.podTemplate.nodeSelector | object | `{}` | The pod node selector |
| flownode.podTemplate.securityContext | object | `{}` | The configurations for flownode security context. |
| flownode.podTemplate.serviceAccount.annotations | object | `{}` | The annotations for flownode serviceaccount |
| flownode.podTemplate.serviceAccount.create | bool | `false` | Create a service account |
| flownode.podTemplate.tolerations | list | `[]` | The pod tolerations |
| flownode.podTemplate.volumes | list | `[]` | The pod volumes |
| flownode.replicas | int | `1` | Flownode replicas |
| flownode.tracing | object | `{"enabled":false,"endpoint":"http://mycluster-monitor-standalone.default:4000/v1/otlp/v1/traces","exportProtocol":"http","sampleRatio":"1.0"}` | Tracing configuration for flownode, if not set, it will use the global tracing configuration. |
| flownode.tracing.enabled | bool | `false` | Enable tracing. |
| flownode.tracing.endpoint | string | `"http://mycluster-monitor-standalone.default:4000/v1/otlp/v1/traces"` | The OTLP tracing endpoint. |
| flownode.tracing.exportProtocol | string | `"http"` | The OTLP tracing export protocol, only support "http" and "grpc". |
| flownode.tracing.sampleRatio | string | `"1.0"` | SampleRatio is the percentage of tracing will be sampled and exported. Valid range `[0, 1]`, 1 means all traces are sampled, 0 means all traces are not sampled, the default value is 1. |
| frontend | object | `{"configData":"","configFile":"","enableHttpApiServer":true,"enableObjectStorage":false,"enabled":true,"httpApiServerPort":4006,"logging":{},"podTemplate":{"affinity":{},"annotations":{},"hostNetwork":false,"labels":{},"main":{"args":[],"command":[],"env":[],"envFrom":[],"extraArgs":[],"image":"","livenessProbe":{},"readinessProbe":{},"resources":{},"securityContext":{},"startupProbe":{},"volumeMounts":[]},"nodeSelector":{},"securityContext":{},"serviceAccount":{"annotations":{},"create":false},"tolerations":[],"volumes":[]},"remoteCache":{},"replicas":1,"service":{},"tls":{},"tracing":{"enabled":false,"endpoint":"http://mycluster-monitor-standalone.default:4000/v1/otlp/v1/traces","exportProtocol":"http","sampleRatio":"1.0"}}` | Frontend configure |
| frontend.configData | string | `""` | Extra raw toml config data of frontend. Skip if the `configFile` is used. |
| frontend.configFile | string | `""` | Extra toml file of frontend. |
| frontend.enableHttpApiServer | bool | `true` | Whether to enable the dedicated HTTP API server on frontend. Requires GreptimeDB >= v1.2.1. |
| frontend.enableObjectStorage | bool | `false` | Whether to enable object storage on frontend. |
| frontend.httpApiServerPort | int | `4006` | The port of the dedicated HTTP API server on frontend. |
| frontend.logging | object | `{}` | Logging configuration for frontend, if not set, it will use the global logging configuration. |
| frontend.podTemplate | object | `{"affinity":{},"annotations":{},"hostNetwork":false,"labels":{},"main":{"args":[],"command":[],"env":[],"envFrom":[],"extraArgs":[],"image":"","livenessProbe":{},"readinessProbe":{},"resources":{},"securityContext":{},"startupProbe":{},"volumeMounts":[]},"nodeSelector":{},"securityContext":{},"serviceAccount":{"annotations":{},"create":false},"tolerations":[],"volumes":[]}` | The pod template for frontend |
| frontend.podTemplate.affinity | object | `{}` | The pod affinity |
| frontend.podTemplate.annotations | object | `{}` | The annotations to be created to the pod. |
| frontend.podTemplate.hostNetwork | bool | `false` | Enable hostNetwork for the pod |
| frontend.podTemplate.labels | object | `{}` | The labels to be created to the pod. |
| frontend.podTemplate.main | object | `{"args":[],"command":[],"env":[],"envFrom":[],"extraArgs":[],"image":"","livenessProbe":{},"readinessProbe":{},"resources":{},"securityContext":{},"startupProbe":{},"volumeMounts":[]}` | The spec of main container |
| frontend.podTemplate.main.args | list | `[]` | The arguments to be passed to the command |
| frontend.podTemplate.main.command | list | `[]` | The command to be executed in the container |
| frontend.podTemplate.main.env | list | `[]` | The environment variables for the container |
| frontend.podTemplate.main.envFrom | list | `[]` | Environment variables from secrets or configmaps to add to the pod |
| frontend.podTemplate.main.extraArgs | list | `[]` | The ExtraArgs specifies additional command-line arguments for the container entrypoint |
| frontend.podTemplate.main.image | string | `""` | The frontend image. |
| frontend.podTemplate.main.livenessProbe | object | `{}` | The config for liveness probe of the main container |
| frontend.podTemplate.main.readinessProbe | object | `{}` | The config for readiness probe of the main container |
| frontend.podTemplate.main.securityContext | object | `{}` | The configurations for frontend container. |
| frontend.podTemplate.main.startupProbe | object | `{}` | The config for startup probe of the main container |
| frontend.podTemplate.main.volumeMounts | list | `[]` | The pod volumeMounts |
| frontend.podTemplate.nodeSelector | object | `{}` | The pod node selector |
| frontend.podTemplate.securityContext | object | `{}` | The configurations for frontend security context. |
| frontend.podTemplate.serviceAccount.annotations | object | `{}` | The annotations for frontend serviceaccount |
| frontend.podTemplate.serviceAccount.create | bool | `false` | Create a service account |
| frontend.podTemplate.tolerations | list | `[]` | The pod tolerations |
| frontend.podTemplate.volumes | list | `[]` | The pod volumes |
| frontend.remoteCache | object | `{}` | Enterprise remote cache client configuration for frontend (`experimental_remote_cache` plugin). Disabled by default; set `enable: true` to opt in. |
| frontend.replicas | int | `1` | Frontend replicas |
| frontend.service | object | `{}` | Frontend service |
| frontend.tls | object | `{}` | Frontend tls configure |
| frontend.tracing | object | `{"enabled":false,"endpoint":"http://mycluster-monitor-standalone.default:4000/v1/otlp/v1/traces","exportProtocol":"http","sampleRatio":"1.0"}` | Tracing configuration for frontend, if not set, it will use the global tracing configuration. |
| frontend.tracing.enabled | bool | `false` | Enable tracing. |
| frontend.tracing.endpoint | string | `"http://mycluster-monitor-standalone.default:4000/v1/otlp/v1/traces"` | The OTLP tracing endpoint. |
| frontend.tracing.exportProtocol | string | `"http"` | The OTLP tracing export protocol, only support "http" and "grpc". |
| frontend.tracing.sampleRatio | string | `"1.0"` | SampleRatio is the percentage of tracing will be sampled and exported. Valid range `[0, 1]`, 1 means all traces are sampled, 0 means all traces are not sampled, the default value is 1. |
| frontendGroups | list | `[]` | Frontend instance groups configure |
| grafana.adminPassword | string | `"gt-operator"` | The default admin password for grafana. |
| grafana.adminUser | string | `"admin"` | The default admin username for grafana. |
| grafana.datasources | object | `{"datasources.yaml":{"datasources":[{"access":"proxy","name":"metrics","type":"prometheus","url":"http://mycluster-monitor-standalone.default.svc.cluster.local:4000/v1/prometheus"},{"access":"proxy","name":"traces","type":"jaeger","url":"http://mycluster-monitor-standalone.default.svc.cluster.local:4000/v1/jaeger"},{"access":"proxy","database":"public","name":"logs","type":"mysql","url":"mycluster-monitor-standalone.default.svc.cluster.local:4002"},{"access":"proxy","database":"information_schema","name":"information_schema","type":"mysql","url":"mycluster-frontend.default.svc.cluster.local:4002"}]}}` | The grafana datasources. |
| grafana.enabled | bool | `false` | Enable grafana deployment. It needs to enable monitoring `monitoring.enabled: true` first. |
| grafana.image | object | `{"registry":"docker.io","repository":"grafana/grafana","tag":"11.6.0"}` | The grafana image. |
| grafana.image.registry | string | `"docker.io"` | The grafana image registry. |
| grafana.image.repository | string | `"grafana/grafana"` | The grafana image repository. |
| grafana.image.tag | string | `"11.6.0"` | The grafana image tag. |
| grafana.initChownData | object | `{"enabled":false}` | Init chown data for grafana. |
| grafana.initChownData.enabled | bool | `false` | Enable init chown data for grafana. |
| grafana.persistence | object | `{"accessModes":["ReadWriteOnce"],"enabled":true,"size":"10Gi","storageClassName":null}` | The grafana persistence configuration. |
| grafana.persistence.accessModes | list | `["ReadWriteOnce"]` | The access modes for the grafana persistence. |
| grafana.persistence.enabled | bool | `true` | Whether to enable the persistence for grafana. |
| grafana.persistence.size | string | `"10Gi"` | The storage size for the grafana persistence. |
| grafana.persistence.storageClassName | string | `nil` | The storageClassName for the grafana persistence. |
| grafana.service | object | `{"annotations":{},"enabled":true,"port":80,"type":"ClusterIP"}` | The grafana service configuration. |
| grafana.service.annotations | object | `{}` | The annotations for the grafana service. |
| grafana.service.enabled | bool | `true` | Whether to create the service for grafana. |
| grafana.service.port | int | `80` | The grafana service port. |
| grafana.service.type | string | `"ClusterIP"` | The type of the service. |
| grafana.sidecar | object | `{"dashboards":{"enabled":true,"provider":{"allowUiUpdates":true},"searchNamespace":"ALL"}}` | The grafana sidecar settings to import dashboards |
| greptimedb-enterprise-dashboard.affinity | object | `{}` |  |
| greptimedb-enterprise-dashboard.args[0] | string | `"--config=/etc/dashboard-apiserver/config.yaml"` |  |
| greptimedb-enterprise-dashboard.config | string | `"servicePort: 19095\nlogLevel: info\nprovisionedInstances:\n- name: mycluster\n  namespace: default\n  type: cluster\n  url: http://mycluster-frontend.default.svc.cluster.local:4000\n  monitoring:\n    greptimedb:\n      url: http://mycluster-monitor-standalone.default.svc.cluster.local:4000\n"` |  |
| greptimedb-enterprise-dashboard.enabled | bool | `false` | Enable greptimedb-enterprise-dashboard deployment. |
| greptimedb-enterprise-dashboard.fullnameOverride | string | `""` |  |
| greptimedb-enterprise-dashboard.image.pullPolicy | string | `"IfNotPresent"` |  |
| greptimedb-enterprise-dashboard.image.repository | string | `"Please set the image repository"` |  |
| greptimedb-enterprise-dashboard.image.tag | string | `"Please set the image repository"` |  |
| greptimedb-enterprise-dashboard.imagePullSecrets | list | `[]` |  |
| greptimedb-enterprise-dashboard.nameOverride | string | `""` |  |
| greptimedb-enterprise-dashboard.nodeSelector | object | `{}` |  |
| greptimedb-enterprise-dashboard.podAnnotations | object | `{}` |  |
| greptimedb-enterprise-dashboard.podSecurityContext | object | `{}` |  |
| greptimedb-enterprise-dashboard.replicaCount | int | `1` |  |
| greptimedb-enterprise-dashboard.resources | object | `{}` |  |
| greptimedb-enterprise-dashboard.securityContext | object | `{}` |  |
| greptimedb-enterprise-dashboard.service.annotations | object | `{}` |  |
| greptimedb-enterprise-dashboard.service.port | int | `19095` |  |
| greptimedb-enterprise-dashboard.service.type | string | `"ClusterIP"` |  |
| greptimedb-enterprise-dashboard.serviceAccount.annotations | object | `{}` |  |
| greptimedb-enterprise-dashboard.serviceAccount.create | bool | `true` |  |
| greptimedb-enterprise-dashboard.serviceAccount.name | string | `""` |  |
| greptimedb-enterprise-dashboard.servicePort | int | `19095` |  |
| greptimedb-enterprise-dashboard.tolerations | list | `[]` |  |
| greptimedb-remote-compaction.compactor | object | `{"affinity":{},"args":[],"command":[],"extraConfigData":"","heartbeatInterval":"5s","image":{"pullPolicy":"IfNotPresent","pullSecret":[],"registry":"Please set the registry","repository":"Please set the repository","tag":"Please set the tag"},"logging":{"format":"text","level":"info"},"maxBackgroundJobs":4,"nodeSelector":{},"objectStorage":{"azblob":{},"gcs":{},"oss":{},"s3":{}},"podAnnotations":{},"podLabels":{},"replicas":1,"resources":{"limits":{"cpu":"4","memory":"8Gi"},"requests":{"cpu":"500m","memory":"256Mi"}},"serviceAccount":{"annotations":{},"create":true},"tolerations":[]}` | The compactor configuration. |
| greptimedb-remote-compaction.compactor.affinity | object | `{}` | The compactor affinity. |
| greptimedb-remote-compaction.compactor.args | list | `[]` | The compactor args. It's used to override the default args. |
| greptimedb-remote-compaction.compactor.command | list | `[]` | The compactor command. It's used to override the default command. |
| greptimedb-remote-compaction.compactor.extraConfigData | string | `""` | The compactor config data. |
| greptimedb-remote-compaction.compactor.heartbeatInterval | string | `"5s"` | The compactor heartbeat interval. |
| greptimedb-remote-compaction.compactor.image | object | `{"pullPolicy":"IfNotPresent","pullSecret":[],"registry":"Please set the registry","repository":"Please set the repository","tag":"Please set the tag"}` | The compactor image. |
| greptimedb-remote-compaction.compactor.image.pullPolicy | string | `"IfNotPresent"` | The compactor image pull policy. |
| greptimedb-remote-compaction.compactor.image.pullSecret | list | `[]` | The compactor image pull secret. |
| greptimedb-remote-compaction.compactor.image.registry | string | `"Please set the registry"` | The compactor image registry. |
| greptimedb-remote-compaction.compactor.image.repository | string | `"Please set the repository"` | The compactor image repository. |
| greptimedb-remote-compaction.compactor.image.tag | string | `"Please set the tag"` | The compactor image tag. |
| greptimedb-remote-compaction.compactor.maxBackgroundJobs | int | `4` | The compactor max background jobs. |
| greptimedb-remote-compaction.compactor.nodeSelector | object | `{}` | The compactor node selector. |
| greptimedb-remote-compaction.compactor.objectStorage | object | `{"azblob":{},"gcs":{},"oss":{},"s3":{}}` | Configure to object storage |
| greptimedb-remote-compaction.compactor.podAnnotations | object | `{}` | The compactor pod annotations. |
| greptimedb-remote-compaction.compactor.podLabels | object | `{}` | The compactor pod labels. |
| greptimedb-remote-compaction.compactor.replicas | int | `1` | The compactor replicas. |
| greptimedb-remote-compaction.compactor.resources | object | `{"limits":{"cpu":"4","memory":"8Gi"},"requests":{"cpu":"500m","memory":"256Mi"}}` | The compactor resources. |
| greptimedb-remote-compaction.compactor.serviceAccount | object | `{"annotations":{},"create":true}` | The compactor service account. |
| greptimedb-remote-compaction.compactor.serviceAccount.annotations | object | `{}` | The annotations for compactor service account |
| greptimedb-remote-compaction.compactor.serviceAccount.create | bool | `true` | Create a service account for compactor |
| greptimedb-remote-compaction.compactor.tolerations | list | `[]` | The compactor tolerations. |
| greptimedb-remote-compaction.enabled | bool | `false` | Enable remote compaction. |
| greptimedb-remote-compaction.scheduler.affinity | object | `{}` | The scheduler affinity. |
| greptimedb-remote-compaction.scheduler.args | list | `[]` | The scheduler args. It's used to override the default args. |
| greptimedb-remote-compaction.scheduler.command | list | `[]` | The scheduler command. It's used to override the default command. |
| greptimedb-remote-compaction.scheduler.extraConfigData | string | `"executorManager:\n  removeInactiveExecutorsInterval: \"2s\"\n  expiration: \"5s\"\n"` | The scheduler extra config data. |
| greptimedb-remote-compaction.scheduler.image | object | `{"pullPolicy":"IfNotPresent","pullSecret":[],"registry":"Please set the registry","repository":"Please set the repository","tag":"Please set the tag"}` | The scheduler image. |
| greptimedb-remote-compaction.scheduler.image.pullPolicy | string | `"IfNotPresent"` | The scheduler image pull policy. |
| greptimedb-remote-compaction.scheduler.image.pullSecret | list | `[]` | The scheduler image pull secret. |
| greptimedb-remote-compaction.scheduler.image.registry | string | `"Please set the registry"` | The scheduler image registry. |
| greptimedb-remote-compaction.scheduler.image.repository | string | `"Please set the repository"` | The scheduler image repository. |
| greptimedb-remote-compaction.scheduler.image.tag | string | `"Please set the tag"` | The scheduler image tag. |
| greptimedb-remote-compaction.scheduler.logLevel | string | `"info"` | The scheduler log level. |
| greptimedb-remote-compaction.scheduler.nodeSelector | object | `{}` | The scheduler node selector. |
| greptimedb-remote-compaction.scheduler.podAnnotations | object | `{}` | The scheduler pod annotations. |
| greptimedb-remote-compaction.scheduler.podLabels | object | `{}` | The scheduler pod labels. |
| greptimedb-remote-compaction.scheduler.replicas | int | `1` | The scheduler replicas. |
| greptimedb-remote-compaction.scheduler.resources | object | `{"limits":{"cpu":"4","memory":"8Gi"},"requests":{"cpu":"500m","memory":"256Mi"}}` | The scheduler resources. |
| greptimedb-remote-compaction.scheduler.serviceAccount | object | `{"annotations":{},"create":true}` | The scheduler service account. |
| greptimedb-remote-compaction.scheduler.serviceAccount.annotations | object | `{}` | The annotations for scheduler service account |
| greptimedb-remote-compaction.scheduler.serviceAccount.create | bool | `true` | Create a service account for scheduler |
| greptimedb-remote-compaction.scheduler.servicePort | int | `10099` | The scheduler service port. |
| greptimedb-remote-compaction.scheduler.tolerations | list | `[]` | The scheduler tolerations. |
| grpcServicePort | int | `4001` | GreptimeDB grpc service port |
| httpServicePort | int | `4000` | GreptimeDB http service port |
| image.pullSecrets | list | `[]` | The image pull secrets |
| image.registry | string | `"docker.io"` | The image registry |
| image.repository | string | `"greptime/greptimedb"` | The image repository |
| image.tag | string | `"v1.3.3"` | The image tag |
| initializer.registry | string | `"docker.io"` | Initializer image registry |
| initializer.repository | string | `"greptime/greptimedb-initializer"` | Initializer image repository |
| initializer.tag | string | `"v1.3.0"` | Initializer image tag |
| jaeger-all-in-one.enableHttpOpenTelemetryCollector | bool | `true` | Enable the opentelemetry collector for jaeger-all-in-one and listen on port 4317. |
| jaeger-all-in-one.enableHttpZipkinCollector | bool | `true` | Enable the zipkin collector for jaeger-all-in-one and listen on port 9411. |
| jaeger-all-in-one.enabled | bool | `false` | Enable jaeger-all-in-one deployment. |
| jaeger-all-in-one.image | object | `{"pullPolicy":"IfNotPresent","repository":"jaegertracing/all-in-one","versionOverride":"latest"}` | The jaeger-all-in-one image configuration. |
| jaeger-all-in-one.image.pullPolicy | string | `"IfNotPresent"` | The jaeger-all-in-one image pull policy. |
| jaeger-all-in-one.image.repository | string | `"jaegertracing/all-in-one"` | The jaeger-all-in-one image repository. |
| jaeger-all-in-one.image.versionOverride | string | `"latest"` | The jaeger-all-in-one image tag. |
| jaeger-all-in-one.resources | object | `{}` | The resources configurations for the jaeger-all-in-one. |
| jaeger-all-in-one.service | object | `{"annotations":{},"port":16686,"type":"ClusterIP"}` | The jaeger-all-in-one service configuration. |
| jaeger-all-in-one.service.annotations | object | `{}` | The annotations for the service. |
| jaeger-all-in-one.service.port | int | `16686` | The service port. |
| jaeger-all-in-one.service.type | string | `"ClusterIP"` | The type of the service. |
| jaeger-all-in-one.volume | object | `{"className":"","enabled":true,"size":"3Gi"}` | The jaeger-all-in-one persistence configuration. |
| jaeger-all-in-one.volume.className | string | `""` | The storageclass for the jaeger-all-in-one. |
| jaeger-all-in-one.volume.enabled | bool | `true` | Whether to enable the persistence for jaeger-all-in-one. |
| jaeger-all-in-one.volume.size | string | `"3Gi"` | The storage size for the jaeger-all-in-one. |
| license.data | string | `""` | The license data. You can use `--set-file license.data=./license.txt` to set the license data. |
| license.enabled | bool | `false` | Enable enterprise features. |
| license.existingSecretName | string | `""` | The existing secret name to get the license. |
| license.mountFileName | string | `"current"` | The license file name. |
| license.mountPath | string | `"/greptime/license"` | The license file path to store the license info. |
| license.secretName | string | `""` | The secret name to store the license. If not set, it will use the ${release-name}-license. |
| logging | object | `{"filters":[],"format":"text","level":"info","logsDir":"/data/greptimedb/logs","maxLogDirSize":"0B","maxLogFiles":720,"onlyLogToStdout":false,"persistentWithData":false}` | Global logging configuration |
| logging.filters | list | `[]` | The log filters, use the syntax of `target[span\{field=value\}]=level` to filter the logs. |
| logging.format | string | `"text"` | The log format for greptimedb, only support "json" and "text" |
| logging.level | string | `"info"` | The log level for greptimedb, only support "debug", "info", "warn", "debug" |
| logging.logsDir | string | `"/data/greptimedb/logs"` | The logs directory for greptimedb |
| logging.maxLogDirSize | string | `"0B"` | The maximum total size of managed log files. Set to `0B` to disable. |
| logging.maxLogFiles | int | `720` | The maximum number of log files to retain. |
| logging.onlyLogToStdout | bool | `false` | Whether to log to stdout only |
| logging.persistentWithData | bool | `false` | indicates whether to persist the log with the datanode data storage. It **ONLY** works for the datanode component. |
| meta | object | `{"backendStorage":{"etcd":{},"mysql":{},"postgresql":{}},"configData":"","configFile":"","enableRegionFailover":false,"logging":{},"podTemplate":{"affinity":{},"annotations":{},"hostNetwork":false,"labels":{},"main":{"args":[],"command":[],"env":[],"envFrom":[],"extraArgs":[],"image":"","livenessProbe":{},"readinessProbe":{},"resources":{},"securityContext":{},"startupProbe":{},"volumeMounts":[]},"nodeSelector":{},"securityContext":{},"serviceAccount":{"annotations":{},"create":false},"tolerations":[],"volumes":[]},"rbac":{"create":false},"replicas":1,"tracing":{"enabled":false,"endpoint":"http://mycluster-monitor-standalone.default:4000/v1/otlp/v1/traces","exportProtocol":"http","sampleRatio":"1.0"}}` | Meta configure |
| meta.backendStorage | object | `{"etcd":{},"mysql":{},"postgresql":{}}` | Meta Backend storage configuration |
| meta.backendStorage.etcd | object | `{}` | Etcd backend storage configuration |
| meta.backendStorage.mysql | object | `{}` | MySQL backend storage configuration |
| meta.backendStorage.postgresql | object | `{}` | PostgreSQL backend storage configuration |
| meta.configData | string | `""` | Extra raw toml config data of meta. Skip if the `configFile` is used. |
| meta.configFile | string | `""` | Extra toml file of meta. |
| meta.enableRegionFailover | bool | `false` | Whether to enable region failover |
| meta.logging | object | `{}` | Logging configuration for meta, if not set, it will use the global logging configuration. |
| meta.podTemplate | object | `{"affinity":{},"annotations":{},"hostNetwork":false,"labels":{},"main":{"args":[],"command":[],"env":[],"envFrom":[],"extraArgs":[],"image":"","livenessProbe":{},"readinessProbe":{},"resources":{},"securityContext":{},"startupProbe":{},"volumeMounts":[]},"nodeSelector":{},"securityContext":{},"serviceAccount":{"annotations":{},"create":false},"tolerations":[],"volumes":[]}` | The pod template for meta |
| meta.podTemplate.affinity | object | `{}` | The pod affinity |
| meta.podTemplate.annotations | object | `{}` | The annotations to be created to the pod. |
| meta.podTemplate.hostNetwork | bool | `false` | Enable hostNetwork for the pod |
| meta.podTemplate.labels | object | `{}` | The labels to be created to the pod. |
| meta.podTemplate.main | object | `{"args":[],"command":[],"env":[],"envFrom":[],"extraArgs":[],"image":"","livenessProbe":{},"readinessProbe":{},"resources":{},"securityContext":{},"startupProbe":{},"volumeMounts":[]}` | The spec of main container |
| meta.podTemplate.main.args | list | `[]` | The arguments to be passed to the command |
| meta.podTemplate.main.command | list | `[]` | The command to be executed in the container |
| meta.podTemplate.main.env | list | `[]` | The environment variables for the container |
| meta.podTemplate.main.envFrom | list | `[]` | Environment variables from secrets or configmaps to add to the pod |
| meta.podTemplate.main.extraArgs | list | `[]` | The ExtraArgs specifies additional command-line arguments for the container entrypoint |
| meta.podTemplate.main.image | string | `""` | The meta image. |
| meta.podTemplate.main.livenessProbe | object | `{}` | The config for liveness probe of the main container |
| meta.podTemplate.main.readinessProbe | object | `{}` | The config for readiness probe of the main container |
| meta.podTemplate.main.securityContext | object | `{}` | The configurations for meta security context. |
| meta.podTemplate.main.startupProbe | object | `{}` | The config for startup probe of the main container |
| meta.podTemplate.main.volumeMounts | list | `[]` | The pod volumeMounts |
| meta.podTemplate.nodeSelector | object | `{}` | The pod node selector |
| meta.podTemplate.securityContext | object | `{}` | The configurations for meta security context. |
| meta.podTemplate.serviceAccount.annotations | object | `{}` | The annotations for meta serviceaccount |
| meta.podTemplate.serviceAccount.create | bool | `false` | Create a service account |
| meta.podTemplate.tolerations | list | `[]` | The pod tolerations |
| meta.podTemplate.volumes | list | `[]` | The pod volumes |
| meta.rbac | object | `{"create":false}` | Install role based access control |
| meta.replicas | int | `1` | Meta replicas |
| meta.tracing | object | `{"enabled":false,"endpoint":"http://mycluster-monitor-standalone.default:4000/v1/otlp/v1/traces","exportProtocol":"http","sampleRatio":"1.0"}` | Tracing configuration for meta, if not set, it will use the global tracing configuration. |
| meta.tracing.enabled | bool | `false` | Enable tracing. |
| meta.tracing.endpoint | string | `"http://mycluster-monitor-standalone.default:4000/v1/otlp/v1/traces"` | The OTLP tracing endpoint. |
| meta.tracing.exportProtocol | string | `"http"` | The OTLP tracing export protocol, only support "http" and "grpc". |
| meta.tracing.sampleRatio | string | `"1.0"` | SampleRatio is the percentage of tracing will be sampled and exported. Valid range `[0, 1]`, 1 means all traces are sampled, 0 means all traces are not sampled, the default value is 1. |
| monitoring | object | `{"enabled":false,"logsCollection":{"pipeline":{"data":""}},"standalone":{"base":{"affinity":{},"annotations":{},"hostNetwork":false,"imagePullSecrets":[],"labels":{},"main":{"args":[],"command":[],"env":[],"envFrom":[],"extraArgs":[],"image":"","livenessProbe":{},"readinessProbe":{},"resources":{},"securityContext":{},"startupProbe":{},"volumeMounts":[]},"nodeSelector":{},"securityContext":{},"serviceAccountName":"","tolerations":[],"volumes":[]},"datanodeStorage":{"dataHome":"/data/greptimedb","fs":{"annotations":{},"labels":{},"mountPath":"/data/greptimedb","storageClassName":null,"storageRetainPolicy":"Retain","storageSize":"30Gi","useEmptyDir":false}},"objectStorage":{"azblob":{},"cache":{},"credentials":{"existingSecretName":""},"gcs":{},"oss":{},"s3":{}}},"ttl":"30d","vector":{"registry":"docker.io","repository":"timberio/vector","tag":"0.49.0-debian"}}` | The monitoring bootstrap configuration |
| monitoring.enabled | bool | `false` | Enable monitoring |
| monitoring.logsCollection | object | `{"pipeline":{"data":""}}` | Configure the logs collection |
| monitoring.logsCollection.pipeline | object | `{"data":""}` | The greptimedb pipeline for logs collection |
| monitoring.standalone | object | `{"base":{"affinity":{},"annotations":{},"hostNetwork":false,"imagePullSecrets":[],"labels":{},"main":{"args":[],"command":[],"env":[],"envFrom":[],"extraArgs":[],"image":"","livenessProbe":{},"readinessProbe":{},"resources":{},"securityContext":{},"startupProbe":{},"volumeMounts":[]},"nodeSelector":{},"securityContext":{},"serviceAccountName":"","tolerations":[],"volumes":[]},"datanodeStorage":{"dataHome":"/data/greptimedb","fs":{"annotations":{},"labels":{},"mountPath":"/data/greptimedb","storageClassName":null,"storageRetainPolicy":"Retain","storageSize":"30Gi","useEmptyDir":false}},"objectStorage":{"azblob":{},"cache":{},"credentials":{"existingSecretName":""},"gcs":{},"oss":{},"s3":{}}}` | Configure the standalone instance for storing monitoring data |
| monitoring.standalone.base | object | `{"affinity":{},"annotations":{},"hostNetwork":false,"imagePullSecrets":[],"labels":{},"main":{"args":[],"command":[],"env":[],"envFrom":[],"extraArgs":[],"image":"","livenessProbe":{},"readinessProbe":{},"resources":{},"securityContext":{},"startupProbe":{},"volumeMounts":[]},"nodeSelector":{},"securityContext":{},"serviceAccountName":"","tolerations":[],"volumes":[]}` | The pod template for the monitoring standalone |
| monitoring.standalone.base.affinity | object | `{}` | The pod affinity |
| monitoring.standalone.base.annotations | object | `{}` | The annotations to be created to the pod |
| monitoring.standalone.base.hostNetwork | bool | `false` | Enable hostNetwork for the pod |
| monitoring.standalone.base.imagePullSecrets | list | `[]` | The image pull secrets |
| monitoring.standalone.base.labels | object | `{}` | The labels to be created to the pod |
| monitoring.standalone.base.main | object | `{"args":[],"command":[],"env":[],"envFrom":[],"extraArgs":[],"image":"","livenessProbe":{},"readinessProbe":{},"resources":{},"securityContext":{},"startupProbe":{},"volumeMounts":[]}` | The spec of main container |
| monitoring.standalone.base.main.args | list | `[]` | The arguments to be passed to the command |
| monitoring.standalone.base.main.command | list | `[]` | The command to be executed in the container |
| monitoring.standalone.base.main.env | list | `[]` | The environment variables for the container |
| monitoring.standalone.base.main.envFrom | list | `[]` | Environment variables from secrets or configmaps to add to the container |
| monitoring.standalone.base.main.extraArgs | list | `[]` | The ExtraArgs specifies additional command-line arguments for the container entrypoint |
| monitoring.standalone.base.main.image | string | `""` | The standalone image, if not set, it will use the cluster image. |
| monitoring.standalone.base.main.livenessProbe | object | `{}` | The config for liveness probe of the main container |
| monitoring.standalone.base.main.readinessProbe | object | `{}` | The config for readiness probe of the main container |
| monitoring.standalone.base.main.resources | object | `{}` | The resource requirements of the main container |
| monitoring.standalone.base.main.securityContext | object | `{}` | The configurations for the main container security context |
| monitoring.standalone.base.main.startupProbe | object | `{}` | The config for startup probe of the main container |
| monitoring.standalone.base.main.volumeMounts | list | `[]` | The pod volumeMounts |
| monitoring.standalone.base.nodeSelector | object | `{}` | The pod node selector |
| monitoring.standalone.base.securityContext | object | `{}` | The pod security context |
| monitoring.standalone.base.serviceAccountName | string | `""` | The service account name for the pod |
| monitoring.standalone.base.tolerations | list | `[]` | The pod tolerations |
| monitoring.standalone.base.volumes | list | `[]` | The pod volumes |
| monitoring.standalone.datanodeStorage.dataHome | string | `"/data/greptimedb"` | The dataHome directory, default is "/data/greptimedb/" |
| monitoring.standalone.datanodeStorage.fs.annotations | object | `{}` | The annotations for the PVC that will be created |
| monitoring.standalone.datanodeStorage.fs.labels | object | `{}` | The labels for the PVC that will be created |
| monitoring.standalone.datanodeStorage.fs.mountPath | string | `"/data/greptimedb"` | The data directory of the storage, default is "/data/greptimedb" |
| monitoring.standalone.datanodeStorage.fs.storageClassName | string | `nil` | Storage class for datanode persistent volume |
| monitoring.standalone.datanodeStorage.fs.storageRetainPolicy | string | `"Retain"` | Storage retain policy for datanode persistent volume |
| monitoring.standalone.datanodeStorage.fs.storageSize | string | `"30Gi"` | Storage size for datanode persistent volume |
| monitoring.standalone.datanodeStorage.fs.useEmptyDir | bool | `false` | The useEmptyDir is a flag to indicate whether to use an empty dir. |
| monitoring.standalone.objectStorage.azblob | object | `{}` | Configure to use azblob storage. |
| monitoring.standalone.objectStorage.cache | object | `{}` | Configure to object storage cache. |
| monitoring.standalone.objectStorage.credentials | object | `{"existingSecretName":""}` | The credentials for the object storage. If not set, the storage uses the default credentials (e.g., IRSA). |
| monitoring.standalone.objectStorage.credentials.existingSecretName | string | `""` | The existing secret name to get the credentials. |
| monitoring.standalone.objectStorage.gcs | object | `{}` | Configure to use gcs storage. |
| monitoring.standalone.objectStorage.oss | object | `{}` | Configure to use oss storage. |
| monitoring.standalone.objectStorage.s3 | object | `{}` | Configure to use s3 storage. |
| monitoring.ttl | string | `"30d"` | The default retention time for monitoring data |
| monitoring.vector | object | `{"registry":"docker.io","repository":"timberio/vector","tag":"0.49.0-debian"}` | Configure vector for logs and metrics collection. |
| monitoring.vector.registry | string | `"docker.io"` | vector image registry |
| monitoring.vector.repository | string | `"timberio/vector"` | vector image repository |
| monitoring.vector.tag | string | `"0.49.0-debian"` | vector image tag |
| mysqlServicePort | int | `4002` | GreptimeDB mysql service port |
| objectStorage | object | `{"azblob":{},"cache":{},"gcs":{},"oss":{},"s3":{}}` | Configure to object storage |
| postgresServicePort | int | `4003` | GreptimeDB postgres service port |
| prometheusMonitor | object | `{"enabled":false,"interval":"30s","labels":{"release":"prometheus"}}` | Configure to prometheus PodMonitor |
| prometheusMonitor.enabled | bool | `false` | Create PodMonitor resource for scraping metrics using PrometheusOperator |
| prometheusMonitor.interval | string | `"30s"` | Interval at which metrics should be scraped |
| prometheusMonitor.labels | object | `{"release":"prometheus"}` | Add labels to the PodMonitor |
| prometheusRule | object | `{"annotations":{},"enabled":false,"labels":{},"namespace":"","rules":[]}` | Configure to PrometheusRule |
| prometheusRule.annotations | object | `{}` | Additional annotations for the rules PrometheusRule resource |
| prometheusRule.enabled | bool | `false` | If enabled, create PrometheusRule resource |
| prometheusRule.labels | object | `{}` | Additional labels for the rules PrometheusRule resource |
| prometheusRule.namespace | string | `""` | The namespace of prometheus rules |
| prometheusRule.rules | list | `[]` | The prometheus rules |
| remoteWal | object | `{"enabled":false,"kafka":{"brokerEndpoints":[],"sasl":{},"tls":{}}}` | Configure to remote wal |
| remoteWal.enabled | bool | `false` | Enable remote wal |
| remoteWal.kafka | object | `{"brokerEndpoints":[],"sasl":{},"tls":{}}` | The remote wal type, only support kafka now. |
| remoteWal.kafka.brokerEndpoints | list | `[]` | The kafka broker endpoints |
| remoteWal.kafka.sasl | object | `{}` | The kafka SASL authentication settings. Use either plaintext username/password or secretRef. |
| remoteWal.kafka.tls | object | `{}` | The kafka TLS settings. Set to {} to use system CA certificates. |
| slowQuery | object | `{"enabled":true,"recordType":"system_table","sampleRatio":"1.0","threshold":"30s","ttl":"30d"}` | The slow query log configuration. |
| slowQuery.enabled | bool | `true` | Enable slow query log. |
| slowQuery.recordType | string | `"system_table"` | The record type of slow query log. |
| slowQuery.sampleRatio | string | `"1.0"` | Sample ratio of slow query log. |
| slowQuery.threshold | string | `"30s"` | The threshold of slow query log in seconds. |
| slowQuery.ttl | string | `"30d"` | The TTL of slow query system table. |
| tracing | object | `{"enabled":false,"endpoint":"http://mycluster-monitor-standalone.default:4000/v1/otlp/v1/traces","exportProtocol":"http","sampleRatio":"1.0"}` | Global tracing configuration |
| tracing.enabled | bool | `false` | Enable tracing. |
| tracing.endpoint | string | `"http://mycluster-monitor-standalone.default:4000/v1/otlp/v1/traces"` | The OTLP tracing endpoint. |
| tracing.exportProtocol | string | `"http"` | The OTLP tracing export protocol, only support "http" and "grpc". |
| tracing.sampleRatio | string | `"1.0"` | SampleRatio is the percentage of tracing will be sampled and exported. Valid range `[0, 1]`, 1 means all traces are sampled, 0 means all traces are not sampled, the default value is 1. |
