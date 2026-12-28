-- Step 65.1: Validate Executive Overview KPIs

SELECT
    COUNT(*) AS total_orders,

    COUNT(*) FILTER (
        WHERE order_status = 'delivered'
    ) AS delivered_orders,

    ROUND(SUM(merchandise_value) FILTER (
        WHERE order_status = 'delivered'
    ), 2) AS delivered_gmv,

    ROUND(AVG(merchandise_value) FILTER (
        WHERE order_status = 'delivered'
    ), 2) AS average_order_value,

    COUNT(DISTINCT customer_unique_id) FILTER (
        WHERE order_status = 'delivered'
    ) AS unique_customers,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE order_status = 'delivered'
            AND delivery_status = 'On time'
        ) / NULLIF(COUNT(*) FILTER (
            WHERE order_status = 'delivered'
            AND delivery_status IN ('On time', 'Late')
        ), 0),
        2
    ) AS on_time_delivery_rate,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE order_status = 'canceled'
        ) / COUNT(*),
        2
    ) AS cancellation_rate

FROM vw_bi_orders;
