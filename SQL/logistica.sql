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