-- 04_staging_clean.sql
-- Purpose: Convert raw text columns into typed, cleaned fields for analysis.

DROP TABLE IF EXISTS stg.customer_shopping_behavior;

CREATE TABLE stg.customer_shopping_behavior AS
WITH cleaned AS (
  SELECT
    NULLIF(TRIM(customer_id), '')                         AS customer_id,

    -- Age: keep only digits; cast to int when possible
    CASE
      WHEN NULLIF(REGEXP_REPLACE(TRIM(age), '[^0-9]', '', 'g'), '') IS NULL THEN NULL
      ELSE (REGEXP_REPLACE(TRIM(age), '[^0-9]', '', 'g'))::int
    END                                                   AS age,

    -- Standardize gender values a bit
    NULLIF(INITCAP(TRIM(gender)), '')                      AS gender,

    NULLIF(TRIM(item_purchased), '')                       AS item_purchased,
    NULLIF(TRIM(category), '')                             AS category,

    -- Purchase Amount (USD): remove $ and commas; cast to numeric
    CASE
      WHEN NULLIF(REPLACE(REPLACE(TRIM(purchase_amount_usd), '$', ''), ',', ''), '') IS NULL THEN NULL
      ELSE REPLACE(REPLACE(TRIM(purchase_amount_usd), '$', ''), ',', '')::numeric(12,2)
    END                                                   AS purchase_amount_usd,

    NULLIF(TRIM(location), '')                             AS location,
    NULLIF(TRIM(size), '')                                 AS size,
    NULLIF(TRIM(color), '')                                AS color,
    NULLIF(INITCAP(TRIM(season)), '')                      AS season,

    -- Review Rating: cast if it looks numeric
    CASE
      WHEN TRIM(review_rating) ~ '^[0-9]+(\.[0-9]+)?$' THEN TRIM(review_rating)::numeric(3,2)
      ELSE NULL
    END                                                   AS review_rating,

    -- Subscription Status: normalize to boolean when possible
    CASE
      WHEN LOWER(TRIM(subscription_status)) IN ('yes','y','true','t','subscribed') THEN true
      WHEN LOWER(TRIM(subscription_status)) IN ('no','n','false','f','not subscribed','unsubscribed') THEN false
      ELSE NULL
    END                                                   AS subscription_status,

    NULLIF(TRIM(shipping_type), '')                        AS shipping_type,

    -- Discount Applied: normalize to boolean when possible
    CASE
      WHEN LOWER(TRIM(discount_applied)) IN ('yes','y','true','t') THEN true
      WHEN LOWER(TRIM(discount_applied)) IN ('no','n','false','f') THEN false
      ELSE NULL
    END                                                   AS discount_applied,

    -- Promo Code Used: normalize to boolean when possible
    CASE
      WHEN LOWER(TRIM(promo_code_used)) IN ('yes','y','true','t') THEN true
      WHEN LOWER(TRIM(promo_code_used)) IN ('no','n','false','f') THEN false
      ELSE NULL
    END                                                   AS promo_code_used,

    -- Previous Purchases: digits to int
    CASE
      WHEN NULLIF(REGEXP_REPLACE(TRIM(previous_purchases), '[^0-9]', '', 'g'), '') IS NULL THEN NULL
      ELSE (REGEXP_REPLACE(TRIM(previous_purchases), '[^0-9]', '', 'g'))::int
    END                                                   AS previous_purchases,

    NULLIF(TRIM(payment_method), '')                       AS payment_method,
    NULLIF(TRIM(frequency_of_purchases), '')               AS frequency_of_purchases

  FROM raw.customer_shopping_behavior_raw
)
SELECT *
FROM cleaned;
