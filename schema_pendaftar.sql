-- Jalankan di Supabase: SQL Editor -> New query -> paste -> Run

create table if not exists public.pendaftar (
  id bigint generated always as identity primary key,
  nama text not null check (char_length(nama) between 1 and 80),
  kontak text not null check (char_length(kontak) between 3 and 80),
  minat text not null check (char_length(minat) between 1 and 40),
  alasan text check (char_length(alasan) <= 500),
  created_at timestamptz not null default now()
);

alter table public.pendaftar enable row level security;

-- Pengunjung hanya boleh KIRIM pendaftaran. Tidak ada aturan baca,
-- jadi data hanya bisa dilihat lewat dashboard Supabase (Table Editor).
create policy "kirim pendaftaran" on public.pendaftar
  for insert to anon, authenticated with check (true);
