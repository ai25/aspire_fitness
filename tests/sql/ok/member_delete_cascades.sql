-- Verifies cascade chains, including indirect cleanup of bill_line_item/payment via weekly_bill ownership.
BEGIN;

INSERT INTO member (id, membership_number, first_name, surname)
VALUES ('11111111-1111-1111-1111-111111111111', 'M-CASCADE-1', 'Alex', 'Cascade');

INSERT INTO membership_plan (id, weekly_subscription_fee, free_classes_per_week, extra_class_fee)
VALUES ('22222222-2222-2222-2222-222222222222', 25.00, 2, 6.00);

INSERT INTO membership (id, member_id, start_date, end_date, plan_id, status)
VALUES ('33333333-3333-3333-3333-333333333333', '11111111-1111-1111-1111-111111111111', DATE '2025-01-01', NULL, '22222222-2222-2222-2222-222222222222', 'ACTIVE');

INSERT INTO staff (id, staff_number, first_name, surname, role)
VALUES ('44444444-4444-4444-4444-444444444444', 'S-CASCADE-1', 'Pat', 'Trainer', 'INSTRUCTOR');

INSERT INTO fitness_class (id, class_code, name, instructor_id, duration_minutes, max_class_size)
VALUES ('55555555-5555-5555-5555-555555555555', 'C-CASCADE-1', 'Mobility', '44444444-4444-4444-4444-444444444444', 60, 20);

INSERT INTO facility_type (id, type_name, max_capacity)
VALUES ('66666666-6666-6666-6666-666666666666', 'Cascade Studio', 20);

INSERT INTO facility (id, facility_type_id, name)
VALUES ('77777777-7777-7777-7777-777777777777', '66666666-6666-6666-6666-666666666666', 'Cascade Hall');

INSERT INTO class_session (id, class_id, facility_id, start_datetime, end_datetime, status)
VALUES ('88888888-8888-8888-8888-888888888888', '55555555-5555-5555-5555-555555555555', '77777777-7777-7777-7777-777777777777', TIMESTAMPTZ '2025-03-10 10:00:00+00', TIMESTAMPTZ '2025-03-10 11:00:00+00', 'SCHEDULED');

INSERT INTO class_booking (id, member_id, session_id, week_start_date, booking_status)
VALUES ('99999999-9999-9999-9999-999999999999', '11111111-1111-1111-1111-111111111111', '88888888-8888-8888-8888-888888888888', DATE '2025-03-10', 'BOOKED');

INSERT INTO facility_hire (id, member_id, facility_id, week_start_date, activity_type, start_datetime, end_datetime, booking_status)
VALUES ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', '11111111-1111-1111-1111-111111111111', '77777777-7777-7777-7777-777777777777', DATE '2025-03-10', 'PRIVATE_USE', TIMESTAMPTZ '2025-03-11 09:00:00+00', TIMESTAMPTZ '2025-03-11 10:00:00+00', 'BOOKED');

INSERT INTO weekly_bill (
  id, member_id, plan_id, week_start_date, week_end_date, subscription_amount,
  free_classes_allowed, extra_classes_count, extra_classes_amount, total_amount, status
)
VALUES (
  'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '11111111-1111-1111-1111-111111111111', '22222222-2222-2222-2222-222222222222',
  DATE '2025-03-10', DATE '2025-03-16', 25.00, 2, 0, 0.00, 25.00, 'ISSUED'
);

INSERT INTO bill_line_item (id, bill_id, booking_id, item_type, unit_amount, quantity, line_total)
VALUES ('cccccccc-cccc-cccc-cccc-cccccccccccc', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '99999999-9999-9999-9999-999999999999', 'EXTRA_CLASS', 6.00, 1, 0.00);

INSERT INTO payment (id, bill_id, amount, method, reference)
VALUES ('dddddddd-dddd-dddd-dddd-dddddddddddd', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 10.00, 'CARD', 'P-CASCADE-1');

DELETE FROM member
WHERE id = '11111111-1111-1111-1111-111111111111';

DO $$
DECLARE
  c_membership integer;
  c_booking integer;
  c_hire integer;
  c_bill integer;
  c_line_item integer;
  c_payment integer;
BEGIN
  SELECT COUNT(*) INTO c_membership FROM membership WHERE member_id = '11111111-1111-1111-1111-111111111111';
  SELECT COUNT(*) INTO c_booking FROM class_booking WHERE member_id = '11111111-1111-1111-1111-111111111111';
  SELECT COUNT(*) INTO c_hire FROM facility_hire WHERE member_id = '11111111-1111-1111-1111-111111111111';
  SELECT COUNT(*) INTO c_bill FROM weekly_bill WHERE member_id = '11111111-1111-1111-1111-111111111111';
  SELECT COUNT(*) INTO c_line_item FROM bill_line_item WHERE bill_id = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb';
  SELECT COUNT(*) INTO c_payment FROM payment WHERE bill_id = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb';

  IF c_membership <> 0 OR c_booking <> 0 OR c_hire <> 0 OR c_bill <> 0 OR c_line_item <> 0 OR c_payment <> 0 THEN
    RAISE EXCEPTION 'Cascade delete failed: membership %, booking %, hire %, bill %, line_item %, payment %', c_membership, c_booking, c_hire, c_bill, c_line_item, c_payment;
  END IF;
END;
$$;

ROLLBACK;
