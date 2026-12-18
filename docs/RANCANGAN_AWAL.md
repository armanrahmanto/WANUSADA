# Rancangan awal WANUSADA v0.2

Tanggal: 18 Desember 2026  
Status: draf konseptual untuk diskusi; Rust serta kompatibilitas Windows dan Linux telah ditetapkan, rincian teknologi lain belum final.

## 1. Tujuan, lingkup dan prinsip

WANUSADA menjadi pusat operasional administrasi pemerintahan desa, bukan sekadar portal informasi. Satu data induk digunakan lintas modul; dokumen terbit memiliki snapshot data pada waktu penerbitan; perubahan penting terlacak. Sistem internal dan website publik dipisahkan agar layanan masyarakat tidak mengekspos data administratif. Desa Kebondalem merupakan calon tempat implementasi pertama, sedangkan konfigurasi identitas, wilayah, template dan aturan lokal diupayakan generik.

## 2. Topologi yang diusulkan

```mermaid
flowchart TB
  subgraph LAN["Lingkungan internal desa"]
    U["Perangkat desa / pejabat"] --> I["WANUSADA Internal"]
    I --> D[("Database internal")]
    I --> A["Pengelolaan dokumen dan audit"]
    I --> X["Integration layer / outbox"]
    T[("Salinan SISKEUDES")] --> I
  end
  subgraph Kabupaten["Sistem resmi kabupaten"]
    S[("SISKEUDES / Microsoft SQL Server")]
  end
  S -->|"Akses baca resmi via NetBird"| X
  X --> T
  subgraph Public["Lingkungan publik terpisah"]
    P["WANUSADA Portal"]
    Q[("Database publik")]
    P --> Q
    W["Masyarakat"] --> P
  end
  X -->|"Publikasi data yang disetujui"| P
  X <-->|"Antrean permohonan dan status yang diizinkan"| P
```

- **Internal:** usulan server lokal untuk aplikasi dan database, dapat diakses di LAN dan berfungsi ketika internet terputus. Akses jarak jauh, jika diperlukan, dirancang tersendiri.
- **Publik:** usulan layanan terpisah di server internet dengan database dan kredensial tersendiri; tanpa akses langsung ke jaringan atau database internal.
- **Integrasi:** adapter per sistem eksternal. Arus publikasi internal ke portal adalah push data yang diizinkan; permohonan dari portal ditarik oleh internal melalui koneksi terautentikasi. Mekanisme ini tidak mengharuskan portal menjangkau jaringan internal.
- **Sinkronisasi:** antrean persisten, percobaan ulang terkontrol, versi data, identitas unik, pencatatan hasil, validasi dan indikator waktu sinkronisasi terakhir. Rekonsiliasi ketika sambungan pulih. Status offline harus jelas.
- Backup terenkripsi dan uji pemulihan; strategi retensi, target pemulihan dan perangkat server belum ditentukan.

## 3. Modul fungsional

| Modul | Tujuan / cakupan awal rancangan |
|---|---|
| Core | Identitas desa, wilayah, pengguna, jabatan, hak akses, pengaturan, audit |
| Kependudukan | Penduduk, keluarga, mutasi, kelahiran, kematian, riwayat |
| Pelayanan | Permohonan, verifikasi, persetujuan, penerbitan dan status |
| Persuratan | Surat masuk/keluar, disposisi, penomoran, template dan penerbitan |
| Pertanahan | Buku C, persil, SPPT/NOP, sertifikat, hubungan penguasaan, mutasi, GIS |
| Keuangan | Data anggaran dan realisasi resmi SISKEUDES, analisis dan monitoring |
| Perencanaan | RPJMDes, RKPDes, usulan, RAB Builder |
| Pembangunan | Kegiatan, SK, pengadaan, kontrak, tenaga kerja, progres, dokumentasi, SPJ |
| Aset | Inventaris, tanah kas desa, pemanfaatan, pemeliharaan, riwayat |
| Kelembagaan | BPD, RT/RW, PKK, lembaga kemasyarakatan dan keanggotaan |
| Kepegawaian | Perangkat desa, riwayat jabatan, SK; absensi masih usulan |
| Kearsipan | File digital, metadata, versi, pencarian, akses dan retensi |
| CMS | Halaman, berita, pengumuman, menu, tema dan persetujuan publikasi |
| Pelaporan | Statistik, rekapitulasi, ekspor dan dashboard menurut jabatan |
| Integrasi | Adapter SISKEUDES dan publikasi; antarmuka ekspansi eksternal |

