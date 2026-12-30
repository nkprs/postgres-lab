\set ON_ERROR_STOP on
CREATE EXTENSION pg_stat_statements;
CREATE SCHEMA lab;
\i /practice/schema/store.sql
\set n 100
\i /practice/seed/store.sql
