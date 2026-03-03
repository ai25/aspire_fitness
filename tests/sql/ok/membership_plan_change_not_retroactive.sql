-- Billing rows are snapshots; changing plan fees later must not mutate historical bill amounts.
BEGIN;

INSERT INTO member (id, membership_number, first_name, surname)
VALUES ('aaaa0000-0000-0000-0000-000000000004', 'M-RETRO-1', 'Alex', 'Member');

INSERT INTO membership_plan (id, weekly_subscription_fee, free_classes_per_week, extra_class_fee)
VALUES ('bbbb0000-0000-0000-0000-000000000004', 20.00, 2, 5.00);

INSERT INTO weekly_bill (
  id, member_id, plan_id, week_start_date, week_end_date, subscription_amount,
  free_classes_allowed, extra_classes_count, extra_classes_amount, total_amount, status
)
VALUES (
  'cccc0000-0000-0000-0000-000000000004',
  'aaaa0000-0000-0000-0000-000000000004',
  'bbbb0000-0000-0000-0000-000000000004',
  DATE '2025-03-03', DATE '2025-03-09',
  20.00, 2, 0, 0.00, 20.00, 'ISSUED'
);

UPDATE membership_plan
SET weekly_subscription_fee = 99.00,
    extra_class_fee = 15.00
WHERE id = 'bbbb0000-0000-0000-0000-000000000004';

DO $$
DECLARE
  got_subscription numeric(10,2);
  got_total numeric(10,2);
BEGIN
  SELECT subscription_amount, total_amount
    INTO got_subscription, got_total
  FROM weekly_bill
  WHERE id = 'cccc0000-0000-0000-0000-000000000004';

  IF got_subscription <> 20.00 OR got_total <> 20.00 THEN
    RAISE EXCEPTION 'Weekly bill changed retroactively (subscription %, total %)', got_subscription, got_total;
  END IF;
END;
$$;

ROLLBACK;