Daftar ini adalah inventaris kebutuhan, bukan perintah membangun semuanya sekaligus. Lingkup dan kriteria penerimaan setiap modul akan disepakati sebelum implementasi.

## 4. Hubungan data dan alur administrasi

### Data induk
Entitas penduduk, keluarga, wilayah, jabatan dan organisasi memiliki identitas internal stabil. Gunakan referensi antarmodul alih-alih duplikasi data. NIK dan identitas resmi bukan kunci primer semua entitas. Data yang diterbitkan dalam surat atau dokumen disimpan menurut versi/snapshot sehingga perubahan data induk tidak mengubah dokumen historis.

Contoh: penduduk dapat menjadi anggota keluarga, pemohon layanan, pemilik atau ahli waris tanah, penerima bantuan, pekerja kegiatan, anggota lembaga, pemilih atau pihak pada perjanjian. Setiap relasi membawa konteks, kewenangan akses dan periode berlakunya sendiri.

### Pertanahan
- Bidang tanah mempunyai identitas internal independen dari nomor SPPT/NOP, sertifikat atau Buku C.
- Satu halaman Buku C dapat berhubungan dengan lebih dari satu bidang. Satu sertifikat dapat berhubungan dengan banyak SPPT dan sebaliknya; jangan mengasumsikan hubungan satu-ke-satu.
- Catat peralihan hak, kepemilikan atau penguasaan, ahli waris, pemecahan/penggabungan bidang dan dokumen pembuktian.
- Luas menurut Buku C, SPPT, sertifikat dan hasil pengukuran merupakan informasi berbeda; jangan timpa satu sama lain tanpa riwayat.
- Data spasial (KML/GeoJSON) dan riwayat geometri terpisah dari identitas bidang. Informasi administrasi tidak dimaksudkan menggantikan registrasi hak tanah oleh instansi berwenang.

### Perencanaan, keuangan dan pembangunan

```mermaid
flowchart TD
  R["RPJMDes / RKPDes"] --> B["RAB dan rencana kegiatan"]
  B --> S["APBDes resmi pada SISKEUDES"]
  S --> K["Referensi anggaran pada WANUSADA"]
  K --> F["Pelaksanaan fisik / pengadaan / SPJ"]
  S --> P["Penatausahaan & realisasi SISKEUDES"]
  P --> Q["Sinkronisasi dan rekonsiliasi"]
  F --> Q
  Q --> L["Laporan dan transparansi yang disetujui"]
```

RAB Builder menjadi kandidat prioritas: harga bahan dan upah, AHSP, volume, referensi RAB terdahulu, simulasi anggaran, ekspor Excel/PDF, pencocokan anggaran. Standar harga, satuan, sumber referensi dan aturan setempat perlu diverifikasi saat analisis.

### Pelayanan dan dokumen
Permohonan dapat masuk dari kantor atau portal publik; validasi petugas, penyiapan dokumen, verifikasi/persetujuan pejabat sesuai kewenangan, penerbitan dan pengarsipan. Template dokumen dapat dikonfigurasi. Alur tanda tangan, penomoran dan penggunaan tanda tangan elektronik harus dibahas menurut prosedur resmi. Pengguna publik hanya memperoleh status/dokumen yang diizinkan.

## 5. Integrasi SISKEUDES

### Kondisi awal dan batas
SISKEUDES tetap sistem keuangan resmi. Kabupaten menggunakan NetBird sebagai jaringan privat dan terdapat lingkungan percobaan SQL Server untuk penelitian. Keberhasilan koneksi NetBird tidak berarti izin database otomatis tersedia. Detail skema, versi, pembatasan per desa, cara koneksi dan hak akses produksi belum diverifikasi.

