-- Capacity boundary test: booking count exactly equal to effective capacity must be accepted.
BEGIN;

INSERT INTO member (id, membership_number, first_name, surname)
VALUES
  ('aaaa0000-0000-0000-0000-000000000005', 'M-CAP-1', 'Alex', 'Member'),
  ('bbbb0000-0000-0000-0000-000000000005', 'M-CAP-2', 'Blair', 'Member');

INSERT INTO membership_plan (id, weekly_subscription_fee, free_classes_per_week, extra_class_fee)
VALUES ('cccc0000-0000-0000-0000-000000000005', 20.00, 2, 5.00);

INSERT INTO membership (id, member_id, start_date, end_date, plan_id, status)
VALUES
  ('dddd0000-0000-0000-0000-000000000005', 'aaaa0000-0000-0000-0000-000000000005', DATE '2025-01-01', NULL, 'cccc0000-0000-0000-0000-000000000005', 'ACTIVE'),
  ('eeee0000-0000-0000-0000-000000000005', 'bbbb0000-0000-0000-0000-000000000005', DATE '2025-01-01', NULL, 'cccc0000-0000-0000-0000-000000000005', 'ACTIVE');

INSERT INTO staff (id, staff_number, first_name, surname, role)
VALUES ('ffff0000-0000-0000-0000-000000000005', 'S-CAP-1', 'Pat', 'Trainer', 'INSTRUCTOR');

INSERT INTO fitness_class (id, class_code, name, instructor_id, duration_minutes, max_class_size)
VALUES ('11110000-0000-0000-0000-000000000005', 'C-CAP-1', 'HIIT', 'ffff0000-0000-0000-0000-000000000005', 45, 10);

INSERT INTO facility_type (id, type_name, max_capacity)
VALUES ('22220000-0000-0000-0000-000000000005', 'Cap Facility Type', 2);

INSERT INTO facility (id, facility_type_id, name)
VALUES ('33330000-0000-0000-0000-000000000005', '22220000-0000-0000-0000-000000000005', 'Cap Facility');

INSERT INTO class_session (id, class_id, facility_id, start_datetime, end_datetime, status)
VALUES ('44440000-0000-0000-0000-000000000005', '11110000-0000-0000-0000-000000000005', '33330000-0000-0000-0000-000000000005', TIMESTAMPTZ '2025-03-12 18:00:00+00', TIMESTAMPTZ '2025-03-12 18:45:00+00', 'SCHEDULED');

INSERT INTO class_booking (id, member_id, session_id, week_start_date, booking_status)
VALUES
  ('55550000-0000-0000-0000-000000000005', 'aaaa0000-0000-0000-0000-000000000005', '44440000-0000-0000-0000-000000000005', DATE '2025-03-03', 'BOOKED'),
  ('66660000-0000-0000-0000-000000000005', 'bbbb0000-0000-0000-0000-000000000005', '44440000-0000-0000-0000-000000000005', DATE '2025-03-03', 'BOOKED');

DO $$
DECLARE
  occupied_count integer;
BEGIN
  SELECT COUNT(*) INTO occupied_count
  FROM class_booking
  WHERE session_id = '44440000-0000-0000-0000-000000000005'
    AND booking_status IN ('BOOKED','ATTENDED','NO_SHOW');

  IF occupied_count <> 2 THEN
    RAISE EXCEPTION 'Expected exactly capacity bookings (2), got %', occupied_count;
  END IF;
END;
$$;

ROLLBACK;
