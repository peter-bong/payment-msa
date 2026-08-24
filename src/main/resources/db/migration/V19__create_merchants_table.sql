CREATE TABLE merchants (
    id UUID PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    api_key VARCHAR(100) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP NOT NULL,
    CONSTRAINT uk_merchants_api_key UNIQUE (api_key)
);
