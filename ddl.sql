CREATE EXTENSION IF NOT EXISTS pgcrypto;  -- gen_random_uuid()
CREATE EXTENSION IF NOT EXISTS btree_gist; -- EXCLUDE constraints with uuid/text equality


CREATE TABLE member (
    id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    membership_number TEXT NOT NULL UNIQUE,
    first_name        TEXT NOT NULL,
    surname           TEXT NOT NULL,
    address           TEXT,
    phone_number      TEXT,
    email             TEXT,
    dob               DATE
);


CREATE TABLE membership_plan (
    id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    -- syntax: column_name NUMERIC(precision, scale)
    weekly_subscription_fee NUMERIC(10,2) NOT NULL CHECK (weekly_subscription_fee >= 0),
    free_classes_per_week   INTEGER NOT NULL CHECK (free_classes_per_week >= 0),
    extra_class_fee         NUMERIC(10,2) NOT NULL CHECK (extra_class_fee >= 0)
);


CREATE TABLE membership (
    id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    member_id  UUID NOT NULL REFERENCES member(id) ON DELETE CASCADE,
    start_date DATE NOT NULL,
    end_date   DATE, -- may be null while membership is active
    plan_id    UUID NOT NULL REFERENCES membership_plan(id),
    -- restrict status to only these values
    status     TEXT NOT NULL CHECK (status IN ('ACTIVE','EXPIRED','CANCELLED','PENDING')),
    -- start_date <= end_date (when end_date present)
    CONSTRAINT membership_dates_chk CHECK (end_date IS NULL OR end_date >= start_date)
);

ALTER TABLE membership
ADD CONSTRAINT membership_active_end_date_null_chk
CHECK (status <> 'ACTIVE' OR end_date IS NULL);

-- at most one ACTIVE membership per member (enforced by partial unique index)
-- this makes it impossible to insert/update a second active membership for the same member_id
CREATE UNIQUE INDEX membership_one_active_per_member
ON membership (member_id)
WHERE status = 'ACTIVE';


CREATE TABLE staff (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    staff_number TEXT NOT NULL UNIQUE,
    first_name   TEXT NOT NULL,
    surname      TEXT NOT NULL,
    role         TEXT NOT NULL CHECK (role IN ('INSTRUCTOR','RECEPTION','MANAGER','ADMIN','OTHER')),
    phone        TEXT
);


CREATE TABLE fitness_class (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    instructor_id    UUID REFERENCES staff(id) ON DELETE SET NULL,
    class_code       TEXT NOT NULL UNIQUE,
    name             TEXT NOT NULL,
    duration_minutes INTEGER NOT NULL CHECK (duration_minutes > 0),
    max_class_size   INTEGER NOT NULL CHECK (max_class_size > 0),
    is_active        BOOLEAN DEFAULT true
);


CREATE TABLE facility_type (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    type_name    TEXT NOT NULL UNIQUE,
    max_capacity INTEGER NOT NULL CHECK (max_capacity > 0)
);


CREATE TABLE facility (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    facility_type_id UUID NOT NULL REFERENCES facility_type(id),
    name             TEXT NOT NULL UNIQUE
);


CREATE TABLE facility_hire (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    member_id       UUID NOT NULL REFERENCES member(id) ON DELETE CASCADE,
    facility_id     UUID NOT NULL REFERENCES facility(id) ON DELETE CASCADE,
    week_start_date DATE NOT NULL,  -- enables one facility per week enforcement
    activity_type   TEXT NOT NULL,
    start_datetime  TIMESTAMPTZ NOT NULL,
    end_datetime    TIMESTAMPTZ NOT NULL,
    booked_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    cancelled_at    TIMESTAMPTZ,
    booking_status  TEXT NOT NULL CHECK (booking_status IN ('BOOKED','CANCELLED','COMPLETED')),
    CHECK (end_datetime > start_datetime),
    -- enforce (end_datetime - start_datetime) <= 2 hours
    CHECK (end_datetime <= start_datetime + interval '2 hours')
);

-- one facility hire per member per week, excluding cancelled
CREATE UNIQUE INDEX facility_hire_one_per_week_uq
ON facility_hire(member_id, week_start_date)
WHERE booking_status <> 'CANCELLED';

-- no overlapping hires in the same facility (ignoring cancelled)
ALTER TABLE facility_hire
ADD CONSTRAINT facility_hire_no_overlap_excl
EXCLUDE USING gist (
    facility_id WITH =,
    tstzrange(start_datetime, end_datetime, '[)') WITH &&
)
WHERE (booking_status <> 'CANCELLED');

