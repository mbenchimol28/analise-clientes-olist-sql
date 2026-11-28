-- Segmentação RFM (recência, frequência, valor) por cliente.
-- Data de referência: o dia seguinte à última compra da base.
-- Como quase todos os clientes compraram uma vez só, F vira 1 (comprou 1 vez) ou 5 (mais de 1),
-- e R e M são quintis (1 = pior, 5 = melhor).
CREATE OR REPLACE VIEW rfm_clientes AS
WITH ref AS (
    SELECT max(order_purchase_timestamp)::date + 1 AS data_ref FROM orders
),
base AS (
    SELECT c.customer_unique_id,
           max(o.order_purchase_timestamp)::date AS ultima_compra,
           count(DISTINCT o.order_id)            AS frequencia,
           sum(p.payment_value)                  AS valor
    FROM orders o
    JOIN customers c      USING (customer_id)
    JOIN order_payments p USING (order_id)
    WHERE o.order_status = 'delivered'
    GROUP BY 1
),
notas AS (
    SELECT b.*,
           r.data_ref - b.ultima_compra                               AS recencia_dias,
           ntile(5) OVER (ORDER BY r.data_ref - b.ultima_compra DESC) AS r,
           CASE WHEN b.frequencia > 1 THEN 5 ELSE 1 END                AS f,
           ntile(5) OVER (ORDER BY b.valor)                            AS m
    FROM base b CROSS JOIN ref r
)
SELECT *,
       CASE
           WHEN f = 5 AND r >= 4  THEN 'Campeões'
           WHEN f = 5             THEN 'Fiéis em risco'
           WHEN r >= 4 AND m >= 4 THEN 'Novos de alto valor'
           WHEN r >= 4            THEN 'Novos'
           WHEN r = 3             THEN 'Precisam de atenção'
           WHEN m >= 4            THEN 'Alto valor sumido'
           ELSE                        'Perdidos'
       END AS segmento
FROM notas;

SELECT segmento,
       count(*)                                               AS clientes,
       round(100.0 * count(*) / sum(count(*)) OVER (), 1)     AS pct_clientes,
       round(avg(recencia_dias))                              AS recencia_media_dias,
       round(avg(frequencia), 2)                              AS pedidos_medios,
       round(sum(valor), 2)                                   AS valor_total,
       round(100.0 * sum(valor) / sum(sum(valor)) OVER (), 1) AS pct_valor
FROM rfm_clientes
GROUP BY segmento
ORDER BY valor_total DESC;
