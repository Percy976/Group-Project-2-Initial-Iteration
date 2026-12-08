USE local_services_marketplace;

-- Add the verification field to an existing database if needed.
SET @verification_column_exists = (
    SELECT COUNT(*)
    FROM information_schema.columns
    WHERE table_schema = DATABASE()
      AND table_name = 'users'
      AND column_name = 'email_verified'
);

SET @verification_migration = IF(
    @verification_column_exists = 0,
    'ALTER TABLE users ADD COLUMN email_verified TINYINT(1) NOT NULL DEFAULT 0',
    'SELECT 1'
);

PREPARE verification_statement FROM @verification_migration;
EXECUTE verification_statement;
DEALLOCATE PREPARE verification_statement;

-- Store token hashes rather than the original email links.
CREATE TABLE IF NOT EXISTS email_verification_tokens (
    token_id INT NOT NULL AUTO_INCREMENT,
    user_id INT NOT NULL,
    token_hash CHAR(64) NOT NULL,
    expires_at DATETIME NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (token_id),
    UNIQUE KEY uq_verification_token_hash (token_hash),
    UNIQUE KEY uq_verification_user (user_id),

    CONSTRAINT fk_verification_user
        FOREIGN KEY (user_id)
        REFERENCES users (user_id)
        ON DELETE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;