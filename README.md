# QOWIY — Bugar ala Sunnah

Aplikasi kebugaran & gaya hidup sehat untuk Muslim dan Muslimah berdasarkan Al-Qur'an dan Sunnah, dengan artikel kesehatan bersumber ilmiah. Strukturnya terinspirasi dari dashboard e-course (peta program, progres otomatis, paket langganan).

## Isi aplikasi

**Aplikasi member (`index.html`)**
- **Tes kebugaran 11 pertanyaan** → hasil personal (IMT klasifikasi Kemenkes, TDEE Mifflin-St Jeor, target kalori, protein, jalur program, rencana harian mengikuti waktu sholat) → diarahkan ke **halaman langganan**. Setiap hasil tersimpan sebagai *lead* di database.
- **Langganan**: 3 paket (bisa diubah di admin), pembayaran QRIS/transfer/link pembayaran + konfirmasi WhatsApp, verifikasi oleh admin.
- **Dashboard**: sapaan & statistik, "Lanjutkan" lesson, **rutinitas hari ini** (Ba'da Subuh, Dhuha, Ba'da Ashar, Ba'da Isya), **peta program** satu jalur 30 hari (Start → Fondasi Sunnah → Pola Latihan → Atur Pola Makan → Pekan 1–4, plus Ramadan Mode & Stuck? sebagai modul tambahan), **checklist sunnah harian** dengan grafik 7 hari & streak, motivasi trainer, artikel, kontak WA.
- **Kalkulator kesehatan** (gratis, tanpa login, gaya calculator.net berbahasa Indonesia): kalori (3 rumus BMR — Mifflin-St Jeor, Revised Harris-Benedict, Katch-McArdle; 7 level aktivitas; target turun/naik 0,25–1 kg/pekan; satuan kkal/kJ; siklus kalori zigzag; tabel kalori makanan & olahraga), **BMR**, **IMT/BMI** (Kemenkes + berat ideal), **lemak tubuh** (U.S. Navy).
- **Rencana makan** otomatis dari hasil kuis: porsi Daftar Bahan Makanan Penukar Kemenkes (nasi, lauk hewani & nabati, sayur, buah, minyak dalam ukuran rumah tangga), menu 7 hari + menu hari puasa (sahur–berbuka kurma–makan malam). Hari 1 tampil gratis di halaman hasil kuis; sisanya untuk member.
- Halaman lesson (video + tandai selesai), video rutinitas & motivasi (dipisah ikhwan/akhwat), artikel dengan dalil (nomor hadits + tautan sunnah.com/quran.com) & sumber ilmiah, kalkulator kalori, akun.

**Panel admin (`admin.html`)**
- Upload **video rutinitas harian** (waktu sholat, hari tayang, untuk ikhwan/akhwat/semua) dan **video motivasi trainer** — upload file langsung ke Supabase Storage (dengan progress bar) atau tempel link YouTube/Google Drive/MP4.
- Kelola modul & lesson peta program, tulis artikel (dalil + sumber ilmiah), verifikasi pembayaran & aktifkan langganan, beri akses manual, lihat & unduh CSV hasil kuis + follow-up WA, pengaturan brand/harga/QRIS/rekening.

## Menjalankan
Tanpa konfigurasi, aplikasi berjalan dalam **mode demo** (data di browser). Akun admin demo: `admin@qowiy.id` / `admin123`.

## Menghubungkan database online (Supabase)
1. Buat proyek di https://supabase.com (gratis).
2. Buka **SQL Editor** → jalankan isi `supabase/schema.sql`, lalu `supabase/seed.sql` (konten awal: modul, lesson, video contoh, 7 artikel).
3. **Project Settings → API Keys** → salin *Project URL* dan *Publishable key* ke `assets/js/config.js`.
4. **Authentication → URL Configuration** → isi *Site URL* dengan domain Vercel Anda.
5. Daftarkan email admin, lalu **daftar** di aplikasi dengan email itu — akun otomatis menjadi admin:
   ```sql
   insert into public.admin_emails values ('email-anda@gmail.com') on conflict do nothing;
   -- akun yang sudah terdaftar:
   update public.profiles set role = 'admin' where email = 'email-anda@gmail.com';
   ```
6. Masuk ke `/admin` dan ubah **Pengaturan** (nomor WA admin, rekening, QRIS, harga).

Catatan: paket gratis Supabase membatasi ukuran file upload 50 MB. Untuk video panjang, unggah ke YouTube (unlisted) lalu tempel linknya.

## Keamanan
- Row Level Security aktif di semua tabel: member hanya bisa membaca/menulis datanya sendiri; konten berbayar & file video hanya bisa diakses member dengan langganan aktif; hanya admin yang bisa mengubah konten.
- File video disimpan di bucket privat `media` dan diputar lewat *signed URL* berumur 3 jam.

## Deploy
Situs statis — tanpa build. Di Vercel: *Import Git Repository* → Framework: **Other** → Deploy. Setiap push ke branch `main` otomatis di-deploy ulang.

Produksi: https://qowiy.vercel.app

## Rujukan utama konten
WHO Guidelines on Physical Activity 2020 · Kemenkes RI (G4 G1 L5, Pedoman Gizi Seimbang) · Fernando dkk., *Nutrients* 2019 (puasa Ramadan) · Paluch dkk., *Lancet Public Health* 2022 (langkah harian) · Morton dkk., *BJSM* 2018 (protein) · Watson dkk., *Sleep* 2015 (durasi tidur) · Andrade dkk., *J Am Diet Assoc* 2008 (makan perlahan) · Mifflin dkk., *AJCN* 1990 (BMR). Hadits dirujuk dengan nomor riwayat ke sunnah.com.

> Konten bersifat edukasi umum dan tidak menggantikan konsultasi dokter. Sebaiknya artikel ditinjau oleh ustadz/ahli gizi tim Anda sebelum dipublikasikan.

## Fitur lanjutan & aktivasinya

### Database (jalankan berurutan di Supabase → SQL Editor)
1. `supabase/migrations/002_gizi_perangkat_chat.sql` — pengaturan makro, menu tersimpan, data tubuh, kuota AI & chat
2. `supabase/migrations/003_google_health.sql` — sambungan Google Health
3. `supabase/migrations/004_pelatih_referral.sql` — role pelatih, pendaftaran pelatih + CV, referral, bagi hasil & komisi, materi pelatih (video + dokumen)
4. `supabase/migrations/005_artikel_riset_update.sql` — update 2 artikel (puasa & jalan kaki) sesuai riset ilmu produk: panduan waktu olahraga saat puasa (Aspetar) dan penjelasan NEAT

### Role: Admin, Pelatih, Member
- **Calon pelatih** mengisi `#/daftar-pelatih` (email, WhatsApp, CV ≤ 5 MB ke bucket privat `cv`). Syarat yang tampil diatur admin di **Admin → Pelatih → Syarat pendaftaran**.
- **Admin** menyetujui di **Admin → Pelatih → Seleksi pendaftar**. Bila email itu sudah punya akun, langsung menjadi pelatih; bila belum, akun otomatis menjadi pelatih saat ia mendaftar dengan email tersebut. Setiap pelatih mendapat kode referral unik.
- **Pelatih** membuka `/pelatih.html`: member binaan (checklist sunnah 7 hari, lesson, berat badan, catatan pelatih), materi sendiri (video/dokumen), penghasilan, dan tautan referral `https://domain/#/r/KODE`.
- **Member** memilih pelatih ikhwan/akhwat di kuis (diurutkan sesuai tujuan & tempat latihan) atau di `#/pilih-pelatih`; materi pelatih bersifat baca saja.
- **Komisi** dihitung otomatis oleh database saat admin mengaktifkan langganan: bagi hasil % dari nominal pembelian member binaan, dan komisi referral (% harga normal atau nominal tetap; pembelian pertama atau setiap pembelian). Atur di **Admin → Transaksi & Komisi**, lalu tandai "dibayar" setelah ditransfer.

### AI (rekomendasi menu & chatbot)
Vercel → proyek → Settings → Environment Variables: `GEMINI_API_KEY` (dari https://aistudio.google.com/apikey), opsional `GEMINI_MODEL` (default `gemini-flash-latest`). Alternatif: `ANTHROPIC_API_KEY` atau `OPENROUTER_API_KEY`. Redeploy. Tanpa kunci, chatbot menjawab dari FAQ dan tetap mengarahkan ke WhatsApp admin.

### Google Health (Fitbit, Pixel Watch, catatan di aplikasi Google Health)
1. Google Cloud Console → buat proyek → aktifkan **Google Health API** (akses developer baru dibuka bertahap oleh Google).
2. OAuth consent screen → tambahkan scope `googlehealth.activity_and_fitness.readonly` dan `googlehealth.health_metrics_and_measurements.readonly`. Semua scope Google Health berstatus *Restricted*: lebih dari 100 pengguna butuh verifikasi & audit keamanan Google.
3. Credentials → OAuth client ID tipe **Web application** → Authorized redirect URI: `https://qowiy.vercel.app/api/google/callback`.
4. Vercel env: `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`, `SUPABASE_SERVICE_ROLE_KEY` (Supabase → Settings → API Keys → secret). Redeploy.

### Bluetooth (jam pintar & timbangan)
Web Bluetooth: Chrome/Edge di Android, Windows, macOS, ChromeOS. iPhone/iPad: gunakan browser Bluefy. Profil standar: Heart Rate (0x180D), Weight Scale (0x181D), Body Composition (0x181B).
