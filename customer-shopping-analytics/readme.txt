README


Link to Dashboard: https://lookerstudio.google.com/reporting/e71d5a16-e2c2-4931-9a5d-35349611a142


Customer Shopping Behavior Analytics Pipeline


Overview

This project demonstrates an end-to-end analytics workflow, from raw data ingestion through warehouse modeling, quality validation, and business-facing dashboards. The analysis focuses on revenue optimization, promotional effectiveness, and customer segmentation.


Business Questions
- Which product categories drive the highest order value?
- Do discounts increase revenue or primarily drive customer acquisition?
- Which customer segments should be prioritized post-acquisition?
- Can stakeholders trust the underlying data?


Data Pipeline
- Raw layer: direct ingestion of source data
- Staging layer: type casting, cleaning, normalization
- Warehouse layer: fact and dimension tables optimized for analysis
- Mart layer: purpose-built tables for dashboards and monitoring


Key Insights
- Revenue is concentrated in Footwear and Clothing categories
- Discounts slightly reduce AOV but dramatically increase subscription conversion
- High-frequency customers with prior purchase history represent the strongest retention opportunity
- All data quality checks pass, indicating reliable inputs


Data Quality & Monitoring

The project includes threshold-based validation checks and informational observability metrics surfaced directly in the dashboard to ensure ongoing trust and transparency.


Tools Used
- PostgreSQL
- SQL (CTEs, window functions, aggregation)
- Looker Studio (dashboarding)
- GitHub (versioned pipeline scripts)


Data Source & Assumptions

The dataset used in this project was sourced from a publicly available customer shopping behavior dataset. The data was largely clean and well-structured prior to ingestion.

To better simulate real-world analytics workflows, the project emphasizes warehouse modeling, data transformation, quality validation, and business analysis rather than raw data collection. Where appropriate, additional structure and validation logic were applied during staging and warehouse layers.