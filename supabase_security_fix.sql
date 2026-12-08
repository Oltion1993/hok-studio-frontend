-- ============================================================
-- HOK STUDIO — SECURITY FIX (run once in Supabase → SQL Editor)
-- Closes the holes that let anyone give themselves free credits.
-- The backend uses the service role key, which bypasses RLS,
-- so it needs no special policies.
-- ============================================================

-- 1. Remove the "full access" policies. They had no "to service_role",
--    so they applied to EVERYONE (even visitors who are not logged in).
drop policy if exists "Service role full access profiles"    on public.profiles;
drop policy if exists "Service role full access generations" on public.generations;
drop policy if exists "Service role full access payments"    on public.payments;

-- 2. Users must not edit their own profile (it holds "credits" and "plan").
drop policy if exists "Users can update own profile" on public.profiles;
drop policy if exists "Users can insert own profile" on public.profiles;  -- the signup trigger creates it

-- 3. Only the backend records generations (users could insert fake ones).
drop policy if exists "Users can insert own generations" on public.generations;

-- 4. The credit functions must only be callable by the backend.
--    Before this, anyone could call add_credits() from the browser.
revoke execute on function public.deduct_credits(uuid, integer)    from public, anon, authenticated;
revoke execute on function public.add_credits(uuid, integer, text) from public, anon, authenticated;
grant  execute on function public.deduct_credits(uuid, integer)    to service_role;
grant  execute on function public.add_credits(uuid, integer, text) to service_role;

-- 5. Allow the new "prompt" generation type (Prompt Pro).
alter table public.generations drop constraint if exists generations_type_check;
alter table public.generations add constraint generations_type_check
  check (type in ('image','video','audio','character','prompt'));

-- What stays: users can READ their own profile, payments and generations,
-- and DELETE their own generations. Nothing else.
