BEGIN;

INSERT INTO member (id, membership_number, first_name, surname)
VALUES ('11110000-0000-0000-0000-000000000020', 'M-PLAN-DEL-FAIL-1', 'Alex', 'Member');

INSERT INTO membership_plan (id, weekly_subscription_fee, free_classes_per_week, extra_class_fee)
VALUES ('22220000-0000-0000-0000-000000000020', 20.00, 2, 5.00);

INSERT INTO membership (id, member_id, start_date, end_date, plan_id, status)
VALUES ('33330000-0000-0000-0000-000000000020', '11110000-0000-0000-0000-000000000020', DATE '2025-03-01', NULL, '22220000-0000-0000-0000-000000000020', 'ACTIVE');

-- plan is referenced by membership; delete should fail NO ACTION FK.
DELETE FROM membership_plan
WHERE id = '22220000-0000-0000-0000-000000000020';
