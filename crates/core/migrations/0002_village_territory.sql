CREATE TABLE village_profile (
    id UUID PRIMARY KEY,
    singleton BOOLEAN NOT NULL DEFAULT TRUE UNIQUE CHECK (singleton),
    official_code TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    district_name TEXT NOT NULL,
    regency_name TEXT NOT NULL,
    province_name TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by UUID,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_by UUID
);

CREATE TABLE territorial_unit_types (
    code TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by UUID,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_by UUID
);
INSERT INTO territorial_unit_types (code, name) VALUES
    ('DUSUN', 'Dusun'), ('RW', 'Rukun Warga'), ('RT', 'Rukun Tetangga');

CREATE TABLE territorial_units (
    id UUID PRIMARY KEY,
    village_id UUID NOT NULL REFERENCES village_profile(id),
    parent_id UUID,
    type_code TEXT NOT NULL REFERENCES territorial_unit_types(code),
    code TEXT NOT NULL,
    name TEXT NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by UUID,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_by UUID,
    UNIQUE (village_id, id),
    FOREIGN KEY (village_id, parent_id) REFERENCES territorial_units(village_id, id),
    CHECK (parent_id IS DISTINCT FROM id)
);
CREATE UNIQUE INDEX territorial_root_code ON territorial_units(village_id, type_code, code) WHERE parent_id IS NULL AND is_active;
CREATE UNIQUE INDEX territorial_child_code ON territorial_units(village_id, parent_id, type_code, code) WHERE parent_id IS NOT NULL AND is_active;
CREATE INDEX territorial_parent ON territorial_units(village_id, parent_id);
CREATE INDEX territorial_lookup ON territorial_units(village_id, type_code, is_active);

CREATE TABLE territorial_unit_history (
    id UUID PRIMARY KEY,
    unit_id UUID NOT NULL REFERENCES territorial_units(id),
    snapshot JSONB NOT NULL,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    recorded_by UUID
);
CREATE INDEX territorial_history_lookup ON territorial_unit_history(unit_id, recorded_at DESC);
