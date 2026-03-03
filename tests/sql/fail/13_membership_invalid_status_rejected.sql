BEGIN;

INSERT INTO member (id, membership_number, first_name, surname)
VALUES ('11110000-0000-0000-0000-000000000013', 'M-STATUS-FAIL-1', 'Alex', 'Member');

INSERT INTO membership_plan (id, weekly_subscription_fee, free_classes_per_week, extra_class_fee)
VALUES ('22220000-0000-0000-0000-000000000013', 20.00, 2, 5.00);

-- Invalid status should fail membership status CHECK.
INSERT INTO membership (id, member_id, start_date, end_date, plan_id, status)
VALUES (
  '33330000-0000-0000-0000-000000000013',
  '11110000-0000-0000-0000-000000000013',
  DATE '2025-03-01',
  NULL,
  '22220000-0000-0000-0000-000000000013',
  'PAUSED'
);