-- useful indexes
CREATE INDEX facility_hire_facility_start_idx ON facility_hire(facility_id, start_datetime);
CREATE INDEX facility_hire_member_week_idx ON facility_hire(member_id, week_start_date);


CREATE TABLE class_session (
    id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    class_id       UUID NOT NULL REFERENCES fitness_class(id),
    facility_id    UUID NOT NULL REFERENCES facility(id),
    start_datetime TIMESTAMPTZ NOT NULL,
    end_datetime   TIMESTAMPTZ NOT NULL,
    status         TEXT NOT NULL CHECK (status IN ('SCHEDULED','CANCELLED','COMPLETED')),
    CHECK (end_datetime > start_datetime),
    -- a facility cannot host overlapping CLASS_SESSION time ranges.
    EXCLUDE USING gist (
        facility_id WITH =,  -- for rows where facility_id is the same (=)
        tstzrange(start_datetime,end_datetime,'[)') WITH &&  -- range between start and end must not overlap ('[' = inclusive start, exclusive end)
    )
    WHERE (status <> 'CANCELLED')  -- exclude cancelled rows
);


CREATE TABLE class_booking (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    member_id       UUID NOT NULL REFERENCES member(id) ON DELETE CASCADE,
    session_id      UUID NOT NULL REFERENCES class_session(id) ON DELETE CASCADE,
    week_start_date DATE NOT NULL, -- enables 5 free classes per week enforcement
    booked_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    cancelled_at    TIMESTAMPTZ,
    attended_at     TIMESTAMPTZ,
    booking_status  TEXT NOT NULL CHECK (booking_status IN ('BOOKED','CANCELLED','ATTENDED','NO_SHOW'))
);

-- enforce no double booking for the same member in the same session
-- however, we should allow duplicates if the previous one is cancelled
CREATE UNIQUE INDEX class_booking_member_session_active_uq
ON class_booking (member_id, session_id)
WHERE booking_status <> 'CANCELLED';


CREATE TABLE weekly_bill (
    id                   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    member_id            UUID NOT NULL REFERENCES member(id) ON DELETE CASCADE,
    plan_id              UUID NOT NULL REFERENCES membership_plan(id),
    week_start_date      DATE NOT NULL,
    week_end_date        DATE NOT NULL,
    subscription_amount  NUMERIC(10,2) NOT NULL CHECK (subscription_amount >= 0),
    free_classes_allowed INTEGER NOT NULL CHECK (free_classes_allowed >= 0),
    extra_classes_count  INTEGER NOT NULL CHECK (extra_classes_count >= 0),
    extra_classes_amount NUMERIC(10,2) NOT NULL CHECK (extra_classes_amount >= 0),
    total_amount         NUMERIC(10,2) NOT NULL CHECK (total_amount >= 0),
    created_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    status               TEXT NOT NULL CHECK (status IN ('DRAFT','ISSUED','PAID','VOID')),
    CHECK (week_end_date > week_start_date)
);

-- ENFORCE: unique(member_id, week_start_date) (one bill per member per week)
CREATE UNIQUE INDEX weekly_bill_member_week
ON weekly_bill (member_id, week_start_date);

CREATE INDEX weekly_bill_status_idx ON weekly_bill(status); -- for status updates


CREATE TABLE bill_line_item (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    bill_id     UUID NOT NULL REFERENCES weekly_bill(id) ON DELETE CASCADE,
    booking_id  UUID REFERENCES class_booking(id) ON DELETE SET NULL,
    item_type   TEXT NOT NULL CHECK (item_type IN ('EXTRA_CLASS')), -- only extra classes produce line items currently
    unit_amount NUMERIC(10,2) NOT NULL CHECK (unit_amount >= 0),
    quantity    INTEGER NOT NULL CHECK (quantity > 0),
    line_total  NUMERIC(10,2) NOT NULL CHECK (line_total >= 0)
);

-- ENFORCE: unique(bill_id, booking_id) to prevent charging the same booking twice.
CREATE UNIQUE INDEX bill_line_item_bill_booking
ON bill_line_item (bill_id, booking_id)
WHERE booking_id IS NOT NULL;

CREATE INDEX bill_line_item_bill_idx ON bill_line_item(bill_id);


CREATE TABLE payment (
    id      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    bill_id UUID NOT NULL REFERENCES weekly_bill(id) ON DELETE CASCADE,
    amount  NUMERIC(10,2) NOT NULL CHECK (amount > 0),
    paid_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    method  TEXT NOT NULL CHECK (method IN ('CASH','CARD','BANK_TRANSFER','OTHER')),
    reference TEXT
);

