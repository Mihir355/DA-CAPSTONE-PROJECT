# ShopSmart: E-Commerce Business Intelligence & Predictive Analytics

End-to-end data analytics capstone for **ShopSmart**, a small consumer-electronics retailer with one year of order data (Jan to Dec 2023) and no analytics. The project covers data cleaning, a SQL database, statistical testing, Python analysis and a churn model, AI-assisted work with BigQuery ML forecasting, an interactive Power BI dashboard, and a tested dbt pipeline.

**Author:** Mihir Biswas

---

## 1. Business questions and answers

| Question                                    | Answer                                                                                                                                                                                                                                                                                         | Where to look                                                                       |
| ------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------- |
| Which products and categories perform well? | **Laptops earn 40% of revenue** (Smartphones 24%, Tablets 19%, Smartwatches 10%, Headphones 7%). All ten top products are laptops; the bottom ten are cheap headphones and smartwatches. Every category sells about 2,100 to 2,200 units, so the revenue gap comes from price, not popularity. | Excel pivot, SQL Q2/Q7/Q8, `analysis.ipynb`                                         |
| What are the purchase patterns?             | Only **43.2%** of buyers order twice or more and **8.2%** return the following month. Segments (Occasional, Regular, VIP) differ in order size (average 963, 1,422, 1,859), not in frequency (1.6 orders each).                                                                                | `analysis.ipynb`, dashboard page 2                                                  |
| Can we predict next month's sales?          | Only as a **range**. BigQuery ML (ARIMA_PLUS) forecast December within **2.9%**, but one year of data cannot separate seasonality from growth, so January 2024 is between about **475k and 1.04M**.                                                                                            | `forecast_and_export.ipynb`, `ai_generated_sql_and_model_sql.sql`, AI documentation |
| Which customers are at risk of churning?    | **Not predictable from purchase history.** Recency, frequency and spend give an AUC of about 0.5 (chance). The model should not be used for targeting.                                                                                                                                         | `analysis.ipynb` (Part D)                                                           |
| Should we keep the new checkout?            | **Yes.** Conversion rose from 15.9% to 26.8% (+10.8 points, 95% CI +7.3 to +14.4, z = 5.89, p < 0.001) and revenue per user from 74.71 to 136.68.                                                                                                                                              | Statistical report, dashboard page 3                                                |
| What are the monthly trends?                | Revenue is flat to slightly down through March (low 390k), recovers mid-year, then **nearly doubles in Q4** (December 915k).                                                                                                                                                                   | Excel dashboard, SQL Q3/Q10, Power BI                                               |

## 2. Key findings

1. **6,490,739** of revenue from **4,765** completed orders (average order value 1,362.17, median 1,050).
2. Revenue is concentrated in laptops; price drives revenue per sale, not unit volume (price vs units r = 0.056, p = 0.43).
3. The Q4 surge is the main driver of the year's revenue; whether it repeats is unknown with a single year.
4. The new checkout wins the A/B test on conversion and on revenue per user, across all device types.
5. Repeat purchasing is the weak spot, and the available features cannot predict who will return.
6. Monthly revenue is almost fully explained by order count (R² = 0.985), but this is close to an accounting identity, not a forecasting model.

## 3. Data

| File               | Rows   | Description                                    |
| ------------------ | ------ | ---------------------------------------------- |
| `transactions.csv` | 5,000  | Orders (loaded as the `orders` table)          |
| `order_items.csv`  | 9,036  | Order lines: product, quantity, unit price     |
| `customers.csv`    | 10,000 | Customers (2,967 placed a completed order)     |
| `products.csv`     | 200    | Products in 5 categories                       |
| `ab_test_data.csv` | 2,000  | Checkout A/B test (Control 961, Variant 1,039) |

### Data decisions and known issues

- **Revenue definition (used everywhere):** completed orders only, on a **line-item basis** (quantity x unit price). It gives **6,490,739.03** in Excel, BigQuery SQL, Python, Power BI and dbt.
- **107 missing order regions** are filled from the customers table (none remain).
- **50 orders have a recorded total that exceeds their line items** by 250,976.85 (3.7% of recorded revenue). The excess is excluded as unverified. All 50 are completed orders.
- **194 high-value outliers** (IQR rule, completed orders) are **flagged, not deleted**, because most are genuine laptop orders. The Excel check on raw order totals flags 222 with a slightly different fence; both are documented.
- **Not in the data:** a marketing channel field (so the email vs non-email test was demonstrated on Mobile vs Desktop and clearly labelled), product-view and add-to-cart events (so the dashboard funnel is a customer lifecycle funnel), and time of day (so peak hours are replaced by day-of-week and month patterns).
- Monthly active customers average **377** (range 295 to 606), far below the 5,000 in the project brief; the dashboard states its definition.

## 4. Repository structure

