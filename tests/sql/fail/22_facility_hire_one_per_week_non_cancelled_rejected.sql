BEGIN;

INSERT INTO member (id, membership_number, first_name, surname)
VALUES ('11110000-0000-0000-0000-000000000022', 'M-HIRE-UQ-FAIL-1', 'Alex', 'Member');

INSERT INTO facility_type (id, type_name, max_capacity)
VALUES ('22220000-0000-0000-0000-000000000022', 'Hire UQ Studio', 20);

INSERT INTO facility (id, facility_type_id, name)
VALUES
  ('33330000-0000-0000-0000-000000000022', '22220000-0000-0000-0000-000000000022', 'Hire UQ Facility A'),
  ('44440000-0000-0000-0000-000000000022', '22220000-0000-0000-0000-000000000022', 'Hire UQ Facility B');

INSERT INTO facility_hire (id, member_id, facility_id, week_start_date, activity_type, start_datetime, end_datetime, booking_status)
VALUES (
  '55550000-0000-0000-0000-000000000022',
  '11110000-0000-0000-0000-000000000022',
  '33330000-0000-0000-0000-000000000022',
  DATE '2025-03-03',
  'PRIVATE_USE',
  TIMESTAMPTZ '2025-03-03 09:00:00+00',
  TIMESTAMPTZ '2025-03-03 10:00:00+00',
  'BOOKED'
);

-- Same member/week with non-cancelled status should fail facility_hire_one_per_week_uq.
INSERT INTO facility_hire (id, member_id, facility_id, week_start_date, activity_type, start_datetime, end_datetime, booking_status)
VALUES (
  '66660000-0000-0000-0000-000000000022',
  '11110000-0000-0000-0000-000000000022',
  '44440000-0000-0000-0000-000000000022',
  DATE '2025-03-03',
  'PRIVATE_USE',
  TIMESTAMPTZ '2025-03-05 09:00:00+00',
  TIMESTAMPTZ '2025-03-05 10:00:00+00',
  'BOOKED'
);
