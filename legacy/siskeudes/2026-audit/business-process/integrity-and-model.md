# Integritas, tipe data dan model kandidat WANUSADA — SISKEUDES 2026

Pendamping [peta bisnis](README.md), 30 Desember 2026. **Status P (usulan desain dan pengujian), bukan migration atau implementasi.** Data aktual belum diprofilkan. Sumber S adalah [CSV katalog 2026](../schema/README.md), F adalah [inventaris form](../../v21-static-analysis/sql-inventory.csv). Query 2018 hanya untuk migrasi historis, tidak dijadikan sumber aturan.

## 1. Audit struktur teramati

- 112 tabel (termasuk dtproperties sistem), 1 view; 1.016 kolom tabel dan 9 view. 96 PK, 3 UNIQUE constraint, 59 FK dengan 77 pasangan kolom. Semua FK tercatat enabled/trusted dan NO ACTION. Sebanyak 16 tabel tidak memiliki PK; sebagian memiliki unique index, sehingga bukan otomatis tanpa identitas. 92 trigger aktif pada 90 tabel; kode tidak diketahui; jangan berasumsi semua trigger hanya validasi integritas.
- Distribusi tipe seluruh 1.025 kolom berdasarkan columns.csv (termasuk view): 609 nvarchar, 137 varchar, 158 float, 6 real, 2 money, 2 decimal, 9 int, 1 tinyint, 44 bit, 23 datetime, 31 smalldatetime, 2 image, 1 ntext. Nilai isi, cardinality, distribusi NULL, panjang efektif, leading zero, range dan pola unik belum diukur.
- FK sering menautkan hanya identitas dokumen atau kode master. Beberapa PK komposit mengandung kode desa secara eksplisit, yang lain tidak. Nama kolom serupa bukan bukti relasi; join harus sesuai key aktual sekaligus memvalidasi scope tahun/desa (termasuk ketika nomor dokumen unik secara fisik).
- Perbedaan panjang kode teramati: Kd_Keg 18 pada Ta_Kegiatan, 20 pada Ta_SPJRinci/SPJBukti; Kd_Desa 8 pada Ta_SPJ, 12 pada Ta_SPJRinci/SPJBukti; Kd_Rincian 12 pada Ta_RAB, 13 pada Ta_AnggaranRinci. Jangan truncation/cast yang diam-diam menghilangkan data.
- Kode gabungan KURincianSD dan RincianSD berpotensi redundan tetapi format, delimiter, karakter dan hubungan derivasi belum dipastikan. Pertahankan nilai asli di staging.

## 2. Relasi teramati dan kandidat FK yang hilang

Relasi di bawah dihasilkan dari foreign_keys.csv dan divalidasi keberadaan nama kolom terhadap columns.csv. Kolom yang disebut sebagai kandidat belum merupakan FK sumber. Notasi 1:N menyatakan kemungkinan model bisnis, bukan cardinality yang telah diukur. Daftar ini terfokus pada transaksi; relasi lengkap katalog tetap di CSV.

