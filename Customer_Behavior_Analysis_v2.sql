-- ============================================================================
-- Customer Shopping Behavior Analysis - v2
-- Source table: public.customer (loaded from customer_shopping_behavior_cleaned.csv
--                via EDA_Enhanced.ipynb)
-- ============================================================================


-- ----------------------------------------------------------------------------
-- SECTION 0: Reusable views
-- Pulled out of the original ad hoc CTEs so they can be queried directly by
-- Power BI or other tools without re-running the logic every time.
-- ----------------------------------------------------------------------------

-- Customer segment based on purchase history
CREATE OR REPLACE VIEW customer_segment_view AS
SELECT
    customer_id,
    previous_purchases,
    CASE
        WHEN previous_purchases <= 1 THEN 'New'
        WHEN previous_purchases BETWEEN 2 AND 10 THEN 'Normal'
        ELSE 'Loyal'
    END AS customer_segment
FROM customer;
-- Note: original logic used "= 1" for New, which silently drops any future
-- customer with 0 previous purchases into "Loyal". Using "<= 1" makes the
-- segmentation robust even if that value shows up later.

-- Rank of each item within its category by order volume
CREATE OR REPLACE VIEW item_rank_by_category_view AS
SELECT
    category,
    item_purchased,
    COUNT(customer_id) AS total_orders,
    ROW_NUMBER() OVER (PARTITION BY category ORDER BY COUNT(customer_id) DESC) AS item_rank
FROM customer
GROUP BY category, item_purchased;


-- ----------------------------------------------------------------------------
-- SECTION 1: Revenue & Demographics
-- ----------------------------------------------------------------------------

-- 1.1 Total revenue by gender
SELECT gender, SUM(purchase_amount) AS revenue
FROM customer
GROUP BY gender;

-- 1.2 Revenue by age group (uses age_group engineered in the notebook)
SELECT age_group, SUM(purchase_amount) AS revenue
FROM customer
GROUP BY age_group
ORDER BY revenue DESC;

-- 1.3 NEW: Revenue and average order value by season
SELECT
    season,
    COUNT(customer_id) AS total_orders,
    ROUND(AVG(purchase_amount), 2) AS avg_order_value,
    SUM(purchase_amount) AS total_revenue
FROM customer
GROUP BY season
ORDER BY total_revenue DESC;

-- 1.4 NEW: Top 10 locations by total revenue
SELECT location, SUM(purchase_amount) AS revenue, COUNT(customer_id) AS total_orders
FROM customer
GROUP BY location
ORDER BY revenue DESC
LIMIT 10;


-- ----------------------------------------------------------------------------
-- SECTION 2: Discounts & Promotions
-- ----------------------------------------------------------------------------

-- 2.1 Customers who used a discount but still spent above average
SELECT customer_id, purchase_amount
FROM customer
WHERE discount_applied = 'Yes'
  AND purchase_amount >= (SELECT AVG(purchase_amount) FROM customer);

-- 2.2 Products with the highest discount application rate
SELECT
    item_purchased,
    SUM(CASE WHEN discount_applied = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS discount_rate_pct
FROM customer
GROUP BY item_purchased
ORDER BY discount_rate_pct DESC;

-- 2.3 NEW: Does discount usage actually change average order value?
-- (promo_code_used was dropped upstream in the notebook because it was 100%
-- identical to discount_applied, so discount_applied alone captures this.)
SELECT
    discount_applied,
    COUNT(customer_id) AS total_orders,
    ROUND(AVG(purchase_amount), 2) AS avg_order_value,
    ROUND(AVG(review_rating), 2) AS avg_review_rating
FROM customer
GROUP BY discount_applied;


-- ----------------------------------------------------------------------------
-- SECTION 3: Products & Ratings
-- ----------------------------------------------------------------------------

-- 3.1 Top 5 products by average review rating
SELECT item_purchased, AVG(review_rating) AS avg_rating
FROM customer
GROUP BY item_purchased
ORDER BY avg_rating DESC
LIMIT 5;

-- 3.2 Top 3 products within each category (via view)
SELECT item_rank, category, item_purchased, total_orders
FROM item_rank_by_category_view
WHERE item_rank <= 3
ORDER BY category, item_rank;

-- 3.3 NEW: Most popular color and size per category
WITH color_rank AS (
    SELECT category, color, COUNT(*) AS orders,
           ROW_NUMBER() OVER (PARTITION BY category ORDER BY COUNT(*) DESC) AS rnk
    FROM customer
    GROUP BY category, color
),
size_rank AS (
    SELECT category, size, COUNT(*) AS orders,
           ROW_NUMBER() OVER (PARTITION BY category ORDER BY COUNT(*) DESC) AS rnk
    FROM customer
    GROUP BY category, size
)
SELECT c.category, c.color AS top_color, s.size AS top_size
FROM color_rank c
JOIN size_rank s ON c.category = s.category AND s.rnk = 1
WHERE c.rnk = 1;


-- ----------------------------------------------------------------------------
-- SECTION 4: Shipping
-- ----------------------------------------------------------------------------

-- 4.1 Average purchase amount by shipping type (Standard vs Express)
SELECT shipping_type, AVG(purchase_amount) AS avg_purchase
FROM customer
WHERE shipping_type IN ('Standard', 'Express')
GROUP BY shipping_type;

-- 4.2 NEW: Average purchase amount across ALL shipping types (not just 2)
SELECT shipping_type, COUNT(customer_id) AS total_orders, ROUND(AVG(purchase_amount), 2) AS avg_purchase
FROM customer
GROUP BY shipping_type
ORDER BY avg_purchase DESC;


-- ----------------------------------------------------------------------------
-- SECTION 5: Subscription & Loyalty
-- ----------------------------------------------------------------------------

-- 5.1 Subscribers vs non-subscribers: volume, spend, revenue
SELECT
    subscription_status,
    COUNT(customer_id) AS total_customers,
    AVG(purchase_amount) AS avg_spend,
    SUM(purchase_amount) AS total_rev
FROM customer
GROUP BY subscription_status;

-- 5.2 Customer segmentation counts (via view)
SELECT customer_segment, COUNT(*) AS counter
FROM customer_segment_view
GROUP BY customer_segment;

-- 5.3 Repeat buyers (>5 previous purchases) by subscription status
SELECT subscription_status, COUNT(customer_id) AS repeat_buyers
FROM customer
WHERE previous_purchases > 5
GROUP BY subscription_status;

-- 5.4 NEW: Does review rating correlate with loyalty segment?
SELECT
    cs.customer_segment,
    ROUND(AVG(c.review_rating), 2) AS avg_review_rating,
    ROUND(AVG(c.purchase_amount), 2) AS avg_purchase_amount
FROM customer c
JOIN customer_segment_view cs ON c.customer_id = cs.customer_id
GROUP BY cs.customer_segment
ORDER BY avg_purchase_amount DESC;

-- 5.5 NEW: Purchase cadence (purchase_freq_days) vs subscription status
SELECT
    subscription_status,
    ROUND(AVG(purchase_freq_days), 1) AS avg_days_between_purchases
FROM customer
GROUP BY subscription_status;


-- ----------------------------------------------------------------------------
-- SECTION 6: Payment Methods
-- ----------------------------------------------------------------------------

-- 6.1 NEW: Revenue and average order value by payment method
SELECT
    payment_method,
    COUNT(customer_id) AS total_orders,
    ROUND(AVG(purchase_amount), 2) AS avg_order_value,
    SUM(purchase_amount) AS total_revenue
FROM customer
GROUP BY payment_method
ORDER BY total_revenue DESC;
