CREATE TABLE user_coupons (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id),
    coupon_id UUID NOT NULL REFERENCES coupons(id),
    status VARCHAR(10) NOT NULL DEFAULT 'UNUSED',
    used_order_id UUID,
    issued_at TIMESTAMP NOT NULL,
    used_at TIMESTAMP
);
CREATE INDEX idx_user_coupons_user_id ON user_coupons(user_id);
