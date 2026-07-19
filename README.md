# Customer Shopping Behavior Analysis

End-to-end analysis of a 3,900-row retail transactions dataset: Python/pandas cleaning →
PostgreSQL → SQL analysis → Power BI dashboard.

## Project structure

```
.
├── customer_shopping_behavior.csv           # raw source data
├── customer_shopping_behavior_cleaned.csv   # output of the notebook, feeds SQL/Power BI
├── EDA_Enhanced.ipynb                       # cleaning, feature engineering, EDA, DB load
├── Customer_Behavior_Analysis_v2.sql        # views + analysis queries (run after DB load)
├── data_dictionary.md                       # column-by-column reference
├── requirements.txt                         # Python dependencies
├── .env.example                             # DB credential template (copy to .env)
└── .gitignore
```

## Setup

1. Create a virtual environment and install dependencies:
   ```bash
   python -m venv venv
   source venv/bin/activate     # Windows: venv\Scripts\activate
   pip install -r requirements.txt
   ```
2. Copy `.env.example` to `.env` and fill in your PostgreSQL credentials:
   ```bash
   cp .env.example .env
   ```
   `.env` is git-ignored — never commit real credentials.
3. Run `EDA_Enhanced.ipynb` top to bottom. It will:
   - clean and validate the raw CSV
   - engineer `age_group` and `purchase_freq_days`
   - produce EDA charts (distributions, revenue breakdowns, correlation heatmap)
   - export `customer_shopping_behavior_cleaned.csv`
   - load the cleaned table into PostgreSQL as `customer` (skipped gracefully if no DB is configured)
4. Run `Customer_Behavior_Analysis_v2.sql` against that database to create the reusable
   views (`customer_segment_view`, `item_rank_by_category_view`) and execute the analysis
   queries.
5. Point the Power BI dashboard at the `customer` table / views for reporting.

## Key findings (from this dataset)

- **Total revenue:** $233,081 across 3,900 orders, average order value **$59.76**.
- **Gender skew:** male customers account for ~68% of revenue ($157,890) vs. female
  customers (~$75,191) — worth checking whether this reflects the customer base or a
  category mix effect, since Clothing (the top category) may skew male in this dataset.
- **Category mix:** Clothing leads revenue ($104K), followed by Accessories ($74K),
  Footwear ($36K), and Outerwear ($19K).
- **Subscriptions don't move average order value:** subscribers and non-subscribers spend
  almost identically per order (~$59.5 vs ~$59.9) — subscription revenue comes from order
  *volume*, not bigger baskets, which has different implications for loyalty program design.
- **Season has only a mild effect** on revenue (Fall $60.0K vs Summer $55.8K) — no
  season dominates, so inventory/marketing planning likely shouldn't over-index on
  seasonality for this dataset.

See `EDA_Enhanced.ipynb` for the full set of charts (distribution plots, correlation
heatmap, category/age-group breakdowns) and `Customer_Behavior_Analysis_v2.sql` for the
complete query set (discounts, shipping, loyalty segments, payment methods).

## Notes on data quality

- 37 missing `review_rating` values were imputed with the category median (see
  `data_dictionary.md`).
- No duplicate rows were found.
- `promo_code_used` was dropped — it was 100% identical to `discount_applied`.
