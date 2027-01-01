-- Template only (replace :'password' variables via psql -v or secret tooling).
-- Run as PostgreSQL superuser after creating database `gpuvista`.
CREATE ROLE gpuvista_migrator LOGIN PASSWORD :'migrator_password' NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT;
CREATE ROLE gpuvista_web LOGIN PASSWORD :'web_password' NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT;
CREATE ROLE gpuvista_scheduler LOGIN PASSWORD :'scheduler_password' NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT;
CREATE ROLE gpuvista_backup LOGIN PASSWORD :'backup_password' NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT;
ALTER DATABASE gpuvista OWNER TO gpuvista_migrator;
REVOKE ALL ON DATABASE gpuvista FROM PUBLIC;
GRANT CONNECT ON DATABASE gpuvista TO gpuvista_migrator, gpuvista_web, gpuvista_scheduler, gpuvista_backup;
GRANT pg_read_all_data TO gpuvista_backup;
\connect gpuvista
-- Phase 6 search indexes require pg_trgm (trusted extension; run as superuser/admin).
CREATE EXTENSION IF NOT EXISTS pg_trgm SCHEMA public;
ALTER SCHEMA public OWNER TO gpuvista_migrator;
REVOKE ALL ON SCHEMA public FROM PUBLIC;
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
ALTER ROLE gpuvista_web SET statement_timeout = '10s';
ALTER ROLE gpuvista_web SET idle_in_transaction_session_timeout = '30s';
ALTER ROLE gpuvista_scheduler SET statement_timeout = '60s';
ALTER ROLE gpuvista_scheduler SET idle_in_transaction_session_timeout = '60s';
ALTER ROLE gpuvista_backup SET statement_timeout = '0';
