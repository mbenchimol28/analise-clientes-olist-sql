-- A experiência da 1ª compra muda a chance de o cliente voltar?
-- Compara a taxa de recompra pelo atraso e pela nota do primeiro pedido.
WITH pedidos AS (
    SELECT c.customer_unique_id,
           o.order_id,
           o.order_purchase_timestamp,
           o.order_delivered_customer_date > o.order_estimated_delivery_date AS atrasou,
           row_number() OVER (PARTITION BY c.customer_unique_id ORDER BY o.order_purchase_timestamp) AS n,
           count(*)     OVER (PARTITION BY c.customer_unique_id)                                     AS total
    FROM orders o
    JOIN customers c USING (customer_id)
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
),
primeiro AS (
    SELECT p.*, r.nota
    FROM pedidos p
    LEFT JOIN (SELECT order_id, min(review_score) AS nota FROM order_reviews GROUP BY 1) r USING (order_id)
    WHERE p.n = 1
      AND p.order_purchase_timestamp < '2018-03-01'   -- 1ª compra com pelo menos 6 meses para o cliente voltar
)
SELECT 'Entrega da 1ª compra' AS dimensao,
       CASE WHEN atrasou THEN 'Atrasou' ELSE 'No prazo' END AS grupo,
       count(*) AS clientes,
       round(100.0 * avg((total > 1)::int), 2) AS pct_voltou
FROM primeiro GROUP BY 1, 2
UNION ALL
SELECT 'Nota da 1ª compra',
       CASE WHEN nota >= 4 THEN 'Nota 4 ou 5' WHEN nota = 3 THEN 'Nota 3' WHEN nota <= 2 THEN 'Nota 1 ou 2' ELSE 'Sem nota' END,
       count(*),
       round(100.0 * avg((total > 1)::int), 2)
FROM primeiro GROUP BY 1, 2
ORDER BY 1, 2;
