-- Modelo do Olist: 9 tabelas, chaves primárias e estrangeiras.
CREATE TABLE customers (
    customer_id              char(32) PRIMARY KEY,
    customer_unique_id       char(32) NOT NULL,   -- a mesma pessoa recebe um customer_id por pedido
    customer_zip_code_prefix char(5),
    customer_city            text,
    customer_state           char(2)
);

CREATE TABLE sellers (
    seller_id              char(32) PRIMARY KEY,
    seller_zip_code_prefix char(5),
    seller_city            text,
    seller_state           char(2)
);

CREATE TABLE category_translation (
    product_category_name         text PRIMARY KEY,
    product_category_name_english text
);

CREATE TABLE products (
    product_id                 char(32) PRIMARY KEY,
    product_category_name      text,
    product_name_lenght        int,
    product_description_lenght int,
    product_photos_qty         int,
    product_weight_g           int,
    product_length_cm          int,
    product_height_cm          int,
    product_width_cm           int
);

CREATE TABLE orders (
    order_id                      char(32) PRIMARY KEY,
    customer_id                   char(32) NOT NULL REFERENCES customers,
    order_status                  text,
    order_purchase_timestamp      timestamp,
    order_approved_at             timestamp,
    order_delivered_carrier_date  timestamp,
    order_delivered_customer_date timestamp,
    order_estimated_delivery_date timestamp
);

CREATE TABLE order_items (
    order_id            char(32) REFERENCES orders,
    order_item_id       int,
    product_id          char(32) REFERENCES products,
    seller_id           char(32) REFERENCES sellers,
    shipping_limit_date timestamp,
    price               numeric(10,2),
    freight_value       numeric(10,2),
    PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE order_payments (
    order_id             char(32) REFERENCES orders,
    payment_sequential   int,
    payment_type         text,
    payment_installments int,
    payment_value        numeric(10,2),
    PRIMARY KEY (order_id, payment_sequential)
);

-- review_id se repete em alguns pedidos na base original, por isso a chave é composta.
CREATE TABLE order_reviews (
    review_id               char(32),
    order_id                char(32) REFERENCES orders,
    review_score            int CHECK (review_score BETWEEN 1 AND 5),
    review_comment_title    text,
    review_comment_message  text,
    review_creation_date    timestamp,
    review_answer_timestamp timestamp,
    PRIMARY KEY (review_id, order_id)
);

CREATE TABLE geolocation (
    geolocation_zip_code_prefix char(5),
    geolocation_lat             double precision,
    geolocation_lng             double precision,
    geolocation_city            text,
    geolocation_state           char(2)
);
