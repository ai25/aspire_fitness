-- Structural smoke test: validates critical schema contracts via metadata queries, independent of data fixtures.
BEGIN;

DO $$
DECLARE
  missing_tables integer;
  missing_pks integer;
  wrong_column_defs integer;
BEGIN
  SELECT COUNT(*) INTO missing_tables
  FROM (
    VALUES
      ('member'),
      ('membership_plan'),
      ('membership'),
      ('medical_condition'),
      ('member_medical_condition'),
      ('staff'),
      ('fitness_class'),
      ('facility_type'),
      ('facility'),
      ('class_session'),
      ('class_booking'),
      ('facility_hire'),
      ('weekly_bill'),
      ('bill_line_item'),
      ('payment')
  ) AS t(table_name)
  WHERE NOT EXISTS (
    SELECT 1
    FROM information_schema.tables it
    WHERE it.table_schema = 'public'
      AND it.table_name = t.table_name
  );

  IF missing_tables <> 0 THEN
    RAISE EXCEPTION 'Missing % required table(s)', missing_tables;
  END IF;

  SELECT COUNT(*) INTO missing_pks
  FROM (
    VALUES
      ('member'),
      ('membership_plan'),
      ('membership'),
      ('medical_condition'),
      ('member_medical_condition'),
      ('staff'),
      ('fitness_class'),
      ('facility_type'),
      ('facility'),
      ('class_session'),
      ('class_booking'),
      ('facility_hire'),
      ('weekly_bill'),
      ('bill_line_item'),
      ('payment')
  ) AS t(table_name)
  WHERE NOT EXISTS (
    SELECT 1
    FROM information_schema.table_constraints tc
    WHERE tc.table_schema = 'public'
      AND tc.table_name = t.table_name
      AND tc.constraint_type = 'PRIMARY KEY'
  );

  IF missing_pks <> 0 THEN
    RAISE EXCEPTION 'Missing primary key on % table(s)', missing_pks;
  END IF;

  SELECT COUNT(*) INTO wrong_column_defs
  FROM (
    VALUES
      ('membership', 'status', 'text', 'NO'),
      ('class_session', 'status', 'text', 'NO'),
      ('class_booking', 'week_start_date', 'date', 'NO'),
      ('facility_hire', 'booked_at', 'timestamp with time zone', 'NO'),
      ('weekly_bill', 'total_amount', 'numeric', 'NO'),
      ('payment', 'method', 'text', 'NO')
  ) AS expected(table_name, column_name, data_type, is_nullable)
  WHERE NOT EXISTS (
    SELECT 1
    FROM information_schema.columns c
    WHERE c.table_schema = 'public'
      AND c.table_name = expected.table_name
      AND c.column_name = expected.column_name
      AND c.data_type = expected.data_type
      AND c.is_nullable = expected.is_nullable
  );

  IF wrong_column_defs <> 0 THEN
    RAISE EXCEPTION 'Unexpected column definitions: % mismatch(es)', wrong_column_defs;
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.columns c
    WHERE c.table_schema = 'public'
      AND c.table_name = 'fitness_class'
      AND c.column_name = 'is_active'
      AND c.column_default = 'true'
  ) THEN
    RAISE EXCEPTION 'fitness_class.is_active default is not true';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.columns c
    WHERE c.table_schema = 'public'
      AND c.table_name = 'member'
      AND c.column_name = 'id'
      AND c.column_default LIKE 'gen_random_uuid()%'
  ) THEN
    RAISE EXCEPTION 'member.id default is not gen_random_uuid()';
  END IF;
END;
$$;

ROLLBACK;
