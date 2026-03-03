BEGIN;

INSERT INTO member (id, membership_number, first_name, surname)
VALUES ('11110000-0000-0000-0000-000000000012', 'M-HIRE-2H-FAIL-1', 'Alex', 'Member');

INSERT INTO facility_type (id, type_name, max_capacity)
VALUES ('22220000-0000-0000-0000-000000000012', 'Hire Duration Studio', 20);

INSERT INTO facility (id, facility_type_id, name)
VALUES ('33330000-0000-0000-0000-000000000012', '22220000-0000-0000-0000-000000000012', 'Hire Duration Facility');

-- Duration > 2 hours should fail facility_hire_max_2h_chk.
INSERT INTO facility_hire (id, member_id, facility_id, week_start_date, activity_type, start_datetime, end_datetime, booking_status)
VALUES (
  '44440000-0000-0000-0000-000000000012',
  '11110000-0000-0000-0000-000000000012',
  '33330000-0000-0000-0000-000000000012',
  NULL,
  'PRIVATE_USE',
  TIMESTAMPTZ '2025-03-10 10:00:00+00',
  TIMESTAMPTZ '2025-03-10 12:01:00+00',
  'BOOKED'
);
