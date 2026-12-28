-- Step 44
-- Rank product categories by merchandise value
SELECT
    COALESCE(
        cat.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS category_name,

    COUNT(*) AS items_sold,

    COUNT(DISTINCT oi.order_id) AS total_orders,

    ROUND(SUM(oi.price), 2) AS total_gmv,

    ROUND(AVG(oi.price), 2) AS average_item_price,

    RANK() OVER (
        ORDER BY SUM(oi.price) DESC
    ) AS category_rank

FROM order_items oi

JOIN products p
    ON oi.product_id = p.product_id

JOIN orders o
    ON oi.order_id = o.order_id

LEFT JOIN categories cat
    ON p.product_category_name = cat.product_category_name

WHERE o.order_status = 'delivered'

GROUP BY 1

ORDER BY total_gmv DESC;