| Kelompok | FK nyata S | Relasi kandidat/risiko yang perlu diuji P | Kebijakan penghapusan kandidat |
|---|---|---|---|
| Aktivitas | Ta_Kegiatan.Kd_Keg → Ta_RPJM_Kegiatan.Kd_Keg; ID_Keg → Ref_Kegiatan.ID_Keg; Kd_Desa → Ref_Desa | Ta_Kegiatan ke Ta_SubBidang menurut (Tahun,Kd_Sub) dan scope desa; Ta_RPJM_Kegiatan.Kd_Sub → Ta_RPJM_SubBidang.Kd_Sub; hierarki tujuan/misi/visi berdasarkan ID | Master dipakai: RESTRICT/nonaktifkan. Draft rencana tak terpakai: penghapusan unit atomik |
| RAB | Ta_RABRinci → Ta_RAB via (Tahun,Kd_Desa,Kd_Keg,Kd_Rincian,Kd_SubRinci) | Ta_RAB ke Ta_Kegiatan dengan (Tahun,Kd_Keg) + desa sebagai invariant; Ta_RABSub ke Ta_RAB adalah key sama, arah kardinalitas harus diuji; link ke sumber dana dari detail | CASCADE khusus detail draft milik induk eksklusif; jika sudah posting/SPP tolak delete |
| Posting | Ta_Anggaran dan Ta_AnggaranRinci → Ta_AnggaranLog via (KdPosting,Tahun,Kd_Desa) | Ta_TriwulanArsip ke log berdasarkan kombinasi yang sama; Ta_Anggaran.KURincianSD dan rincian perlu grain eksplisit; Ta_AnggaranRinci.No_Urut 3 digit teks vs RABRinci 2 digit teks | Posting resmi immutable; versi draft bisa dibatalkan |
| SPP | Ta_SPPRinci.No_SPP → Ta_SPP.No_SPP; Ta_SPPBukti → rincian via (No_SPP,Kd_Keg,Kd_Rincian,Kd_SubRinci,Sumberdana); Ta_SPPPot.No_Bukti → Ta_SPPBukti.No_Bukti | Tahun/desa harus cocok di semua level. Detail anggaran dan sumber terikat versi; potongan bisa memiliki nomor SPP/kegiatan berbeda dari bukti jika tidak divalidasi | Header draft beserta anak eksklusif boleh dihapus atomik setelah cek tidak ada pembayaran/rujukan; final/paid RESTRICT |
| Nominatif | Tidak ada FK DN dalam snapshot | Ta_DaftarNominatifRinci.IdDN → Ta_DaftarNominatif.Id; Ta_SPPBukti.IdDNR → Ta_DaftarNominatifRinci.Id; Ta_SPPRinci.No_DN → nomor DN (bukan PK, perlu resolusi scope). UUID berbentuk varchar(36) bukan bukti format UUID nyata | DN terpakai RESTRICT; rincian tidak terpakai dapat dihapus setelah pemeriksaan; bukti historis tidak berubah saat master perangkat berubah |
| Pencairan | Ta_Pencairan.No_SPP → Ta_SPP.No_SPP | PK (No_Cek,No_SPP); tahun/desa dan nominal sesuai SPP, alternatif beberapa pencairan perlu diuji. Jangan join seluruh rincian SPP per pencairan lalu agregasi | Bukti pembayaran tidak dihapus; pembatalan/koreksi sesuai kewenangan |
| SPJ | Ta_SPJRinci.No_SPJ → Ta_SPJ.No_SPJ; Ta_SPJBukti → Ta_SPJRinci via (No_SPJ,Kd_Keg,Kd_Rincian,Kd_SubRinci,Sumberdana); Ta_SPJPot.No_Bukti → Ta_SPJBukti.No_Bukti; Ta_SPJSisa.No_SPJ → Ta_SPJ.No_SPJ | Ta_SPJ.No_SPP dan Ta_SPJRinci.No_SPP ke SPP; tidak ada FK eksplisit tersebut. Cocokkan tahun/desa/sumber, jenis panjar dan alokasi pencairan; Ta_SPJSisa.No_SPP harus konsisten; rincian SPJPot tanpa PK | Panjar yang sudah dicairkan atau dipertanggungjawabkan tidak dihapus; koreksi berjejak |
| Pendapatan dan setoran | Ta_TBPRinci.No_Bukti → Ta_TBP.No_Bukti; Ta_STSRinci.No_Bukti → Ta_STS.No_Bukti | Ta_STSRinci.No_TBP → Ta_TBP.No_Bukti tidak dilindungi FK; uji penerimaan tunai/setoran gabungan/parsial dan scope; TBP dapat dipakai pengembalian (FormPengembalian), sehingga subtype harus ditentukan | Draft tanpa rujukan dapat dihapus; kas tercatat melalui pembalikan/koreksi |
| Pajak | Ta_PajakRinci.No_SSP → Ta_Pajak.No_SSP | No_Bukti dapat berkaitan SPPBukti atau SPJBukti; tidak aman memilih tabel hanya berdasarkan keberadaan nomor. Cocokkan potongan yang sesuai tipe sumber dan alokasi. XMLRinci ke Ta_XML via (Tahun,Kd_Desa,No_Dokumen) tidak punya FK | Setoran/bukti resmi immutable; ekspor XML turunan bisa dibuat ulang dengan versi |
| Output | Ta_KegiatanOutput punya FK desa dan tahun | Ta_KegiatanRealOutput → Ta_KegiatanOutput via (Tahun,Kd_Desa,Kd_Keg,Kd_Sumber,No_ID), kemudian Kd_Tahap pada realisasi; Ta_Tagging punya No_ID tanpa sumber, jangan join paket dengan key tidak lengkap | Draft paket dapat dihapus jika tanpa realisasi; jika ada laporan final, tolak |
| Jurnal | Ta_JurnalUmumRinci → Ta_JurnalUmum via (Tahun,NoBukti); Ta_JurnalBuktiRinci → Ta_JurnalBukti via (Tahun,No_Bukti) | Header jurnal memakai unique index pada key yang dirujuk (bukan PK); detail jurnal umum tanpa PK; gunakan ID baris sumber/ordinal yang stabil, bukan hash isi sebagai identitas tunggal | Jurnal posted dan audit tidak dihapus; reversal/supersede |
| Tutup kas | Tidak ada FK Ta_PenutupanKas dalam katalog | Id PK varchar(36), Tahun/Kd_Pemda/Kd_Desa/Bulan/Kunci. Kandidat uniqueness periode aktif dan riwayat perubahan, bukan asumsi sumber memiliki UNIQUE periode | Larang delete penutupan sah; pembukaan resmi dengan alasan/aktor |
| Saldo dan lanjutan | Ta_SaldoAwal.Kd_Desa → Ref_Desa | Ta_SaldoAkhir dan Awal PK (Tahun,Kd_Desa,Kd_Rincian); tidak ada kolom sumber dana eksplisit. Jangan mengarang pemetaan SILPA per sumber dari saldo akun saja. Ta_Lanj_RABRinci→Ta_Lanj_RAB memakai key 5 kolom kandidat; Ta_Lanj_Kegiatan key berbeda | Saldo sah, DPAL, snapshot tahun lalu dipertahankan |

