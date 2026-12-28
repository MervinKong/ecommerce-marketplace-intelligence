-- Step 40
-- Create an order-level analytics view
-- Each row represents one order

CREATE OR REPLACE VIEW vw_order_summary AS

WITH item_totals AS (
    SELECT
        order_id,
        COUNT(*) AS item_count,
        SUM(price) AS merchandise_value,
        SUM(freight_value) AS freight_value
    FROM order_items
    GROUP BY order_id
),

payment_totals AS (
    SELECT
        order_id,
        SUM(payment_value) AS total_payment
    FROM payments
    GROUP BY order_id
),

review_totals AS (
    SELECT
        order_id,
        AVG(review_score) AS average_review_score
    FROM reviews
    GROUP BY order_id
)

SELECT
    o.order_id,
    o.customer_id,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    i.item_count,
    i.merchandise_value,
    i.freight_value,
    p.total_payment,
    r.average_review_score,

    -- Calculate delivery duration in days
    EXTRACT(EPOCH FROM (
        o.order_delivered_customer_date
        - o.order_purchase_timestamp
    )) / 86400 AS delivery_days,

    -- Classify delivery performance
    CASE
        WHEN o.order_status <> 'delivered'
            OR o.order_delivered_customer_date IS NULL
            THEN NULL

        WHEN o.order_delivered_customer_date::DATE
            <= o.order_estimated_delivery_date::DATE
            THEN 'On time'

        ELSE 'Late'
    END AS delivery_status

FROM orders o

JOIN customers c
    ON o.customer_id = c.customer_id

LEFT JOIN item_totals i
    ON o.order_id = i.order_id

LEFT JOIN payment_totals p
    ON o.order_id = p.order_id

LEFT JOIN review_totals r
    ON o.order_id = r.order_id;