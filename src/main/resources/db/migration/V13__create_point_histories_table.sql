CREATE TABLE point_histories (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id),
    amount BIGINT NOT NULL,
    type VARCHAR(10) NOT NULL,
    reason VARCHAR(200),
    order_id UUID,
    created_at TIMESTAMP NOT NULL
);
CREATE INDEX idx_point_histories_user_id ON point_histories(user_id);
