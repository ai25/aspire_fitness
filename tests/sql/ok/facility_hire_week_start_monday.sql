-- Guards the week key convention by asserting the stored booking week aligns to the intended Monday anchor.
BEGIN;

INSERT INTO member (id, membership_number, first_name, surname)
VALUES ('aaaa0000-0000-0000-0000-000000000001', 'M-HIRE-WEEK-1', 'Alex', 'Member');

INSERT INTO facility_type (id, type_name, max_capacity)
VALUES ('bbbb0000-0000-0000-0000-000000000001', 'Week Studio', 10);

INSERT INTO facility (id, facility_type_id, name)
VALUES ('cccc0000-0000-0000-0000-000000000001', 'bbbb0000-0000-0000-0000-000000000001', 'Week Facility');

INSERT INTO facility_hire (id, member_id, facility_id, week_start_date, activity_type, start_datetime, end_datetime, booking_status)
VALUES (
  'dddd0000-0000-0000-0000-000000000001',
  'aaaa0000-0000-0000-0000-000000000001',
  'cccc0000-0000-0000-0000-000000000001',
  DATE '2025-03-3',
  'PRIVATE_USE',
  TIMESTAMPTZ '2025-03-06 19:00:00+00',
  TIMESTAMPTZ '2025-03-06 20:00:00+00',
  'BOOKED'
);

DO $$
DECLARE
  got_week date;
BEGIN
  SELECT week_start_date INTO got_week
  FROM facility_hire
  WHERE id = 'dddd0000-0000-0000-0000-000000000001';

  IF got_week <> DATE '2025-03-03' THEN
    RAISE EXCEPTION 'Expected Monday week_start_date 2025-03-03, got %', got_week;
  END IF;
END;
$$;

ROLLBACK;
