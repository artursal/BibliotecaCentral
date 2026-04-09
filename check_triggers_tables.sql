SELECT event_object_table, trigger_name, action_statement
FROM information_schema.triggers
WHERE action_statement LIKE '%ftg_thor_u%' OR action_statement LIKE '%ftg_iut%';
