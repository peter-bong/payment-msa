CREATE TABLE payment_methods (
    id UUID PRIMARY KEY,
    merchant_id UUID NOT NULL REFERENCES merchants(id),
    type VARCHAR(20) NOT NULL,
    detail VARCHAR(200),
    created_at TIMESTAMP NOT NULL
);
CREATE INDEX idx_payment_methods_merchant_id ON payment_methods(merchant_id);
