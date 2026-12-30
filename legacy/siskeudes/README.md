# Referensi kompatibilitas field Password SISKEUDES V209

**Status:** penelitian offline, belum menjadi adapter operasional WANUSADA. Referensi
Python 3 murni; bukan perubahan stack Rust. Cakupan hanya kolom `Password`,
bukan `IDPassword`, `IDLevel`, atau kredensial koneksi database.

## Kontrak referensi

- Transformasi per byte dengan offset posisi dan aritmetika modulo 256.
- Profil memerlukan tepat 34 byte offset. Input boleh kosong, maksimum 34 byte,
  tanpa padding atau pemotongan otomatis.
- Representasi teks memakai Windows-1252 sesuai perilaku decoder browser,
  termasuk lima posisi C1 yang tidak didefinisikan oleh codec cp1252 Python.
  Gunakan fungsi byte untuk menghindari konversi lossy pada driver.
- Profil aktual merupakan material sensitif: sediakan hanya dari sumber lokal
  yang telah diotorisasi, jangan masukkan konstanta aktual ke repo publik.
  Tidak ada default atau pencarian profil otomatis; versi tidak dikenal harus
  ditolak di adapter pemanggil.
- Tidak ada koneksi DB, ekstraksi data, CLI pemulihan massal, penulisan DB,
  atau integrasi login. Jangan mencatat input/output rahasia.

`password_codec.py` memisahkan representasi byte, teks dan transformasi.
`test_password_codec.py` menggunakan profil sintetis, bukan profil SISKEUDES
yang sebenarnya. Dari root repo jalankan:

```sh
python -m unittest discover -s legacy/siskeudes -v
```

## Rencana integrasi

Validasi versi executable, encoding driver, dan kecocokan dengan data uji
sintetis atau akun uji pada salinan DB berizin sebelum porting Rust. Field
legacy adalah obfuscation yang dapat dibalik, **bukan hash password aman**.
Jangan gunakan untuk autentikasi internal WANUSADA. Migrasi identitas tidak
memerlukan ekspor plaintext; prioritaskan reset atau verifikasi terotorisasi
dan penyimpanan password modern. Tidak ada akses produksi atau aktivasi M0.5
dalam referensi ini.

Sumber: analisis fungsi kolom Password dari materi V209 yang diberikan pemilik
proyek; file HTML dan profil offset aktual tidak dipublikasikan. Kompatibilitas
dengan database aktual belum diuji.

Bukti pengujian referensi (29 Desember 2026): 8 unit test Python 3.12 lulus;
258 input byte sintetis juga cocok dengan aritmetika JavaScript sumber pada
pengujian lokal. Tidak ada data akun asli dalam pengujian; ini bukan bukti
interoperabilitas dengan driver atau database operasional.

## Referensi interoperabilitas lain

- [SISKEUDES 2018 R1.06](2018-r1.06/README.md): skema, relasi, query historis.
- [Analisis statis V21](v21-static-analysis/README.md): inventaris DFM/SQL non-sensitif.
- [Audit metadata SISKEUDES 2026](2026-audit/README.md): trigger, parameter, dependensi, algoritma jurnal historis, risiko rekonsiliasi CACM dan query pemeriksaan read-only. Algoritma trigger terenkripsi tidak diketahui; kandidat validator independen ditandai sebagai usulan.
- [Analisis template laporan V21](v21-report-analysis/README.md): metadata 129 RTM/9 XLSX, kontrak field, observasi algoritma event RAP dan fixture sintetis; tanpa template atau kode mentah.
- [Peta proses bisnis TA 2026](2026-audit/business-process/README.md): alur, sumber aktual, korelasi form/skema, desain integritas dan rencana rekonsiliasi. Query 2018 dipertahankan khusus backward compatibility; tidak menjadi baseline model baru.
