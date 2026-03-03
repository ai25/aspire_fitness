BEGIN;

INSERT INTO member (id, membership_number, first_name, surname)
VALUES ('00000000-0000-0000-0000-000000000001', 'M-001', 'Alex', 'Member');

INSERT INTO staff (id, staff_number, first_name, surname, role)
VALUES ('00000000-0000-0000-0000-000000000201', 'S-001', 'Pat', 'Trainer', 'INSTRUCTOR');

INSERT INTO fitness_class (id, class_code, name, instructor_id, duration_minutes, max_class_size)
VALUES ('00000000-0000-0000-0000-000000000301', 'C-001', 'BoxFit', '00000000-0000-0000-0000-000000000201', 60, 20);

INSERT INTO facility_type (id, type_name, max_capacity)
VALUES ('00000000-0000-0000-0000-000000000401', 'Studio', 25);

INSERT INTO facility (id, facility_type_id, name)
VALUES ('00000000-0000-0000-0000-000000000501', '00000000-0000-0000-0000-000000000401', 'Studio A');

INSERT INTO class_session (id, class_id, facility_id, start_datetime, end_datetime, status)
VALUES ('00000000-0000-0000-0000-000000000601', '00000000-0000-0000-0000-000000000301', '00000000-0000-0000-0000-000000000501', TIMESTAMPTZ '2025-03-05 10:00:00+00', TIMESTAMPTZ '2025-03-05 11:00:00+00', 'SCHEDULED');

-- Overlaps class_session in same facility; should fail facility_hire_no_overlap_sessions_biu.
INSERT INTO facility_hire (id, member_id, facility_id, week_start_date, activity_type, start_datetime, end_datetime, booking_status)
VALUES ('00000000-0000-0000-0000-000000000701', '00000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000501', DATE '2025-03-03', 'PRIVATE_USE', TIMESTAMPTZ '2025-03-05 10:30:00+00', TIMESTAMPTZ '2025-03-05 11:00:00+00', 'BOOKED');
