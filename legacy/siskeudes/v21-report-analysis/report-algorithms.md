# Algoritma pelaporan — observasi terbatas V21

Ini penjelasan makna hitungan yang ditemukan di Source RAP dari template
yang disediakan pemilik; bukan salinan kode asli, bukan definisi trigger,
stored procedure atau implementasi lengkap. Fixture menggunakan Decimal
agar ekspektasi sintetis deterministik; tipe aktual sumber dapat float dan
perilaku Variant/NULL/pembulatan Delphi belum diuji.

## 1. Penatausahaan

| Template / event | Observasi aritmetika |
|---|---|
| Penatausahaan/RptBKU_Desa.rtm / MSaldoRunOnCalc, MJmlKeluarOnCalc | Tambahkan Debet − Kredit ke akumulator; makna label MJmlKeluar tidak disimpulkan hanya dari nama |
| RptBKU_Desa / MSaldoBukuOnCalc | Selisih nilai dua komponen kalkulasi (DBCalc3 − DBCalc4), bukan bukti perhitungan saldo awal |
| RptBKU_Desa / TunaiOnCalc, BankOnCalc, TotalOnCalc | Saldo neto untuk Kd_Trans=1 dan =2 secara terpisah; total kedua akumulator |
| Penatausahaan/RptBKU_Bank.rtm / MSaldoRunOnCalc, MSaldoAkOnCalc | Net akumulatif: Debet + Bunga − Kredit − Admin − Pajak |

Field BKU Desa yang dilihat melalui DataField termasuk Debet, Kredit,
Kd_Rincian, No_Bukti, Tgl_Bukti, Uraian; Kd_Trans terlihat di Source event,
meskipun bukan binding DataField. Buku bank juga merujuk Bunga, Admin,
Pajak. Ketiganya tidak boleh ditambahkan lagi bila dataset sumber sudah
memasukkannya dalam Debet/Kredit; kontrak dataset perlu diuji. Belum
memastikan nilai awal, reset per kelompok, urutan dan transaksi antar kas.

Fixture contoh dengan saldo awal sintetis 100, arus debit 40, kredit 10:
saldo akhir 130. Dengan bunga 2, admin 1, pajak 0,5: net bank 130,5.
Untuk debit tunai 20, kredit tunai 3, debit bank 10, kredit bank 4:
net tunai 17, net bank 6, total 23; jenis lain tidak masuk dua akumulator.

## 2. Penganggaran dan realisasi

Anggaran/RptAPBDes1a_Perubahan.rtm:
- MSelisih1/2: untuk Akun 4. atau Kelompok 6.1., tambahkan nilai perubahan
  (JmlAnggaranPAK) dikurangi awal (JmlAnggaran); untuk kondisi lain sebaliknya.
- MSelisih3 berbeda: tiga kondisi independen, bukan if/else tunggal.
  Akun 4. atau Kelompok 6.1. memakai perubahan − awal; Akun 5. memakai
  awal − perubahan; Kelompok 6.2. memakai perubahan − awal. Kondisi yang
  tumpang tindih dapat menambahkan dua kontribusi. Jangan disatukan menjadi
  fungsi selisih generik atau mengganti dengan kategori yang diasumsikan.
  Riwayat kode yang dikomentari bukan jalur aktif.
- MSelisih4/5: perubahan − awal tanpa kondisi tersebut.
- Field teramati: JmlAnggaran, JmlAnggaranPAK, Nama_Akun, Nama_Kelompok,
  Nama_Jenis, JnAPBDes, No_Perdes_PB; Source memakai Akun, Kelompok.
  Tidak menentukan prosedur posting, batas waktu atau legalitas perubahan APBDes.

Pelaporan/RptRealisasi_APBDes.rtm: tujuh handler MSisa5/3/2/A1/A2/6/7
mengakumulasi JmlAnggaran − JmlRealisasi. Ini bukan pembuktian formula SILPA,
saldo kas, atau seluruh laporan realisasi. Grup dan sumber alias perlu diuji.

## 3. Neraca: kandidat kontrak dataset

Pelaporan/RptNeraca_Desa.rtm memuat DataField:
Akun, Footer, Jbt_Kades, Jenis, JmlRealIni, JmlRealLalu, Kelompok,
Nama_Akun, Nama_Desa, Nama_Jenis, Nama_Kecamatan, Nama_Kelompok, Nama_Obyek,
Nm_Kades, Obyek. Source antara lain membaca Tahun, TglAkhir, NoLap,
Kelompok, Nama_Akun, Nama_Kelompok dari dbReport. JmlRealIni/JmlRealLalu
tidak cocok dengan nama kolom fisik snapshot; kandidat nilai agregat/alias.
Arti periode sekarang/lalu masih inferensi. Footer juga kandidat nilai
parameter/alias; parameter RptNeraca @Footer teramati di metadata 2026.
Kecocokan nama bukan bukti seluruh field dikembalikan SP secara langsung.
Analisis executable menemukan path template yang sama dan fragmen EXEC
RptNeraca; lihat [arsip V21](../v21-static-analysis/README.md). Tidak
ada hasil eksekusi SP atau query lokal yang membuktikan bentuk dataset.

## 4. Monitoring XLSX

| Nama | Observasi formula | Kandidat interpretasi |
|---|---|---|
| MBOP | 3 formula: 2 SUM/OFFSET dan rasio *100 | Persentase BOP; denominator dan kasus nol perlu verifikasi |
| MPajak | 1 formula selisih dua sel | Neto pajak; bukan rumus kepatuhan final |
| MPanjar | 6 formula | Agregasi/selisih; rentang awal mungkin placeholder; jangan eksekusi template kosong |
| MPengembalian | 6 formula | Agregasi/selisih pengembalian |
| MPosting | 10 formula IF | Penanda status dari field angka, bukan algoritma posting |
| MSaldoKas | 3 SUM/OFFSET | Agregasi kas |
| MStatusSPP | 4 SUM/OFFSET | Agregasi status SPP |
| MTutupKas | 24 formula IF | Penanda penutupan kas dari nilai status |
| MLastLogin | 0 formula | Dataset disiapkan di luar formula workbook; jangan ekspor log akun |

Penggunaan OFFSET berarti ukuran area setelah pengisian dinamis perlu
diverifikasi. Tidak ada nilai hasil perhitungan yang diuji.

## 5. Acceptance yang belum terpenuhi

- Cocokkan nama, tipe, nullability dan urutan kolom dataset aktual dengan
  binding template; dokumentasikan sumber/lokasi transformasi masing-masing alias.
- Uji grouping/reset/ordering event, saldo awal, nilai NULL, pembulatan,
  tahun, batas tanggal, sumber dana dan versi anggaran dengan fixture lokal.
- Cocokkan multiset per dokumen/jurnal dan angka laporan pembanding; jangan
  menyamakan selisih anggaran dengan SILPA atau saldo kas.
- Hanya database uji terisolasi berizin; tidak menjalankan query tebak-tebakan
  atau Fn_SPJurnal tanpa parameter pada produksi. Tidak mengubah trigger,
  tidak mengambil akun/token aktivasi, dan tidak mengklaim kompatibilitas aplikasi.