### Usulan connector
- Tahap pertama hanya membaca data melalui akun dan akses yang disetujui administrator; tidak mengubah database kabupaten. Lingkup data dibatasi pada desa dan informasi yang menjadi kewenangannya.
- Mulai penelitian pada salinan percobaan yang sah: tabel, kolom, tipe, PK/FK, indeks, view, stored procedure, trigger, alur perubahan dan versi skema.
- Pemetaan APBDes, RAB, kode rekening, kegiatan, pendapatan, SPP, pencairan, realisasi, buku kas/bank, pajak, sumber dana dan SILPA bersifat kandidat sampai dibuktikan tersedia dengan akses yang sah.
- Simpan salinan terverifikasi lokal; incremental sync hanya jika tersedia kunci atau mekanisme perubahan yang dapat dipercaya. Jika tidak, gunakan snapshot terbatas yang divalidasi; tangani update/hapus, duplikasi dan konflik secara eksplisit.
- Rekonsiliasi jumlah serta periode, simpan waktu dan versi sumber, catat kegagalan; jika struktur berubah atau validasi gagal, pertahankan data valid terakhir, beri peringatan dan hentikan sinkronisasi yang berisiko.
- Uji terisolasi dengan data sintetis atau anonim, bukan server kabupaten, sampai ada izin dan kesiapan operasional.

### Ekspansi, tidak dalam pengembangan awal

SISKEUDES Link, CMS/GIBS Bank Jateng, payment gateway bank HIMBARA, virtual account, QRIS dan rekonsiliasi perbankan otomatis. Alur real-time transfer dana pada sistem resmi tetap berjalan di luar WANUSADA. Belum ada spesifikasi API, autentikasi atau kewenangan transaksi yang diverifikasi; jangan menebak protokol, membuat transaksi, mengotomatiskan transfer maupun menulis adapter bank pada tahap ini. Cukup jaga batas integration layer sehingga ekspansi dapat dirancang saat ada kebutuhan nyata dan akses resmi.

## 6. Antarmuka

Internal: konsep dashboard ERP dengan sidebar modul, daftar pekerjaan, ringkasan laporan dan kondisi sinkronisasi. Dashboard disesuaikan menurut jabatan dan kewenangan; angka contoh harus ditandai sebagai simulasi.

Portal publik: profil, potensi, berita, pengumuman, statistik agregat, informasi pembangunan dan transparansi anggaran yang telah disetujui, produk hukum yang boleh dipublikasikan, formulir layanan dan pelacakan yang terautentikasi. Pengelolaan konten dari internal melalui CMS, dengan status draft, review, terbit dan penarikan publikasi. Desain visual, fitur portal final dan layanan mandiri dibahas kemudian.

## 7. Keamanan dan batas publikasi

- Hak akses minimal berdasarkan peran dan kewenangan; verifikasi otorisasi pada server, bukan sekadar menyembunyikan menu.
- Isolasi database internal/publik; portal tidak memiliki kredensial atau jalur baca database internal.
- Daftar field publik yang diizinkan, review konten, agregasi statistik dan perlindungan terhadap identifikasi kembali pada kelompok kecil.
- Enkripsi kanal komunikasi, perlindungan kredensial, audit akses/perubahan penting, backup terenkripsi dan uji pemulihan.
- Data kependudukan, dokumen pribadi, detail transaksi dan database operasional dilarang masuk repository publik. Gunakan fixture sintetis tanpa identitas nyata. Jangan mencatat rahasia atau data mentah pribadi ke log.
- Persyaratan hukum, kebijakan akses dan retensi perlu ditelaah sebelum pilot; rancangan ini bukan klaim kepatuhan.

## 8. Arsitektur software dan teknologi

### Keputusan v0.2

