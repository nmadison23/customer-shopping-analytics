SELECT
  discount_applied,
  promo_code_used,
  COUNT(*) AS records,
  AVG(purchase_amount_usd) AS avg_purchase_amount,
  AVG(CASE WHEN subscription_status THEN 1 ELSE 0 END)::numeric(6,4) AS subscription_rate
FROM wh.fact_shopping_behavior
GROUP BY 1,2
ORDER BY 4 DESC;

SELECT
  c.category,
  f.discount_applied,
  COUNT(*) AS records,
  AVG(f.purchase_amount_usd) AS avg_purchase_amount
FROM wh.fact_shopping_behavior f
JOIN wh.dim_category c ON c.category_key = f.category_key
GROUP BY 1,2
ORDER BY 1,2;

SELECT
  fr.frequency_of_purchases,
  CASE
    WHEN f.previous_purchases >= 6 THEN 'high_history'
    WHEN f.previous_purchases BETWEEN 3 AND 5 THEN 'mid_history'
    ELSE 'low_history'
  END AS purchase_history_segment,
  COUNT(*) AS records,
  AVG(f.purchase_amount_usd) AS avg_purchase_amount,
  AVG(CASE WHEN f.subscription_status THEN 1 ELSE 0 END)::numeric(6,4) AS subscription_rate
FROM wh.fact_shopping_behavior f
JOIN wh.dim_frequency fr ON fr.frequency_key = f.frequency_key
GROUP BY 1,2
ORDER BY 4 DESC;
