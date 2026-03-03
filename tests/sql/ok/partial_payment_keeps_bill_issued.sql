-- Partial payment must not close the invoice; status should remain ISSUED until fully paid.
BEGIN;

INSERT INTO member (id, membership_number, first_name, surname)
VALUES ('aaaa0000-0000-0000-0000-000000000003', 'M-PAY-1', 'Alex', 'Member');

INSERT INTO membership_plan (id, weekly_subscription_fee, free_classes_per_week, extra_class_fee)
VALUES ('bbbb0000-0000-0000-0000-000000000003', 30.00, 2, 7.00);

INSERT INTO weekly_bill (
  id, member_id, plan_id, week_start_date, week_end_date, subscription_amount,
  free_classes_allowed, extra_classes_count, extra_classes_amount, total_amount, status
)
VALUES (
  'cccc0000-0000-0000-0000-000000000003',
  'aaaa0000-0000-0000-0000-000000000003',
  'bbbb0000-0000-0000-0000-000000000003',
  DATE '2025-03-03', DATE '2025-03-09',
  30.00, 2, 0, 0.00, 30.00, 'ISSUED'
);

INSERT INTO payment (id, bill_id, amount, method, reference)
VALUES ('dddd0000-0000-0000-0000-000000000003', 'cccc0000-0000-0000-0000-000000000003', 10.00, 'CARD', 'PARTIAL-1');

DO $$
DECLARE
  got_status text;
BEGIN
  SELECT status INTO got_status
  FROM weekly_bill
  WHERE id = 'cccc0000-0000-0000-0000-000000000003';

  IF got_status <> 'ISSUED' THEN
    RAISE EXCEPTION 'Expected status ISSUED after partial payment, got %', got_status;
  END IF;
END;
$$;

ROLLBACK;
