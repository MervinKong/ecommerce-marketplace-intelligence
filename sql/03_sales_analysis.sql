-- Step 34
-- Analyse the distribution of orders by status
SELECT
    order_status,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

--Step 36
-- Calculate merchandise value and freight charges
-- for successfully delivered orders
SELECT
    SUM(oi.price) AS total_gmv,
    SUM(oi.freight_value) AS total_freight,
    SUM(oi.price + oi.freight_value) AS total_order_value
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered';

-- step 38
-- Aggregate merchandise values at the order level
WITH order_totals AS (
    SELECT
        order_id,
        SUM(price) AS merchandise_value,
        SUM(freight_value) AS freight_value
    FROM order_items
    GROUP BY order_id
)

-- Calculate commercial KPIs for delivered orders
SELECT
    COUNT(*) AS total_delivered_orders,

    COUNT(DISTINCT c.customer_unique_id)
        AS unique_customers,

    SUM(ot.merchandise_value)
        AS total_gmv,

    ROUND(AVG(ot.merchandise_value), 2)
        AS average_order_value,

    SUM(ot.freight_value)
        AS total_freight,

    COUNT(*) FILTER (WHERE ot.order_id IS NULL)
        AS orders_without_items

FROM orders o

JOIN customers c
    ON o.customer_id = c.customer_id

LEFT JOIN order_totals ot
    ON o.order_id = ot.order_id

WHERE o.order_status = 'delivered';

-- Step 42
-- Analyse monthly commercial performance
SELECT
    DATE_TRUNC('month', order_purchase_timestamp)::DATE
        AS sales_month,

    COUNT(*) AS delivered_orders,

    COUNT(DISTINCT customer_unique_id)
        AS unique_customers,

    ROUND(SUM(merchandise_value), 2)
        AS monthly_gmv,

    ROUND(AVG(merchandise_value), 2)
        AS average_order_value

FROM vw_order_summary

WHERE order_status = 'delivered'

GROUP BY 1

ORDER BY sales_month;

-- Step 43
-- Calculate monthly GMV growth
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', order_purchase_timestamp)::DATE
            AS sales_month,

        SUM(merchandise_value) AS monthly_gmv

    FROM vw_order_summary
    WHERE order_status = 'delivered'
    GROUP BY 1
),

growth_analysis AS (
    SELECT
        sales_month,
        monthly_gmv,

        LAG(monthly_gmv) OVER (
            ORDER BY sales_month
        ) AS previous_month_gmv

    FROM monthly_sales
)

SELECT
    sales_month,
    monthly_gmv,
    previous_month_gmv,

    ROUND(
        (monthly_gmv - previous_month_gmv)
        / NULLIF(previous_month_gmv, 0) * 100,
        2
    ) AS growth_percentage

FROM growth_analysis

ORDER BY sales_month;