-- =====================================================================
-- Migration 006: gabungkan jalur ganda (Turun Berat / Bugar & Kuat)
--   jadi SATU jalur dengan konsep "30 Hari Menuju Sehat & Bugar"
--   (permintaan user: "jadikan hanya 1 jalur saja" +
--   "buat konsepnya menuju sehat dan bugar selama 30 hari")
--
--   - 5 modul track 'turun' (ID dipertahankan) di-REPURPOSE jadi
--     track 'inti': Atur Pola Makan, Pekan 1, Pekan 2, Pekan 3, Pekan 4.
--     ID & lesson di dalamnya DIPERTAHANKAN agar progres member yang
--     sudah ada (completions) tidak hilang.
--   - 5 modul track 'kuat' DIHAPUS (lessons & progress di dalamnya ikut
--     terhapus lewat ON DELETE CASCADE) karena kontennya sudah digabung
--     secara konsep ke 5 modul di atas.
--   - Teks 5 lesson yang dipertahankan diperbarui jadi versi gabungan
--     (tidak lagi spesifik "diet saja" / "otot saja").
--   - Lesson pembuka (Start) & artikel puasa: hapus sebutan jalur ganda.
--   - settings.hero_sub & fitur paket "Program Mandiri": "12–16 minggu"
--     → "30 hari".
-- Aman dijalankan berkali-kali (idempotent).
-- =====================================================================

-- 1) Repurpose 5 modul 'turun' -> track tunggal 'inti'
update public.modules set title = 'Atur Pola Makan', subtitle = 'Kalori & gizi sesuai targetmu', track = 'inti', tag = 'ATUR MAKAN'
  where id = 'f204832e-ba35-4683-af77-457669b6c9e2';
update public.modules set title = 'Pekan 1', subtitle = 'Adaptasi', track = 'inti', tag = 'HARI 1–7'
  where id = '58b4b968-309a-4789-ac0e-6ae1d912a368';
update public.modules set title = 'Pekan 2', subtitle = 'Rutinitas', track = 'inti', tag = 'HARI 8–14'
  where id = 'b0f470ca-67f4-424e-a117-45d203ed0bfd';
update public.modules set title = 'Pekan 3', subtitle = 'Progresif', track = 'inti', tag = 'HARI 15–21'
  where id = '4c8e963d-4231-4787-af5d-53cdde55d50f';
update public.modules set title = 'Pekan 4', subtitle = 'Pemantapan', track = 'inti', tag = 'HARI 22–30'
  where id = 'b17fd764-e849-4011-a178-732a68763e5f';

-- 2) Hapus 5 modul 'kuat' (lessons & progress ikut terhapus via cascade)
delete from public.modules where id in (
  '0fb91bb9-569a-413f-a048-ddaed154e545',
  'a25d0e5d-2430-48b5-a5cc-5ca961af726f',
  'e3caa7c6-b73f-4241-a382-e7080ce1e241',
  '6c85aa72-4594-44ee-ac6c-72e774827cb9',
  '75507038-b7e5-4e8d-a056-e364d683b2ac'
);

-- 3) Perbarui teks 5 lesson yang dipertahankan jadi versi gabungan
update public.lessons set
  title = 'Atur pola makan sesuai targetmu',
  description = 'Pakai hasil kalkulator: defisit ±550 kkal bila ingin turun berat, surplus ringan ±5–10% bila ingin bina otot, atau pemeliharaan bila ingin menjaga stamina — protein ±1,6–1,8 g/kg berat badan, menu halal-thayyib yang mengenyangkan.'
  where id = '6cfd4d7c-5543-47de-aa40-99fbe245f62f';
update public.lessons set
  title = 'Adaptasi: pekan pertama',
  description = 'Mulai jalan kaki harian, 2–3 sesi latihan ringan (gerakan dasar: squat, push-up, hinge, row dengan teknik aman), dan biasakan berhenti makan sebelum kenyang.'
  where id = 'b0b70ada-bd23-4ee0-a3d3-b90b97d2333b';
update public.lessons set
  title = 'Rutinitas: membangun konsistensi',
  description = 'Menambah volume & repetisi latihan secara bertahap, mengunci jadwal di sekitar waktu sholat, dan checklist sunnah jadi kebiasaan.'
  where id = '491a02b7-2bd6-4d9e-a6f9-e4b8bcfd333b';
update public.lessons set
  title = 'Progresif: naikkan beban & langkah',
  description = 'Progressive overload, variasi beban, target langkah harian, dan evaluasi hasil (lingkar perut atau kekuatan/stamina sesuai tujuanmu).'
  where id = '8a8ac68c-478f-4869-ab0b-cef1e3d1f20e';
update public.lessons set
  title = 'Pemantapan: menjaga hasil',
  description = 'Hasil mulai terlihat; transisi ke pola makan pemeliharaan dan menyusun kebiasaan mandiri agar hasil 30 hari ini bertahan jangka panjang.'
  where id = 'b229b666-fabc-4189-ae50-fceef8b8e01c';

-- 4) Lesson pembuka: hapus sebutan "memilih jalur"
update public.lessons set
  description = 'Cara memakai aplikasi dan gambaran perjalanan 30 hari menuju sehat & bugar, serta meluruskan niat: menjaga amanah tubuh agar kuat beribadah.'
  where id = 'c7100c9b-168a-4010-ae70-cbc5dddab3b9';

-- 5) Artikel puasa: hapus sebutan "jalur Turun Berat" (no-op bila teks
--    sudah berbeda dari ekspektasi, misal pernah diedit admin)
update public.articles set
  body = replace(body, 'Bagi peserta jalur Turun Berat, dua hari ini', 'Bagi yang ingin turun berat badan, dua hari ini')
  where slug = 'puasa-dan-penelitian';

-- 6) settings: ganti framing "12–16 minggu" -> "30 hari" (string replace
--    di level teks JSON, no-op bila teks sudah berbeda/sudah diedit admin)
update public.settings set data = (
  replace(
    replace(
      data::text,
      'Program kebugaran 12–16 minggu untuk Muslim & Muslimah: latihan yang mengikuti waktu sholat, pola makan sepertiga perut, dan kebiasaan sunnah harian — dipandu trainer, dibuktikan sains.',
      'Program kebugaran 30 hari menuju sehat & bugar untuk Muslim & Muslimah: satu jalur yang jelas — latihan mengikuti waktu sholat, pola makan sepertiga perut, dan kebiasaan sunnah harian — dipandu trainer, dibuktikan sains.'
    ),
    'Semua kelas video program 12–16 minggu',
    'Semua kelas video program 30 hari'
  )
)::jsonb
where id = 1;
