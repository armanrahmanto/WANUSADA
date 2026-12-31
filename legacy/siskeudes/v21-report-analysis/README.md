# SISKEUDES V21 — Referensi template pelaporan
30 Desember 2026 · Penelitian M0.5 WANUSADA, bukan adapter operasional.

Sumber: arsip `Report.rar` diberikan pemilik proyek, SHA-256
`f0de29e359cd6faa59559023b6a19f3b446097ef74e9d7263fb8fc1ba65260d8`.
Menurut pemilik versi sama dengan executable yang diteliti dalam
[analisis statis V21](../v21-static-analysis/README.md); versi rilis tepat belum
dikonfirmasi independen. Korelasi menggunakan [skema SQL Server 2026](../2026-audit/schema/README.md),
baseline main 75e23fd1ffbe754a4337d2833258ecfa56c6880e. Tidak ada eksekusi
executable, report, macro, RAP, query, koneksi database, atau perubahan produksi.

## Inventaris dan metode

Arsip RAR5 berhasil diekstrak lokal dengan libarchive: 150 file regular, 13.447.681
byte tidak terkompresi. Isinya 129 RTM (semuanya signature TPF0/TppReport), 9
XLSX, 7 RTF, 5 INI. RTF/INI tidak dianalisis isinya atau diterbitkan. RTM dibaca
sebagai binary DFM dengan pemindaian properti length-prefixed (short string,
long string, UTF-8/UTF-16, list) untuk DataField, DataPipelineName,
SQLText.Strings dan Source. Ini pemindaian selektif, bukan parser lengkap DFM/RAP.
Source disaring berdasarkan awalan procedure/function/begin; nama/field
dalam CSV dibatasi identifier ASCII; perbandingan tanpa membedakan kapitalisasi.
XLSX dibaca dengan openpyxl read-only, data_only=False, link eksternal tidak
dipertahankan; formula tidak dihitung. Tidak menyalin desain, teks dokumen,
kode event asli, sheet/cell asli, koneksi, token atau kredensial ke repo.

| Kelompok RTM | Jumlah |
|---|---:|
| Pelaporan | 51 |
| Penatausahaan | 35 |
| Anggaran | 30 |
| Parameter | 8 |
| Perencanaan | 5 |
| Total | 129 |

- 117 template memuat kandidat Source RAP; 1.634 properti (809 nama event
  berakhiran OnCalc, 643 OnGetText, 182 lainnya). Bukan jumlah fungsi unik
  atau bukti eksekusi; beberapa handler berulang antar template.
- 129 template merujuk pipeline dbReport; 51 merujuk Ta_Pemda; 1 merujuk
  ppDBPipeline2. Pipeline name tidak identik dengan tabel fisik.
- 286 nama DataField dan 217 nama referensi literal dbReport dalam Source
  sebelum normalisasi kapitalisasi/pembatasan identifier. Gabungan
  ter-normalisasi: 318 nama, 193 cocok secara nama dengan kolom skema 2026,
  125 tidak cocok (kandidat alias, field kalkulasi, parameter, atau legacy).
  Nama sama tidak membuktikan tabel sumber, tipe, grain, atau semantik.
- 51 properti SQLText.Strings teridentifikasi; semuanya SELECT Ta_Pemda
  dengan predikat literal selalu salah, kandidat placeholder desain.
  Tidak diketahui bagaimana atau apakah aplikasi menggantinya saat runtime.
  Sembilan kolom teramati: Tahun, Kd_Prov, Kd_Kab, Nama_Pemda, Nama_Provinsi,
  Ibukota, Nm_Bupati, Jbt_Bupati, Logo. Ini bukan query autentikasi atau
  bukti aktivasi.
- XLSX: 57 sel formula di 9 workbook, 3 sheet per workbook, formula ada di
  Sheet1 (8 workbook); MLastLogin tidak memiliki formula yang teramati.

## Artefak

- [rtm-inventory.csv](rtm-inventory.csv): satu baris per template; kategori
  membedakan nama yang sama lintas folder. Nama field dan pipeline, referensi
  literal event dbReport, pencocokan nama schema, hitungan SQL dan event.
  Referensi dalam komentar Source mungkin termasuk; tidak ada teks kode.
- [xlsx-inventory.csv](xlsx-inventory.csv): satu baris per workbook, dimensi
  Sheet1 berdasarkan metadata, jumlah formula dan nama fungsi Excel.
- [report-algorithms.md](report-algorithms.md): interpretasi algoritma
  terarah, kontrak field dan rencana validasi. Tidak mengklaim menjelaskan
  semua event atau logika resmi pada 2026.
- [test_reference.py](test_reference.py): pemeriksaan konsistensi metadata
  dan fixture independen aritmetika Decimal dari interpretasi terbatas.
  Tidak menggunakan data riil atau library eksternal.

Jalankan dari direktori ini:
```sh
python -m unittest -v test_reference.py
```

## Implikasi interoperabilitas

Kombinasi bukti query DFM executable, metadata SQL aktual, definisi query
historis 2018, dan field/event template memungkinkan audit kontrak
input/output per laporan. Khusus Ta_Pemda, 51 query template memperkuat
ketergantungan laporan pada identitas pemda; FormUtama juga mempunyai
referensi (lihat arsip executable). Ini tidak membuktikan urutan startup,
kebutuhan aktivasi, atau izin memindahkan akun dan token. Gunakan backup
native resmi berizin apabila membutuhkan aplikasi asli dan objek SQL
terenkripsi; DDL referensi + row copy tidak memulihkan objek tersebut.

Prioritas lokal: cocokkan hasil dataset dengan field RTM, amati query
runtime di database uji terisolasi menggunakan akun uji berizin, lalu
bandingkan keluaran per dokumen, rekening, tahun, desa, sumber dana dan
revisi dengan laporan pembanding. Uji event reset, grouping, nilai NULL,
urutan, akumulasi, pembulatan dan periode sebelum implementasi. M0.5
implementasi tetap ditunda; tidak mengubah stack Rust, M1, atau schema produksi.
