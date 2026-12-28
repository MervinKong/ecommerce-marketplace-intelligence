-- Step 56
-- Step 56.1: Create an order-level reporting view

CREATE OR REPLACE VIEW vw_bi_orders AS
SELECT
    *,
    order_purchase_timestamp::date AS purchase_date
FROM vw_order_summary;


-- Step 56.2: Create an item-level reporting view

CREATE OR REPLACE VIEW vw_bi_items AS
SELECT
    oi.order_id,
    oi.order_item_id,
    oi.product_id,
    oi.seller_id,
    oi.price,
    oi.freight_value,
    COALESCE(
        c.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS product_category,
    s.seller_city,
    s.seller_state
FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN categories c
    ON p.product_category_name = c.product_category_name
LEFT JOIN sellers s
    ON oi.seller_id = s.seller_id;


-- Step 56.3: Create a calendar reporting view

CREATE OR REPLACE VIEW vw_bi_calendar AS
SELECT
    d::date AS calendar_date,
    EXTRACT(YEAR FROM d)::integer AS year,
    EXTRACT(MONTH FROM d)::integer AS month_number,
    TO_CHAR(d, 'FMMonth') AS month_name,
    DATE_TRUNC('month', d)::date AS month_start
FROM GENERATE_SERIES(
    (SELECT DATE_TRUNC('year', MIN(order_purchase_timestamp))
     FROM orders),
    (SELECT DATE_TRUNC('year', MAX(order_purchase_timestamp))
        + INTERVAL '1 year' - INTERVAL '1 day'
     FROM orders),
    INTERVAL '1 day'
) AS dates(d);
