-- =====================================================================
-- Migration 007: isi modul & lesson jalur tunggal "inti" (30 hari)
--
--   Migrasi 006 berasumsi production masih punya modul track 'turun'
--   (5 modul) untuk di-REPURPOSE jadi 'inti'. Ternyata di production
--   modul & lesson track 'turun'/'kuat' sudah tidak ada sama sekali
--   (sudah dihapus/diedit sebelumnya lewat panel admin), jadi migrasi
--   006 tidak menemukan baris untuk diubah (no-op, aman — tidak ada
--   data yang rusak olehnya).
--
--   Migrasi ini mengisi 5 modul track 'inti' + lesson pembukanya dari
--   awal (INSERT, bukan UPDATE), memakai ID yang sama seperti yang
--   dipakai migrasi 006/seed.sql agar konsisten dengan kode frontend
--   (assets/js/app.js, seed.js) yang sudah di-deploy.
-- Aman dijalankan berkali-kali (idempotent, on conflict do update).
-- =====================================================================

insert into public.modules (id,title,subtitle,track,sort,tag,published) values
 ('f204832e-ba35-4683-af77-457669b6c9e2','Atur Pola Makan','Kalori & gizi sesuai targetmu','inti',1,'ATUR MAKAN',true),
 ('58b4b968-309a-4789-ac0e-6ae1d912a368','Pekan 1','Adaptasi','inti',2,'HARI 1–7',true),
 ('b0f470ca-67f4-424e-a117-45d203ed0bfd','Pekan 2','Rutinitas','inti',3,'HARI 8–14',true),
 ('4c8e963d-4231-4787-af5d-53cdde55d50f','Pekan 3','Progresif','inti',4,'HARI 15–21',true),
 ('b17fd764-e849-4011-a178-732a68763e5f','Pekan 4','Pemantapan','inti',5,'HARI 22–30',true)
on conflict (id) do update set
  title = excluded.title, subtitle = excluded.subtitle, track = excluded.track,
  sort = excluded.sort, tag = excluded.tag, published = excluded.published;

insert into public.lessons (id,module_id,title,description,sort,is_free,published) values
 ('6cfd4d7c-5543-47de-aa40-99fbe245f62f','f204832e-ba35-4683-af77-457669b6c9e2','Atur pola makan sesuai targetmu','Pakai hasil kalkulator: defisit ±550 kkal bila ingin turun berat, surplus ringan ±5–10% bila ingin bina otot, atau pemeliharaan bila ingin menjaga stamina — protein ±1,6–1,8 g/kg berat badan, menu halal-thayyib yang mengenyangkan.',1,false,true),
 ('b0b70ada-bd23-4ee0-a3d3-b90b97d2333b','58b4b968-309a-4789-ac0e-6ae1d912a368','Adaptasi: pekan pertama','Mulai jalan kaki harian, 2–3 sesi latihan ringan (gerakan dasar: squat, push-up, hinge, row dengan teknik aman), dan biasakan berhenti makan sebelum kenyang.',1,false,true),
 ('491a02b7-2bd6-4d9e-a6f9-e4b8bcfd333b','b0f470ca-67f4-424e-a117-45d203ed0bfd','Rutinitas: membangun konsistensi','Menambah volume & repetisi latihan secara bertahap, mengunci jadwal di sekitar waktu sholat, dan checklist sunnah jadi kebiasaan.',1,false,true),
 ('8a8ac68c-478f-4869-ab0b-cef1e3d1f20e','4c8e963d-4231-4787-af5d-53cdde55d50f','Progresif: naikkan beban & langkah','Progressive overload, variasi beban, target langkah harian, dan evaluasi hasil (lingkar perut atau kekuatan/stamina sesuai tujuanmu).',1,false,true),
 ('b229b666-fabc-4189-ae50-fceef8b8e01c','b17fd764-e849-4011-a178-732a68763e5f','Pemantapan: menjaga hasil','Hasil mulai terlihat; transisi ke pola makan pemeliharaan dan menyusun kebiasaan mandiri agar hasil 30 hari ini bertahan jangka panjang.',1,false,true)
on conflict (id) do update set
  title = excluded.title, description = excluded.description, sort = excluded.sort,
  is_free = excluded.is_free, published = excluded.published;
