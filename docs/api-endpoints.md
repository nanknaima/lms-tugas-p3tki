# API Endpoint List (REST)

Base URL: `/api`. Semua endpoint (kecuali yang ditandai **Public**) butuh header `Authorization: Bearer <access_token>`. Kolom **Role** menunjukkan middleware `role:` yang diizinkan.

## 1. Auth

| Method | Endpoint | Role | Keterangan |
|---|---|---|---|
| POST | `/auth/login` | Public | Body: `{identifier, password}`. `identifier` = email/NIP/NIS |
| POST | `/auth/refresh` | Public (refresh token) | Tukar refresh token → access token baru |
| POST | `/auth/logout` | All | Revoke token aktif |
| GET | `/auth/me` | All | Profil user yang sedang login |

## 2. Pendaftaran Murid Baru

| Method | Endpoint | Role | Keterangan |
|---|---|---|---|
| POST | `/pendaftaran` | Public | Form pendaftaran + upload dokumen |
| GET | `/admin/pendaftaran` | Admin | List, filter status |
| GET | `/admin/pendaftaran/{id}` | Admin | Detail |
| POST | `/admin/pendaftaran/{id}/approve` | Admin | Generate NIS + kirim email kredensial |
| POST | `/admin/pendaftaran/{id}/reject` | Admin | Body: `{alasan}` |

## 3. Admin — Manajemen Akun

| Method | Endpoint | Role | Keterangan |
|---|---|---|---|
| GET | `/admin/dashboard` | Admin | Statistik total guru/murid/kelas/paket |
| GET/POST | `/admin/guru` | Admin | List (filter) / tambah guru |
| GET/PUT/DELETE | `/admin/guru/{id}` | Admin | Detail / edit / nonaktifkan (soft delete) |
| GET/POST | `/admin/murid` | Admin | List (filter paket & status) / tambah murid |
| GET/PUT/DELETE | `/admin/murid/{id}` | Admin | Detail / edit / nonaktifkan |
| GET/POST | `/admin/admin-akun` | Super Admin | Daftar / buat akun admin; password awal dibuat sistem |
| DELETE | `/admin/admin-akun/{id}` | Super Admin | Hapus akun admin lain |

## 3a. Admin — Pembayaran, Honor, dan Keuangan

| Method | Endpoint | Role | Keterangan |
|---|---|---|---|
| GET/POST | `/admin/pembayaran` | Admin | Daftar tagihan murid / buat tagihan per murid dan periode |
| GET | `/admin/pembayaran/{tagihan}` | Admin | Detail tagihan dan riwayat cicilan |
| POST | `/admin/pembayaran/{tagihan}/catat` | Admin | Catat pembayaran manual; cicilan tidak boleh melebihi sisa tagihan |
| DELETE | `/admin/pembayaran/{tagihan}` | Admin | Hapus tagihan yang belum memiliki pembayaran |
| GET/POST | `/admin/rekap-honor` | Admin | Lihat rekap / masukkan honor guru manual per periode |
| PUT | `/admin/rekap-honor/{honor}` | Admin | Ubah nominal honor yang belum dibayar |
| POST | `/admin/rekap-honor/{honor}/bayar` | Admin | Tandai honor dibayar dan catat sebagai pengeluaran |
| GET/POST | `/admin/keuangan` | Admin | Rekap arus kas (tanggal/mata uang) / catat transaksi manual |

Nominal mendukung IDR dan NTD; saldo diringkas terpisah per mata uang tanpa konversi.

## 4. Kelas & Mapel

| Method | Endpoint | Role | Keterangan |
|---|---|---|---|
| GET/POST | `/admin/kelas` | Admin | Kelola kelas (paket, tingkat, wali kelas) |
| PUT/DELETE | `/admin/kelas/{id}` | Admin | |
| GET/POST | `/admin/mapel` | Admin | Kelola mapel per paket |
| PUT/DELETE | `/admin/mapel/{id}` | Admin | |
| GET | `/jadwal` | All (scoped) | Jadwal pelajaran sesuai role/kelas |

## 5. Materi

| Method | Endpoint | Role | Keterangan |
|---|---|---|---|
| GET/POST | `/guru/materi` | Guru | List/tambah materi (scoped ke mapel guru) |
| PUT/DELETE | `/guru/materi/{id}` | Guru | |
| GET | `/murid/materi` | Murid | List materi mapel di kelasnya |
| GET | `/murid/materi/{id}/download` | Murid | Signed URL download |

## 6. Tugas

| Method | Endpoint | Role | Keterangan |
|---|---|---|---|
| GET/POST | `/guru/tugas` | Guru | List/buat tugas |
| GET/PUT/DELETE | `/guru/tugas/{id}` | Guru | |
| GET | `/guru/tugas/{id}/submissions` | Guru | List hasil submit murid |
| GET | `/guru/tugas/{id}/submissions/{submissionId}/download` | Guru | Download file jawaban murid |
| POST | `/guru/submissions/{id}/grade` | Guru | Body: `{nilai, feedback}` |
| GET | `/murid/tugas` | Murid | List tugas + status pengerjaan |
| GET | `/murid/tugas/{id}` | Murid | Detail tugas |
| POST | `/murid/tugas/{id}/submit` | Murid | Upload file/jawaban |

## 7. Kuis

