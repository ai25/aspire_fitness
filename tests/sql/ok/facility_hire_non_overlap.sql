-- Facility hires are back-to-back in the same facility; this guards the boundary case where end==next start.
BEGIN;

INSERT INTO member (id, membership_number, first_name, surname)
VALUES
  ('00000000-0000-0000-0000-000000000001', 'M-001', 'Alex', 'Member'),
  ('00000000-0000-0000-0000-000000000002', 'M-002', 'Blair', 'Member');

INSERT INTO facility_type (id, type_name, max_capacity)
VALUES ('00000000-0000-0000-0000-000000000401', 'Court', 30);

INSERT INTO facility (id, facility_type_id, name)
VALUES ('00000000-0000-0000-0000-000000000501', '00000000-0000-0000-0000-000000000401', 'Court A');

INSERT INTO facility_hire (id, member_id, facility_id, week_start_date, activity_type, start_datetime, end_datetime, booking_status)
VALUES
  ('00000000-0000-0000-0000-000000000701', '00000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000501', '2025-03-05 10:00:00+00', 'TENNIS', TIMESTAMPTZ '2025-03-05 10:00:00+00', TIMESTAMPTZ '2025-03-05 11:00:00+00', 'BOOKED'),
  ('00000000-0000-0000-0000-000000000702', '00000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000501', '2025-03-05 10:00:00+00', 'BADMINTON', TIMESTAMPTZ '2025-03-05 11:00:00+00', TIMESTAMPTZ '2025-03-05 12:00:00+00', 'BOOKED');

DO $$
DECLARE
  hire_count integer;
BEGIN
  SELECT COUNT(*) INTO hire_count FROM facility_hire;
  IF hire_count <> 2 THEN
    RAISE EXCEPTION 'Expected 2 facility_hire rows, got %', hire_count;
  END IF;
END;
$$;

ROLLBACK;
