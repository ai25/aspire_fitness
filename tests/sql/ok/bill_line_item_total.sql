-- line_total is intentionally wrong on insert; trigger must overwrite it with unit_amount * quantity.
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
  20.00,
  2,
  0,
  0.00,
  20.00,
  'ISSUED'
);

INSERT INTO bill_line_item (id, bill_id, booking_id, item_type, unit_amount, quantity, line_total)
VALUES ('00000000-0000-0000-0000-000000001001', '00000000-0000-0000-0000-000000000901', NULL, 'EXTRA_CLASS', 7.50, 3, 0.00);

DO $$
DECLARE
  got_line_total numeric(10,2);
BEGIN
  SELECT line_total INTO got_line_total
  FROM bill_line_item
  WHERE id = '00000000-0000-0000-0000-000000001001';

  IF got_line_total <> 22.50 THEN
    RAISE EXCEPTION 'Expected line_total 22.50, got %', got_line_total;
  END IF;
END;
$$;

ROLLBACK;
