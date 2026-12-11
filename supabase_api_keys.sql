-- ============================================================
-- HOK STUDIO — API KEYS (for n8n, Make, Zapier, scripts)
-- Run once in Supabase → SQL Editor.
-- Only a SHA-256 hash of each key is stored. Only the backend
-- (service role) can create, use or revoke keys.
-- ============================================================

create table if not exists public.api_keys (
  id            uuid default gen_random_uuid() primary key,
  user_id       uuid references public.profiles(id) on delete cascade not null,
  name          text not null default 'n8n',
  prefix        text not null,
  key_hash      text not null unique,
  created_at    timestamptz default now(),
  last_used_at  timestamptz,
  revoked_at    timestamptz
);

create index if not exists idx_api_keys_user on public.api_keys(user_id);

alter table public.api_keys enable row level security;
-- No policies on purpose: browsers (anon / authenticated) can not read or write this table.
-- The backend uses the service role key, which bypasses RLS.
revoke all on public.api_keys from anon, authenticated;
