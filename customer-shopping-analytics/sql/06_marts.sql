-- 06_marts.sql
-- Purpose: Create dashboard-ready aggregate tables (marts).

DROP TABLE IF EXISTS mart.category_performance;
DROP TABLE IF EXISTS mart.promo_discount_lift;
DROP TABLE IF EXISTS mart.customer_segments;

-- 1) Category performance mart
CREATE TABLE mart.category_performance AS
SELECT
  c.category,
  COUNT(*)                                  AS records,
  AVG(f.purchase_amount_usd)                AS avg_purchase_amount,
  PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY f.purchase_amount_usd) AS median_purchase_amount,
  AVG(f.review_rating)                      AS avg_review_rating,
  AVG(CASE WHEN f.subscription_status THEN 1 ELSE 0 END)::numeric(6,4) AS subscription_rate,
  AVG(CASE WHEN f.discount_applied THEN 1 ELSE 0 END)::numeric(6,4)    AS discount_rate,
  AVG(CASE WHEN f.promo_code_used THEN 1 ELSE 0 END)::numeric(6,4)     AS promo_rate
FROM wh.fact_shopping_behavior f
JOIN wh.dim_category c ON c.category_key = f.category_key
WHERE f.purchase_amount_usd IS NOT NULL
GROUP BY 1;

-- 2) Promo/discount lift mart (simple A/B style)
CREATE TABLE mart.promo_discount_lift AS
SELECT
  CASE WHEN f.discount_applied THEN 'discount' ELSE 'no_discount' END AS discount_group,
  CASE WHEN f.promo_code_used THEN 'promo' ELSE 'no_promo' END        AS promo_group,
  COUNT(*)                               AS records,
  AVG(f.purchase_amount_usd)             AS avg_purchase_amount,
  AVG(f.review_rating)                   AS avg_review_rating,
  AVG(CASE WHEN f.subscription_status THEN 1 ELSE 0 END)::numeric(6,4) AS subscription_rate
FROM wh.fact_shopping_behavior f
WHERE f.purchase_amount_usd IS NOT NULL
GROUP BY 1,2;

-- 3) Customer segmentation mart (frequency + previous purchases bucket)
CREATE TABLE mart.customer_segments AS
SELECT
  fr.frequency_of_purchases,
  CASE
    WHEN f.previous_purchases IS NULL THEN 'unknown'
    WHEN f.previous_purchases = 0 THEN '0'
    WHEN f.previous_purchases BETWEEN 1 AND 2 THEN '1-2'
    WHEN f.previous_purchases BETWEEN 3 AND 5 THEN '3-5'
    WHEN f.previous_purchases BETWEEN 6 AND 10 THEN '6-10'
    ELSE '11+'
  END AS previous_purchases_bucket,
  COUNT(*)                               AS records,
  AVG(f.purchase_amount_usd)             AS avg_purchase_amount,
  AVG(f.review_rating)                   AS avg_review_rating,
  AVG(CASE WHEN f.subscription_status THEN 1 ELSE 0 END)::numeric(6,4) AS subscription_rate,
  AVG(CASE WHEN f.discount_applied THEN 1 ELSE 0 END)::numeric(6,4)    AS discount_rate,
  AVG(CASE WHEN f.promo_code_used THEN 1 ELSE 0 END)::numeric(6,4)     AS promo_rate
FROM wh.fact_shopping_behavior f
JOIN wh.dim_frequency fr ON fr.frequency_key = f.frequency_key
WHERE f.purchase_amount_usd IS NOT NULL
GROUP BY 1,2;
