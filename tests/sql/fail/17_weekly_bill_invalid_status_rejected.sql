BEGIN;

INSERT INTO member (id, membership_number, first_name, surname)
VALUES ('11110000-0000-0000-0000-000000000017', 'M-BILL-STATUS-FAIL-1', 'Alex', 'Member');

INSERT INTO membership_plan (id, weekly_subscription_fee, free_classes_per_week, extra_class_fee)
VALUES ('22220000-0000-0000-0000-000000000017', 20.00, 2, 5.00);

-- Invalid status should fail weekly_bill status CHECK.
INSERT INTO weekly_bill (
  id, member_id, plan_id, week_start_date, week_end_date, subscription_amount,
  free_classes_allowed, extra_classes_count, extra_classes_amount, total_amount, status
)
VALUES (
  '33330000-0000-0000-0000-000000000017',
  '11110000-0000-0000-0000-000000000017',
  '22220000-0000-0000-0000-000000000017',
  DATE '2025-03-03', DATE '2025-03-09',
  20.00, 2, 0, 0.00, 20.00,
  'SENT'
);
