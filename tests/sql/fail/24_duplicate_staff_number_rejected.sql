BEGIN;

INSERT INTO staff (id, staff_number, first_name, surname, role)
VALUES ('11110000-0000-0000-0000-000000000024', 'S-UQ-FAIL-1', 'Pat', 'Trainer', 'INSTRUCTOR');

-- Duplicate staff_number should fail UNIQUE constraint.
INSERT INTO staff (id, staff_number, first_name, surname, role)
VALUES ('22220000-0000-0000-0000-000000000024', 'S-UQ-FAIL-1', 'Chris', 'Coach', 'INSTRUCTOR');
