-- Adjacent membership periods (end one day, start next day) should remain valid; no overlap rejection is expected.
BEGIN;

INSERT INTO member (id, membership_number, first_name, surname)
VALUES ('00000000-0000-0000-0000-000000000001', 'M-001', 'Alex', 'Member');

INSERT INTO membership_plan (id, weekly_subscription_fee, free_classes_per_week, extra_class_fee)
VALUES ('00000000-0000-0000-0000-000000000101', 20.00, 2, 5.00);

INSERT INTO membership (id, member_id, start_date, end_date, plan_id, status)
VALUES ('00000000-0000-0000-0000-000000000111', '00000000-0000-0000-0000-000000000001', DATE '2025-01-01', DATE '2025-01-31', '00000000-0000-0000-0000-000000000101', 'EXPIRED');

INSERT INTO membership (id, member_id, start_date, end_date, plan_id, status)
VALUES ('00000000-0000-0000-0000-000000000112', '00000000-0000-0000-0000-000000000001', DATE '2025-02-01', NULL, '00000000-0000-0000-0000-000000000101', 'ACTIVE');

DO $$
DECLARE
  membership_count integer;
BEGIN
  SELECT COUNT(*) INTO membership_count FROM membership;
  IF membership_count <> 2 THEN
    RAISE EXCEPTION 'Expected 2 membership rows, got %', membership_count;
  END IF;
END;
$$;

ROLLBACK;
