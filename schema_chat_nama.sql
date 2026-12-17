-- Jalankan di Supabase: SQL Editor -> New query -> paste -> Run
-- (Aktifkan dulu: Authentication -> Sign In / Providers -> Anonymous sign-ins)

-- 1. Tabel nama pengguna: satu akun satu nama, unik, tidak bisa diubah
create table if not exists public.chat_users (
  user_id uuid primary key default auth.uid(),
  name text not null check (char_length(name) between 2 and 30),
  created_at timestamptz not null default now()
);
create unique index if not exists chat_users_name_uniq on public.chat_users (lower(name));
alter table public.chat_users enable row level security;

drop policy if exists "lihat nama sendiri" on public.chat_users;
create policy "lihat nama sendiri" on public.chat_users
  for select to authenticated using (user_id = auth.uid());

drop policy if exists "daftar nama sekali" on public.chat_users;
create policy "daftar nama sekali" on public.chat_users
  for insert to authenticated with check (user_id = auth.uid());
-- sengaja tidak ada aturan update/delete: nama tidak bisa diganti

-- 2. Pesan: nama pengirim diisi server, tidak bisa dipalsukan
alter table public.chat_messages add column if not exists user_id uuid;

create or replace function public.chat_set_sender() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  new.user_id := auth.uid();
  select name into new.name from public.chat_users where user_id = auth.uid();
  if new.name is null then raise exception 'Nama belum terdaftar'; end if;
  return new;
end $$;

drop trigger if exists chat_set_sender on public.chat_messages;
create trigger chat_set_sender before insert on public.chat_messages
  for each row execute function public.chat_set_sender();

drop policy if exists "kirim chat" on public.chat_messages;
create policy "kirim chat" on public.chat_messages
  for insert to authenticated with check (user_id = auth.uid());
