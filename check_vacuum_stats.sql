SELECT relname, n_dead_tup, last_autovacuum, autovacuum_count 
FROM pg_stat_user_tables 
WHERE relname IN ('logins', 'worklogs', 'itpeds', 'fins') 
ORDER BY last_autovacuum DESC NULLS LAST;
