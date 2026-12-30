# SISKEUDES 2026 — Audit interoperabilitas WANUSADA

Tanggal audit: 29–30 Desember 2026. Status: penelitian referensi M0.5, bukan aktivasi adapter, bukan migrasi, bukan pengganti laporan resmi. Tidak ada perubahan kode aplikasi, skema atau data SISKEUDES. Seluruh bukti 2026 berasal dari hasil SELECT metadata yang diberikan pemilik proyek; pembacaan data produksi, pembongkaran enkripsi, dan eksekusi procedure tidak dilakukan oleh auditor.

## Bukti dan provenance

- Ekspor metadata INFORMATION_SCHEMA / sys katalog yang diberikan pemilik: 112 tabel fisik, 1 view (QrSP_Jurnal), 1.025 definisi kolom termasuk view, 96 PK, 59 FK, 3 UNIQUE constraint. 247 entri katalog index global termasuk heap; pencocokan lanjutan menunjukkan 155 entri pada 112 tabel (139 indeks + 16 heap), dan 92 entri objek sistem di luar snapshot.
- Hasil SELECT objek, trigger/event, parameter, output kolom dan dependensi, diberikan 30 Desember. Daftar hasil berisi 97 objek: 92 SQL trigger, 3 SQL stored procedure, 1 SQL table-valued function, 1 view, seluruhnya IsEncrypted=1. Bukan inventaris semua tipe objek server.
- [Referensi Access 2018 R1.06](../2018-r1.06/README.md): 70 tabel dan 577 kolom; [SQL historis](../2018-r1.06/queries.reference.sql), [katalog query](../2018-r1.06/query_definitions.json). 70/70 nama tabel dan 564/577 pasangan tabel-kolom lama masih cocok pada 2026. Nama yang cocok tidak membuktikan tipe atau semantik yang sama; 13 kolom historis tidak cocok tepat.
- [Analisis statis executable V21](../v21-static-analysis/README.md): inventaris DFM/SQL tanpa mengeksekusi aplikasi. Versi executable tidak diasumsikan sama persis dengan basis data 2026.
- Pemeriksaan publik CACM pihak ketiga: [Go service](https://github.com/septiannugraha/go-cacm-service/blob/main/internal/database/queries.go), [Prisma schema](https://github.com/septiannugraha/cacm-desa-next/blob/main/prisma/schema.prisma). Bukan repository resmi Kemendagri/BPKP yang telah diverifikasi; lisensi dan rumus resmi tidak diasumsikan. Tidak menyalin kode pihak ketiga.
- Tidak menyertakan database asli, data transaksi/warga, nama wilayah operasional, kredensial, konfigurasi koneksi, token, definisi SQL terenkripsi, atau binary. Tanggal modifikasi objek disimpan sampai hari saja. CSV merepresentasikan metadata, bukan kode asli.

## 1. Trigger

[triggers.csv](triggers.csv) berisi satu baris per trigger, events dipisah titik koma. Hasil asal 272 baris event, 92 trigger pada 90 dari 112 tabel; seluruhnya AFTER dan aktif (IsDisabled=0). 90 trigger menangani INSERT/UPDATE/DELETE; 2 tambahan hanya UPDATE. Total event INSERT 90, DELETE 90, UPDATE 92. Kelompok: 24 Ref_, 5 Rek_Asset, 61 Ta_ cek, 2 Ta_ post. Tahun modifikasi: 2018=60, 2023=23, 2024=4, 2025=1, 2026=4. Modifikasi baru: Ta_Pajak dan Ta_PajakRinci serta Ta_Pencairan pada 29 Desember, Ta_SPP pada 30 Desember 2026. Tanggal ALTER tercatat bukan bukti jenis perubahan, penyebab, atau versi rilis.

Ta_SPPBukti dan Ta_SPJBukti masing-masing memiliki trigger cek tiga event plus trgPost_Upd yang khusus AFTER UPDATE. Urutan dua trigger, kondisi IF, efek perubahan, dan aturan rollback tidak diketahui. Nama trgCek/trgPost mengisyaratkan validasi/post-processing, bukan bukti algoritma. AFTER bukan bukti commit final; SQL Server menjalankan trigger dalam konteks transaksi statement pemicu.

22 tabel tidak memiliki trigger dalam hasil yang disampaikan, antara lain Ta_PenutupanKas, Ta_SaldoAkhir, Ta_DaftarNominatif/Rinci, Ta_Tagging, Ta_XML/Rinci, Ref_Query_CekDB/SIKD, Ref_MAP_Pajak, Ref_StatusSPP. Tidak adanya trigger bukan bukti tidak adanya aturan aplikasi atau constraint.

[trigger-research.md](trigger-research.md) mendokumentasikan algoritma audit independen kandidat dan metode verifikasi, bukan kode trigger SISKEUDES.

## 2. Mesin pelaporan: kontrak teramati

| Objek | Tipe | Parameter | Dependensi langsung tercatat |
|---|---|---:|---:|
| Fn_SPJurnal | SQL table-valued function | 0 | 19 |
| QrSP_Jurnal | View | tidak berlaku | 1 (dbo.Fn_SPJurnal) |
| RptNeraca | Procedure | 6 | 30 |
| RptRekapDesa | Procedure | 8 | 20 |
| SP_Situwassa | Procedure | 2 | 13 |

Semua terenkripsi. [parameters.csv](parameters.csv) menyimpan 16 parameter (input, is_output=0); panjang dalam byte. [dependencies.csv](dependencies.csv) menyimpan 83 baris; schema kosong berarti NULL pada metadata, bukan objek tanpa schema. Dependensi katalognya tidak menjamin semua SQL dinamis atau jalur runtime tercakup.

Fn_SPJurnal() tidak menerima parameter. QrSP_Jurnal tercatat merujuk langsung padanya. Kedua objek memiliki output identik, semua nullable:

| Ordinal | Kolom | Tipe |
|---:|---|---|
| 1 | Kd_Source | int |
| 2 | Tahun | varchar(4) |
| 3 | Kd_Desa | varchar(8) |
| 4 | Tgl_Bukti | datetime |
| 5 | No_Bukti | varchar(30) |
| 6 | Kd_Rincian | varchar(12) |
| 7 | D_K | varchar(2) |
| 8 | Debet | money (19,4) |
| 9 | Kredit | money (19,4) |

Set 19 nama tabel Fn_SPJurnal sama persis dengan 19 tabel yang dirujuk query historis 2018; 77 pasangan referensi alias-kolom historis yang terdeteksi masih ada. QrSP_Jurnal historis juga mengeluarkan sembilan nama kolom tersebut. Kesamaan tipe/nullable terbukti antara dua objek 2026, bukan antara semua versi; kesamaan nilai, aturan posting, percabangan dan presisi historis belum dibuktikan.

RptNeraca merujuk seluruh 19 tabel sumber jurnal dan 11 tambahan: Ref_Desa, Ref_Kecamatan, Ref_NeracaClose, Ref_Potongan, Ref_Rek1–4, Ta_Desa, Ta_Pemda, Ta_SaldoAwal. Tidak tercatat dependensi langsung ke view/function jurnal; mungkin menghitung sendiri (belum teruji). @Tahun, @Kd_Desa, @D1, @D2, @Jenis, @Footer adalah parameter aktual; arti nilai @Jenis, batas tanggal, dan efek @Footer belum dipastikan.

RptRekapDesa merujuk Ta_Anggaran, Ta_AnggaranLog, Ta_AnggaranRinci dan tabel transaksi/master. @APBDes varchar(5), @posting varchar(1) belum diketahui domain nilainya; tipe @posting cocok dengan KdPosting pada Ta_AnggaranLog tetapi bukan bukti relasi atau semantik. SP_Situwassa hanya memiliki @Tahun dan @Jenis; referensi Ta_Tagging dan Ta_RABRinci menarik untuk analitik, tetapi tujuan/hasil/output procedure belum dipastikan. Jangan mengeksekusi procedure berdasarkan dugaan nama atau parameter.

Metadata perubahan: Fn_SPJurnal, QrSP_Jurnal, RptNeraca, RptRekapDesa terakhir dimodifikasi 6 Agustus 2026; SP_Situwassa dibuat/dimodifikasi 21 Juni 2023.

## 3. Query referensi dan logika jurnal historis

Sumber asli yang telah diarsipkan: [queries.reference.sql](../2018-r1.06/queries.reference.sql), bagian QrSP_Jurnal: 37 SELECT, 36 UNION ALL, 14 Kd_Source. [journal-algorithm.md](journal-algorithm.md) memetakan cabang, tanggal/identitas, pasangan debit-kredit, dan potensi fan-out. Ini penjelasan query 2018 yang telah tersedia, bukan deklarasi algoritma 2026. Gunakan aturan independen yang divalidasi terhadap keluaran versi aktual; kode rekening historis bukan konstanta permanen.

Ref_Query_CekDB (Jenis nvarchar(50), Nama_Query nvarchar(100), Query nvarchar(MAX)) dan Ref_Query_SIKD (tambahan namadata nvarchar(50), kodedata nvarchar(10)) tercatat dibuat 4 Juni 2026; tidak memiliki PK/index selain heap. Pemilik melaporkan hasil pemeriksaan daftar kosong. DFM FormKirimSIKD merujuk Ref_Query_SIKD melalui QrQuery, QrRefQuery, QrCekData. Tidak ada query 2026 yang dapat disalin; hipotesis pengisian dinamis belum teruji.

## 4. Temuan CACM dan interoperabilitas

Seluruh 20 tabel sumber query CACM yang diperiksa tersedia; 12 dari 19 indikator memiliki kandidat sumber/perhitungan (6 finansial, 3 administrasi, 3 statistik), bukan implementasi atau threshold resmi.
- Ta_KegiatanOutput PK (Tahun,Kd_Desa,Kd_Keg,Kd_Sumber,No_ID): JOIN CACM tanpa tahun dan sumber dana berpotensi fan-out. Fixture sintetis Rp1 juta dengan 3 padanan menghasilkan Rp3 juta dibanding Rp1 juta join lengkap.
- Ta_JurnalUmum unique (Tahun,NoBukti): join hanya NoBukti tidak lengkap, bisa lintas tahun. Ta_Desa PK (Tahun,Kd_Desa): join desa tanpa tahun risiko serupa. Ta_Pemda PK Tahun: cross join dapat mengalikan hasil jika beberapa tahun.
- Ta_Pencairan PK (No_Cek,No_SPP), memungkinkan beberapa pencairan; jangan mengulang seluruh nominal rincian SPP per pencairan. Ta_SPP.No_SPP, Ta_SPJ.No_SPJ, Ta_TBP.No_Bukti, Ta_SPPBukti.No_Bukti, Ta_SPJBukti.No_Bukti adalah single-column PK pada schema yang diperiksa; bukan semua nomor dokumen berpotensi benturan di DB sama.
- MAX(KdPosting) bukan jaminan posting resmi terbaru; periksa tanggal, status/kunci, periode, versi. Ta_JurnalUmumRinci/Ta_SPJPot tidak memiliki PK/unique tercatat; jangan menyamakan record berbeda hanya karena isi sama.
- Pertahankan grain per tahun/desa/kegiatan/sumber dana/revisi; nominal float sumber harus direkonsiliasi sebelum konversi decimal, jangan membulatkan diam-diam atau mengubah NULL menjadi 0 tanpa aturan.
- Kandidat indikator: BOP, SILPA, pencairan, panjar, potong/setor pajak; Perdes APBDes, RKPDes, IDM; Benford, Z-score, IQR. SDM, geografi, pembinaan, pengawasan, manipulasi, CACM dan lainnya memerlukan data/aturan tambahan. Jangan menyimpulkan fraud hanya dari outlier; SILPA bukan sinonim saldo kas. Definisi, denominator, status transaksi, periode dan threshold resmi belum diverifikasi.

## 5. Query pemeriksaan dan next step

[audit_queries.sql](audit_queries.sql) mengarsipkan SELECT metadata yang telah dipakai; SQL Server 2008 R2-compatible secara sintaks, belum dieksekusi ulang oleh auditor. Tidak berisi EXEC procedure, ALTER, trigger DDL, atau pengubahan data. Jangan menjalankan scan Fn_SPJurnal() database kabupaten; function tanpa parameter dapat memproses seluruh data. Pada salinan lokal berizin, gunakan fixture sintetis, cocokkan multiset jurnal, uji tiap skenario, dan rekonsiliasi ke laporan resmi. Tidak cukup memeriksa selisih total debit-kredit saja.

M0.5 implementasi tetap ditunda. Tidak ada klaim bahwa SISKEUDES open source, tidak ada klaim hak atas kode asli; dokumen ini merupakan observasi metadata dan desain audit independen. Sumber katalog: [sys.triggers](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-triggers-transact-sql), [sys.parameters](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-parameters-transact-sql), [sys.sql_expression_dependencies](https://learn.microsoft.com/en-us/sql/relational-databases/system-catalog-views/sys-sql-expression-dependencies-transact-sql).

## 6. Snapshot schema terstruktur

[Folder schema/](schema/README.md) memuat definisi 112 tabel dan 9 kolom view, 96 PK, 59 FK (77 pasangan kolom dari sys.foreign_key_columns), 3 UNIQUE, 139 indeks nyata, 3 identity dan DDL referensi untuk DB lokal kosong. Validasi statis Python PASS; belum dijalankan pada SQL Server. View/function/trigger terenkripsi tidak direkonstruksi. Perbandingan 2018/2026 dan keterbatasan tersedia di folder tersebut.

## 7. Peta proses bisnis TA 2026

[Penelitian proses bisnis](business-process/README.md) mengaitkan 20 kelompok alur aktual, manual 2026, form dan schema, dengan [matriks integritas/tipe data](business-process/integrity-and-model.md) dan [rencana 30 skenario verifikasi batch](business-process/validation-plan.md). Query 2018 hanya referensi backward compatibility; bukan aturan bisnis TA 2026. Seluruh usulan model/validator belum diuji runtime.
