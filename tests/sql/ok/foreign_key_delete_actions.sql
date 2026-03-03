-- Reads FK metadata directly to ensure ON DELETE behavior matches design (CASCADE/SET NULL/NO ACTION).
BEGIN;

DO $$
DECLARE
  got_rule text;
BEGIN
  SELECT rc.delete_rule INTO got_rule
  FROM information_schema.referential_constraints rc
  JOIN information_schema.key_column_usage kcu
    ON rc.constraint_schema = kcu.constraint_schema
   AND rc.constraint_name = kcu.constraint_name
  WHERE kcu.table_schema = 'public'
    AND kcu.table_name = 'membership'
    AND kcu.column_name = 'member_id';

  IF got_rule <> 'CASCADE' THEN
    RAISE EXCEPTION 'Expected membership.member_id delete rule CASCADE, got %', got_rule;
  END IF;

  SELECT rc.delete_rule INTO got_rule
  FROM information_schema.referential_constraints rc
  JOIN information_schema.key_column_usage kcu
    ON rc.constraint_schema = kcu.constraint_schema
   AND rc.constraint_name = kcu.constraint_name
  WHERE kcu.table_schema = 'public'
    AND kcu.table_name = 'membership'
    AND kcu.column_name = 'plan_id';

  IF got_rule <> 'NO ACTION' THEN
    RAISE EXCEPTION 'Expected membership.plan_id delete rule NO ACTION, got %', got_rule;
  END IF;

  SELECT rc.delete_rule INTO got_rule
  FROM information_schema.referential_constraints rc
  JOIN information_schema.key_column_usage kcu
    ON rc.constraint_schema = kcu.constraint_schema
   AND rc.constraint_name = kcu.constraint_name
  WHERE kcu.table_schema = 'public'
    AND kcu.table_name = 'class_booking'
    AND kcu.column_name = 'session_id';

  IF got_rule <> 'CASCADE' THEN
    RAISE EXCEPTION 'Expected class_booking.session_id delete rule CASCADE, got %', got_rule;
  END IF;

  SELECT rc.delete_rule INTO got_rule
  FROM information_schema.referential_constraints rc
  JOIN information_schema.key_column_usage kcu
    ON rc.constraint_schema = kcu.constraint_schema
   AND rc.constraint_name = kcu.constraint_name
  WHERE kcu.table_schema = 'public'
    AND kcu.table_name = 'bill_line_item'
    AND kcu.column_name = 'booking_id';

  IF got_rule <> 'SET NULL' THEN
    RAISE EXCEPTION 'Expected bill_line_item.booking_id delete rule SET NULL, got %', got_rule;
  END IF;
END;
$$;

ROLLBACK;
