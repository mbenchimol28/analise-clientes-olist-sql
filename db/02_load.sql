-- Carga dos CSVs (montados em /data pelo docker-compose).
COPY customers            FROM '/data/olist_customers_dataset.csv'        CSV HEADER;
COPY sellers              FROM '/data/olist_sellers_dataset.csv'          CSV HEADER;
COPY category_translation FROM '/data/product_category_name_translation.csv' CSV HEADER;
COPY products             FROM '/data/olist_products_dataset.csv'         CSV HEADER;
COPY orders               FROM '/data/olist_orders_dataset.csv'           CSV HEADER;
COPY order_items          FROM '/data/olist_order_items_dataset.csv'      CSV HEADER;
COPY order_payments       FROM '/data/olist_order_payments_dataset.csv'   CSV HEADER;
COPY order_reviews        FROM '/data/olist_order_reviews_dataset.csv'    CSV HEADER;
COPY geolocation          FROM '/data/olist_geolocation_dataset.csv'      CSV HEADER;

CREATE INDEX ON orders (customer_id);
CREATE INDEX ON order_items (product_id);
CREATE INDEX ON order_reviews (order_id);
CREATE INDEX ON customers (customer_unique_id);
ANALYZE;
