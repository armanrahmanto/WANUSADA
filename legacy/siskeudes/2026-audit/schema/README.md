# Snapshot schema referensi SISKEUDES 2026

Tanggal penelitian 30 Desember 2026. Dokumen metadata-only pada M0.5 WANUSADA (implementasi keuangan tetap ditunda). Sumber adalah tiga ekspor struktur yang diserahkan pemilik: access-schema.json (INFORMATION_SCHEMA), sys-schema.json (sys catalog; termasuk sys_columns, sys_identity_columns, sys_foreign_keys, sys_foreign_key_columns), table-inventory.json (inventaris hasil konversi Access). Prefix dbo_ hasil konversi tidak dipakai sebagai nama native. Tidak ada data tabel, database backup asli, value identity terakhir, data/kode wilayah, password/token, konfigurasi koneksi, raw export atau kode terenkripsi dipublikasikan. Hanya definisi dan metadata struktur, tanggal sampai hari. Snapshot bukan schema rilis resmi yang diverifikasi terhadap distribusi pengembang.

## Inventaris
| Artefak | Isi |
|---|---|
| [tables.csv](tables.csv) | 112 tabel fisik (termasuk dtproperties, is_ms_shipped=1) dan 1 view |
| [columns.csv](columns.csv) | 1016 kolom tabel + 9 kolom view; tipe, panjang karakter/byte, precision/scale, default, nullable, collation dan flag sys_columns jika tersedia |
| [primary_keys.csv](primary_keys.csv) | 96 PK / 206 baris kolom berurutan |
| [unique_constraints.csv](unique_constraints.csv) | 3 UNIQUE / 14 baris kolom berurutan |
| [foreign_keys.csv](foreign_keys.csv) | 59 FK / 77 pasangan kolom exact, reference index termasuk 6 yang bukan UNIQUE constraint, aturan update/delete dan status |
| [indexes.csv](indexes.csv) | 155 entri pada 112 tabel: 16 heap + 139 index (96 PK, 3 UNIQUE constraint, 40 lain termasuk 6 unique) |
| [index_columns.csv](index_columns.csv) | 297 relasi index-column termasuk 21 INCLUDE, arah ASC/DESC dan urutan asli |
| [schema.reference.sql](schema.reference.sql) | DDL rekonstruksi 112 tabel kosong, 96 PK, 3 UNIQUE, 40 indeks tambahan, 59 FK; bukan migration WANUSADA |
| [schema-diff-2018-2026.md](schema-diff-2018-2026.md) | Perbandingan nama schema 2018/2026 |
| [validate_reference.py](validate_reference.py) | Pemeriksaan statis CSV/DDL standar library Python; tidak mengakses database |

Catatan: katalog indeks mentah berisi 247 entri, 92 untuk objek sistem di luar 112 tabel; hanya 155 yang dipetakan ke objek snapshot. Heap bukan indeks nyata. 3 kolom IDENTITY terverifikasi pada Ta_Pesan.Id, Ta_Pesan_Desa.Id dan dtproperties.id, seed/increment 1/1 (tanpa nilai terakhir). Semua 59 FK enabled, trusted, NO ACTION update/delete, tidak NOT FOR REPLICATION. 18 default teramati hanya literal 0/1 dan getdate(). Tidak ada computed, sparse, ROWGUIDCOL atau FILESTREAM pada 1016 kolom tabel dalam sys_columns.

## Metode dan hasil verifikasi
- 112 tabel sys_tables cocok dengan 112 BASE TABLE. 1016 kolom sys_columns yang terkait tabel tersebut cocok persis nama/ordinal/nullability dengan INFORMATION_SCHEMA, termasuk panjang byte karakter kecuali tipe legacy LOB yang representasinya sendiri berbeda; 9 view columns berasal dari INFORMATION_SCHEMA dan hasil metadata pelaporan. Kolom flag sys khusus tabel kosong untuk view, bukan false.
- 99 daftar kolom PK/UNIQUE cocok menurut dua katalog (INFORMATION_SCHEMA vs sys_index_columns). Seluruh 59 daftar kolom anak FK cocok; pasangan kolom tujuan menggunakan sys_foreign_key_columns (bukan ditebak dari urutan nama constraint).
- DDL: CREATE TABLE dengan tipe SQL Server (termasuk nvarchar/varchar(max), decimal, float(53), money, ntext/image legacy), NULL/NOT NULL, explicit collation, identity seed/increment, default. Tambahkan key/index dan terakhir FK. INCLUDE dan arah index dipertahankan. Tidak ada filter index pada tabel snapshot. CHECK constraint tidak tercantum dalam TABLE_CONSTRAINTS; sys.check_constraints tidak tersedia, sehingga tidak mengklaim ketiadaan CHECK.
- Pengujian statis, bukan validasi eksekusi SQL Server. Jalankan `python validate_reference.py` di folder ini untuk mengulangi pemeriksaan relasi referensi, jumlah dan coverage statement DDL. Jangan memakai output untuk migrasi production.
- Nama constraint default asli, ANSI_PADDING per kolom (flag ada di CSV), filegroup/storage/database options, physical index tuning, extended properties, izin/role, user, trigger/procedure/function, view dan kolom/enkripsi bisnis tidak direkonstruksi. dtproperties dibuat sebagai tabel biasa pada referensi, flag sistem tidak direplikasi. Default collation DB tidak ditetapkan; collation sumber pada kolom karakter dicantumkan. Tidak ada seed master resmi.
- DDL sengaja tidak membuat QrSP_Jurnal atau Fn_SPJurnal palsu. Keluaran view/function dan 19 tabel dependensi sudah didokumentasikan di [audit 2026](../README.md); definisi asli terenkripsi tidak diperoleh.

## Cara penggunaan nanti
Untuk pengujian **lokal terisolasi**: pemilik membuat database baru kosong dengan nama SISKEUDES_REFERENCE_2026 di SQL Server uji, lalu memilih database itu sebelum menjalankan file. Guard nama dan tabel/view kosong + transaksi TRY/CATCH mengurangi risiko salah target; bukan pengganti isolasi lingkungan. Jangan menjalankan pada server kabupaten atau DB SISKEUDES yang sudah ada. Skrip belum dijalankan pada SQL Server 2008 R2 maupun 2022, sehingga tidak dianggap restorasi yang telah tervalidasi. Setelah uji DDL, compare katalog output terhadap CSV dan isi fixture sintetis secara terpisah. Dilarang menulis data produksi, menguji akun asli, menggunakan schema placeholder untuk mengirim transaksi, atau menyamakan aplikasi referensi dengan SISKEUDES resmi.

Folder ini hanya referensi pengembangan. Implementasi adapter dan mesin akuntansi menunggu validasi lokal serta otorisasi lingkup M0.5 berikutnya.
