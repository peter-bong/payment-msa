CREATE TABLE coupons (
    id UUID PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    discount_type VARCHAR(10) NOT NULL,
    discount_value BIGINT NOT NULL,
    min_order_amount BIGINT NOT NULL DEFAULT 0,
    valid_from TIMESTAMP NOT NULL,
    valid_to TIMESTAMP NOT NULL,
    created_at TIMESTAMP NOT NULL
);