CREATE INDEX payment_bill_idx ON payment(bill_id);


CREATE TABLE medical_condition (
    id      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name    TEXT NOT NULL UNIQUE,
    notes   TEXT
);


CREATE TABLE member_medical_condition (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    member_id    UUID NOT NULL REFERENCES member(id) ON DELETE CASCADE,
    condition_id UUID NOT NULL REFERENCES medical_condition(id),
    details      TEXT,
    active_from  DATE NOT NULL,
    active_to    DATE,
    CONSTRAINT mmc_dates_chk CHECK (active_to IS NULL OR active_to >= active_from),
    CONSTRAINT mmc_unique_member_condition_period UNIQUE (member_id, condition_id, active_from)
);

CREATE INDEX mmc_member_condition_idx ON member_medical_condition(
    member_id, condition_id, active_from
);


-- =====================================================
-- Triggers
-- =====================================================


-- enforce effective session capacity = min(FACILITY_TYPE.max_capacity, FITNESS_CLASS.max_class_size)
-- and number of BOOKED/ATTENDED bookings must not exceed it.
CREATE OR REPLACE FUNCTION class_booking_enforce_capacity()
RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
    effective_capacity integer;
    active_count integer;
BEGIN
    -- only enforce when the NEW row consumes capacity
    IF NEW.booking_status NOT IN ('BOOKED','ATTENDED') THEN
        RETURN NEW;
    END IF;

    -- lock the session row so concurrent inserts for the same session queue up
    -- ideally, in a real world scenario, we would also lock fitness_class and facility_type,
    -- since someone could be lowering capacity concurrently with inserts
    SELECT LEAST(ft.max_capacity, fc.max_class_size)
    INTO effective_capacity
    FROM class_session cs
    JOIN facility f        ON f.id = cs.facility_id
    JOIN facility_type ft  ON ft.id = f.facility_type_id
    JOIN fitness_class fc  ON fc.id = cs.class_id
    WHERE cs.id = NEW.session_id
    FOR UPDATE;  -- FOR UPDATE locks the row until the transaction ends

    IF effective_capacity IS NULL THEN
        RAISE EXCEPTION 'Cannot determine effective capacity for session %', NEW.session_id;
    END IF;

    -- count current active bookings for that session
    SELECT COUNT(*)
    INTO active_count
    FROM class_booking cb
    WHERE cb.session_id = NEW.session_id
      AND cb.booking_status IN ('BOOKED','ATTENDED');

    -- if this insert would exceed capacity, block it
    IF active_count >= effective_capacity THEN
        RAISE EXCEPTION 'Session % is full (%/%).',
            NEW.session_id, active_count, effective_capacity
            USING ERRCODE = 'check_violation';
    END IF;

    RETURN NEW;
END;
$$;


CREATE TRIGGER trg_class_booking_capacity
BEFORE INSERT OR UPDATE ON class_booking
FOR EACH ROW
EXECUTE FUNCTION class_booking_enforce_capacity();


-- ENFORCE (no overlap with classes): FACILITY_HIRE must not overlap CLASS_SESSION in same facility.
CREATE OR REPLACE FUNCTION prevent_hire_overlapping_class_session()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    hire_range tstzrange;
BEGIN
    -- skip checks for cancelled hires
    IF NEW.booking_status = 'CANCELLED' THEN
        RETURN NEW;
    END IF;

    hire_range := tstzrange(NEW.start_datetime, NEW.end_datetime, '[)');

    IF EXISTS (
        SELECT 1
        FROM class_session cs
        WHERE cs.facility_id = NEW.facility_id
          AND cs.status <> 'CANCELLED'
          AND tstzrange(cs.start_datetime, cs.end_datetime, '[)') && hire_range
    ) THEN
        RAISE EXCEPTION
            'Facility hire overlaps an existing class session (facility_id=%).',
            NEW.facility_id
            USING ERRCODE = 'check_violation';
    END IF;

    RETURN NEW;
END;
$$;


CREATE TRIGGER trg_prevent_hire_overlap_class
BEFORE INSERT OR UPDATE OF facility_id, start_datetime, end_datetime, booking_status
ON facility_hire
FOR EACH ROW
EXECUTE FUNCTION prevent_hire_overlapping_class_session();


