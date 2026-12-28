#!/bin/sh
set -eu
cd /etc/console
request() {
  if [ -n "${MONITOR_USERNAME:-}" ]; then
    set -- --user "$MONITOR_USERNAME:$MONITOR_PASSWORD" "$@"
  fi
  curl --silent --show-error --connect-timeout 5 --max-time 30 "$@"
}

request --fail-with-body --data-urlencode sql@table.sql "$MONITOR_URL/v1/sql?db=public"
pipeline="$MONITOR_URL/v1/events/pipelines/dashboard-console-logs?db=public"
# GreptimeDB returns HTTP 400 for an unknown pipeline. Do not create a new
# pipeline version on each upgrade or on auth/network errors.
status=$(request -o /tmp/pipeline-response -w '%{http_code}' "$pipeline")
case "$status" in
  200) exit 0 ;;
  400|404) grep -qi 'pipeline not found' /tmp/pipeline-response || exit 1 ;;
  *) echo "Pipeline lookup failed (HTTP $status)" >&2; exit 1 ;;
esac
request --fail-with-body -F 'file=@pipeline.yaml' "$pipeline"
