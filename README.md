# Robux Store — GitHub Pages + Supabase

## Isi project
- `index.html`: halaman toko, katalog, pencarian, kategori, keranjang, checkout WhatsApp.
- `admin.html`: login username dan panel pengelolaan produk.
- `supabase-setup.sql`: tabel, Row Level Security (RLS), dan Storage policies.

## A. Buat project Supabase
1. Buat project di https://supabase.com.
2. Buka Project Settings > API. Salin Project URL dan anon/public key.
3. Di `index.html` dan `admin.html`, ganti:
   - `https://YOUR-PROJECT.supabase.co`
   - `YOUR_SUPABASE_ANON_KEY`
   Gunakan anon/publishable key saja. JANGAN pernah masukkan `service_role` key ke file website.
4. Di `index.html`, ubah `WHATSAPP_NUMBER` menjadi nomor WhatsApp toko dengan format internasional, misalnya `6281234567890`.

## B. Buat satu akun admin (username login)
Supabase Auth memakai email/password. Untuk tampilan login username, project ini menggunakan alias email internal.
1. Buka Authentication > Providers > Email. Aktifkan Email provider.
2. Nonaktifkan Confirm email untuk pola alias internal ini (tidak ada email verifikasi yang akan dibaca admin).
3. Buka Authentication > Users > Add user.
4. Buat user dengan email `admin@akun-toko.com` dan password kuat yang kamu tentukan.
5. Salin UUID user yang muncul.
6. Pada `admin.html`, atur `ADMIN_USERNAME` (misalnya `admin`) dan `ADMIN_LOGIN_EMAIL` (tetap harus sama dengan email user Supabase).
7. Admin cukup membuka `/admin.html`, lalu memasukkan username `admin` dan password. Alias email tidak perlu diberitahukan.

PENTING: matikan pendaftaran publik (signups) di Authentication settings. Jangan membuat akun lain. Akses database tetap dibatasi oleh UUID admin melalui RLS.

## C. Database dan Storage
1. Buka SQL Editor, tempel isi `supabase-setup.sql`.
2. Ganti SEMUA teks `GANTI-DENGAN-UUID-ADMIN` dengan UUID user admin yang disalin tadi.
3. Jalankan SQL.
4. Buka Storage > New bucket. Buat bucket `product-images` dan centang Public bucket.
5. Jalankan ulang bagian STORAGE di SQL Editor jika bucket baru dibuat sebelum policy storage dijalankan.

## D. Upload ke GitHub Pages
1. Buat repository GitHub, misalnya `robux-store`.
2. Upload `index.html` dan `admin.html` ke root repository.
3. Buka Settings > Pages > Deploy from a branch > pilih `main` dan folder `/ (root)` > Save.
4. Website publik berada di URL GitHub Pages. Admin berada di URL yang sama ditambah `/admin.html`.

## E. Batasan dan keamanan
- Admin hanya dapat mengelola data produk. Admin tidak diberi halaman pengaturan atau pengelolaan akun.
- Owner mengelola kredensial Supabase, GitHub, dan konfigurasi teknis. Jangan membagikan akses GitHub/Supabase ke admin toko.
- Jangan pernah menaruh Supabase `service_role` key di frontend.
- RLS membatasi operasi produk dan upload gambar ke satu UUID admin. Username di frontend hanya antarmuka; keamanan sesungguhnya ada pada autentikasi dan RLS.
- Penghapusan produk tidak otomatis menghapus file gambar lama dari Storage; file lama dapat dibersihkan manual dari Storage.
- Checkout WhatsApp tidak memproses pembayaran otomatis dan tidak mengurangi stok otomatis.
- Ini starter project statis. Sebelum digunakan untuk transaksi nyata, uji login, RLS, unggah gambar, tampilan mobile, dan alur checkout.