- Rust menjadi bahasa utama backend dan komponen inti, baik aplikasi internal maupun portal publik dan adapter integrasi. Python/Django bukan lagi usulan backend.
- WANUSADA harus dapat dibangun, dipasang dan dijalankan secara native di Windows dan Linux. Docker tetap pilihan deployment, bukan prasyarat menggunakan aplikasi. Dukungan OS harus dibuktikan dengan tes, bukan diasumsikan karena menggunakan Rust.
- Antarmuka tetap berbasis web dan diakses melalui browser; aplikasi desktop native belum menjadi keputusan. Komponen web standar (HTML/CSS/JavaScript) digunakan sesuai kebutuhan, tidak harus ditulis seluruhnya dalam Rust.
- Pertahankan pemisahan aplikasi internal dan portal publik, isolasi data dan kemampuan operasional internal tanpa internet.

### Usulan stack (belum diputuskan)

| Bagian | Kandidat |
|---|---|
| Model | Modular monolith internal; portal independen |
| Backend Rust | Axum + Tokio; evaluasi pilihan framework sebelum menetapkan |
| UI internal | Server-rendered HTML (mis. Askama), HTMX + Bootstrap atau alternatif |
| Database | PostgreSQL, PostGIS untuk spasial; akses Rust melalui SQLx atau alternatif |
| Peta | Leaflet |
| SISKEUDES | Adapter SQL Server berbahasa Rust; evaluasi ODBC (odbc-api) atau driver TDS (mis. Tiberius) sesuai autentikasi, enkripsi dan OS |
| Dokumen | Evaluasi pustaka Rust untuk DOCX, PDF, XLSX dengan uji hasil; konverter eksternal lintas OS hanya bila diperlukan |
| API | HTTPS, kontrak terdefinisi; OpenAPI jika relevan |
| Deployment | Binary native Windows dan Linux; Docker opsional |
| Pengembangan | Cargo workspace, GitHub, GitHub Actions, test otomatis lintas OS |

### Portabilitas dan kriteria awal

- Satu basis kode untuk Windows dan Linux. Hindari ketergantungan OS di logika bisnis; isolasi adapter yang khusus OS jika diperlukan.
- Gunakan abstraksi path standar Rust, direktori dan konfigurasi yang dapat dipindahkan; jangan hardcode drive Windows atau path Linux.
- Layanan dapat berjalan sebagai proses biasa saat pengembangan, dengan opsi Windows Service atau systemd untuk produksi; detail packaging dan instalasi menyusul.
- CI harus menjalankan build dan tes pada runner Windows dan Linux. Uji startup/shutdown, migrasi database, penyimpanan dokumen, backup/restore, serta adapter eksternal pada kedua platform sesuai cakupan masing-masing.
- Ketergantungan eksternal (database, driver SQL Server, NetBird, font, converter dokumen) dan versi OS minimum perlu diinventarisasi dan diuji. Tidak boleh mensyaratkan WSL sebagai satu-satunya cara menjalankan aplikasi di Windows.
- Target arsitektur CPU dan versi minimum Windows/Linux belum ditentukan; dukungan operasional tidak boleh diklaim sampai hasil uji tercatat.

Struktur konseptual Cargo workspace: `apps/internal/`, `apps/public/`, `modules/` (batas fungsi), `integrations/`, `tests/`, `docs/`, `deployment/`. Pembagian crate harus mengikuti kebutuhan nyata; jangan membuat skeleton kosong sebelum desain kerja disetujui. Versi Rust, dependensi, database dan format skema belum ditetapkan.

## 9. Usulan urutan pengembangan

0. Finalisasi kebutuhan, batas modul dan arsitektur; penelitian SISKEUDES secara terisolasi dapat dilakukan setelah disetujui.
1. Fondasi sistem: identitas, autentikasi, hak akses, konfigurasi dan audit.
2. Data induk penduduk, wilayah dan keluarga.
3. Pelayanan, persuratan dan dokumen.
4. Connector SISKEUDES dan validasi data.
5. RAB Builder, keuangan, kegiatan dan pertanggungjawaban.
6. Pertanahan/GIS.
7. Aset, kelembagaan, kepegawaian, kearsipan.
8. CMS dan portal publik (kontrak batas publik perlu dirancang lebih awal).
9. Uji integrasi, keamanan, backup/pemulihan dan pilot.

Urutan merupakan usulan; prioritas dan definisi selesai ditetapkan bersama sebelum coding. Tidak ada target tanggal rilis pada draf ini.
