## Validação dos pedidos por status e mês

Foi realizada uma investigação dos meses que apresentavam zero pedidos entregues na análise mensal.

Os resultados mostraram:

- Setembro de 2018: 15 pedidos cancelados e 1 enviado.
- Outubro de 2018: 4 pedidos cancelados.
- Não foram encontrados pedidos entregues nesses dois meses.

Também foram identificadas divergências entre resultados de consultas anteriores e a consulta revisada com COUNT(DISTINCT order_id)`. Para a análise final, foram adotados os resultados da consulta revisada, que também foram comparados com a contagem mensal de pedidos realizados.

## Decisão analítica

Os meses sem pedidos entregues foram mantidos na série temporal, com quantidade de pedidos entregues igual a zero e valor de vendas entregues igual a zero.

Os percentuais de variação foram mantidos como NULL quando o mês anterior não possuía valor positivo para comparação.



## Inconsistência nas datas de entrega

Durante a análise logística, foram identificados 8 pedidos com status `delivered`, mas sem data efetiva de entrega preenchida.

A investigação mostrou que esses registros possuíam valores vazios, e não necessariamente NULL, o que exigiu uma validação adicional utilizando TRIM() e julianday().

### Decisão de tratamento

Os 8 registros foram excluídos do cálculo de pontualidade, pois não possuem informações suficientes para comparar a data real com a data estimada.

Esses registros foram mantidos na base original e documentados como uma inconsistência de qualidade dos dados.