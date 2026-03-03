BEGIN;

INSERT INTO facility_type (id, type_name, max_capacity)
VALUES ('11110000-0000-0000-0000-000000000026', 'Type UQ Fail', 20);

-- Duplicate type_name should fail UNIQUE constraint.
INSERT INTO facility_type (id, type_name, max_capacity)
VALUES ('22220000-0000-0000-0000-000000000026', 'Type UQ Fail', 30);
