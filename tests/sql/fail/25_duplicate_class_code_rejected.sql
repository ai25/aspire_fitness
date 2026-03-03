BEGIN;

INSERT INTO staff (id, staff_number, first_name, surname, role)
VALUES ('11110000-0000-0000-0000-000000000025', 'S-CLASS-UQ-FAIL-1', 'Pat', 'Trainer', 'INSTRUCTOR');

INSERT INTO fitness_class (id, class_code, name, instructor_id, duration_minutes, max_class_size)
VALUES ('22220000-0000-0000-0000-000000000025', 'C-UQ-FAIL-1', 'Yoga', '11110000-0000-0000-0000-000000000025', 60, 20);

-- Duplicate class_code should fail UNIQUE constraint.
INSERT INTO fitness_class (id, class_code, name, instructor_id, duration_minutes, max_class_size)
VALUES ('33330000-0000-0000-0000-000000000025', 'C-UQ-FAIL-1', 'Spin', '11110000-0000-0000-0000-000000000025', 45, 20);
