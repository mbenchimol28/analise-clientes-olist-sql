-- Faturamento, clientes e ticket médio por estado do cliente (pedidos entregues).
SELECT c.customer_state                     AS uf,
       count(DISTINCT c.customer_unique_id) AS clientes,
       count(DISTINCT o.order_id)           AS pedidos,
       round(sum(p.payment_value), 2)       AS faturamento,
       round(sum(p.payment_value) / count(DISTINCT o.order_id), 2) AS ticket_medio,
       round(100.0 * sum(p.payment_value) / sum(sum(p.payment_value)) OVER (), 1) AS pct_faturamento
FROM orders o
JOIN customers c      USING (customer_id)
JOIN order_payments p USING (order_id)
WHERE o.order_status = 'delivered'
GROUP BY 1
ORDER BY faturamento DESC;
