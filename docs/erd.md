# ERD — LMS Kesetaraan (Paket A/B/C)

Skema ini adalah versi lengkap dari struktur database pada spesifikasi, dinormalisasi ke 3NF dan ditambah kolom operasional (timestamps, soft delete, foreign key) yang dibutuhkan agar siap diimplementasikan sebagai migration Laravel.

## Diagram (Mermaid ERD)

```mermaid
erDiagram
    USERS ||--o| GURU_PROFILE : "punya (jika role=guru)"
    USERS ||--o| MURID_PROFILE : "punya (jika role=murid)"
    USERS ||--o{ PENGUMUMAN : "dibuat oleh (admin)"
    USERS ||--o{ NOTIFIKASI : menerima
    USERS ||--o{ PENDAFTARAN : "diverifikasi oleh (admin, nullable)"

    MAPEL ||--o| GURU_PROFILE : "diampu oleh"
    MAPEL ||--o{ MATERI : memiliki
    MAPEL ||--o{ TUGAS : memiliki
    MAPEL ||--o{ KUIS : memiliki
    MAPEL ||--o{ ABSENSI : untuk
    MAPEL ||--o{ PERTEMUAN_ONLINE : dijadwalkan
    MAPEL ||--o{ NILAI_AKHIR : dihitung
    MAPEL }o--|| KELAS : "diajarkan di (via jadwal, m-to-n disederhanakan)"

    KELAS ||--o{ MURID_PROFILE : menampung
    KELAS ||--o| USERS : "wali kelas (guru)"

    MURID_PROFILE ||--o{ SUBMISSION_TUGAS : mengumpulkan
    MURID_PROFILE ||--o{ JAWABAN_KUIS : mengerjakan
    MURID_PROFILE ||--o{ ABSENSI : dicatat
    MURID_PROFILE ||--o{ NILAI_AKHIR : memiliki

    TUGAS ||--o{ SUBMISSION_TUGAS : menerima
    KUIS ||--o{ SOAL_KUIS : berisi
    KUIS ||--o{ JAWABAN_KUIS : direkam
    SOAL_KUIS ||--o{ JAWABAN_KUIS : dijawab

    PENGUMUMAN ||--o{ NOTIFIKASI : memicu
    PERTEMUAN_ONLINE ||--o{ NOTIFIKASI : memicu

    USERS {
        bigint id PK
        string nama
        string email UK
        string password
        enum role "admin|guru|murid"
        string nis UK "nullable, khusus murid"
        string nip UK "nullable, khusus guru"
        enum status "aktif|nonaktif|lulus|bermasalah"
        string avatar_url
        timestamp deleted_at "soft delete"
        timestamps created_at_updated_at
    }
    GURU_PROFILE {
        bigint user_id PK_FK
        bigint mapel_id FK "1 guru = 1 mapel"
        string no_hp
    }
    MURID_PROFILE {
        bigint user_id PK_FK
        enum paket "A|B|C"
        bigint kelas_id FK
        date tgl_lahir
        text alamat
        enum status_kelulusan "pending|lulus|tidak_lulus"
    }
    MAPEL {
        bigint id PK
        string nama_mapel
        string kode UK
        enum paket "A|B|C"
    }
    KELAS {
        bigint id PK
        string nama_kelas
        enum paket "A|B|C"
        string tingkat
        bigint wali_kelas_id FK "users.id, role=guru, nullable"
    }
    MATERI {
        bigint id PK
        bigint mapel_id FK
        bigint guru_id FK
        string judul
        enum tipe "pdf|video|link|teks"
        string file_url
        text deskripsi
        timestamps created_at_updated_at
    }
    TUGAS {
        bigint id PK
        bigint mapel_id FK
        bigint guru_id FK
        bigint kelas_id FK
        string judul
        text instruksi
        string lampiran_url
        datetime deadline
        timestamps created_at_updated_at
    }
    SUBMISSION_TUGAS {
        bigint id PK
        bigint tugas_id FK
        bigint murid_id FK
        string file_url
        text jawaban
        decimal nilai "nullable"
        text feedback
        datetime submitted_at
        enum status "belum|terlambat|dinilai"
    }
    KUIS {
        bigint id PK
        bigint mapel_id FK
        bigint guru_id FK
        string judul
        int durasi_menit
        int total_soal
        boolean random_soal
        timestamps created_at_updated_at
    }
    SOAL_KUIS {
        bigint id PK
        bigint kuis_id FK
        text pertanyaan
        enum tipe "pilihan_ganda|benar_salah|isian_singkat|esai"
        json opsi "nullable, untuk PG"
        string jawaban_benar "nullable, untuk auto-grade"
        int poin
    }
    JAWABAN_KUIS {
        bigint id PK
        bigint kuis_id FK
        bigint murid_id FK
        bigint soal_id FK
        text jawaban
        decimal skor "nullable, esai dinilai manual"
        boolean auto_graded
    }
    ABSENSI {
        bigint id PK
        bigint mapel_id FK
        bigint murid_id FK
        date tanggal
        enum status "hadir|izin|sakit|alpa"
        text keterangan
    }
    PENDAFTARAN {
        bigint id PK
        string nama
        string email
        string no_hp
        enum paket "A|B|C"
        date tgl_lahir
        text alamat
        string dokumen_url
        enum status "pending|approved|rejected"
        string nis_generated "nullable"
        bigint diverifikasi_oleh FK "users.id, nullable"
        timestamps created_at_updated_at
    }
    PERTEMUAN_ONLINE {
        bigint id PK
        bigint mapel_id FK
        bigint guru_id FK
        string judul
        string link_meeting
        enum platform "zoom|google_meet|lainnya"
        date tanggal
        time jam_mulai
        time jam_selesai
        text agenda
        enum status "terjadwal|terlaksana|batal"
        timestamps created_at_updated_at
    }
    PENGUMUMAN {
        bigint id PK
        bigint admin_id FK
        string judul
        text konten
        string gambar_url
        enum target "semua|paket|kelas"
        bigint target_id "nullable, id paket/kelas"
        date tanggal_mulai
        date tanggal_berakhir
        boolean pinned
        enum status_publish "draft|published|expired"
        timestamps created_at_updated_at
    }
    NILAI_AKHIR {
        bigint id PK
        bigint murid_id FK
        bigint mapel_id FK
        decimal nilai_tugas
        decimal nilai_kuis
        decimal nilai_absensi
        decimal nilai_ujian
        decimal nilai_akhir "hasil kalkulasi bobot"
        enum status_kelulusan "lulus|tidak_lulus|pending"
        text catatan_guru
        boolean verified_by_admin
        bigint verified_by FK "users.id, nullable"
        timestamps created_at_updated_at
    }
    NOTIFIKASI {
        bigint id PK
        bigint user_id FK
        enum tipe "tugas|kuis|pertemuan|pengumuman|nilai|sistem"
        string judul
        text pesan
        string link
        boolean is_read
        timestamp created_at
    }
    BOBOT_NILAI_CONFIG {
        bigint id PK
        bigint mapel_id FK "nullable = default global"
        decimal bobot_tugas "default 30"
        decimal bobot_kuis "default 30"
        decimal bobot_absensi "default 10"
        decimal bobot_ujian "default 30"
        decimal passing_grade "default 75"
    }
    AUDIT_LOG {
        bigint id PK
        bigint user_id FK
        string aksi
        string model
        bigint model_id
        json data_before
        json data_after
        timestamp created_at
    }
```

