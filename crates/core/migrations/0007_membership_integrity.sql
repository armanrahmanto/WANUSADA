CREATE FUNCTION validate_position_membership() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    p organization_positions%ROWTYPE;
    m organization_memberships%ROWTYPE;
BEGIN
    SELECT * INTO STRICT p FROM organization_positions WHERE id = NEW.position_id FOR UPDATE;
    IF NEW.membership_id IS NULL THEN
        IF p.requires_membership THEN
            RAISE EXCEPTION 'Membership required';
        END IF;
        RETURN NEW;
    END IF;
    SELECT * INTO STRICT m FROM organization_memberships WHERE id = NEW.membership_id FOR UPDATE;
    IF m.organization_id <> p.organization_id OR NEW.starts_on < m.starts_on
        OR (m.ends_on IS NOT NULL AND (NEW.ends_on IS NULL OR NEW.ends_on > m.ends_on)) THEN
        RAISE EXCEPTION 'Assignment outside membership organization or period';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER position_membership_guard
BEFORE INSERT OR UPDATE OF position_id, membership_id, starts_on, ends_on
ON position_assignments FOR EACH ROW EXECUTE FUNCTION validate_position_membership();

CREATE FUNCTION validate_membership_term() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    t organization_terms%ROWTYPE;
BEGIN
    SELECT * INTO STRICT t FROM organization_terms WHERE id = NEW.term_id FOR UPDATE;
    IF NEW.starts_on < t.starts_on OR
        (t.ends_on IS NOT NULL AND (NEW.ends_on IS NULL OR NEW.ends_on > t.ends_on)) THEN
        RAISE EXCEPTION 'Membership outside organization term';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER membership_term_guard
BEFORE INSERT OR UPDATE OF term_id, starts_on, ends_on
ON organization_memberships FOR EACH ROW EXECUTE FUNCTION validate_membership_term();
