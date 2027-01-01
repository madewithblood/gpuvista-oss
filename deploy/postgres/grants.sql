-- Idempotent table/sequence grants for existing GPUVista roles.
-- Run as gpuvista_migrator after schema creation/recreation:
--   psql "$GPUVISTA_MIGRATOR_DATABASE_URL" -v ON_ERROR_STOP=1 -f deploy/postgres/grants.sql
-- (Fresh installs that keep the original public schema already get these via roles.sql
--  + ALTER DEFAULT PRIVILEGES; rerun this if the public schema is dropped/recreated.)
GRANT USAGE ON SCHEMA public TO gpuvista_web, gpuvista_scheduler, gpuvista_backup;
GRANT ALL ON SCHEMA public TO gpuvista_migrator;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO gpuvista_web;
GRANT SELECT ON ALL SEQUENCES IN SCHEMA public TO gpuvista_web;
ALTER DEFAULT PRIVILEGES FOR ROLE gpuvista_migrator IN SCHEMA public GRANT SELECT ON TABLES TO gpuvista_web;
ALTER DEFAULT PRIVILEGES FOR ROLE gpuvista_migrator IN SCHEMA public GRANT SELECT ON SEQUENCES TO gpuvista_web;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO gpuvista_scheduler;
GRANT USAGE, SELECT, UPDATE ON ALL SEQUENCES IN SCHEMA public TO gpuvista_scheduler;
ALTER DEFAULT PRIVILEGES FOR ROLE gpuvista_migrator IN SCHEMA public GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO gpuvista_scheduler;
ALTER DEFAULT PRIVILEGES FOR ROLE gpuvista_migrator IN SCHEMA public GRANT USAGE, SELECT, UPDATE ON SEQUENCES TO gpuvista_scheduler;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO gpuvista_backup;
GRANT SELECT ON ALL SEQUENCES IN SCHEMA public TO gpuvista_backup;
ALTER DEFAULT PRIVILEGES FOR ROLE gpuvista_migrator IN SCHEMA public GRANT SELECT ON TABLES TO gpuvista_backup;
ALTER DEFAULT PRIVILEGES FOR ROLE gpuvista_migrator IN SCHEMA public GRANT SELECT ON SEQUENCES TO gpuvista_backup;
-- Backup runner records backup_runs rows only; all other tables remain read-only.
GRANT INSERT, UPDATE ON TABLE backup_runs TO gpuvista_backup;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE backup_runs_id_seq TO gpuvista_backup;
