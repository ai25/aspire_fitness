BEGIN;

INSERT INTO member (id, membership_number, first_name, surname)
VALUES ('11110000-0000-0000-0000-000000000009', 'M-DATE-FAIL-1', 'Alex', 'Member');

INSERT INTO membership_plan (id, weekly_subscription_fee, free_classes_per_week, extra_class_fee)
VALUES ('22220000-0000-0000-0000-000000000009', 20.00, 2, 5.00);

INSERT INTO membership (id, member_id, start_date, end_date, plan_id, status)
VALUES (
  '33330000-0000-0000-0000-000000000009',
  '11110000-0000-0000-0000-000000000009',
  DATE '2025-03-10',
  DATE '2025-03-09',
  '22220000-0000-0000-0000-000000000009',
  -- Use EXPIRED (not ACTIVE) so we target membership_dates_chk instead of active-end-date-null validation.
  'EXPIRED'
);
