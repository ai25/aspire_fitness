BEGIN;

INSERT INTO member (id, membership_number, first_name, surname)
VALUES ('11110000-0000-0000-0000-000000000016', 'M-HIRE-STATUS-FAIL-1', 'Alex', 'Member');

INSERT INTO facility_type (id, type_name, max_capacity)
VALUES ('22220000-0000-0000-0000-000000000016', 'Hire Status Studio', 20);

INSERT INTO facility (id, facility_type_id, name)
VALUES ('33330000-0000-0000-0000-000000000016', '22220000-0000-0000-0000-000000000016', 'Hire Status Facility');

-- Invalid booking_status should fail facility_hire status CHECK.
INSERT INTO facility_hire (id, member_id, facility_id, week_start_date, activity_type, start_datetime, end_datetime, booking_status)
VALUES (
  '44440000-0000-0000-0000-000000000016',
  '11110000-0000-0000-0000-000000000016',
  '33330000-0000-0000-0000-000000000016',
  NULL,
  'PRIVATE_USE',
  TIMESTAMPTZ '2025-03-12 10:00:00+00',
  TIMESTAMPTZ '2025-03-12 11:00:00+00',
  'RESERVED'
);
