-- Categorias com mais avaliações ruins (nota 1 ou 2), com pelo menos 500 pedidos avaliados.
WITH cat AS (
    SELECT DISTINCT oi.order_id,
           coalesce(t.product_category_name_english, p.product_category_name, 'sem categoria') AS categoria
    FROM order_items oi
    JOIN products p USING (product_id)
    LEFT JOIN category_translation t USING (product_category_name)
)
SELECT c.categoria,
       count(*)                                          AS pedidos_avaliados,
       round(avg(r.review_score), 2)                     AS nota_media,
       round(100.0 * avg((r.review_score <= 2)::int), 1) AS pct_nota_1_ou_2
FROM cat c
JOIN order_reviews r USING (order_id)
GROUP BY 1
HAVING count(*) >= 500
ORDER BY pct_nota_1_ou_2 DESC
LIMIT 15;
