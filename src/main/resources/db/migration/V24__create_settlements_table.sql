CREATE TABLE settlements (
    id UUID PRIMARY KEY,
    merchant_id UUID NOT NULL REFERENCES merchants(id),
    period_start DATE NOT NULL,
    period_end DATE NOT NULL,
    total_amount BIGINT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    created_at TIMESTAMP NOT NULL
);
CREATE INDEX idx_settlements_merchant_id ON settlements(merchant_id);
