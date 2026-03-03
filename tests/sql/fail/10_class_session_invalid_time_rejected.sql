BEGIN;

INSERT INTO staff (id, staff_number, first_name, surname, role)
VALUES ('11110000-0000-0000-0000-000000000010', 'S-TIME-FAIL-1', 'Pat', 'Trainer', 'INSTRUCTOR');

INSERT INTO fitness_class (id, class_code, name, instructor_id, duration_minutes, max_class_size)
VALUES ('22220000-0000-0000-0000-000000000010', 'C-TIME-FAIL-1', 'Yoga', '11110000-0000-0000-0000-000000000010', 60, 20);

INSERT INTO facility_type (id, type_name, max_capacity)
VALUES ('33330000-0000-0000-0000-000000000010', 'Time Studio', 20);

INSERT INTO facility (id, facility_type_id, name)
VALUES ('44440000-0000-0000-0000-000000000010', '33330000-0000-0000-0000-000000000010', 'Time Facility');

-- end_datetime <= start_datetime should fail class_session_time_chk.
INSERT INTO class_session (id, class_id, facility_id, start_datetime, end_datetime, status)
VALUES (
  '55550000-0000-0000-0000-000000000010',
  '22220000-0000-0000-0000-000000000010',
  '44440000-0000-0000-0000-000000000010',
  TIMESTAMPTZ '2025-03-10 10:00:00+00',
  TIMESTAMPTZ '2025-03-10 10:00:00+00',
  'SCHEDULED'
);
