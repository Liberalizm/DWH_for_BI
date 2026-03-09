CREATE OR REPLACE PROCEDURE dq.sp_run_data_quality_checks()
LANGUAGE plpgsql
AS $$
BEGIN
  -- Optionally keep history; if you want "latest only", uncomment next line:
  -- TRUNCATE TABLE dq.data_quality_issues;

  -- (1) Duplicate transaction events (logical duplicates)
  INSERT INTO dq.data_quality_issues (check_name, severity, entity, record_key, details)
  SELECT
    'transactions_duplicate_event' AS check_name,
    'WARN' AS severity,
    'crm.raw_transactions' AS entity,
    CONCAT('sub_id=', sub_id, '|tx_date=', tx_date, '|status=', status) AS record_key,
    CONCAT('Duplicate events found: ', COUNT(*), ' rows share same (sub_id, tx_date, status).') AS details
  FROM crm.raw_transactions
  GROUP BY sub_id, tx_date, status
  HAVING COUNT(*) > 1;

  -- (2) Orphan transactions (sub_id not found in subscriptions)
  INSERT INTO dq.data_quality_issues (check_name, severity, entity, record_key, details)
  SELECT
    'transactions_orphan_subscription',
    'ERROR',
    'crm.raw_transactions',
    CONCAT('tx_id=', rt.tx_id),
    CONCAT('Transaction refers to missing subscription sub_id=', rt.sub_id)
  FROM crm.raw_transactions rt
  LEFT JOIN crm.raw_subscriptions rs
    ON rs.sub_id = rt.sub_id
  WHERE rs.sub_id IS NULL;

  -- (3) Orphan subscriptions (customer_id not found)
  INSERT INTO dq.data_quality_issues (check_name, severity, entity, record_key, details)
  SELECT
    'subscriptions_orphan_customer',
    'ERROR',
    'crm.raw_subscriptions',
    CONCAT('sub_id=', rs.sub_id),
    CONCAT('Subscription refers to missing customer customer_id=', rs.customer_id)
  FROM crm.raw_subscriptions rs
  LEFT JOIN crm.raw_customers rc
    ON rc.customer_id = rs.customer_id
  WHERE rc.customer_id IS NULL;

  -- (4) Bad date ranges on subscriptions
  INSERT INTO dq.data_quality_issues (check_name, severity, entity, record_key, details)
  SELECT
    'subscriptions_bad_date_range',
    'ERROR',
    'crm.raw_subscriptions',
    CONCAT('sub_id=', sub_id),
    CONCAT('end_date (', end_date, ') is earlier than start_date (', start_date, ')')
  FROM crm.raw_subscriptions
  WHERE end_date IS NOT NULL
    AND end_date < start_date;

  -- (5) Non-positive amounts
  INSERT INTO dq.data_quality_issues (check_name, severity, entity, record_key, details)
  SELECT
    'subscriptions_non_positive_amount',
    'ERROR',
    'crm.raw_subscriptions',
    CONCAT('sub_id=', sub_id),
    CONCAT('amount is non-positive: ', amount)
  FROM crm.raw_subscriptions
  WHERE amount <= 0;

END;
$$;