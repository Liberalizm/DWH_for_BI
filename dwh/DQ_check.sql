CREATE TABLE IF NOT EXISTS dq.data_quality_issues (
  issue_id      BIGSERIAL PRIMARY KEY,
  issue_ts      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  check_name    TEXT NOT NULL,
  severity      TEXT NOT NULL CHECK (severity IN ('WARN', 'ERROR')),
  entity        TEXT NOT NULL,
  record_key    TEXT,
  details       TEXT
);

CREATE INDEX IF NOT EXISTS ix_dq_issues_ts ON dq.data_quality_issues(issue_ts);
CREATE INDEX IF NOT EXISTS ix_dq_issues_check ON dq.data_quality_issues(check_name);