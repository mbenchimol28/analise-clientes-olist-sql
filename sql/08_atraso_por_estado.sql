-- Onde o atraso pesa mais: % de pedidos atrasados, prazo real e nota média por estado.
SELECT c.customer_state AS uf,
       count(*) AS pedidos,
       round(100.0 * avg((o.order_delivered_customer_date > o.order_estimated_delivery_date)::int), 1) AS pct_atrasados,
       round(avg(o.order_delivered_customer_date::date - o.order_purchase_timestamp::date), 1)        AS dias_entrega_medio,
       round(avg(r.review_score), 2) AS nota_media
FROM orders o
JOIN customers c USING (customer_id)
LEFT JOIN order_reviews r USING (order_id)
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY 1
HAVING count(*) >= 300
ORDER BY pct_atrasados DESC;
