BEGIN;

DO $$
DECLARE
  missing_uniques integer;
BEGIN
  SELECT COUNT(*) INTO missing_uniques
  FROM (
    VALUES
      ('member_membership_number_key'),
      ('staff_staff_number_key'),
      ('fitness_class_class_code_key'),
      ('facility_type_type_name_key'),
      ('facility_name_key'),
      ('medical_condition_name_key'),
      ('class_booking_member_session_uq'),
      ('weekly_bill_member_week_uq'),
      ('bill_line_item_bill_booking_uq'),
      ('membership_one_active_per_member_uq'),
      ('facility_hire_one_per_week_uq')
  ) AS expected(index_name)
  WHERE NOT EXISTS (
    SELECT 1
    FROM pg_indexes i
    WHERE i.schemaname = 'public'
      AND i.indexname = expected.index_name
  );

  IF missing_uniques <> 0 THEN
    RAISE EXCEPTION 'Missing % expected unique index(es)', missing_uniques;
  END IF;
END;
$$;

ROLLBACK;
