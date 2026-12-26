CREATE TABLE organization_terms (
    id UUID PRIMARY KEY,
    organization_id UUID NOT NULL REFERENCES organizations(id),
    starts_on DATE NOT NULL,
    ends_on DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by UUID,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_by UUID,
    UNIQUE (organization_id, id),
    CHECK (ends_on IS NULL OR ends_on >= starts_on)
);

CREATE TABLE representation_allocations (
    id UUID PRIMARY KEY,
    term_id UUID NOT NULL REFERENCES organization_terms(id),
    representation_type TEXT NOT NULL,
    code TEXT NOT NULL,
    name TEXT NOT NULL,
    territorial_unit_id UUID REFERENCES territorial_units(id),
    seat_count INTEGER NOT NULL CHECK (seat_count > 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by UUID,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_by UUID,
    UNIQUE (term_id, code),
    UNIQUE (term_id, id)
);

CREATE TABLE organization_memberships (
    id UUID PRIMARY KEY,
    organization_id UUID NOT NULL,
    term_id UUID NOT NULL,
    allocation_id UUID,
    holder_name TEXT NOT NULL CHECK (btrim(holder_name) <> ''),
    starts_on DATE NOT NULL,
    ends_on DATE,
    appointment_reference TEXT,
    termination_reference TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by UUID,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_by UUID,
    FOREIGN KEY (organization_id, term_id) REFERENCES organization_terms(organization_id, id),
    FOREIGN KEY (term_id, allocation_id) REFERENCES representation_allocations(term_id, id),
    UNIQUE (organization_id, id),
    CHECK (ends_on IS NULL OR ends_on >= starts_on)
);

CREATE INDEX organization_memberships_term_idx ON organization_memberships(term_id, starts_on);
CREATE INDEX organization_memberships_allocation_idx ON organization_memberships(allocation_id, starts_on);

ALTER TABLE organization_positions
    ADD COLUMN requires_membership BOOLEAN NOT NULL DEFAULT false,
    ADD CONSTRAINT organization_positions_org_id_unique UNIQUE (organization_id, id);

ALTER TABLE position_assignments
    ADD COLUMN membership_id UUID REFERENCES organization_memberships(id);

CREATE INDEX position_assignments_membership_idx ON position_assignments(membership_id);