Contoh invariants yang FK saja tidak memadai: revisi terbaru boleh tidak aktif; dokumen dengan nomor induk benar tetapi desa/tahun salah; RAB dan detail nominal berbeda; dua SPP bersamaan melewati pagu; transaksi dipindah dari bulan tertutup ke bulan lain; pencairan dan SPJ diakui dua kali. Trigger asal tidak diperlukan untuk merumuskan invariants independen, namun perilaku aktual harus dibuktikan via uji lokal.

## 3. Kebijakan integritas kandidat

| ID | Aturan yang harus dibuktikan | Tempat enforcement kandidat di WANUSADA |
|---|---|---|
| I01 | Semua entitas yang semestinya punya induk lengkap dan scope benar | FK ke PK/surrogate ID + composite unique/FK jika perlu memastikan scope; staging quarantine orphan, jangan hapus dari sumber |
| I02 | Setiap dokumen dan item punya ID bisnis stabil; kode/nomor resmi tetap utuh; duplikasi hanya jika benar-benar sah | UNIQUE natural key setelah profil, UUIDv7 aplikasi untuk entitas utama, idempotency key sumber/versi/ordinal |
| I03 | Pagu dan alokasi RAK konsisten menurut revisi/konfigurasi; komitmen dan realisasi tidak melampaui batas yang sah | Transaksi serializable atau row lock atas bucket budget, recheck saat commit; CHECK untuk nilai lokal, transaksi/constraint trigger yang diuji untuk agregat lintas baris |
| I04 | Header dan rincian setara sesuai aturan pembulatan, gross/net/potongan tidak tertukar | Derivasi query/view; cached sum hanya update atomik bersamaan detail, rebuild dan audit selisih |
| I05 | State, otorisasi dan lock periode valid untuk create/update/delete/post/reversal | Domain service Rust, proteksi DB untuk kondisi kritis, simpan aktor, waktu, approval; cek periode lama dan baru; race uji |
| I06 | Pencairan alokasi, SPJ dan sisa panjar konsisten | Relasi ke sumber pembayaran dan alokasi per detail, no double counting; tidak mengasumsikan satu pencairan per SPP |
| I07 | Potongan, pembayaran pajak, gross/net dan bukti bank dapat ditelusuri | Settlement allocation, unique bukti sesuai tipe, rekonsiliasi saldo kewajiban per periode |
| I08 | Mutasi internal tidak mengubah penerimaan/belanja agregat desa | Event paired transfer dengan rekening asal/tujuan dan amount sama; biaya eksternal sebagai event terpisah |
| I09 | Laporan resmi dapat dihasilkan as-of versi, pengesahan dan cutoff | Immutable snapshot, sumber dan versi aturan; laporan kandidat terpisah dari data resmi |
| I10 | Penghapusan induk tidak meninggalkan anak, tidak memusnahkan histori keuangan | RESTRICT default; CASCADE hanya komponen draft eksklusif yang sudah dipastikan, dilakukan transaksional; koreksi posted berupa reversal/versi |
| I11 | Akun user historis tidak hilang atau reuse ID | Nonaktifkan, audit append-only dan metadata actor sesuai AGENTS |
| I12 | Impor ulang tidak menggandakan record; update sumber tidak menimpa arsip sah | Staging fingerprint/manifest, mapping berversi, delta diff dan publish atomik lokal, rollback jika validasi gagal |
| I13 | Desa/tahun/sumber tidak bercampur pada agregasi | Foreign key scoped dan filter grain lengkap; dataset uji lintas desa/tahun; anti fan-out |
| I14 | Kode master/aturan valid pada waktu transaksi (bukan hanya saat impor) | Referensi berversi + effective dates; tidak reklasifikasi histori |

