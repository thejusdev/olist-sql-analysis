# Olist E-commerce Analysis (SQL)

**Question:** Why did Olist's growth stall in 2018, and what should the business fix first?

**Tools:** PostgreSQL 17, pgAdmin · **Data:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce): about 100k orders from 2016–2018 across 8 related tables.

## Key findings

1. **Late deliveries cut review scores almost in half.** On-time orders average **4.29** stars; late orders average **2.27**.
2. **6.8% of orders arrive late, concentrated in two places.** Northeast states are the worst by rate (Alagoas: 21.4% late, 24.5-day average delivery). Rio de Janeiro is the worst by volume (≈1,500 late orders, 4.5× more than the four worst Northeast states combined), even though it is close to the sellers in São Paulo.
3. **Growth stalled in 2018.** Monthly revenue grew about 8× from Jan 2017 to Jan 2018, then stayed flat at ≈1.0–1.1M BRL per month through Aug 2018.
4. **97% of customers buy only once.** Only 2,801 of 93,350 customers placed a second order.
5. **A late first order lowers repeat buying, but only slightly.** Customers whose first order was late came back 2.59% of the time vs 3.03% for on-time customers (≈15% lower, z ≈ 2.1). Delivery is one retention lever, but not the main one.
6. **Volume ≠ value.** Bed/bath/table has the most orders (9,272) but ranks 3rd in revenue; watches/gifts has 40% fewer orders but ranks 2nd because of higher prices.
7. **Distant customers pay more and wait longer.** Freight is ≈12% of an average São Paulo order vs ≈16.5% in Bahia.

## Recommendations

1. **Fix delivery in Rio de Janeiro first.** It has the largest number of late orders and a short distance from sellers, which points to a logistics issue rather than geography.
2. **Set more realistic delivery estimates for the Northeast.** A late order costs about 2 review stars, so a later but accurate estimate is better than an early one that is missed.
3. **Treat retention as its own problem.** Even on-time customers rarely return (3%), so growth needs a re-engagement strategy (follow-up offers, loyalty incentives), not only better logistics.

## Data quality issues found and handled

| Issue | Handling |
|---|---|
| `customer_id` is created per order (99,441 ids, 96,096 real customers) | Used `customer_unique_id` for customer-level analysis |
| 8 orders marked delivered with no delivery date | Excluded (96,470 clean delivered orders) |
| 814 duplicate review rows | Aggregated reviews per `order_id` before joining |
| 610 products with no category; 2 categories with no English name | Kept, labelled with the Portuguese name or `unknown` via `COALESCE` |
| 775 orders with no items (mostly cancelled) | Excluded from revenue |
| Sparse edge months (Sep–Dec 2016, Sep–Oct 2018) and no orders at all in Nov 2016 | Trends use Jan 2017 – Aug 2018 only |
| Join fan-out (orders × items × payments double-counts revenue) | Built `v_order_value` to aggregate items per order before any join |

## Project structure

| File | Purpose |
|---|---|
| `01_schema.sql` | 8 tables with primary keys (including composite keys) |
| `02_data_quality.sql` | 7 data-quality checks |
| `03_views.sql` | Clean, reusable views: `v_delivered_orders`, `v_order_value`, `v_products` |
| `04_delivery_analysis.sql` | Delivery time, late %, by state, by month, impact on reviews |
| `05_sales_analysis.sql` | Revenue by category and state, monthly growth, retention, late-first-order retention test |

## SQL techniques used

Multi-table joins · LEFT JOIN + `IS NULL` to find missing data · CTEs · views · window functions (`ROW_NUMBER`, `RANK`, `LAG`, `COUNT() OVER`, `SUM(SUM()) OVER ()`) · `CASE` inside aggregates · `COALESCE` · `DATE_TRUNC` · `HAVING` with a minimum sample size · aggregating before joining to avoid double counting.

## How to reproduce

1. Download the dataset from Kaggle (link above).
2. Create a PostgreSQL database and run `01_schema.sql`.
3. Import the 8 CSVs (UTF-8, header on, quote and escape `"`). `olist_geolocation_dataset.csv` is not needed.
4. Run `02` to `05` in order.
