# YARF PROJECT

Starter website React + Vite untuk YARF PROJECT. Tampilan, navigasi, halaman kalender, detail event, disclaimer, dua video edukasi, link Saweria, serta integrasi Supabase dasar sudah disiapkan.

## Jalankan di komputer
1. Install Node.js versi LTS.
2. Ekstrak ZIP.
3. Buka folder proyek di terminal.
4. Jalankan `npm install`.
5. Salin `.env.example` menjadi `.env` dan isi URL serta anon key Supabase.
6. Jalankan `npm run dev`.

Untuk build: `npm run build`.

## Login Google + Supabase
1. Buat project di Supabase.
2. Buka Authentication → Providers → Google dan aktifkan.
3. Konfigurasikan Google OAuth Client ID/Secret di Google Cloud dan Supabase.
4. Di Authentication → URL Configuration, masukkan URL lokal dan URL domain produksi ke Redirect URLs.
5. Isi `VITE_SUPABASE_URL` dan `VITE_SUPABASE_ANON_KEY` pada `.env`.
6. Jalankan SQL di `supabase/schema.sql`.
7. Buat akun admin dan ubah role profilnya melalui SQL Editor sesuai petunjuk di schema.

Tanpa konfigurasi Supabase, website berjalan dalam mode demo (tidak ada autentikasi sungguhan; perubahan admin tidak persisten). Jangan gunakan mode demo sebagai website publik.

## Deploy
Build dengan `npm run build`, lalu deploy folder `dist` ke Vercel/Netlify. Masukkan dua environment variable Supabase di pengaturan hosting.

## Catatan penting
- Kalender bawaan adalah contoh/demo untuk memperlihatkan antarmuka, bukan jadwal ekonomi terverifikasi atau feed live.
- Analisis default adalah NEUTRAL dan tidak boleh diperlakukan sebagai sinyal trading.
- Supabase Realtime digunakan untuk pembaruan tabel economic_events dan ai_analysis setelah schema dan publikasi Realtime disiapkan.
- Admin role harus diberikan dari backend/SQL yang aman. Jangan pernah mempercayai role yang dikirim oleh browser.
