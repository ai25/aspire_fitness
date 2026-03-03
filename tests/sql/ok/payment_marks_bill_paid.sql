-- payment trigger should promote status to PAID only when cumulative payments cover total_amount.
BEGIN;

INSERT INTO member (id, membership_number, first_name, surname)
VALUES ('00000000-0000-0000-0000-000000000001', 'M-001', 'Alex', 'Member');

INSERT INTO membership_plan (id, weekly_subscription_fee, free_classes_per_week, extra_class_fee)
VALUES ('00000000-0000-0000-0000-000000000101', 20.00, 2, 5.00);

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
  30.00,
  2,
  0,
  0.00,
  30.00,
  'ISSUED'
);

INSERT INTO payment (id, bill_id, amount, method, reference)
VALUES ('00000000-0000-0000-0000-000000001101', '00000000-0000-0000-0000-000000000901', 30.00, 'CARD', 'PAY-001');

DO $$
DECLARE
  got_status text;
BEGIN
  SELECT status INTO got_status
  FROM weekly_bill
  WHERE id = '00000000-0000-0000-0000-000000000901';

  IF got_status <> 'PAID' THEN
    RAISE EXCEPTION 'Expected weekly_bill status PAID, got %', got_status;
  END IF;
END;
$$;

ROLLBACK;
