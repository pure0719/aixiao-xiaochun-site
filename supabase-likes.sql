-- Supabase SQL for public cumulative like counts.
-- Run this once in Supabase SQL Editor, then put your Project URL and anon key
-- into the `supabase` config object near the bottom of outputs/index.html.

create table if not exists public.tool_likes (
  tool_id text primary key,
  count bigint not null default 0 check (count >= 0),
  updated_at timestamptz not null default now(),
  constraint tool_likes_known_tool check (
    tool_id in (
      'hotspot',
      'ip-diagnosis',
      'ip-distillation',
      'viral-remake',
      'viral-production',
      'qa-system',
      'lead-gen',
      'distribution',
      'workbench'
    )
  )
);

insert into public.tool_likes (tool_id, count)
values
  ('hotspot', 0),
  ('ip-diagnosis', 0),
  ('ip-distillation', 0),
  ('viral-remake', 0),
  ('viral-production', 0),
  ('qa-system', 0),
  ('lead-gen', 0),
  ('distribution', 0),
  ('workbench', 0)
on conflict (tool_id) do nothing;

alter table public.tool_likes enable row level security;

revoke insert, update, delete on public.tool_likes from anon, authenticated;
grant select on public.tool_likes to anon, authenticated;

drop policy if exists "Public can read like counts" on public.tool_likes;
create policy "Public can read like counts"
on public.tool_likes
for select
to anon
using (true);

drop policy if exists "Authenticated can read like counts" on public.tool_likes;
create policy "Authenticated can read like counts"
on public.tool_likes
for select
to authenticated
using (true);

-- No public insert/update/delete policies are created.
-- Public users can only increment through the validated RPC below.

create or replace function public.increment_tool_like(p_tool_id text)
returns bigint
language plpgsql
security definer
set search_path = public
as $$
declare
  next_count bigint;
begin
  if p_tool_id not in (
    'hotspot',
    'ip-diagnosis',
    'ip-distillation',
    'viral-remake',
    'viral-production',
    'qa-system',
    'lead-gen',
    'distribution',
    'workbench'
  ) then
    raise exception 'Unknown tool_id: %', p_tool_id
      using errcode = '22023';
  end if;

  insert into public.tool_likes as likes (tool_id, count, updated_at)
  values (p_tool_id, 1, now())
  on conflict (tool_id) do update
    set count = likes.count + 1,
        updated_at = now()
  returning count into next_count;

  return next_count;
end;
$$;

revoke all on function public.increment_tool_like(text) from public;
grant execute on function public.increment_tool_like(text) to anon;
grant execute on function public.increment_tool_like(text) to authenticated;
