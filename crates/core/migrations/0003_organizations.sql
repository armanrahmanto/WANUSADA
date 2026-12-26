CREATE TABLE organizations (
    id UUID PRIMARY KEY,
    village_id UUID NOT NULL REFERENCES village_profile(id),
    parent_id UUID,
    code TEXT NOT NULL,
    name TEXT NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by UUID,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_by UUID,
    UNIQUE (village_id, id),
    UNIQUE (village_id, code),
    FOREIGN KEY (village_id, parent_id) REFERENCES organizations(village_id, id),
    CHECK (parent_id IS DISTINCT FROM id)
);
CREATE INDEX organizations_parent ON organizations(village_id, parent_id);

CREATE TABLE organization_positions (
    id UUID PRIMARY KEY,
    organization_id UUID NOT NULL REFERENCES organizations(id),
    code TEXT NOT NULL,
    name TEXT NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by UUID,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_by UUID,
    UNIQUE (organization_id, code)
);
CREATE INDEX organization_positions_active ON organization_positions(organization_id, is_active);
