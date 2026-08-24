CREATE TABLE webhook_events (
    id UUID PRIMARY KEY,
    pg_code VARCHAR(20) NOT NULL,
    payload TEXT NOT NULL,
    processed BOOLEAN NOT NULL DEFAULT FALSE,
    received_at TIMESTAMP NOT NULL
);
CREATE INDEX idx_webhook_events_processed ON webhook_events(processed);