Jangan menerapkan cascade luas hanya karena pengguna ingin database compact. FK dapat mencegah orphan tetapi tidak menjamin konsistensi ekonomi. Rancangan tidak memodifikasi SQL Server sumber. Untuk audit data nanti, hitung orphan, duplicate, cross-scope dan total mismatch satu batch read-only di salinan lokal. Simpan hanya hasil hitungan sanitasi di GitHub.

## 4. Tipe data: pisahkan kode resmi dari ID internal

| Bentuk sumber 2026 | Contoh | Kandidat PostgreSQL WANUSADA | Prasyarat keputusan |
|---|---|---|---|
| Tahun teks 4 | Tahun, Kd_Tahun, TahunA/TahunN | SMALLINT untuk tahun kalender valid; kode tahun rencana jika bukan tahun kalender tetap text | Validasi range, whitespace, sentinel, jenis kode; raw source disimpan |
| Urutan kecil teks | No_Urut 2/3, No_ID 2/3, Kd_SubRinci 2 | SMALLINT atau INTEGER untuk urutan internal setelah terbukti makna numerik; tampilan format resmi terpisah | leading zero boleh signifikan; uji round-trip dan collision ('01' vs '1') |
| Kode kategori numerik semu | ID_Bank, KdBayar (real/int), Kd_Mutasi (real), Jns_Jabatan | Referensi kategori integer kecil jika finite domain terbukti; kode asal text; BOOL hanya domain biner sesungguhnya | Cari nilai pecahan, NULL, sentinel, leading zero; jangan membulatkan real menjadi integer otomatis |
| Kode hierarkis | Kd_Desa, Kd_Keg, Kd_Rincian, KURincianSD | Kode asli text dan reference key lokal integer/UUID sesuai jenis | Struktur bertingkat, regional/version scoped; perubahan panjang dan format antar patch |
| Nomor dokumen/grup identitas | No_SPP, No_Bukti, No_DN | TEXT (atau batas panjang sesuai kontrak), UUIDv7 ID entitas bisnis; unique key scope | Nomor memiliki separator, prefix, leading zero, jangan cast |
| Identitas resmi/penerima | NIK, nomor bank/pajak | Teks, bukan integer, tidak menjadi PK; akses terbatas | Ketepatan karakter dan privasi; tidak publikasi data individu |
| Id varchar(36) | DN/penutupan | UUID jika parsing berhasil dan unik; jika bukan UUID, buat surrogate dan simpan kode asal | Validasi setiap nilai di staging; tidak buang ID tidak valid |
| Float/real uang | Nilai, Anggaran, HrgSatuan, Jumlah, Debet/Kredit | NUMERIC tanpa typmod sesuai M0.4.1; Rust BigDecimal | Simpan representasi raw dan skala sumber; bandingkan angka resmi dan pembulatan per tahap. Dilarang silent cast/rounding |
| Kuantitas fisik | JmlSatuan, Volume, Durasi_Kerja | NUMERIC + unit; integer bila count benar-benar diskret | Toleransi/precision ditetapkan per unit; jangan samakan semua float |
| Bulan/masa pajak numerik | Bulan float/tinyint, Masa_Pajak float | SMALLINT dengan CHECK domain setelah verifikasi | Bulan 1–12, kode khusus masa pajak tidak disamakan dengan bulan tanpa bukti |
| Tanggal legacy | datetime/smalldatetime | DATE untuk tanggal bisnis jika waktu tidak bermakna; TIMESTAMPTZ untuk event/audit | smalldatetime memiliki resolusi menit; timezone historis belum terkonfirmasi; raw timestamp dipertahankan |
| bit dan status teks | Kunci, Posted, Status | BOOLEAN jika benar-benar biner, code reference atau state enum terkontrol bila multistate | NULL berbeda dengan false/0; preserve original |
| image/large text | Logo, link_bukti | Media Server untuk objek yang sah, metadata/ref di core; TEXT untuk URI/uraian | Tidak mengambil blob atau link sensitif untuk repo; validasi akses dan provenance |

