CREATE TABLE ratings (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id),
    target_type VARCHAR(20) NOT NULL,
    target_id UUID NOT NULL,
    score SMALLINT NOT NULL,
    content VARCHAR(500),
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL,
    CONSTRAINT uk_ratings_user_target UNIQUE (user_id, target_type, target_id),
    CONSTRAINT chk_ratings_score CHECK (score BETWEEN 1 AND 5)
);
