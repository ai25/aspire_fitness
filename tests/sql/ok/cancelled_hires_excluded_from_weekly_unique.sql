-- Partial unique index excludes CANCELLED rows, so two cancelled hires in one week must coexist.
BEGIN;

INSERT INTO member (id, membership_number, first_name, surname)
VALUES ('aaaa0000-0000-0000-0000-000000000002', 'M-HIRE-CAN-1', 'Alex', 'Member');

INSERT INTO facility_type (id, type_name, max_capacity)
VALUES ('bbbb0000-0000-0000-0000-000000000002', 'Cancel Studio', 10);

INSERT INTO facility (id, facility_type_id, name)
VALUES ('cccc0000-0000-0000-0000-000000000002', 'bbbb0000-0000-0000-0000-000000000002', 'Cancel Facility');

INSERT INTO facility_hire (id, member_id, facility_id, week_start_date, activity_type, start_datetime, end_datetime, booking_status)
VALUES
  (
    'dddd0000-0000-0000-0000-000000000002',
    'aaaa0000-0000-0000-0000-000000000002',
    'cccc0000-0000-0000-0000-000000000002',
    DATE '2025-03-03',
    'PRIVATE_USE',
    TIMESTAMPTZ '2025-03-04 09:00:00+00',
    TIMESTAMPTZ '2025-03-04 10:00:00+00',
    'CANCELLED'
  ),
  (
    'eeee0000-0000-0000-0000-000000000002',
    'aaaa0000-0000-0000-0000-000000000002',
    'cccc0000-0000-0000-0000-000000000002',
    DATE '2025-03-03',
    'PRIVATE_USE',
    TIMESTAMPTZ '2025-03-04 09:00:00+00',
    TIMESTAMPTZ '2025-03-04 10:00:00+00',
    'CANCELLED'
  );

DO $$
DECLARE
  hire_count integer;
BEGIN
  SELECT COUNT(*) INTO hire_count
  FROM facility_hire
  WHERE member_id = 'aaaa0000-0000-0000-0000-000000000002'
    AND week_start_date = DATE '2025-03-03';

  IF hire_count <> 2 THEN
    RAISE EXCEPTION 'Expected 2 cancelled hires in same week, got %', hire_count;
  END IF;
END;
$$;

ROLLBACK;
