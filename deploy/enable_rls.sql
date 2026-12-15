-- FOR A HUMAN TO REVIEW AND RUN in the Supabase SQL editor (AGENTS.md: agents must not run it).
-- Run AFTER the schema is in sync, so new tables are included.
-- Enables Row Level Security on every table in "public" and adds no policies, so Supabase's
-- Data API (anon / authenticated roles) can't read or change rows. The PassKru API connects
-- as the table owner ("postgres"), which is not subject to RLS unless it is forced.
do $$
declare t record;
begin
  for t in select tablename from pg_tables where schemaname = 'public' loop
    execute format('alter table public.%I enable row level security', t.tablename);
  end loop;
end $$;

-- Check: every row should show rowsecurity = true.
select tablename, rowsecurity from pg_tables where schemaname = 'public' order by tablename;
