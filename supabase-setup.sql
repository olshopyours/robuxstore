-- ROBUX STORE: setup database dan storage Supabase
-- Jalankan di Supabase Dashboard > SQL Editor.
-- Sebelum menjalankan bagian POLICY, buat satu user admin melalui Authentication > Users.
-- Gunakan email alias yang sama dengan ADMIN_LOGIN_EMAIL di admin.html:
-- admin@akun-toko.com. Setelah user dibuat, salin UUID user tersebut.

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  description text not null default '',
  price bigint not null check (price >= 0),
  category text not null default 'Lainnya',
  image_url text not null default '',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists products_active_created_idx
on public.products (is_active, created_at desc);

alter table public.products enable row level security;

-- Hapus policy lama bila SQL dijalankan ulang.
drop policy if exists "Public can view active products" on public.products;
drop policy if exists "Admin can view all products" on public.products;
drop policy if exists "Admin can insert products" on public.products;
drop policy if exists "Admin can update products" on public.products;
drop policy if exists "Admin can delete products" on public.products;

-- Katalog publik hanya dapat membaca produk aktif.
create policy "Public can view active products"
on public.products for select
to anon
using (is_active = true);

-- GANTI UUID DI BAWAH dengan UUID user admin dari Authentication > Users.
-- Terapkan policy admin yang membatasi akses ke satu user tersebut.
create policy "Admin can view all products"
on public.products for select
to authenticated
using (auth.uid() = 'ecc06c68-7d89-478e-8e38-c885a2846e9d'::uuid);

create policy "Admin can insert products"
on public.products for insert
to authenticated
with check (auth.uid() = 'ecc06c68-7d89-478e-8e38-c885a2846e9d'::uuid);

create policy "Admin can update products"
on public.products for update
to authenticated
using (auth.uid() = 'ecc06c68-7d89-478e-8e38-c885a2846e9d'::uuid)
with check (auth.uid() = 'ecc06c68-7d89-478e-8e38-c885a2846e9d'::uuid);

create policy "Admin can delete products"
on public.products for delete
to authenticated
using (auth.uid() = 'ecc06c68-7d89-478e-8e38-c885a2846e9d'::uuid);

-- STORAGE:
-- Buat bucket bernama product-images melalui Storage > New bucket.
-- Set bucket sebagai PUBLIC agar gambar produk dapat dilihat pengunjung.
-- Lalu jalankan policy di bawah setelah mengganti UUID admin.

drop policy if exists "Public can view product images" on storage.objects;
drop policy if exists "Admin can upload product images" on storage.objects;
drop policy if exists "Admin can update product images" on storage.objects;
drop policy if exists "Admin can delete product images" on storage.objects;

create policy "Public can view product images"
on storage.objects for select
to anon, authenticated
using (bucket_id = 'product-images');

create policy "Admin can upload product images"
on storage.objects for insert
to authenticated
with check (
  bucket_id = 'product-images'
  and auth.uid() = 'ecc06c68-7d89-478e-8e38-c885a2846e9d'::uuid
);

create policy "Admin can update product images"
on storage.objects for update
to authenticated
using (
  bucket_id = 'product-images'
  and auth.uid() = 'ecc06c68-7d89-478e-8e38-c885a2846e9d'::uuid
)
with check (
  bucket_id = 'product-images'
  and auth.uid() = 'ecc06c68-7d89-478e-8e38-c885a2846e9d'::uuid
);

create policy "Admin can delete product images"
on storage.objects for delete
to authenticated
using (
  bucket_id = 'product-images'
  and auth.uid() = 'ecc06c68-7d89-478e-8e38-c885a2846e9d'::uuid
);
