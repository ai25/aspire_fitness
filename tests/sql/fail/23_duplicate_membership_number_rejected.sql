BEGIN;

INSERT INTO member (id, membership_number, first_name, surname)
VALUES ('11110000-0000-0000-0000-000000000023', 'M-UQ-FAIL-1', 'Alex', 'Member');

-- Duplicate membership_number should fail UNIQUE constraint.
INSERT INTO member (id, membership_number, first_name, surname)
VALUES ('22220000-0000-0000-0000-000000000023', 'M-UQ-FAIL-1', 'Blair', 'Member');