```
ShopSmart_Capstone/
├── README.md
├── data/                                  the five CSV files
├── 1_excel_sql/
│   ├── ShopSmart_Analysis.xlsx            cleaning, formulas, one pivot, dashboard
│   ├── schema.sql                         BigQuery tables
│   └── queries.sql                        10 essential queries
├── 2_statistics/
│   ├── ShopSmart_Statistical_Analysis_Report.pdf
│   └── ShopSmart_Statistical_Analysis.ipynb
├── 3_python/
│   └── analysis.ipynb                     cleaning, features, 6 charts, EDA, churn model
├── 4_ai_assisted/
│   ├── AI_tools_documentation.docx
│   ├── ai_generated_sql_and_model_sql.sql AI-written queries A and B, plus the BigQuery ML forecast
│   ├── clean_data.py                      reusable cleaning script
│   └── forecast_and_export.ipynb          manual forecast baseline + dashboard export
├── 5_dashboard/
│   ├── CAPSTONE.pbix                      3-page Power BI dashboard
│   └── dashboard_fact_lines.csv           flat order-line file used by the dashboard
├── 6_dbt/
│   ├── shopsmart_dbt/                     3 models, 12 tests
│   ├── dbt_documentation.docx
│   └── dbt_verification.sql               reconciliation queries for the dbt output
├── 7_presentation/
│   └── ShopSmart_Final_Presentation.pptx
└── evidence/
    └── Screenshots.docx                   screenshots of query results, dbt build and dashboard
```

## 5. Tools and requirements

| Area            | Tool                                                                                          |
| --------------- | --------------------------------------------------------------------------------------------- |
| Spreadsheet     | Microsoft Excel 2016 or later                                                                 |
| Database and ML | Google BigQuery (sandbox is enough), BigQuery ML                                              |
| Python          | Python 3.9+, Jupyter or Google Colab; pandas, numpy, matplotlib, seaborn, scipy, scikit-learn |
| Dashboard       | Power BI Desktop (Windows)                                                                    |
| Pipeline        | dbt Core with `dbt-bigquery`, Google Cloud CLI                                                |

## 6. Setup and how to reproduce

### BigQuery (database)

1. Create a Google Cloud project and open BigQuery.
2. Run `schema.sql` to create the dataset `shopsmart` and its five tables.
3. Load each CSV into its table (header rows to skip: 1, write preference: append). The order is customers, products, orders, order_items, ab_test_data.
4. Check the row counts (10,000 / 200 / 5,000 / 9,036 / 2,000), then run `queries.sql`.

### Python notebooks

```bash
pip install pandas numpy matplotlib seaborn scipy scikit-learn jupyter
```

The CSV files are stored in the `../data/` folder, from which `analysis.ipynb` and `forecast_and_export.ipynb` acquire their data. Run **Restart & Run All** in both notebooks.

`ShopSmart_Statistical_Analysis.ipynb` was written in Google Colab. Open it in Colab and upload the required CSV files when prompted.

The `forecast_and_export.ipynb` notebook generates `dashboard_fact_lines.csv` for Power BI.

### Cleaning script

```bash
python clean_data.py --input . --output cleaned
```

Writes `cleaned_orders.csv`, `cleaned_order_items.csv` and `cleaning_log.txt`.

### AI-written queries and BigQuery ML forecast

`ai_generated_sql_and_model_sql.sql` holds both parts. The first part has the two AI-written queries (time between a customer's first and second order, and each product's share of its category). The second part builds the `daily_revenue` table, trains an ARIMA_PLUS model on data through 30 Nov 2023, forecasts December and compares it with the actual, then retrains on all data to forecast January 2024. Run it in BigQuery after the tables are loaded.

### dbt pipeline

```bash
cd shopsmart_dbt
gcloud auth application-default login
dbt debug          # check the BigQuery connection
dbt build          # run 3 models and 12 tests (15 steps in total)
dbt docs generate
dbt docs serve     # documentation and lineage graph
```

dbt reads the raw tables in the `shopsmart` dataset and writes `stg_orders` (view), `int_customer_metrics` (view) and `mart_monthly_revenue` (table) to `shopsmart_dbt`. `dbt_verification.sql` holds the reconciliation queries that check the output against the totals above. Connection settings live in your own `~/.dbt/profiles.yml`; no credentials are stored in this project.

### Dashboard

Open `CAPSTONE.pbix` in Power BI Desktop. Monthly metrics read from the BigQuery mart (`shopsmart_dbt.mart_monthly_revenue`); product and category visuals read `dashboard_fact_lines.csv`. If you move that file, update the source under **Transform data > Data source settings**.

## 7. Verification checks

| Check                                  | Expected                                     |
| -------------------------------------- | -------------------------------------------- |
| Completed revenue (any tool)           | 6,490,739.03                                 |
| Completed orders / average order value | 4,765 / 1,362.17                             |
| Mismatched orders / excess             | 50 / 250,976.85                              |
| dbt build                              | PASS=15 WARN=0 ERROR=0 (3 models + 12 tests) |
| Mart December row                      | revenue 915,095.49, change +5.6%             |
| A/B test                               | 15.92% vs 26.76%, z = 5.89, p < 0.001        |
| BigQuery ML December forecast          | 888,967 vs actual 915,095 (2.9% error)       |

## 8. Limitations and next steps

- Only **12 months** of history, so seasonality cannot be separated from growth. A second year would allow a proper seasonal forecast.
- The A/B test ran over a **holiday period** and shows an unusually large lift, so event tracking should be verified.
- The churn model performs **at chance level**; engagement data (email, browsing) and longer history are needed.
- Add **email vs paid channel attribution** to complete the channel comparison, and product-view and cart events to build a true conversion funnel.
- Refresh the dashboard after new data with `dbt build` and a Power BI refresh. Scheduling this end to end is a next step.

## 9. AI use

Claude (Anthropic) was used to draft SQL queries, a cleaning script, documents and an executive summary, and BigQuery ML for forecasting. All outputs were checked against independently computed figures; prompts, verification and limitations are documented in `AI_tools_documentation.docx`.
