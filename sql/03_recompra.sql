-- Quantos clientes compram mais de uma vez?
-- customer_id muda a cada pedido; a pessoa é o customer_unique_id.
WITH por_cliente AS (
    SELECT c.customer_unique_id, count(DISTINCT o.order_id) AS pedidos
    FROM orders o
    JOIN customers c USING (customer_id)
    WHERE o.order_status = 'delivered'
    GROUP BY 1
)
SELECT pedidos,
       count(*) AS clientes,
       round(100.0 * count(*) / sum(count(*)) OVER (), 2) AS pct_clientes
FROM por_cliente
GROUP BY pedidos
ORDER BY pedidos;
