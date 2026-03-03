BEGIN;

INSERT INTO member (id, membership_number, first_name, surname)
VALUES ('11110000-0000-0000-0000-000000000011', 'M-HIRE-TIME-FAIL-1', 'Alex', 'Member');

INSERT INTO facility_type (id, type_name, max_capacity)
VALUES ('22220000-0000-0000-0000-000000000011', 'Hire Time Studio', 20);

INSERT INTO facility (id, facility_type_id, name)
VALUES ('33330000-0000-0000-0000-000000000011', '22220000-0000-0000-0000-000000000011', 'Hire Time Facility');

INSERT INTO facility_hire (id, member_id, facility_id, week_start_date, activity_type, start_datetime, end_datetime, booking_status)
VALUES (
  '44440000-0000-0000-0000-000000000011',
  '11110000-0000-0000-0000-000000000011',
  '33330000-0000-0000-0000-000000000011',
  DATE '2025-03-10',
  'PRIVATE_USE',
  TIMESTAMPTZ '2025-03-10 10:00:00+00',
  TIMESTAMPTZ '2025-03-10 09:30:00+00',
  -- CANCELLED bypasses overlap-vs-session trigger logic, isolating the base start/end time CHECK.
  'CANCELLED'
);
