\copy raw.customer_shopping_behavior_raw
FROM /Users/nickmadison/Documents/Coding/shopping-analytics-portfolio/data/customer-shopping-behavior.csv
WITH (FORMAT csv, HEADER true);