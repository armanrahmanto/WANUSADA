# SISKEUDES V21 — Analisis statis untuk interoperabilitas WANUSADA
29 Desember 2026 · Penelitian offline · Tidak ada eksekusi aplikasi, akses DB produksi, atau pembongkaran kontrol akses.

## 1. Identitas dan verifikasi
- Sumber: SimKeuDesaV21.exe, file yang diberikan pemilik proyek; ukuran 4.718.080 byte.
- SHA-256 asli: a6076e819d5aa8fd8478c12ecd243adb907099b228d546054ea4097ee43e1e42.
- PE32, Intel x86, Windows GUI, native; tidak ada CLR header. Section UPX0, UPX1, .rsrc.
- UPX header versi internal 13, metode 8 (NRV2E LE32). UPX CLI tidak tersedia; digunakan decoder aliran data statis berbatas panjang, bukan menjalankan stub atau executable.
- Payload terkompresi 4.680.236 byte; seluruh input habis dikonsumsi. Payload terdekompresi 15.863.325 byte; panjang dan kedua checksum Adler-32 (kompresi dan dekompresi) sesuai header UPX.
- SHA-256 payload terdekompresi: 4b0c05f780ed748e6dd6d905c3dfd38419f926c0027aa9c991cdc42ca3492df4.
- Ini merupakan ekstraksi payload untuk analisis, bukan rekonstruksi file PE lengkap siap eksekusi.
- Delphi VCL sangat kuat terverifikasi dari signature TPF0, streaming DFM, TApplication/TForm, komponen Delphi ADO dan resource. Marker `borland\\delphi7` mendukung dugaan Delphi 7; belum ditemukan bukti deterministik versi compiler sehingga tidak dinyatakan pasti.

## 2. DFM dan arsitektur data
Metode: pemindaian signature TPF0 dan parser nilai biner Delphi DFM dengan validasi struktur object/property, daftar, koleksi, dan panjang data. Tidak membangun UI atau memuat DLL. Properti koneksi/rahasia tidak dikeluarkan. Hanya inventaris metadata yang dipertahankan.
- 170 kandidat signature; 168 struktur DFM selesai diparse, 2 tidak lolos parser. DFM meliputi form, data module, dan resource library—bukan 168 layar bisnis.
- 13 akar dikecualikan dengan filter nama terkait autentikasi/konfigurasi; 155 akar tersisa sebelum penyaringan tambahan.
- Dari akar yang lolos dan komponen non-sensitif: 545 TADOQuery, 317 TDataSource, 194 TDBGrid, 44 TDBGridEh, 4 TADOCommand, 1 TADOTable, 41 TppReport, 41 TppDBPipeline, 17 TdaADOQueryDataView.
- Marker ADODB, SQLOLEDB, MSDASQL, Microsoft.Jet.OLEDB, Microsoft.ACE.OLEDB ditemukan. Bukti kuat aplikasi memakai Delphi ADO/OLE DB dan memiliki jalur SQL Server serta Access; belum membuktikan driver yang dipakai oleh setiap fungsi saat runtime.
- TppReport dan TppDBPipeline mendukung penggunaan ReportBuilder. DBGridEh mendukung penggunaan EhLib.

[dfm-component-counts.csv](dfm-component-counts.csv) memberikan hitungan komponen data/laporan yang masuk allowlist pada 108 akar yang juga terdapat dalam inventaris SQL publik; bukan salinan DFM atau daftar seluruh komponen.

## 3. Inventaris operasi SQL
372 properti DFM yang cocok dengan pengenal operasi SQL: 371 SELECT dan 1 EXEC; 114 akar DFM memiliki kandidat query. 91 nama objek terdeteksi, 89 di antaranya mengikuti pola Ta_/Ref_. Ini jumlah kandidat properti, bukan jumlah statement unik atau jumlah query yang dilakukan saat runtime. [sql-inventory.csv](sql-inventory.csv) memberikan subset aman (363 baris, 108 akar, 87 objek berbeda) yang berisi nama form, komponen, properti, verb, dan objek—tanpa teks SQL, nilai literal, konfigurasi atau data akun.
Pemindaian token tambahan dalam seluruh payload (bukan parsing SQL lengkap):
| Token | Kemunculan | Nama objek Ta_/Ref_ berbeda |
|---|---:|---:|
| FROM | 1562 | 98 |
| JOIN | 2274 | 68 |
| UPDATE | 39 | 16 |
| DELETE | 27 | 22 |
| INSERT | 20 | 9 |

