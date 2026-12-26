CREATE TABLE position_assignments (
    id UUID PRIMARY KEY,
    position_id UUID NOT NULL REFERENCES organization_positions(id),
    holder_name TEXT NOT NULL CHECK (length(btrim(holder_name)) > 0),
    starts_on DATE NOT NULL,
    ends_on DATE,
    appointment_reference TEXT,
    termination_reference TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by UUID,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_by UUID,
    CHECK (ends_on IS NULL OR ends_on >= starts_on)
);
CREATE INDEX position_assignments_history ON position_assignments(position_id, starts_on DESC);
