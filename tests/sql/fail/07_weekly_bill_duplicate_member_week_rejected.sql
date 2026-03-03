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

-- Duplicate member/week should fail weekly_bill_member_week_uq.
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
  '00000000-0000-0000-0000-000000000902',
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
