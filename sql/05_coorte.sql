-- Coorte: dos clientes que fizeram a 1ª compra em cada mês,
-- quantos % voltaram a comprar 1, 2, 3 e 6 meses depois, e em até 12 meses.
WITH compras AS (
    SELECT c.customer_unique_id,
           date_trunc('month', o.order_purchase_timestamp)::date AS mes
    FROM orders o
    JOIN customers c USING (customer_id)
    WHERE o.order_status = 'delivered'
),
primeira AS (
    SELECT customer_unique_id, min(mes) AS coorte FROM compras GROUP BY 1
),
atividade AS (
    SELECT DISTINCT p.coorte,
           ((extract(year FROM c.mes) - extract(year FROM p.coorte)) * 12
             + extract(month FROM c.mes) - extract(month FROM p.coorte))::int AS mes_n,
           c.customer_unique_id
    FROM compras c JOIN primeira p USING (customer_unique_id)
),
tamanho AS (
    SELECT coorte, count(*) AS clientes FROM primeira GROUP BY 1
)
SELECT a.coorte,
       t.clientes,
       round(100.0 * count(*) FILTER (WHERE mes_n = 1) / t.clientes, 2) AS m1_pct,
       round(100.0 * count(*) FILTER (WHERE mes_n = 2) / t.clientes, 2) AS m2_pct,
       round(100.0 * count(*) FILTER (WHERE mes_n = 3) / t.clientes, 2) AS m3_pct,
       round(100.0 * count(*) FILTER (WHERE mes_n = 6) / t.clientes, 2) AS m6_pct,
       round(100.0 * count(DISTINCT customer_unique_id) FILTER (WHERE mes_n BETWEEN 1 AND 12) / t.clientes, 2) AS voltou_em_12m_pct
FROM atividade a
JOIN tamanho t USING (coorte)
WHERE a.coorte BETWEEN '2017-01-01' AND '2018-06-01'
GROUP BY a.coorte, t.clientes
ORDER BY a.coorte;
