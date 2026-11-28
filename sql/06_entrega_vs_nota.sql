-- Atraso na entrega x nota da avaliação.
WITH entregas AS (
    SELECT order_id,
           order_delivered_customer_date::date - order_estimated_delivery_date::date AS dias_vs_prazo,
           order_delivered_customer_date::date - order_purchase_timestamp::date      AS dias_entrega
    FROM orders
    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
),
notas AS (
    SELECT order_id, avg(review_score) AS nota FROM order_reviews GROUP BY 1
)
SELECT CASE
           WHEN dias_vs_prazo <= -7 THEN '1. 7+ dias antes do prazo'
           WHEN dias_vs_prazo <=  0 THEN '2. No prazo (até 6 dias antes)'
           WHEN dias_vs_prazo <=  3 THEN '3. 1 a 3 dias de atraso'
           WHEN dias_vs_prazo <= 10 THEN '4. 4 a 10 dias de atraso'
           ELSE                          '5. Mais de 10 dias de atraso'
       END AS faixa,
       count(*)                                           AS pedidos,
       round(100.0 * count(*) / sum(count(*)) OVER (), 1) AS pct_pedidos,
       round(avg(n.nota), 2)                              AS nota_media,
       round(100.0 * avg((n.nota <= 2)::int), 1)          AS pct_nota_1_ou_2,
       round(avg(dias_entrega), 1)                        AS dias_entrega_medio
FROM entregas e
JOIN notas n USING (order_id)
GROUP BY 1
ORDER BY 1;
