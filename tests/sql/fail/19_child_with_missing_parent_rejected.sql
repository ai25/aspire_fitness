BEGIN;

INSERT INTO membership_plan (id, weekly_subscription_fee, free_classes_per_week, extra_class_fee)
VALUES ('11110000-0000-0000-0000-000000000019', 20.00, 2, 5.00);

-- member_id does not exist; should fail membership.member_id FK.
INSERT INTO membership (id, member_id, start_date, end_date, plan_id, status)
VALUES (
  '22220000-0000-0000-0000-000000000019',
  '99990000-0000-0000-0000-000000000019',
  DATE '2025-03-01',
  NULL,
  '11110000-0000-0000-0000-000000000019',
  'ACTIVE'
);
