# greptimedb-remote-compaction

Remote compaction components (scheduler, compactor) for GreptimeDB Enterprise.

![Version: 0.3.0](https://img.shields.io/badge/Version-0.3.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: 0.1.0](https://img.shields.io/badge/AppVersion-0.1.0-informational?style=flat-square)

## Overview

This chart is used to deploy the remote compaction components (remote-job-scheduler and compactor) for [GreptimeDB Enterprise](https://greptime.com/product/enterprise).

## Use a Metasrv-hosted Scheduler

Enable the Scheduler plugin on Metasrv and remote scheduling on the Datanodes. Each Scheduler must advertise an endpoint reachable from the Datanodes. For a monitored cluster named `basic`, save the following as `remote-compaction.yaml`:

```yaml
scheduler:
  mode: metasrv
compactor:
  replicas: 2
  monitoring:
    enabled: true
    existingVectorConfigMap: vector-config  # Use the ConfigMap mounted by the Datanodes.
```

When installing this chart separately from the database, choose a new Helm release name and point it at the existing Meta Service. Reuse your Compactor image, license mounts and object storage values in `compactor-site.yaml`. The storage bucket and root must match the Datanodes.

```console
helm upgrade --install workers greptime/greptimedb-remote-compaction \
  --namespace mycluster \
  -f compactor-site.yaml -f remote-compaction.yaml \
  --set 'compactor.metasrvAddrs[0]=basic-meta:3002'
kubectl -n mycluster rollout status deployment/workers-compactor
```

When the chart is a dependency of the cluster release, nest the example under `greptimedb-remote-compaction` and set its `enabled` value to `true`. The chart derives `<release>-meta:3002`. Supply `compactor.metasrvAddrs` only for a different endpoint. If you override `compactor.args`, include the discovery argument yourself.

After a remote compaction, run these queries in the monitoring database. Match the job ID in the Compactor log to the Scheduler dispatch log.

```sql
SELECT pod, message FROM _gt_logs
WHERE role = 'compactor' AND message LIKE 'Execute the compaction job%successfully'
ORDER BY timestamp DESC LIMIT 5;

SELECT pod, max(greptime_value) AS slots FROM greptime_compactor_max_background_jobs
WHERE namespace = 'mycluster' GROUP BY pod;
```

The default `standalone` mode deploys the Scheduler from this chart. Scaling its replicas to zero keeps that mode selected.

## Send compactor logs and metrics to cluster self-monitoring

Deploy in the monitored cluster's namespace and reference the same Vector ConfigMap as a monitored Datanode Pod. The ConfigMap must contain `vector.yaml`. Use a compactor image that serves the internal HTTP listener on port 4000.

```yaml
compactor:
  monitoring:
    enabled: true
    existingVectorConfigMap: <cluster-vector-configmap>
```

The sidecar reads JSON logs from the compactor's log volume and scrapes the Pod's `/metrics` endpoint. The referenced Vector configuration supplies the destination, pipeline and cluster labels. Filter logs by `role = 'compactor'` and check `greptime_compactor_max_background_jobs` by Pod in the monitoring database. Kubernetes probes use `/health` and `/ready` on the same internal HTTP port.

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| compactor | object | `{"affinity":{},"args":[],"command":[],"extraConfigData":"","heartbeatInterval":"5s","image":{"pullPolicy":"IfNotPresent","pullSecret":[],"registry":"Please set the registry","repository":"Please set the repository","tag":"Please set the tag"},"logging":{"format":"text","level":"info"},"maxBackgroundJobs":4,"metasrvAddrs":[],"monitoring":{"enabled":false,"existingVectorConfigMap":"","vector":{"registry":"docker.io","repository":"timberio/vector","resources":{},"tag":"0.49.0-debian"}},"nodeSelector":{},"objectStorage":{"azblob":{},"gcs":{},"oss":{},"s3":{}},"podAnnotations":{},"podLabels":{},"replicas":1,"resources":{"limits":{"cpu":"4","memory":"8Gi"},"requests":{"cpu":"500m","memory":"256Mi"}},"serviceAccount":{"annotations":{},"create":true},"tolerations":[]}` | The compactor configuration. |
| compactor.affinity | object | `{}` | The compactor affinity. |
| compactor.args | list | `[]` | The compactor args. It's used to override the default args. |
| compactor.command | list | `[]` | The compactor command. It's used to override the default command. |
| compactor.extraConfigData | string | `""` | The compactor config data. |
| compactor.heartbeatInterval | string | `"5s"` | The compactor heartbeat interval. |
| compactor.image | object | `{"pullPolicy":"IfNotPresent","pullSecret":[],"registry":"Please set the registry","repository":"Please set the repository","tag":"Please set the tag"}` | The compactor image. |
| compactor.image.pullPolicy | string | `"IfNotPresent"` | The compactor image pull policy. |
| compactor.image.pullSecret | list | `[]` | The compactor image pull secret. |
| compactor.image.registry | string | `"Please set the registry"` | The compactor image registry. |
| compactor.image.repository | string | `"Please set the repository"` | The compactor image repository. |
| compactor.image.tag | string | `"Please set the tag"` | The compactor image tag. |
| compactor.maxBackgroundJobs | int | `4` | The compactor max background jobs. |
| compactor.metasrvAddrs | list | `[]` | Override the Metasrv gRPC seeds in metasrv mode. Defaults to <release>-meta:3002. |
| compactor.monitoring.enabled | bool | `false` | Collect each compactor's logs and metrics with the cluster's Vector configuration. |
| compactor.monitoring.existingVectorConfigMap | string | `""` | Name of the cluster's Vector ConfigMap in this release's namespace. |
| compactor.monitoring.vector.registry | string | `"docker.io"` | Vector image registry. |
| compactor.monitoring.vector.repository | string | `"timberio/vector"` | Vector image repository. |
| compactor.monitoring.vector.resources | object | `{}` | Vector container resource requests and limits. |
| compactor.monitoring.vector.tag | string | `"0.49.0-debian"` | Vector image tag. |
| compactor.nodeSelector | object | `{}` | The compactor node selector. |
| compactor.objectStorage | object | `{"azblob":{},"gcs":{},"oss":{},"s3":{}}` | Configure to object storage |
| compactor.podAnnotations | object | `{}` | The compactor pod annotations. |
| compactor.podLabels | object | `{}` | The compactor pod labels. |
| compactor.replicas | int | `1` | The compactor replicas. |
| compactor.resources | object | `{"limits":{"cpu":"4","memory":"8Gi"},"requests":{"cpu":"500m","memory":"256Mi"}}` | The compactor resources. |
| compactor.serviceAccount | object | `{"annotations":{},"create":true}` | The compactor service account. |
| compactor.serviceAccount.annotations | object | `{}` | The annotations for compactor service account |
| compactor.serviceAccount.create | bool | `true` | Create a service account for compactor |
| compactor.tolerations | list | `[]` | The compactor tolerations. |
| scheduler.affinity | object | `{}` | The scheduler affinity. |
| scheduler.args | list | `[]` | The scheduler args. It's used to override the default args. |
| scheduler.command | list | `[]` | The scheduler command. It's used to override the default command. |
| scheduler.extraConfigData | string | `"executorManager:\n  removeInactiveExecutorsInterval: \"2s\"\n  expiration: \"5s\"\n"` | The scheduler extra config data. |
| scheduler.image | object | `{"pullPolicy":"IfNotPresent","pullSecret":[],"registry":"Please set the registry","repository":"Please set the repository","tag":"Please set the tag"}` | The scheduler image. |
| scheduler.image.pullPolicy | string | `"IfNotPresent"` | The scheduler image pull policy. |
| scheduler.image.pullSecret | list | `[]` | The scheduler image pull secret. |
| scheduler.image.registry | string | `"Please set the registry"` | The scheduler image registry. |
| scheduler.image.repository | string | `"Please set the repository"` | The scheduler image repository. |
| scheduler.image.tag | string | `"Please set the tag"` | The scheduler image tag. |
| scheduler.logLevel | string | `"info"` | The scheduler log level. |
| scheduler.mode | string | `"standalone"` | Where the Scheduler runs: standalone or metasrv. |
| scheduler.nodeSelector | object | `{}` | The scheduler node selector. |
| scheduler.podAnnotations | object | `{}` | The scheduler pod annotations. |
| scheduler.podLabels | object | `{}` | The scheduler pod labels. |
| scheduler.replicas | int | `1` | The scheduler replicas. |
| scheduler.resources | object | `{"limits":{"cpu":"4","memory":"8Gi"},"requests":{"cpu":"500m","memory":"256Mi"}}` | The scheduler resources. |
| scheduler.serviceAccount | object | `{"annotations":{},"create":true}` | The scheduler service account. |
| scheduler.serviceAccount.annotations | object | `{}` | The annotations for scheduler service account |
| scheduler.serviceAccount.create | bool | `true` | Create a service account for scheduler |
| scheduler.servicePort | int | `10099` | The scheduler service port. |
| scheduler.tolerations | list | `[]` | The scheduler tolerations. |