Token dapat muncul berulang pada metadata, string, kode atau resource, termasuk kode yang belum tentu aktif. Penamaan objek tidak membuktikan tabel itu tersedia di DB kabupaten; verifikasi metadata SQL Server aktual.

## 4. Hubungan modul bisnis yang teramati
Tabel di bawah adalah kandidat hubungan berbasis properti DFM, bukan urutan prosedur, FK, atau aturan final.
| Form | Contoh objek SQL non-sensitif | Implikasi penelitian |
|---|---|---|
| FormRAB / FormRABKeg | Ta_Kegiatan, Ta_RAB, Ta_RABRinci, Ta_SubBidang, Ref_Sumber, Ref_Rek4, Ta_KegiatanOutput | Struktur kegiatan, detail RAB, sumber dana, referensi rekening, output |
| FormSPPKegiatan | Ta_SPP, Ta_SPPRinci, Ta_SPPBukti, Ta_SPPPot, Ta_RABRinci, Ta_DaftarNominatif, Ref_StatusSPP | Header/detail/bukti/potongan SPP; hubungan ke anggaran dan nominatif |
| FormPencairanSPP | Ta_Pencairan, Ta_SPP, Ta_Kegiatan, Ref_Bank_Desa | Kandidat hubungan pencairan dengan SPP dan rekening bank |
| FormSPJKegiatan | Ta_SPJ, Ta_SPJRinci, Ta_SPJBukti, Ta_SPJPot, Ta_SPPRinci, Ta_Pencairan | Pertanggungjawaban dan kaitannya dengan pencairan/SPP |
| FormPajak | Ta_Pajak, Ta_PajakRinci, Ta_SPJBukti, Ta_SPPBukti, Ref_MAP_Pajak, Ref_Potongan | Hubungan pajak dan bukti transaksi |
| FormJurnalUmum | Ta_JurnalUmum, Ta_JurnalUmumRinci, Ta_RABRinci, Ref_Rek4 | Jurnal header/detail, referensi akun dan anggaran |
| FormMutasiKas | Ta_Mutasi, Ref_Bank_Desa, Ta_Kegiatan | Mutasi kas dan referensi bank |
| FormSaldoAwal | Ta_SaldoAwal, Ref_Rek4 | Saldo awal dan referensi rekening |
| FormLapAnggaran | Ta_Bidang, Ta_Kegiatan, Ta_Desa, Ref_Rek2, Ref_Rek4 | Kandidat sumber laporan anggaran |

Contoh temuan token SQL perubahan non-autentikasi: UPDATE terhadap Ta_RAB, Ta_RABRinci, Ta_SPJ, Ta_Pencairan dan Ta_KegiatanOutput; INSERT terhadap Ta_Anggaran dan Ta_AnggaranRinci. Ini petunjuk fungsi aplikasi, bukan arahan mengeksekusi query tersebut atau bukti perubahan yang benar-benar terjadi.

## 5. Rencana validasi WANUSADA
1. Jadikan SQL Server kabupaten 2008 R2 SP2 (compatibility 100, collation database SQL_Latin1_General_CP1_CI_AS) sebagai acuan yang sebelumnya diperiksa pengguna. Akses produksi hanya metadata read-only berizin; jangan mengambil data akun/keuangan nonpublik tanpa izin.
2. Rekonstruksi skema pada SQL Server lokal dengan data sintetis: nama/tipe kolom, PK/FK/index, view, prosedur, fungsi, trigger. Bedakan struktur SQL Server dari prefix dbo_ hasil konversi Access. Jangan samakan nama antarversi tanpa bukti.
3. Pada instance lokal, lakukan satu aktivitas bisnis sintetis per skenario (RAB, SPP, pencairan, SPJ, pajak, jurnal). Rekam query melalui mekanisme auditing/Extended Events pada DB lokal, dengan snapshot sebelum/sesudah. Jangan merekam rahasia atau mengakses jaringan produksi dari aplikasi uji.
4. Dari bukti itu, buat kontrak pemetaan berversi ke PostgreSQL WANUSADA. Pertahankan tahun, identitas sumber, versi skema, revisi anggaran, provenance, audit dan konsistensi nilai. Tidak boleh menulis ke database produksi.
5. Validasi aturan pembulatan, pengukuran output, nominal kas, rekonsiliasi nominal, master/detail dan transaksi atomik dengan fixture sintetis. Jangan menebak aturan berdasarkan nama form atau tabel saja.

