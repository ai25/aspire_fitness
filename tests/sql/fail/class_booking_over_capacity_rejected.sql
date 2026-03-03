BEGIN;

INSERT INTO member (id, membership_number, first_name, surname)
VALUES
  ('00000000-0000-0000-0000-000000000001', 'M-001', 'Alex', 'Member'),
  ('00000000-0000-0000-0000-000000000002', 'M-002', 'Blair', 'Member'),
  ('00000000-0000-0000-0000-000000000003', 'M-003', 'Casey', 'Member');

INSERT INTO membership_plan (id, weekly_subscription_fee, free_classes_per_week, extra_class_fee)
VALUES ('00000000-0000-0000-0000-000000000101', 20.00, 2, 5.00);

INSERT INTO membership (id, member_id, start_date, end_date, plan_id, status)
VALUES
  -- Keep all members ACTIVE in the same week so the rejection source is capacity, not membership eligibility.
  ('00000000-0000-0000-0000-000000000111', '00000000-0000-0000-0000-000000000001', DATE '2025-01-01', NULL, '00000000-0000-0000-0000-000000000101', 'ACTIVE'),
  ('00000000-0000-0000-0000-000000000112', '00000000-0000-0000-0000-000000000002', DATE '2025-01-01', NULL, '00000000-0000-0000-0000-000000000101', 'ACTIVE'),
  ('00000000-0000-0000-0000-000000000113', '00000000-0000-0000-0000-000000000003', DATE '2025-01-01', NULL, '00000000-0000-0000-0000-000000000101', 'ACTIVE');

INSERT INTO staff (id, staff_number, first_name, surname, role)
VALUES ('00000000-0000-0000-0000-000000000201', 'S-001', 'Pat', 'Trainer', 'INSTRUCTOR');

INSERT INTO fitness_class (id, class_code, name, instructor_id, duration_minutes, max_class_size)
VALUES ('00000000-0000-0000-0000-000000000301', 'C-001', 'Spin', '00000000-0000-0000-0000-000000000201', 45, 2);

INSERT INTO facility_type (id, type_name, max_capacity)
VALUES ('00000000-0000-0000-0000-000000000401', 'Studio', 5);

INSERT INTO facility (id, facility_type_id, name)
VALUES ('00000000-0000-0000-0000-000000000501', '00000000-0000-0000-0000-000000000401', 'Studio A');

INSERT INTO class_session (id, class_id, facility_id, start_datetime, end_datetime, status)
VALUES ('00000000-0000-0000-0000-000000000601', '00000000-0000-0000-0000-000000000301', '00000000-0000-0000-0000-000000000501', TIMESTAMPTZ '2025-03-05 18:00:00+00', TIMESTAMPTZ '2025-03-05 18:45:00+00', 'SCHEDULED');

INSERT INTO class_booking (id, member_id, session_id, week_start_date, booking_status)
VALUES
  ('00000000-0000-0000-0000-000000000801', '00000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000601', DATE '2025-03-03', 'BOOKED'),
  ('00000000-0000-0000-0000-000000000802', '00000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000601', DATE '2025-03-03', 'BOOKED');

-- Third occupied booking exceeds capacity 2; should fail class_booking_capacity_biu.
INSERT INTO class_booking (id, member_id, session_id, week_start_date, booking_status)
VALUES ('00000000-0000-0000-0000-000000000803', '00000000-0000-0000-0000-000000000003', '00000000-0000-0000-0000-000000000601', DATE '2025-03-03', 'BOOKED');
