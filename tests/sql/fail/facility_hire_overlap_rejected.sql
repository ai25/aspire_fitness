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
VALUES ('00000000-0000-0000-0000-000000000701', '00000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000501', DATE '2025-03-03', 'TENNIS', TIMESTAMPTZ '2025-03-05 10:00:00+00', TIMESTAMPTZ '2025-03-05 11:00:00+00', 'BOOKED');

-- Overlaps existing hire in same facility; should fail facility_hire_no_overlap_excl.
INSERT INTO facility_hire (id, member_id, facility_id, week_start_date, activity_type, start_datetime, end_datetime, booking_status)
VALUES ('00000000-0000-0000-0000-000000000702', '00000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000501', DATE '2025-03-03', 'BADMINTON', TIMESTAMPTZ '2025-03-05 10:30:00+00', TIMESTAMPTZ '2025-03-05 11:30:00+00', 'BOOKED');
