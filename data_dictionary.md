# Data Dictionary — `customer_shopping_behavior_cleaned.csv`

3,900 rows, one row per customer/order. Produced by `EDA_Enhanced.ipynb` from the raw
`customer_shopping_behavior.csv`.

| Column | Type | Description | Notes |
|---|---|---|---|
| `customer_id` | int | Unique identifier for the customer/order | 3,900 unique values (1 per row) |
| `age` | int | Customer age in years | Range: 18–70 |
| `gender` | string | Customer gender | `Male`, `Female` |
| `item_purchased` | string | Specific product bought | 25 distinct items |
| `category` | string | Product category | `Clothing`, `Footwear`, `Outerwear`, `Accessories` |
| `purchase_amount` | int | Order value in USD | Renamed from raw `Purchase Amount (USD)` |
| `location` | string | Customer's US state | 50 distinct states |
| `size` | string | Item size | `S`, `M`, `L`, `XL` |
| `color` | string | Item color | 25 distinct colors |
| `season` | string | Season of purchase | `Spring`, `Summer`, `Fall`, `Winter` |
| `review_rating` | float | Customer's rating of the item (1–5 scale) | 37 originally-missing values were imputed with the median rating for that item's `category` |
| `subscription_status` | string | Whether the customer has an active subscription | `Yes`, `No` |
| `shipping_type` | string | Delivery method selected | `Standard`, `Express`, `Free Shipping`, `Next Day Air`, `2-Day Shipping`, `Store Pickup` |
| `discount_applied` | string | Whether a discount was applied to the order | `Yes`, `No`. Identical to the raw `promo_code_used` column, which was dropped as redundant |
| `previous_purchases` | int | Number of prior purchases by this customer | Range: 1–50 |
| `payment_method` | string | Payment method used | 6 distinct methods (Credit Card, PayPal, Cash, Venmo, etc.) |
| `frequency_of_purchases` | string | Self-reported typical purchase cadence | `Weekly`, `Fortnightly`, `Bi-Weekly`, `Monthly`, `Quarterly`, `Every 3 Months`, `Annually` |

## Engineered columns (added during cleaning)

| Column | Type | Description |
|---|---|---|
| `age_group` | string (categorical) | `age` bucketed into `Young Adult (18-25)`, `Adult (26-40)`, `Middle-Aged (41-55)`, `Senior (56-70)` |
| `purchase_freq_days` | int | `frequency_of_purchases` converted to an approximate number of days between purchases (e.g. `Weekly` → 7, `Monthly` → 30) |

## Columns dropped from the raw file

| Column | Reason |
|---|---|
| `promo_code_used` | 100% identical to `discount_applied` across all 3,900 rows — carries no extra signal |
