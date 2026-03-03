-- Sessions touch at the boundary (11:00). With [) time ranges, adjacency is valid and should not be treated as overlap.
BEGIN;

INSERT INTO staff (id, staff_number, first_name, surname, role)
VALUES ('00000000-0000-0000-0000-000000000201', 'S-001', 'Pat', 'Trainer', 'INSTRUCTOR');

INSERT INTO fitness_class (id, class_code, name, instructor_id, duration_minutes, max_class_size)
VALUES ('00000000-0000-0000-0000-000000000301', 'C-001', 'Yoga Basics', '00000000-0000-0000-0000-000000000201', 60, 20);

INSERT INTO facility_type (id, type_name, max_capacity)
VALUES ('00000000-0000-0000-0000-000000000401', 'Studio', 25);

INSERT INTO facility (id, facility_type_id, name)
VALUES ('00000000-0000-0000-0000-000000000501', '00000000-0000-0000-0000-000000000401', 'Studio A');

INSERT INTO class_session (id, class_id, facility_id, start_datetime, end_datetime, status)
VALUES ('00000000-0000-0000-0000-000000000601', '00000000-0000-0000-0000-000000000301', '00000000-0000-0000-0000-000000000501', TIMESTAMPTZ '2025-03-04 10:00:00+00', TIMESTAMPTZ '2025-03-04 11:00:00+00', 'SCHEDULED');

INSERT INTO class_session (id, class_id, facility_id, start_datetime, end_datetime, status)
VALUES ('00000000-0000-0000-0000-000000000602', '00000000-0000-0000-0000-000000000301', '00000000-0000-0000-0000-000000000501', TIMESTAMPTZ '2025-03-04 11:00:00+00', TIMESTAMPTZ '2025-03-04 12:00:00+00', 'SCHEDULED');

DO $$
DECLARE
  session_count integer;
BEGIN
  SELECT COUNT(*) INTO session_count FROM class_session;
  IF session_count <> 2 THEN
    RAISE EXCEPTION 'Expected 2 class_session rows, got %', session_count;
  END IF;
END;
$$;

ROLLBACK;