## 6. Keterbatasan dan status
- Belum merekonstruksi PE lengkap, belum menjalankan executable, tidak menguji perilaku runtime atau mengakses database. Tidak ada bukti urutan transaksi, implementasi kalkulasi, foreign key, atau cara validasi tertentu hanya dari string/DFM.
- Versi compiler tepat masih indikatif. Inventaris DFM tidak mencakup seluruh objek yang dibuat saat runtime; parser gagal pada 2 kandidat signature.
- SQL dinamis, fragment statement, dan aksi ADO berbasis dataset dapat tidak terwakili; regex juga bisa salah klasifikasi. CSV adalah indeks penelitian, bukan SQL siap eksekusi.
- Tidak mempublikasikan executable, payload dekompresi atau DFM mentah. Tidak mengekstrak kredensial atau menganalisis mekanisme kontrol akses. Hanya laporan metadata dan inventaris yang telah disaring dipublikasikan sebagai referensi penelitian; tidak ada perubahan kode runtime atau migrasi WANUSADA.

## 7. Pemeriksaan terarah objek SQL Server (29 Desember 2026)

Offset di bawah adalah offset byte pada payload hasil dekompresi, bukan alamat virtual PE. Pencarian case-insensitive atas nama ASCII, bukan jumlah pemanggilan runtime.

| Objek | Kemunculan nama | Bukti terverifikasi |
|---|---:|---|
| RptNeraca | 4 | Pemeriksaan keberadaan procedure (0x5A388C); fragmen EXEC (0x5AEA04); path resource Report/Pelaporan/RptNeraca_Desa.rtm (0x5AEA60); catatan V17 mengenai SQL Server 2000–2017 (0x8A3115) |
| RptRekapDesa | 4 | Pemeriksaan keberadaan procedure (0x674360); pesan kebutuhan SP untuk fitur SpeedUp (0x6743F1); fragmen EXEC (0x67EC5C); catatan V16 tentang laporan kompilasi (0x8A3055) |
| SP_Situwassa | 2 | Fragmen EXEC pada 0x736594 dan 0x8E6695; tidak menyimpulkan kontrak parameter dari literal |
| QrSP_Jurnal | 23 | Nama pada payload; komponen DFM FormLapPembukuan/QrSPJurnal mempunyai properti SELECT dengan 17 objek Ta_/Ref_ |
| Fn_SPJurnal | 0 | Tidak ditemukan sebagai nama ASCII/UTF-16LE langsung; tidak membuktikan fungsi tidak dipakai secara tidak langsung |

Dalam rentang 0x5AE800–0x5AEA04 terdapat fragmen SQL penyusunan neraca meliputi filter akun, tahun/desa, agregasi, dan pengurutan hierarki akun. Hipotesis: jalur query langsung dan jalur procedure dapat hidup berdampingan; percabangan, parameter lengkap, akurasi hasil, dan kondisi pemilihan belum dibuktikan. Untuk RptRekapDesa, pesan SpeedUp mendukung kemungkinan optimasi berbasis SP; bukan bukti perilaku saat runtime.

### Korelasi lintas versi

- [Database Access 2018 R1.06](../2018-r1.06/README.md) memiliki definisi QrSP_Jurnal (37 SELECT, 36 UNION ALL, 19 objek Ta_/Ref_). Semua 17 objek yang terdeteksi pada DFM QrSPJurnal V21 terdapat dalam definisi historis itu; dua tambahan pada 2018 ialah Ta_SPP dan Ta_SPJ. Ini kemiripan referensi tabel, bukan pembuktian kesetaraan hasil.
- Inventaris metadata SQL Server 2026 yang diberikan pemilik proyek mengidentifikasi RptNeraca, RptRekapDesa dan SP_Situwassa sebagai procedure terenkripsi, Fn_SPJurnal sebagai fungsi tabel terenkripsi, dan QrSP_Jurnal sebagai view terenkripsi. Definisi objek tersebut tidak diperoleh dan enkripsi tidak dibongkar.
- Prioritas interoperabilitas: uji jurnal, neraca, rekap desa, dan ekspor pengawasan dengan data sintetis serta laporan resmi pembanding; jangan menebak kontrak procedure atau menyamakan versi executable ini dengan rilis 2026.
