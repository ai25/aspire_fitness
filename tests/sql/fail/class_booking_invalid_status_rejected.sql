BEGIN;

INSERT INTO member (id, membership_number, first_name, surname)
VALUES ('11110000-0000-0000-0000-000000000015', 'M-BOOK-STATUS-FAIL-1', 'Alex', 'Member');

INSERT INTO membership_plan (id, weekly_subscription_fee, free_classes_per_week, extra_class_fee)
VALUES ('22220000-0000-0000-0000-000000000015', 20.00, 2, 5.00);

INSERT INTO membership (id, member_id, start_date, end_date, plan_id, status)
VALUES ('33330000-0000-0000-0000-000000000015', '11110000-0000-0000-0000-000000000015', DATE '2025-01-01', NULL, '22220000-0000-0000-0000-000000000015', 'ACTIVE');

INSERT INTO staff (id, staff_number, first_name, surname, role)
VALUES ('44440000-0000-0000-0000-000000000015', 'S-BOOK-STATUS-FAIL-1', 'Pat', 'Trainer', 'INSTRUCTOR');

INSERT INTO fitness_class (id, class_code, name, instructor_id, duration_minutes, max_class_size)
VALUES ('55550000-0000-0000-0000-000000000015', 'C-BOOK-STATUS-FAIL-1', 'Yoga', '44440000-0000-0000-0000-000000000015', 60, 20);

INSERT INTO facility_type (id, type_name, max_capacity)
VALUES ('66660000-0000-0000-0000-000000000015', 'Book Status Studio', 20);

INSERT INTO facility (id, facility_type_id, name)
VALUES ('77770000-0000-0000-0000-000000000015', '66660000-0000-0000-0000-000000000015', 'Book Status Facility');

INSERT INTO class_session (id, class_id, facility_id, start_datetime, end_datetime, status)
VALUES ('88880000-0000-0000-0000-000000000015', '55550000-0000-0000-0000-000000000015', '77770000-0000-0000-0000-000000000015', TIMESTAMPTZ '2025-03-11 10:00:00+00', TIMESTAMPTZ '2025-03-11 11:00:00+00', 'SCHEDULED');

-- Membership and week are valid here, so rejection should be attributable only to status domain validation.
INSERT INTO class_booking (id, member_id, session_id, week_start_date, booking_status)
VALUES ('99990000-0000-0000-0000-000000000015', '11110000-0000-0000-0000-000000000015', '88880000-0000-0000-0000-000000000015', DATE '2025-03-10', 'PENDING');
