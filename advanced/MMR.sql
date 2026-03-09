WITH successful_tx_months AS (
  SELECT DISTINCT
    t.sub_id,
    date_trunc('month', t.tx_date)::date AS revenue_month
  FROM dwh.v_transactions_deduped t
  WHERE t.status = 'Success'
),
subscription_monthly_revenue AS (
  SELECT
    rs.sub_id,
    stm.revenue_month,
    CASE
      WHEN rs.plan_type = 'Annual'  THEN rs.amount / 12.0
      WHEN rs.plan_type = 'Monthly' THEN rs.amount
      ELSE NULL
    END AS mrr_amount
  FROM crm.raw_subscriptions rs
  JOIN successful_tx_months stm
    ON stm.sub_id = rs.sub_id
   AND stm.revenue_month >= date_trunc('month', rs.start_date)::date
   AND (
        rs.end_date IS NULL
        OR stm.revenue_month <= date_trunc('month', rs.end_date)::date
   )
)
SELECT
  revenue_month,
  ROUND(SUM(mrr_amount)::numeric, 2) AS mrr
FROM subscription_monthly_revenue
GROUP BY revenue_month
ORDER BY revenue_month;