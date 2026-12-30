--Step 46
-- Calculate the number of orders placed by each customer
WITH customer_orders AS (
    SELECT
        customer_unique_id,
        COUNT(*) AS order_count
    FROM vw_order_summary
    WHERE order_status = 'delivered'
    GROUP BY customer_unique_id
)

-- Calculate customer retention indicators
SELECT
    COUNT(*) AS total_customers,

    COUNT(*) FILTER (
        WHERE order_count = 1
    ) AS one_time_customers,

    COUNT(*) FILTER (
        WHERE order_count > 1
    ) AS repeat_customers,

    ROUND(
        COUNT(*) FILTER (WHERE order_count > 1)
        * 100.0 / COUNT(*),
        2
    ) AS repeat_purchase_rate

FROM customer_orders;

--Step 47
-- Create a reusable customer-level RFM view
CREATE OR REPLACE VIEW vw_customer_rfm AS

WITH reference_date AS (
    SELECT
        MAX(order_purchase_timestamp)::DATE + 1
        AS analysis_date
    FROM vw_order_summary
    WHERE order_status = 'delivered'
)

SELECT
    customer_unique_id,

    MAX(order_purchase_timestamp)::DATE
        AS last_purchase_date,

    (SELECT analysis_date FROM reference_date)
        - MAX(order_purchase_timestamp)::DATE
        AS recency,

    COUNT(*) AS frequency,

    SUM(merchandise_value) AS monetary

FROM vw_order_summary

WHERE order_status = 'delivered'
AND merchandise_value IS NOT NULL

GROUP BY customer_unique_id;

--Step 48
-- Identify the top quartile of customer spending
WITH spending_threshold AS (
    SELECT
        PERCENTILE_CONT(0.75)
        WITHIN GROUP (ORDER BY monetary)
        AS high_value_threshold
    FROM vw_customer_rfm
),

-- Assign customers to mutually exclusive segments
customer_segments AS (
    SELECT
        *,
        CASE
            WHEN frequency >= 2
                AND recency <= 90
                THEN 'Active repeat customers'

            WHEN frequency >= 2
                AND recency > 90
                THEN 'Inactive repeat customers'

            WHEN monetary >= (
                SELECT high_value_threshold
                FROM spending_threshold
            )
                THEN 'High-value one-time customers'

            WHEN recency <= 90
                THEN 'Recent one-time customers'

            ELSE 'Other one-time customers'

        END AS customer_segment

    FROM vw_customer_rfm
)

SELECT
    customer_segment,
    COUNT(*) AS customer_count,
    ROUND(SUM(monetary), 2) AS total_gmv,
    ROUND(AVG(monetary), 2) AS average_customer_spending

FROM customer_segments

GROUP BY customer_segment
ORDER BY total_gmv DESC;