-- Zero extra classes should keep extra amount at 0 while preserving subscription in total_amount.
BEGIN;

INSERT INTO member (id, membership_number, first_name, surname)
VALUES ('aaaa0000-0000-0000-0000-000000000006', 'M-ZERO-1', 'Alex', 'Member');

INSERT INTO membership_plan (id, weekly_subscription_fee, free_classes_per_week, extra_class_fee)
VALUES ('bbbb0000-0000-0000-0000-000000000006', 18.50, 3, 4.50);

INSERT INTO weekly_bill (
  id, member_id, plan_id, week_start_date, week_end_date, subscription_amount,
  free_classes_allowed, extra_classes_count, extra_classes_amount, total_amount, status
)
VALUES (
  'cccc0000-0000-0000-0000-000000000006',
  'aaaa0000-0000-0000-0000-000000000006',
  'bbbb0000-0000-0000-0000-000000000006',
  DATE '2025-03-03', NULL,
  18.50, 3, 0, 0.00, 0.00, 'ISSUED'
);

DO $$
DECLARE
  got_total numeric(10,2);
BEGIN
  SELECT total_amount INTO got_total
  FROM weekly_bill
  WHERE id = 'cccc0000-0000-0000-0000-000000000006';

  IF got_total <> 18.50 THEN
    RAISE EXCEPTION 'Expected total_amount 18.50 for zero extra classes, got %', got_total;
  END IF;
END;
$$;

ROLLBACK;
