-- Faturamento, pedidos e ticket médio por mês (pedidos entregues).
-- Período jan/2017 a ago/2018: antes e depois disso a base tem poucos pedidos.
WITH pedidos AS (
    SELECT o.order_id,
           date_trunc('month', o.order_purchase_timestamp)::date AS mes,
           sum(p.payment_value) AS valor
    FROM orders o
    JOIN order_payments p USING (order_id)
    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp >= '2017-01-01'
      AND o.order_purchase_timestamp <  '2018-09-01'
    GROUP BY 1, 2
)
SELECT mes,
       count(*)             AS pedidos,
       round(sum(valor), 2) AS faturamento,
       round(avg(valor), 2) AS ticket_medio,
       round(100.0 * (sum(valor) / lag(sum(valor)) OVER (ORDER BY mes) - 1), 1) AS var_mes_pct
FROM pedidos
GROUP BY mes
ORDER BY mes;
