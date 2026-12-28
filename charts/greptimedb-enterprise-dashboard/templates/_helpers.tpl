{{/*
Expand the name of the chart.
*/}}
{{- define "enterprise-dashboard.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "enterprise-dashboard.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "enterprise-dashboard.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "enterprise-dashboard.labels" -}}
helm.sh/chart: {{ include "enterprise-dashboard.chart" . }}
{{ include "enterprise-dashboard.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "enterprise-dashboard.selectorLabels" -}}
app.kubernetes.io/name: {{ include "enterprise-dashboard.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "enterprise-dashboard.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "enterprise-dashboard.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/* An explicit opt-out in the application config takes precedence as well. */}}
{{- define "enterprise-dashboard.consoleEnabled" -}}
{{- $config := fromYaml .Values.config -}}
{{- if and .Values.consoleLogs.enabled (dig "consoleLog" "enabled" true $config) }}true{{ end -}}
{{- end -}}

{{- define "enterprise-dashboard.consoleDir" -}}
{{- dig "consoleLog" "logDir" "" (fromYaml .Values.config) | default "/data/dashboard/console-logs" -}}
{{- end -}}

{{/* Accept both the original chart layout and the current apiserver settings layout. */}}
{{- define "enterprise-dashboard.monitorUrl" -}}
{{- $instances := (fromYaml .Values.config).provisionedInstances | default list -}}
{{- $instance := first $instances | default dict -}}
{{- $settings := $instance.settings | default $instance -}}
{{- $url := .Values.consoleLogs.monitorUrl | default (dig "monitoring" "greptimedb" "url" "" $settings) -}}
{{- if include "enterprise-dashboard.consoleEnabled" . -}}
{{- trimSuffix "/" $url -}}
{{- end -}}
{{- end -}}

{{- define "enterprise-dashboard.consoleName" -}}
{{- printf "%s-console" (include "enterprise-dashboard.fullname" . | trunc 45 | trimSuffix "-") -}}
{{- end -}}

{{- define "enterprise-dashboard.consoleEnv" -}}
- name: MONITOR_URL
  value: {{ include "enterprise-dashboard.monitorUrl" . | quote }}
{{- with .Values.consoleLogs.existingSecret }}
{{- range $key := list "username" "password" }}
- name: MONITOR_{{ $key | upper }}
  valueFrom:
    secretKeyRef:
      name: {{ $.Values.consoleLogs.existingSecret | quote }}
      key: {{ $key }}
{{- end }}
{{- end }}
{{- end -}}