-- enforce that quota-consuming bookings are allowed only for members with an
-- ACTIVE membership covering that booking week.
-- IMPORTANT: free_classes_per_week is a billing threshold, not a booking cap.
-- Members may book more than the free allowance; excess classes become billable.
CREATE OR REPLACE FUNCTION enforce_free_class_quota_per_week()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    has_active_membership boolean;
BEGIN
    -- enforce membership only for statuses that consume weekly quota/billing.
    IF NEW.booking_status NOT IN ('BOOKED','ATTENDED','NO_SHOW') THEN
        RETURN NEW;
    END IF;

    SELECT EXISTS (
        SELECT 1
        FROM membership m
        WHERE m.member_id = NEW.member_id
          AND m.status = 'ACTIVE'
          AND m.start_date <= NEW.week_start_date
          AND (m.end_date IS NULL OR m.end_date >= NEW.week_start_date)
    )
    INTO has_active_membership;

    IF NOT has_active_membership THEN
        RAISE EXCEPTION
            'No active membership/plan found for member % in week starting %',
            NEW.member_id, NEW.week_start_date
            USING ERRCODE = 'check_violation';
    END IF;

    RETURN NEW;
END;
$$;


CREATE TRIGGER trg_enforce_free_class_quota
BEFORE INSERT OR UPDATE OF member_id, week_start_date, booking_status
ON class_booking
FOR EACH ROW
EXECUTE FUNCTION enforce_free_class_quota_per_week();


-- compute bill header totals consistently.
CREATE OR REPLACE FUNCTION trg_weekly_bill_compute_totals()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    -- week end date convention: start + 6 days (Mon..Sun)
    IF NEW.week_end_date IS NULL THEN
        NEW.week_end_date := NEW.week_start_date + 6;
    END IF;

    NEW.extra_classes_amount :=
        round(
            (NEW.extra_classes_count::numeric *
             (NEW.extra_classes_amount / NULLIF(NEW.extra_classes_count, 0))),
        2);

    -- the above is a no-op if caller already set amount; below is safer: compute from plan if amounts are missing.

    -- if caller didn't set extra_classes_amount explicitly, keep it computed from plan if possible.
    IF (TG_OP = 'INSERT' OR TG_OP = 'UPDATE') THEN
        IF NEW.extra_classes_amount IS NULL THEN
            NEW.extra_classes_amount := 0;
        END IF;

        IF NEW.subscription_amount IS NULL THEN
            NEW.subscription_amount := 0;
        END IF;

        NEW.total_amount := round(NEW.subscription_amount + NEW.extra_classes_amount, 2);
    END IF;

    RETURN NEW;
END;
$$;


CREATE TRIGGER weekly_bill_compute_totals_biu
BEFORE INSERT OR UPDATE OF week_start_date, week_end_date,
    subscription_amount, extra_classes_amount, extra_classes_count
ON weekly_bill
FOR EACH ROW
EXECUTE FUNCTION trg_weekly_bill_compute_totals();


-- compute bill line item totals.
CREATE OR REPLACE FUNCTION trg_bill_line_item_compute_total()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.line_total := round(NEW.unit_amount * NEW.quantity, 2);
    RETURN NEW;
END;
$$;


CREATE TRIGGER bill_line_item_compute_total_biu
BEFORE INSERT OR UPDATE OF unit_amount, quantity
ON bill_line_item
FOR EACH ROW
EXECUTE FUNCTION trg_bill_line_item_compute_total();


-- update weekly_bill.status when payments are recorded (simple “paid in full” logic).
CREATE OR REPLACE FUNCTION trg_payment_update_bill_status()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    paid_sum numeric(10,2);
    bill_total numeric(10,2);
BEGIN
    SELECT COALESCE(SUM(p.amount), 0)::numeric(10,2)
    INTO paid_sum
    FROM payment p
    WHERE p.bill_id = NEW.bill_id;

    SELECT total_amount
    INTO bill_total
    FROM weekly_bill b
    WHERE b.id = NEW.bill_id;

    IF bill_total IS NULL THEN
        RAISE EXCEPTION 'Unknown bill_id %', NEW.bill_id;
    END IF;

    IF paid_sum >= bill_total AND bill_total > 0 THEN
        UPDATE weekly_bill
        SET status = 'PAID'
        WHERE id = NEW.bill_id
          AND status <> 'VOID';
    END IF;

    RETURN NEW;
END;
$$;


CREATE TRIGGER payment_update_bill_status_ai
AFTER INSERT
ON payment
FOR EACH ROW
EXECUTE FUNCTION trg_payment_update_bill_status();
