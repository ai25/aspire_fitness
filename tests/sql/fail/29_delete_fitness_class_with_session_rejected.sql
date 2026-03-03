BEGIN;

INSERT INTO staff (id, staff_number, first_name, surname, role)
VALUES ('11110000-0000-0000-0000-000000000029', 'S-DEL-FAIL-1', 'Pat', 'Trainer', 'INSTRUCTOR');

INSERT INTO fitness_class (id, class_code, name, instructor_id, duration_minutes, max_class_size)
VALUES ('22220000-0000-0000-0000-000000000029', 'C-DEL-FAIL-1', 'Strength', '11110000-0000-0000-0000-000000000029', 60, 20);

INSERT INTO facility_type (id, type_name, max_capacity)
VALUES ('33330000-0000-0000-0000-000000000029', 'Delete Guard Type', 20);

INSERT INTO facility (id, facility_type_id, name)
VALUES ('44440000-0000-0000-0000-000000000029', '33330000-0000-0000-0000-000000000029', 'Delete Guard Facility');

INSERT INTO class_session (id, class_id, facility_id, start_datetime, end_datetime, status)
VALUES ('55550000-0000-0000-0000-000000000029', '22220000-0000-0000-0000-000000000029', '44440000-0000-0000-0000-000000000029', TIMESTAMPTZ '2025-03-12 10:00:00+00', TIMESTAMPTZ '2025-03-12 11:00:00+00', 'SCHEDULED');

-- class_session references fitness_class; delete should fail FK.
DELETE FROM fitness_class
WHERE id = '22220000-0000-0000-0000-000000000029';
