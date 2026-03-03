BEGIN;

INSERT INTO medical_condition (id, name, notes)
VALUES ('11110000-0000-0000-0000-000000000028', 'Asthma', 'Mild');

-- Duplicate condition name should fail UNIQUE constraint.
INSERT INTO medical_condition (id, name, notes)
VALUES ('22220000-0000-0000-0000-000000000028', 'Asthma', 'Moderate');
