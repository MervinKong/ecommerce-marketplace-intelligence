-- Step 51
-- Calculate overall delivery performance indicators
SELECT
    COUNT(*) AS delivered_orders,

    COUNT(delivery_status) AS evaluated_deliveries,

    ROUND(AVG(delivery_days), 2)
        AS average_delivery_days,

    COUNT(*) FILTER (
        WHERE delivery_status = 'On time'
    ) AS on_time_orders,

    COUNT(*) FILTER (
        WHERE delivery_status = 'Late'
    ) AS late_orders,

    ROUND(
        COUNT(*) FILTER (WHERE delivery_status = 'Late')
        * 100.0 / NULLIF(COUNT(delivery_status), 0),
        2
    ) AS late_delivery_rate

FROM vw_order_summary

WHERE order_status = 'delivered';

-- Step 52
-- Compare delivery performance across customer states
SELECT
    customer_state,

    COUNT(*) AS total_deliveries,

    ROUND(AVG(delivery_days), 2)
        AS average_delivery_days,

    COUNT(*) FILTER (
        WHERE delivery_status = 'Late'
    ) AS late_deliveries,

    ROUND(
        COUNT(*) FILTER (WHERE delivery_status = 'Late')
        * 100.0 / NULLIF(COUNT(delivery_status), 0),
        2
    ) AS late_delivery_rate

FROM vw_order_summary

WHERE order_status = 'delivered'
AND delivery_status IS NOT NULL

GROUP BY customer_state

ORDER BY late_delivery_rate DESC;

--Step 53
-- Compare customer satisfaction by delivery performance
SELECT
    delivery_status,

    COUNT(*) AS reviewed_orders,

    ROUND(AVG(average_review_score), 2)
        AS average_review_score,

    COUNT(*) FILTER (
        WHERE average_review_score <= 2
    ) AS low_rating_orders,

    ROUND(
        COUNT(*) FILTER (WHERE average_review_score <= 2)
        * 100.0 / COUNT(*),
        2
    ) AS low_rating_percentage

FROM vw_order_summary

WHERE order_status = 'delivered'
AND delivery_status IS NOT NULL
AND average_review_score IS NOT NULL

GROUP BY delivery_status;
