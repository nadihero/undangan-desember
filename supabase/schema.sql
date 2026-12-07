create table if not exists public.wedding_rsvps (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  attendance text not null check (attendance in ('hadir', 'tidak', 'ragu')),
  guest_count integer not null check (guest_count between 1 and 4),
  created_at timestamptz not null default now()
);

create table if not exists public.wedding_wishes (
  id uuid primary key default gen_random_uuid(),
  rsvp_id uuid not null unique references public.wedding_rsvps (id) on delete cascade,
  name text not null,
  message text not null,
  created_at timestamptz not null default now()
);

grant usage on schema public to anon, authenticated;

alter table public.wedding_rsvps enable row level security;
alter table public.wedding_wishes enable row level security;

revoke all on table public.wedding_rsvps from public, anon, authenticated;
revoke all on table public.wedding_wishes from public, anon, authenticated;

create or replace function public.submit_wedding_rsvp(
  p_name text,
  p_attendance text,
  p_guest_count integer,
  p_message text default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  normalized_name text := pg_catalog.btrim(coalesce(p_name, ''));
  normalized_message text := pg_catalog.btrim(coalesce(p_message, ''));
  new_rsvp_id uuid;
begin
  if pg_catalog.char_length(normalized_name) not between 1 and 120 then
    raise exception 'Nama harus berisi 1 sampai 120 karakter.';
  end if;

  if p_attendance is null or p_attendance not in ('hadir', 'tidak', 'ragu') then
    raise exception 'Status kehadiran tidak valid.';
  end if;

  if p_guest_count is null or p_guest_count not between 1 and 4 then
    raise exception 'Jumlah tamu harus antara 1 dan 4.';
  end if;

  if pg_catalog.char_length(normalized_message) > 1000 then
    raise exception 'Ucapan maksimal 1000 karakter.';
  end if;

  insert into public.wedding_rsvps (name, attendance, guest_count)
  values (normalized_name, p_attendance, p_guest_count)
  returning id into new_rsvp_id;

  if normalized_message <> '' then
    insert into public.wedding_wishes (rsvp_id, name, message)
    values (new_rsvp_id, normalized_name, normalized_message);
  end if;
end;
$$;

create or replace function public.get_public_wishes()
returns table (
  id uuid,
  name text,
  message text,
  created_at timestamptz
)
language sql
stable
security definer
set search_path = ''
as $$
  select w.id, w.name, w.message, w.created_at
  from public.wedding_wishes as w
  order by w.created_at desc
  limit 100;
$$;

revoke all on function public.submit_wedding_rsvp(text, text, integer, text) from public;
revoke all on function public.get_public_wishes() from public;
grant execute on function public.submit_wedding_rsvp(text, text, integer, text) to anon, authenticated;
grant execute on function public.get_public_wishes() to anon, authenticated;
