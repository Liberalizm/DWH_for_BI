WITH successful_tx_months AS (
  SELECT DISTINCT
    t.sub_id,
    date_trunc('month', t.tx_date)::date AS revenue_month
  FROM dwh.v_transactions_deduped t
  WHERE t.status = 'Success'
),
customer_monthly_revenue AS (
  SELECT
    rs.customer_id,
    stm.revenue_month,
    SUM(
      CASE
        WHEN rs.plan_type = 'Annual'  THEN rs.amount / 12.0
        WHEN rs.plan_type = 'Monthly' THEN rs.amount
        ELSE 0
      END
    ) AS revenue_amount
  FROM crm.raw_subscriptions rs
  JOIN successful_tx_months stm
    ON stm.sub_id = rs.sub_id
   AND stm.revenue_month >= date_trunc('month', rs.start_date)::date
   AND (
        rs.end_date IS NULL
        OR stm.revenue_month <= date_trunc('month', rs.end_date)::date
   )
  GROUP BY rs.customer_id, stm.revenue_month
),
customer_bounds AS (
  SELECT
    c.customer_id,
    c.company_name,
    c.signup_date,
    date_trunc('month', c.signup_date)::date AS signup_month,
    COALESCE(MAX(cmr.revenue_month), date_trunc('month', c.signup_date)::date) AS last_month
  FROM crm.raw_customers c
  LEFT JOIN customer_monthly_revenue cmr
    ON cmr.customer_id = c.customer_id
  GROUP BY c.customer_id, c.company_name, c.signup_date
),
customer_month_series AS (
  SELECT
    cb.customer_id,
    cb.company_name,
    cb.signup_date,
    gs.month::date AS month
  FROM customer_bounds cb
  CROSS JOIN LATERAL generate_series(cb.signup_month, cb.last_month, interval '1 month') AS gs(month)
),
ltv_monthly AS (
  SELECT
    cms.customer_id,
    cms.company_name,
    cms.signup_date,
    cms.month,
    COALESCE(cmr.revenue_amount, 0) AS revenue_amount
  FROM customer_month_series cms
  LEFT JOIN customer_monthly_revenue cmr
    ON cmr.customer_id = cms.customer_id
   AND cmr.revenue_month = cms.month
)
SELECT
  customer_id,
  company_name,
  signup_date,
  month,
  ROUND(revenue_amount::numeric, 2) AS revenue_in_month,
  ROUND(
    SUM(revenue_amount) OVER (
      PARTITION BY customer_id
      ORDER BY month
      ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    )::numeric,
    2
  ) AS cumulative_ltv
FROM ltv_monthly
ORDER BY customer_id, month;