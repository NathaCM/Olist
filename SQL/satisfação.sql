--percentual notas obtidas
SELECT
    review_score AS nota,
    COUNT(*) AS quantidade_avaliacoes,
    ROUND(
        100.0 * COUNT(*) / (SELECT COUNT(*) FROM order_reviews),
        2
    ) AS percentual
FROM order_reviews
GROUP BY review_score
ORDER BY review_score;

-- relacao de pedidos atrasados com avaliacoes baixas
WITH entregas AS (
    SELECT
        t1.order_id,
        t2.review_score,
        julianday(t1.order_delivered_customer_date)
        - julianday(t1.order_estimated_delivery_date) AS dias_atraso
    FROM orders AS t1
    LEFT JOIN order_reviews AS t2
        ON t1.order_id = t2.order_id
    WHERE t1.order_status = 'delivered'
      AND TRIM(t1.order_delivered_customer_date) <> ''
      AND TRIM(t1.order_estimated_delivery_date) <> ''
      AND julianday(t1.order_delivered_customer_date) IS NOT NULL
      AND julianday(t1.order_estimated_delivery_date) IS NOT NULL
)

SELECT
    review_score AS nota,
    COUNT(DISTINCT order_id) AS quantidade_pedidos,
    ROUND(AVG(dias_atraso), 2) AS media_dias_atraso
FROM entregas
WHERE dias_atraso > 0
GROUP BY review_score
ORDER BY review_score;