CREATE TABLE store_follows (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id),
    store_id UUID NOT NULL REFERENCES stores(id),
    created_at TIMESTAMP NOT NULL,
    CONSTRAINT uk_store_follows_user_store UNIQUE (user_id, store_id)
);
