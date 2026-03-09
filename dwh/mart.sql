CREATE OR REPLACE VIEW mart.dm_sales_performance AS
WITH successful_payments AS (
  SELECT
    sub_id,
    COUNT(*) AS total_successful_payments
  FROM dwh.v_transactions_deduped
  WHERE status = 'Success'
  GROUP BY sub_id
)
SELECT
  rs.sub_id,
  rc.company_name AS customer_name,
  rc.country AS customer_country,

  rs.plan_type,
  rs.start_date,
  rs.end_date,

  (COALESCE(rs.end_date, CURRENT_DATE) - rs.start_date) AS subscription_duration_days,

  COALESCE(sp.total_successful_payments, 0) AS total_successful_payments,

  rs.amount
FROM crm.raw_subscriptions rs
JOIN crm.raw_customers rc
  ON rc.customer_id = rs.customer_id
LEFT JOIN successful_payments sp
  ON sp.sub_id = rs.sub_id;