-- 08_monitoring_mart_fix.sql
-- Purpose: Fix data_quality_checks to return exactly one row per check

DROP TABLE IF EXISTS mart.data_quality_checks;

CREATE TABLE mart.data_quality_checks AS
WITH base AS (
  SELECT * FROM stg.customer_shopping_behavior
),
dup AS (
  SELECT COALESCE(SUM(dup_count - 1), 0) AS duplicate_excess_rows
  FROM (
    SELECT COUNT(*) AS dup_count
    FROM base
    GROUP BY customer_id, item_purchased, purchase_amount_usd, review_rating, season, location
    HAVING COUNT(*) > 1
  ) d
),
metrics AS (
  SELECT
    COUNT(*)::numeric                                         AS row_count,
    AVG(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END)::numeric(12,6) AS missing_customer_id_rate,
    AVG(CASE WHEN purchase_amount_usd IS NULL THEN 1 ELSE 0 END)::numeric(12,6) AS missing_purchase_amount_rate,
    AVG(CASE WHEN age IS NULL THEN 0 WHEN age < 10 OR age > 100 THEN 1 ELSE 0 END)::numeric(12,6) AS age_out_of_range_rate,
    AVG(CASE WHEN purchase_amount_usd IS NULL THEN 0 WHEN purchase_amount_usd < 0 OR purchase_amount_usd > 1000 THEN 1 ELSE 0 END)::numeric(12,6) AS purchase_amount_out_of_range_rate,
    AVG(CASE WHEN review_rating IS NULL THEN 0 WHEN review_rating < 0 OR review_rating > 5 THEN 1 ELSE 0 END)::numeric(12,6) AS review_rating_out_of_range_rate,
    (SELECT duplicate_excess_rows FROM dup)::numeric(12,6) / NULLIF(COUNT(*)::numeric, 0)          AS duplicate_record_rate,
    COUNT(DISTINCT customer_id)::numeric                      AS distinct_customers,
    COUNT(DISTINCT item_purchased)::numeric                   AS distinct_items
  FROM base
),
checks AS (
  SELECT 'stg_row_count' AS check_name, row_count AS check_value, NULL::numeric AS threshold_min, NULL::numeric AS threshold_max FROM metrics
  UNION ALL SELECT 'missing_customer_id_rate', missing_customer_id_rate, 0, 0.001 FROM metrics
  UNION ALL SELECT 'missing_purchase_amount_rate', missing_purchase_amount_rate, 0, 0.05 FROM metrics
  UNION ALL SELECT 'age_out_of_range_rate', age_out_of_range_rate, 0, 0.01 FROM metrics
  UNION ALL SELECT 'purchase_amount_out_of_range_rate', purchase_amount_out_of_range_rate, 0, 0.01 FROM metrics
  UNION ALL SELECT 'review_rating_out_of_range_rate', review_rating_out_of_range_rate, 0, 0.01 FROM metrics
  UNION ALL SELECT 'duplicate_record_rate', duplicate_record_rate, 0, 0.01 FROM metrics
  UNION ALL SELECT 'distinct_customers', distinct_customers, NULL, NULL FROM metrics
  UNION ALL SELECT 'distinct_items', distinct_items, NULL, NULL FROM metrics
)
SELECT
  NOW()::timestamptz AS captured_at,
  check_name,
  check_value,
  threshold_min,
  threshold_max,
  CASE
    WHEN threshold_min IS NULL AND threshold_max IS NULL THEN NULL
    WHEN threshold_min IS NOT NULL AND check_value < threshold_min THEN false
    WHEN threshold_max IS NOT NULL AND check_value > threshold_max THEN false
    ELSE true
  END AS pass
FROM checks;
