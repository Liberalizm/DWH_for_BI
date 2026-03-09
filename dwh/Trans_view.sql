CREATE OR REPLACE VIEW dwh.v_transactions_deduped AS
WITH ranked AS (
  SELECT
    rt.*,
    ROW_NUMBER() OVER (
      PARTITION BY rt.sub_id, rt.tx_date, rt.status
      ORDER BY rt.tx_id
    ) AS rn
  FROM crm.raw_transactions rt
)
SELECT
  tx_id,
  sub_id,
  tx_date,
  status
FROM ranked
WHERE rn = 1;