Efisiensi: index integer referensi cenderung lebih compact daripada string panjang, tetapi jangan mengubah seluruh PK UUIDv7 atau memaksakan integer pada identitas resmi. Kunci referensi sederhana bisa integer; untuk entitas bisnis utama standar UUIDv7 tetap. Uji actual workload sebelum klaim penghematan. SQL Server CI_AS vs PostgreSQL text comparison (case, trailing spaces, Unicode) wajib rekonsiliasi; tidak lower/trim diam-diam.

## 5. Normalisasi/denormalisasi terkontrol

```mermaid
erDiagram
  FISCAL_YEAR ||--o{ BUDGET_REVISION : has
  PLAN_ACTIVITY ||--o{ ANNUAL_ACTIVITY : informs
  ANNUAL_ACTIVITY ||--o{ BUDGET_ITEM : contains
  BUDGET_REVISION ||--o{ BUDGET_ITEM : versions
  BUDGET_ITEM ||--o{ CASH_PLAN_MONTH : schedules
  BUDGET_ITEM ||--o{ REQUEST_LINE : allocates
  PAYMENT_REQUEST ||--o{ REQUEST_LINE : holds
  PAYMENT_REQUEST ||--o{ SETTLEMENT : settles
  SETTLEMENT ||--o{ ACCOUNTABILITY : relates
  ACCOUNTABILITY ||--o{ EXPENSE_EVIDENCE : documents
  PAYMENT_REQUEST ||--o{ EXPENSE_EVIDENCE : relates
  EXPENSE_EVIDENCE ||--o{ TAX_WITHHOLDING : has
  TAX_WITHHOLDING ||--o{ TAX_ALLOCATION : allocated
  CASH_EVENT ||--o{ ACCOUNT_ENTRY : produces
  FISCAL_YEAR ||--o{ CASH_PERIOD_CLOSE : closes
  FISCAL_YEAR ||--o{ REPORT_SNAPSHOT : archives
```

Diagram **konseptual P**, bukan DDL. Hubungan settlement/accountability/evidence dapat memerlukan tabel alokasi n:m; bukti bisa terkait jalur SPP definitif atau SPJ panjar (bukan keduanya wajib). Entitas detail pada diagram tidak menetapkan nullable/cardinality final. Master akun/sumber/rekening/aktor dan provenance dihilangkan dari diagram agar terbaca.

