BEGIN;

INSERT INTO staff (id, staff_number, first_name, surname, role)
VALUES ('11110000-0000-0000-0000-000000000014', 'S-STATUS-FAIL-1', 'Pat', 'Trainer', 'INSTRUCTOR');

INSERT INTO fitness_class (id, class_code, name, instructor_id, duration_minutes, max_class_size)
VALUES ('22220000-0000-0000-0000-000000000014', 'C-STATUS-FAIL-1', 'Spin', '11110000-0000-0000-0000-000000000014', 45, 20);

INSERT INTO facility_type (id, type_name, max_capacity)
VALUES ('33330000-0000-0000-0000-000000000014', 'Status Studio', 20);

INSERT INTO facility (id, facility_type_id, name)
VALUES ('44440000-0000-0000-0000-000000000014', '33330000-0000-0000-0000-000000000014', 'Status Facility');

-- Invalid status should fail class_session status CHECK.
INSERT INTO class_session (id, class_id, facility_id, start_datetime, end_datetime, status)
VALUES (
  '55550000-0000-0000-0000-000000000014',
  '22220000-0000-0000-0000-000000000014',
  '44440000-0000-0000-0000-000000000014',
  TIMESTAMPTZ '2025-03-11 10:00:00+00',
  TIMESTAMPTZ '2025-03-11 11:00:00+00',
  'ARCHIVED'
);
