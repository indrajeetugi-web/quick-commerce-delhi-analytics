# Quick Commerce in Delhi: SQL + Python + Power BI
 
An end-to-end data analytics capstone comparing five quick commerce platforms in Delhi (Blinkit, Zepto, Swiggy Instamart, Flipkart Minutes, Amazon Now) on **speed, reliability, price, availability and dark store coverage**.
 
> **Data note:** the dataset is **synthetic** (simulated for this project). No public dataset of per-platform dark stores, prices and delivery times exists for Delhi, so realistic patterns were generated to demonstrate the full pipeline. Findings illustrate the method, not real market facts. The same code runs on real data.
> 
 
## Business question
 
Which quick commerce platform serves Delhi best, and what drives the difference?
 
## Tools
 
| Stage | Tool | What it does |
|---|---|---|
| Storage and querying | MySQL | 6 tables, de-duplicating view, joins, CTEs, window functions |
| Cleaning and EDA | Python (pandas, seaborn, scipy) | Cleaning, 8 charts, statistical tests, clean CSV export |
| Dashboard | Power BI | Data model, DAX measures, home page with clickable logos, 5 platform pages |
 
## Dataset (synthetic)
 
| Table | Rows | Description |
|---|---|---|
| `orders` | 6,025 raw (6,000 after removing 25 duplicates) | Jan 2025 orders: value, fees, delivery time, lateness, rating, customer type |
| `price_snapshots` | 8,400 | 40 products × 5 platforms × 6 localities × 7 days |
| `dark_stores` | 110 | Platform, locality, size, opening year, SKU count |
| `products` | 40 | 8 categories |
| `localities` | 15 | Delhi areas with zone and income tier |
| `platforms` | 5 | Fee rules per platform |
 
`orders` includes deliberate duplicates and missing values for cleaning practice. Regenerate everything with `python data/generate_data.py`.
 
## Repository structure
 
```
├── data/                 # CSV files + generate_data.py
├── sql/
│   ├── quick_commerce_schema.sql
│   ├── platform_performance.sql
│   ├── dark_stores_and_coverage.sql
│   └── demand_availability_trend.sql
├── notebooks/
│   └── quick_commerce_eda.ipynb
├── powerbi/              # .pbix file and screenshots
├── charts/               # PNG outputs from the notebook
├── presentation/         # Slides (PDF/PPTX)
└── README.md
```
 
## Cleaning decisions
 
- Removed 25 exact duplicate orders (6,025 to 6,000).
- Missing ratings filled with the median; missing delivery times with the platform median.
- Outliers checked with the IQR rule and kept, as they are plausible.
 
## SQL techniques used
 
`SELECT DISTINCT` view, multi-table `JOIN`s, CTEs, `RANK()`, `SUM() OVER`, `CASE` for peak hours and order-value bands, conditional aggregation.
 
## Key findings (on the synthetic data)
 
| Platform | Avg delivery | Late orders | Avg rating | Dark stores | Price index* |
|---|---|---|---|---|---|
| Zepto | 13.4 min | 3.7% | 4.37 | 30 | 1.035 |
| Blinkit | 14.0 min | 6.3% | 4.34 | 34 | 1.058 |
| Swiggy Instamart | 15.7 min | 12.6% | 4.25 | 26 | 1.103 |
| Flipkart Minutes | 19.2 min | 25.2% | 4.10 | 12 | 1.015 |
| Amazon Now | 19.8 min | 34.5% | 4.02 | 8 | 1.004 |
 
*1.00 = cheapest platform per product, averaged over 40 products.
 
- **Dark store coverage drives performance:** orders served from a store in the same locality take 14.2 min vs 21.1 min otherwise, with 5.5% vs 45.1% late.
- **Peak hours (6-9 PM)** add about 3.2 minutes to delivery.
- **Slower delivery lowers ratings** (correlation r = −0.41).
- **Cheaper platforms are slower and less available:** Amazon Now and Flipkart Minutes have the lowest prices but also the lowest stock availability (85% and 89%).
 
## Recommendations
 
1. Open dark stores in East and North Delhi for platforms with none there today.
2. Add rider capacity during the 6-9 PM peak.
3. Review pricing on the highest-priced platforms.
4. Improve stock availability on the lowest-availability platforms.
 
## Limitations
 
- Synthetic data, so findings demonstrate the method rather than real market facts.
- Price data covers 7 days, 6 localities and 40 products; orders cover one month.
- Statistical tests show very small p-values because the simulated differences are large.
 
## Next steps
 
Replace the synthetic data with real scraped or panel data, extend the price tracking window, and add a delivery-time forecasting model.
