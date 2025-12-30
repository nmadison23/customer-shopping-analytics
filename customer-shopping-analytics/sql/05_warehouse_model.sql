-- 05_warehouse_model.sql
-- Purpose: Create a simple star schema from staged shopping behavior data.

-- Clean reruns
DROP TABLE IF EXISTS wh.fact_shopping_behavior;

DROP TABLE IF EXISTS wh.dim_customer;
DROP TABLE IF EXISTS wh.dim_item;
DROP TABLE IF EXISTS wh.dim_category;
DROP TABLE IF EXISTS wh.dim_location;
DROP TABLE IF EXISTS wh.dim_payment_method;
DROP TABLE IF EXISTS wh.dim_shipping_type;
DROP TABLE IF EXISTS wh.dim_color;
DROP TABLE IF EXISTS wh.dim_size;
DROP TABLE IF EXISTS wh.dim_season;
DROP TABLE IF EXISTS wh.dim_gender;
DROP TABLE IF EXISTS wh.dim_frequency;

-- Dimensions
CREATE TABLE wh.dim_customer (
  customer_key bigserial PRIMARY KEY,
  customer_id  text UNIQUE
);

CREATE TABLE wh.dim_item (
  item_key       bigserial PRIMARY KEY,
  item_purchased text UNIQUE
);

CREATE TABLE wh.dim_category (
  category_key bigserial PRIMARY KEY,
  category     text UNIQUE
);

CREATE TABLE wh.dim_location (
  location_key bigserial PRIMARY KEY,
  location     text UNIQUE
);

CREATE TABLE wh.dim_payment_method (
  payment_method_key bigserial PRIMARY KEY,
  payment_method     text UNIQUE
);

CREATE TABLE wh.dim_shipping_type (
  shipping_type_key bigserial PRIMARY KEY,
  shipping_type     text UNIQUE
);

CREATE TABLE wh.dim_color (
  color_key bigserial PRIMARY KEY,
  color     text UNIQUE
);

CREATE TABLE wh.dim_size (
  size_key bigserial PRIMARY KEY,
  size     text UNIQUE
);

CREATE TABLE wh.dim_season (
  season_key bigserial PRIMARY KEY,
  season     text UNIQUE
);

CREATE TABLE wh.dim_gender (
  gender_key bigserial PRIMARY KEY,
  gender     text UNIQUE
);

CREATE TABLE wh.dim_frequency (
  frequency_key          bigserial PRIMARY KEY,
  frequency_of_purchases text UNIQUE
);

-- Load dimensions
INSERT INTO wh.dim_customer (customer_id)
SELECT DISTINCT customer_id
FROM stg.customer_shopping_behavior
WHERE customer_id IS NOT NULL;

INSERT INTO wh.dim_item (item_purchased)
SELECT DISTINCT item_purchased
FROM stg.customer_shopping_behavior
WHERE item_purchased IS NOT NULL;

INSERT INTO wh.dim_category (category)
SELECT DISTINCT category
FROM stg.customer_shopping_behavior
WHERE category IS NOT NULL;

INSERT INTO wh.dim_location (location)
SELECT DISTINCT location
FROM stg.customer_shopping_behavior
WHERE location IS NOT NULL;

INSERT INTO wh.dim_payment_method (payment_method)
SELECT DISTINCT payment_method
FROM stg.customer_shopping_behavior
WHERE payment_method IS NOT NULL;

INSERT INTO wh.dim_shipping_type (shipping_type)
SELECT DISTINCT shipping_type
FROM stg.customer_shopping_behavior
WHERE shipping_type IS NOT NULL;

INSERT INTO wh.dim_color (color)
SELECT DISTINCT color
FROM stg.customer_shopping_behavior
WHERE color IS NOT NULL;

INSERT INTO wh.dim_size (size)
SELECT DISTINCT size
FROM stg.customer_shopping_behavior
WHERE size IS NOT NULL;

INSERT INTO wh.dim_season (season)
SELECT DISTINCT season
FROM stg.customer_shopping_behavior
WHERE season IS NOT NULL;

INSERT INTO wh.dim_gender (gender)
SELECT DISTINCT gender
FROM stg.customer_shopping_behavior
WHERE gender IS NOT NULL;

INSERT INTO wh.dim_frequency (frequency_of_purchases)
SELECT DISTINCT frequency_of_purchases
FROM stg.customer_shopping_behavior
WHERE frequency_of_purchases IS NOT NULL;

-- Fact table
CREATE TABLE wh.fact_shopping_behavior (
  behavior_key          bigserial PRIMARY KEY,
  customer_key          bigint REFERENCES wh.dim_customer(customer_key),
  item_key              bigint REFERENCES wh.dim_item(item_key),
  category_key          bigint REFERENCES wh.dim_category(category_key),
  location_key          bigint REFERENCES wh.dim_location(location_key),
  payment_method_key    bigint REFERENCES wh.dim_payment_method(payment_method_key),
  shipping_type_key     bigint REFERENCES wh.dim_shipping_type(shipping_type_key),
  color_key             bigint REFERENCES wh.dim_color(color_key),
  size_key              bigint REFERENCES wh.dim_size(size_key),
  season_key            bigint REFERENCES wh.dim_season(season_key),
  gender_key            bigint REFERENCES wh.dim_gender(gender_key),
  frequency_key         bigint REFERENCES wh.dim_frequency(frequency_key),

  age                   integer,
  purchase_amount_usd   numeric(12,2),
  review_rating         numeric(3,2),
  subscription_status   boolean,
  discount_applied      boolean,
  promo_code_used       boolean,
  previous_purchases    integer
);

-- Load fact table by looking up dimension keys
INSERT INTO wh.fact_shopping_behavior (
  customer_key, item_key, category_key, location_key,
  payment_method_key, shipping_type_key, color_key, size_key,
  season_key, gender_key, frequency_key,
  age, purchase_amount_usd, review_rating,
  subscription_status, discount_applied, promo_code_used, previous_purchases
)
SELECT
  dc.customer_key,
  di.item_key,
  dcat.category_key,
  dl.location_key,
  dpm.payment_method_key,
  dst.shipping_type_key,
  dco.color_key,
  ds.size_key,
  dse.season_key,
  dg.gender_key,
  df.frequency_key,
  s.age,
  s.purchase_amount_usd,
  s.review_rating,
  s.subscription_status,
  s.discount_applied,
  s.promo_code_used,
  s.previous_purchases
FROM stg.customer_shopping_behavior s
LEFT JOIN wh.dim_customer dc        ON dc.customer_id = s.customer_id
LEFT JOIN wh.dim_item di            ON di.item_purchased = s.item_purchased
LEFT JOIN wh.dim_category dcat      ON dcat.category = s.category
LEFT JOIN wh.dim_location dl        ON dl.location = s.location
LEFT JOIN wh.dim_payment_method dpm ON dpm.payment_method = s.payment_method
LEFT JOIN wh.dim_shipping_type dst  ON dst.shipping_type = s.shipping_type
LEFT JOIN wh.dim_color dco          ON dco.color = s.color
LEFT JOIN wh.dim_size ds            ON ds.size = s.size
LEFT JOIN wh.dim_season dse         ON dse.season = s.season
LEFT JOIN wh.dim_gender dg          ON dg.gender = s.gender
LEFT JOIN wh.dim_frequency df       ON df.frequency_of_purchases = s.frequency_of_purchases;
