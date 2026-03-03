-- week_end_date and total_amount are intentionally provided as placeholders to verify trigger recomputation.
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
  NULL,
  20.00,
  2,
  1,
  5.00,
  0.00,
  'ISSUED'
);

DO $$
DECLARE
  got_end_date date;
  got_total numeric(10,2);
BEGIN
  SELECT week_end_date, total_amount
    INTO got_end_date, got_total
  FROM weekly_bill
  WHERE id = '00000000-0000-0000-0000-000000000901';

  IF got_end_date <> DATE '2025-03-09' THEN
    RAISE EXCEPTION 'Expected week_end_date 2025-03-09, got %', got_end_date;
  END IF;

  IF got_total <> 25.00 THEN
    RAISE EXCEPTION 'Expected total_amount 25.00, got %', got_total;
  END IF;
END;
$$;

ROLLBACK;
