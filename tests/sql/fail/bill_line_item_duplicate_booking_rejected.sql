BEGIN;

INSERT INTO member (id, membership_number, first_name, surname)
VALUES ('00000000-0000-0000-0000-000000000001', 'M-001', 'Alex', 'Member');

INSERT INTO membership_plan (id, weekly_subscription_fee, free_classes_per_week, extra_class_fee)
VALUES ('00000000-0000-0000-0000-000000000101', 20.00, 2, 5.00);

INSERT INTO membership (id, member_id, start_date, end_date, plan_id, status)
VALUES ('00000000-0000-0000-0000-000000000111', '00000000-0000-0000-0000-000000000001', DATE '2025-01-01', NULL, '00000000-0000-0000-0000-000000000101', 'ACTIVE');

INSERT INTO staff (id, staff_number, first_name, surname, role)
VALUES ('00000000-0000-0000-0000-000000000201', 'S-001', 'Pat', 'Trainer', 'INSTRUCTOR');

INSERT INTO fitness_class (id, class_code, name, instructor_id, duration_minutes, max_class_size)
VALUES ('00000000-0000-0000-0000-000000000301', 'C-001', 'Yoga Basics', '00000000-0000-0000-0000-000000000201', 60, 20);

INSERT INTO facility_type (id, type_name, max_capacity)
VALUES ('00000000-0000-0000-0000-000000000401', 'Studio', 25);

INSERT INTO facility (id, facility_type_id, name)
VALUES ('00000000-0000-0000-0000-000000000501', '00000000-0000-0000-0000-000000000401', 'Studio A');

INSERT INTO class_session (id, class_id, facility_id, start_datetime, end_datetime, status)
VALUES ('00000000-0000-0000-0000-000000000601', '00000000-0000-0000-0000-000000000301', '00000000-0000-0000-0000-000000000501', TIMESTAMPTZ '2025-03-05 10:00:00+00', TIMESTAMPTZ '2025-03-05 11:00:00+00', 'SCHEDULED');

-- Create a real booking so booking_id is FK-valid; final failure must come from duplicate (bill_id, booking_id).
INSERT INTO class_booking (id, member_id, session_id, week_start_date, booking_status)
VALUES ('00000000-0000-0000-0000-000000000801', '00000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000601', DATE '2025-03-03', 'BOOKED');

INSERT INTO weekly_bill (
  id,
  member_id,
  plan_id,
  week_start_date,
  week_end_date,
  subscription_amount,
  free_classes_allowed,
  extra_classes_count,
  extra_classes_amount,
  total_amount,
  status
)
VALUES (
  '00000000-0000-0000-0000-000000000901',
  '00000000-0000-0000-0000-000000000001',
  '00000000-0000-0000-0000-000000000101',
  DATE '2025-03-03',
  DATE '2025-03-09',
  20.00,
  2,
  1,
  5.00,
  25.00,
  'ISSUED'
);

INSERT INTO bill_line_item (id, bill_id, booking_id, item_type, unit_amount, quantity, line_total)
VALUES ('00000000-0000-0000-0000-000000001001', '00000000-0000-0000-0000-000000000901', '00000000-0000-0000-0000-000000000801', 'EXTRA_CLASS', 5.00, 1, 0.00);

INSERT INTO bill_line_item (id, bill_id, booking_id, item_type, unit_amount, quantity, line_total)
VALUES ('00000000-0000-0000-0000-000000001002', '00000000-0000-0000-0000-000000000901', '00000000-0000-0000-0000-000000000801', 'EXTRA_CLASS', 5.00, 1, 0.00);