| Pola sumber | Normalisasi kandidat | Redundansi yang dipertahankan dan syarat |
|---|---|---|
| Ta_RPJM_Kegiatan.Tahun1…8, Pagu_Indikatif.Tahun1…6 | Satu baris rencana per periode/tahun/sumber; periode RPJM fleksibel | Matrix tahunan report/view agar cepat dibaca; bukan kolom hardcoded 8 tahun |
| Ta_Triwulan Jan…Des, Ta_TriwulanArsip | Cash plan per revision/item/month dengan UNIQUE scope | View pivot 12 bulan atau snapshot laporan; indeks atas budget_id/month; benchmark row vs wide source |
| Ta_KegiatanOutput RealisasiS0/S1/S2 dan RealOutput.Kd_Tahap | Satu record realisasi per paket/tahap/metric yang bermakna; cek tumpang tindih | Ringkasan paket/stage yang dapat dibangun ulang, jangan menjumlahkan kedua representasi |
| RAB Anggaran, AnggaranPAK dan AnggaranStlhPAK berulang | Detail revisi berversi dan total terhitung | Snapshot nilai resmi sumber dan total terbit, cached total jika manfaat terbukti |
| Identitas perangkat/penerima tersebar | Master person/party dan jabatan temporal; peran administratif terpisah | Nama/jabatan/rekening **snapshot pada dokumen resmi** jika diperlukan dan sesuai otorisasi; bukan data master mutable berulang |
| Kd_Rincian/KURincianSD/RincianSD dan sumber string | FK ke referensi rekening/sumber, kode versi asli disimpan, hubungan n:m bila relevan | Materialized path/summary hanya untuk query terbukti; verifikasi derivasi dan versi alias |
| Bukti, pajak, lampiran/settlement | Dokumen, event, alokasi dan lampiran dengan provenance eksplisit | Snapshot nomor dan status final, nominal official serta metadata audit |
| Laporan/kompilasi | Query agregasi detail atau projection | Balance/read model per TA/desa/akun/sumber/revisi/cutoff, rebuild deterministik; report snapshot immutable |

**Kontrak denormalisasi:** (1) definisikan pemilik sumber kebenaran; (2) definisikan grain dan aturan NULL/rounding; (3) simpan versi as-of; (4) update atomik dalam transaksi atau projection dengan lag terukur; (5) rebuild dan bandingkan dengan sumber; (6) tidak dipakai sebagai bukti resmi tanpa verifikasi. Hindari menambah summary tabel sebelum query profiler menunjukkan bottleneck. Deduplikasi dilarang bila record asli identik isinya tetapi multiplicity sah.

## 6. Kandidat indeks dan strategi adapter

- Fokus query scoped desa/tahun → status/tanggal, akun/sumber/kegiatan/revisi, serta FK induk anak; desain urutan indeks setelah melihat filter/join/order. UNIQUE tidak otomatis berarti perlu index duplikat. PostgreSQL tidak otomatis mengindeks semua kolom FK anak.
- Kandidat indeks: budget item (revision_id, activity_id, account_id, funding_source_id), transaksi (fiscal_year_id, business_date, status) disesuaikan dengan scope desa, cash plan (budget_item_id, month), evidence (request_line_id), tax allocation (withholding_id, settlement_id). Tidak menetapkan DDL atau urutan final tanpa cardinality/EXPLAIN.
- Rantai impor: koneksi baca berizin → extract snapshot scope yang disetujui → staging immutable per source/version/import_id (bukan seluruh DB kabupaten) → validasi tipe/key/scope/referensi → mapping ke proyeksi lokal → rekonsiliasi → publish atomik atau quarantine. Jangan menebak SQL dinamis/versi tidak dikenal. No credentials di logs/repo; sumber resmi tidak ditulis.
- Provenance: source system/schema fingerprint, TA/desa, source table dan source key (representasi lossless), waktu ekstraksi, mapping version, source record digest, raw nilai yang diperlukan, lineage laporan. Duplicate rows sah harus memakai ordinal/extraction identity dengan kontrak eksplisit, bukan hanya digest.
- Prioritas optimasi: correctness → compact type → query plan → denormalisasi selektif. Benchmark hanya sesudah workload dan skema kandidat tersedia, lakukan batch sesuai [rencana uji](validation-plan.md).
