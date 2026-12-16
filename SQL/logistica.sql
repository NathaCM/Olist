--media de dias para entrega do produto
SELECT
    COUNT(*) AS pedidos_entregues,
    ROUND(
        AVG(
            julianday(order_delivered_customer_date) - julianday(order_purchase_timestamp)
        ),
        2
    ) AS media_dias_entrega
FROM
    ORDERS
WHERE
    order_status = 'delivered'
    AND order_purchase_timestamp IS NOT NULL
    AND order_delivered_customer_date IS NOT NULL

--quantidade de pedidos atrasados, no prazo e percuntual de pedidos atrasados
SELECT
    COUNT(*) AS total_pedidos_analisados,

    SUM(
        CASE
            WHEN julianday(order_delivered_customer_date)
               > julianday(order_estimated_delivery_date)
            THEN 1
            ELSE 0
        END
    ) AS pedidos_atrasados,

    SUM(
        CASE
            WHEN julianday(order_delivered_customer_date)
               <= julianday(order_estimated_delivery_date)
            THEN 1
            ELSE 0
        END
    ) AS pedidos_no_prazo,

    ROUND(
        100.0 * SUM(
            CASE
                WHEN julianday(order_delivered_customer_date)
                   > julianday(order_estimated_delivery_date)
                THEN 1
                ELSE 0
            END
        ) / COUNT(*),
        2
    ) AS percentual_atrasados

FROM orders

WHERE order_status = 'delivered'

AND TRIM(order_delivered_customer_date) <> ''
AND TRIM(order_estimated_delivery_date) <> ''

AND julianday(order_delivered_customer_date) IS NOT NULL
AND julianday(order_estimated_delivery_date) IS NOT NULL;


--media de dias de atraso
WITH atrasos AS (
    SELECT
        julianday(order_delivered_customer_date)
        - julianday(order_estimated_delivery_date) AS dias_atraso

    FROM orders

    WHERE order_status = 'delivered'
      AND TRIM(order_delivered_customer_date) <> ''
      AND TRIM(order_estimated_delivery_date) <> ''
      AND julianday(order_delivered_customer_date) IS NOT NULL
      AND julianday(order_estimated_delivery_date) IS NOT NULL
)

SELECT
    COUNT(*) AS pedidos_atrasados,

    ROUND(AVG(dias_atraso), 2) AS dias_medios_atraso

FROM atrasos
WHERE dias_atraso > 0;


--pedidos atrasados e percentual de atrasos por estado
WITH entregas AS (
    SELECT
        t2.customer_state,
        t1.order_id,
        julianday(t1.order_delivered_customer_date) AS data_entrega,
        julianday(t1.order_estimated_delivery_date) AS data_estimada
    FROM orders AS t1
    
    LEFT  JOIN customers AS t2
        ON t1.customer_id = t2.customer_id
    
    WHERE t1.order_status = 'delivered'
      AND TRIM(t1.order_delivered_customer_date) <> ''
      AND TRIM(t1.order_estimated_delivery_date) <> ''
      AND julianday(t1.order_delivered_customer_date) IS NOT NULL
      AND julianday(t1.order_estimated_delivery_date) IS NOT NULL
)

SELECT
    customer_state,
    COUNT(*) AS total_pedidos,
    SUM(
        CASE
            WHEN data_entrega > data_estimada THEN 1
            ELSE 0
        END
    ) AS pedidos_atrasados,
   
    ROUND(
        100.0 * SUM(
            CASE
                WHEN data_entrega > data_estimada THEN 1
                ELSE 0
            END
        ) / COUNT(*),
        2
    ) AS percentual_atrasos
FROM entregas

GROUP BY customer_state
ORDER BY percentual_atrasos DESC;