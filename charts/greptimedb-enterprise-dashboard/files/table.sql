CREATE TABLE IF NOT EXISTS public."_gt_console_logs" (
  "time" TIMESTAMP(9) NOT NULL,
  "event_id" STRING,
  "instance" STRING,
  "user" STRING,
  "identity" STRING,
  "client_ip" STRING,
  "category" STRING,
  "action" STRING,
  "resource" STRING,
  "status" STRING,
  "http_status" BIGINT,
  "auth_method" STRING,
  "detail" STRING,
  TIME INDEX ("time"),
  PRIMARY KEY ("instance", "category", "action", "status")
) WITH (append_mode = 'true', ttl = '{{ .Values.consoleLogs.ttlDays | int }}d');
