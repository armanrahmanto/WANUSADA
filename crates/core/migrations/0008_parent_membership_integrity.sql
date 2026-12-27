-- Reject parent changes that would invalidate existing historical records.
CREATE FUNCTION guard_term_memberships() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM organization_memberships m WHERE m.term_id = OLD.id
        AND (m.starts_on < NEW.starts_on OR
            (NEW.ends_on IS NOT NULL AND (m.ends_on IS NULL OR m.ends_on > NEW.ends_on)))) THEN
        RAISE EXCEPTION 'Term change would invalidate membership';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER term_memberships_guard
BEFORE UPDATE OF starts_on, ends_on ON organization_terms
FOR EACH ROW EXECUTE FUNCTION guard_term_memberships();

CREATE FUNCTION guard_membership_assignments() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM position_assignments a
        JOIN organization_positions p ON p.id = a.position_id
        WHERE a.membership_id = OLD.id AND
        (p.organization_id <> NEW.organization_id OR a.starts_on < NEW.starts_on OR
         (NEW.ends_on IS NOT NULL AND (a.ends_on IS NULL OR a.ends_on > NEW.ends_on)))) THEN
        RAISE EXCEPTION 'Membership change would invalidate assignment';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER membership_assignments_guard
BEFORE UPDATE OF organization_id, starts_on, ends_on ON organization_memberships
FOR EACH ROW EXECUTE FUNCTION guard_membership_assignments();

CREATE FUNCTION guard_position_assignments() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM position_assignments a
        LEFT JOIN organization_memberships m ON m.id = a.membership_id
        WHERE a.position_id = OLD.id AND
        ((NEW.requires_membership AND a.membership_id IS NULL) OR
         (a.membership_id IS NOT NULL AND m.organization_id <> NEW.organization_id))) THEN
        RAISE EXCEPTION 'Position change would invalidate assignment';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER position_assignments_guard
BEFORE UPDATE OF organization_id, requires_membership ON organization_positions
FOR EACH ROW EXECUTE FUNCTION guard_position_assignments();
