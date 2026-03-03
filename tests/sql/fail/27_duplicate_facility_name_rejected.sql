BEGIN;

INSERT INTO facility_type (id, type_name, max_capacity)
VALUES ('11110000-0000-0000-0000-000000000027', 'Facility Name UQ Type', 20);

INSERT INTO facility (id, facility_type_id, name)
VALUES ('22220000-0000-0000-0000-000000000027', '11110000-0000-0000-0000-000000000027', 'Facility UQ Name');

-- Duplicate facility name should fail UNIQUE constraint.
INSERT INTO facility (id, facility_type_id, name)
VALUES ('33330000-0000-0000-0000-000000000027', '11110000-0000-0000-0000-000000000027', 'Facility UQ Name');
