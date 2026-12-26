ALTER TABLE organization_positions
    ADD COLUMN max_holders INTEGER NOT NULL DEFAULT 1,
    ADD CONSTRAINT organization_positions_max_holders_positive CHECK (max_holders > 0);