| Method | Endpoint | Role | Keterangan |
|---|---|---|---|
| GET/POST | `/guru/kuis` | Guru | |
| GET/PUT/DELETE | `/guru/kuis/{id}` | Guru | |
| POST | `/guru/kuis/{id}/soal` | Guru | Tambah soal (PG/BS/isian/esai) |
| PUT/DELETE | `/guru/soal/{id}` | Guru | |
| GET | `/guru/kuis/{id}/hasil` | Guru | Rekap nilai, esai pending grade |
| POST | `/guru/jawaban-kuis/{id}/grade` | Guru | Nilai manual untuk esai |
| GET | `/murid/kuis` | Murid | List kuis tersedia |
| GET | `/murid/kuis/{id}/mulai` | Murid | Mulai (soal diacak jika random_soal) |
| POST | `/murid/kuis/{id}/jawab` | Murid | Auto-save per soal |
| POST | `/murid/kuis/{id}/submit` | Murid | Submit final → auto-grade PG |

## 8. Absensi

| Method | Endpoint | Role | Keterangan |
|---|---|---|---|
| GET/POST | `/guru/absensi` | Guru | Input/lihat absensi per mapel & tanggal |
| PUT | `/guru/absensi/{id}` | Guru | |
| GET | `/guru/absensi/rekap` | Guru | Rekap bulanan per kelas |
| GET | `/murid/absensi` | Murid | Rekap absensi pribadi |

## 9. Pertemuan Online

| Method | Endpoint | Role | Keterangan |
|---|---|---|---|
| GET/POST | `/guru/pertemuan-online` | Guru | Jadwalkan (validasi link Zoom/Meet) |
| GET/PUT/DELETE | `/guru/pertemuan-online/{id}` | Guru | |
| POST | `/guru/pertemuan-online/{id}/batalkan` | Guru | Set status batal |
| GET | `/pertemuan-online/upcoming` | Guru, Murid | Pertemuan terdekat (untuk dashboard) |
| GET | `/pertemuan-online/riwayat` | Guru, Murid | Riwayat (terlaksana/batal) |
| GET | `/pertemuan-online/{id}/join` | Murid | Validasi terdaftar di mapel → redirect link |

## 10. Pengumuman (Slide Show)

| Method | Endpoint | Role | Keterangan |
|---|---|---|---|
| GET/POST | `/admin/pengumuman` | Admin | Upload gambar, set target & periode tayang |
| GET/PUT/DELETE | `/admin/pengumuman/{id}` | Admin | |
| POST | `/admin/pengumuman/{id}/pin` | Admin | Toggle pin |
| GET | `/pengumuman/slideshow` | All | Hanya status published & dalam periode tayang, terurut pinned dulu |
| GET | `/pengumuman/{id}` | All | Detail (badge "BARU" jika < 3 hari) |

## 11. Penilaian Akhir & Kelulusan

| Method | Endpoint | Role | Keterangan |
|---|---|---|---|
| GET | `/admin/bobot-nilai` | Admin | Lihat/atur bobot (tugas/kuis/absensi/ujian) global & per mapel |
| PUT | `/admin/bobot-nilai` | Admin | |
| GET | `/guru/nilai-akhir` | Guru | Rekap nilai akhir per kelas/mapel |
| POST | `/guru/nilai-akhir/{muridId}/hitung` | Guru | Trigger auto-kalkulasi (bisa override manual) |
| PUT | `/guru/nilai-akhir/{id}` | Guru | Override nilai + catatan + rekomendasi lulus/tidak |
| POST | `/guru/nilai-akhir/{id}/kirim-admin` | Guru | Submit untuk validasi admin |
| GET | `/admin/kelulusan` | Admin | List rekomendasi guru menunggu validasi |
| POST | `/admin/kelulusan/{id}/verifikasi` | Admin | Approve/reject + rilis ke murid |
| GET | `/murid/nilai-akhir` | Murid | Nilai & status kelulusan (setelah dirilis) |

## 12. Export & Print

| Method | Endpoint | Role | Keterangan |
|---|---|---|---|
| GET | `/guru/export/nilai?format=xlsx\|pdf&kelas_id=&mapel_id=` | Guru | |
| GET | `/guru/export/absensi?format=xlsx\|pdf&kelas_id=&bulan=` | Guru | |
| GET | `/guru/export/tugas?format=xlsx\|pdf&tugas_id=` | Guru | |
| GET | `/admin/export/laporan?format=xlsx\|pdf&jenis=guru\|murid\|kelulusan` | Admin | |
| GET | `/murid/rapor/{muridId}?format=pdf` | Murid, Admin | Rapor digital |

## 13. Notifikasi

| Method | Endpoint | Role | Keterangan |
|---|---|---|---|
| GET | `/notifikasi` | All | List (unread first) |
| POST | `/notifikasi/{id}/read` | All | Tandai dibaca |
| POST | `/notifikasi/read-all` | All | |

## 14. Chat/Forum (opsional)

| Method | Endpoint | Role | Keterangan |
|---|---|---|---|
| GET/POST | `/mapel/{id}/forum` | Guru, Murid (scoped kelas) | Thread diskusi per mapel |
| POST | `/forum/{threadId}/reply` | Guru, Murid | |

---

**Konvensi umum**: semua response sukses `{ "data": ..., "meta": {...} }`; error `{ "message": ..., "errors": {...} }` (HTTP 422 untuk validasi, 403 untuk otorisasi, 404 not found). List endpoint mendukung `?page=&per_page=&search=&sort=`.
