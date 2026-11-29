-- MIGRASI FITUR TAMBAHAN ROBUX STORE
-- Jalankan SETELAH SQL awal. Tabel products dan policy lamanya tidak dihapus.
-- UUID admin harus sama dengan UUID yang dipakai pada SQL awal.

create table if not exists public.store_settings (
  id integer primary key default 1 check (id = 1),
  store_name text not null default 'Robux Store',
  logo_url text not null default '',
  tagline text not null default 'Top up Robux lebih praktis.',
  hero_description text not null default 'Pilih produk, masukkan ke keranjang, lalu lanjutkan pesanan.',
  accent_color text not null default '#8b5cf6',
  background_color text not null default '#f7f7fb',
  header_color text not null default '#171725',
  whatsapp_number text not null default '6281234567890',
  fake_orders_enabled boolean not null default false,
  fake_orders_interval integer not null default 3 check (fake_orders_interval between 3 and 60),
  fake_orders jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now()
);
insert into public.store_settings (id) values (1) on conflict (id) do nothing;

create table if not exists public.payment_methods (
  id uuid primary key default gen_random_uuid(),
  method_type text not null check (method_type in ('qris','ewallet','bank')),
  name text not null,
  account_name text not null default '',
  account_number text not null default '',
  instructions text not null default '',
  image_url text not null default '',
  is_active boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists payment_methods_active_sort_idx
on public.payment_methods (is_active, sort_order, created_at);

alter table public.store_settings enable row level security;
alter table public.payment_methods enable row level security;

drop policy if exists "Public can view store settings" on public.store_settings;
drop policy if exists "Admin can manage store settings" on public.store_settings;
drop policy if exists "Public can view active payment methods" on public.payment_methods;
drop policy if exists "Admin can view all payment methods" on public.payment_methods;
drop policy if exists "Admin can insert payment methods" on public.payment_methods;
drop policy if exists "Admin can update payment methods" on public.payment_methods;
drop policy if exists "Admin can delete payment methods" on public.payment_methods;

-- Pengunjung dapat membaca tema/nomor WhatsApp toko.
create policy "Public can view store settings"
on public.store_settings for select to anon, authenticated using (true);

-- Admin saja yang dapat mengubah pengaturan toko.
create policy "Admin can manage store settings"
on public.store_settings for all to authenticated
using (auth.uid() = 'ecc06c68-7d89-478e-8e38-c885a2846e9d'::uuid)
with check (auth.uid() = 'ecc06c68-7d89-478e-8e38-c885a2846e9d'::uuid);

create policy "Public can view active payment methods"
on public.payment_methods for select to anon using (is_active = true);
create policy "Admin can view all payment methods"
on public.payment_methods for select to authenticated
using (auth.uid() = 'ecc06c68-7d89-478e-8e38-c885a2846e9d'::uuid);
create policy "Admin can insert payment methods"
on public.payment_methods for insert to authenticated
with check (auth.uid() = 'ecc06c68-7d89-478e-8e38-c885a2846e9d'::uuid);
create policy "Admin can update payment methods"
on public.payment_methods for update to authenticated
using (auth.uid() = 'ecc06c68-7d89-478e-8e38-c885a2846e9d'::uuid)
with check (auth.uid() = 'ecc06c68-7d89-478e-8e38-c885a2846e9d'::uuid);
create policy "Admin can delete payment methods"
on public.payment_methods for delete to authenticated
using (auth.uid() = 'ecc06c68-7d89-478e-8e38-c885a2846e9d'::uuid);

-- Gunakan bucket product-images yang sudah dibuat pada SQL awal.
-- Policy publik untuk membaca file dan policy admin untuk upload sudah ada.
-- Pastikan bucket product-images berstatus PUBLIC.