## Catatan Desain Skema

1. **`users` sebagai tabel induk tunggal** untuk admin/guru/murid (single-table inheritance by `role`), dengan `guru_profile` dan `murid_profile` sebagai extension 1-to-1. Ini menyederhanakan auth (satu tabel untuk login) sambil tetap memisahkan atribut spesifik role.
2. **`guru_profile.mapel_id` bersifat unik per guru** (1 guru = 1 mapel) — divalidasi di level aplikasi (unique constraint tidak cukup karena satu mapel bisa diampu banyak guru di kelas berbeda pada skala lebih besar; untuk skala sekolah kesetaraan ini di-enforce sebagai 1:1 sesuai aturan bisnis #1).
3. **`kelas` menyimpan `wali_kelas_id`** agar satu kelas punya satu wali (guru), terpisah dari relasi guru↔mapel↔tugas/materi (guru mengajar mapel ke banyak kelas Paket A/B/C sekaligus, tapi tetap hanya 1 mapel).
4. **`bobot_nilai_config`** ditambahkan (tidak eksplisit ada di draft awal tapi diperlukan) agar admin bisa mengatur bobot nilai akhir per mapel atau default global — mendukung aturan bisnis "bobot bisa dikonfigurasi admin".
5. **`audit_log`** ditambahkan untuk memenuhi aturan bisnis #15 ("semua aktivitas penting dicatat"), menyimpan snapshot before/after dalam JSON agar bisa diaudit tanpa perlu versioning tabel lain.
6. **Soft delete** hanya pada `users` (sesuai aturan bisnis #6); tabel transaksional (tugas, nilai, absensi) tidak perlu soft delete karena histori tetap valid selama `users` idnya masih ada (soft-deleted).
7. **Index & constraint penting**: `users.email` unique, `users.nis` unique (nullable), `users.nip` unique (nullable), composite index `(mapel_id, murid_id)` pada `nilai_akhir` dan `absensi` untuk query rekap cepat.
