# Pemetaan algoritma jurnal historis (2018) dan kontrak 2026

Sumber: [query historis](../2018-r1.06/queries.reference.sql#L1) bagian QrSP_Jurnal. 37 cabang SELECT bergabung dengan UNION ALL; tabel sumber 19 sama persis dengan dependensi Fn_SPJurnal 2026. Semua 77 pasangan kolom berkualifikasi alias yang dikenali masih ada di skema 2026. Kesamaan algoritma belum dibuktikan. Uraian ini bukan kode asli 2026.

| Kd_Source | Cabang | Pemicu/sumber historis | Logika debit-kredit historis (ringkas) |
|---:|---:|---|---|
| 1 | 2 | TBP/rinci, KdBayar=1 | D kas tunai, K rekening penerimaan |
| 2 | 2 | TBP/rinci, KdBayar=2 | D bank, K rekening penerimaan |
| 3 | 2 | STS/rinci | D bank, K kas tunai |
| 4 | 4 | SPP/rinci + pencairan | D belanja atau uang muka jika Jn_SPP=UM; K kas/bank menurut KdBayar |
| 5 | 4 | Mutasi Kd_Mutasi 1/2 | Pasangan kas tunai dan rekening lawan, arah mengikuti jenis |
| 6 | 2 | SPJ/rinci | D rekening pertanggungjawaban, K uang muka |
| 7 | 2 | SPJSisa | D kas, K uang muka |
| 8 | 3 | Pencairan + SPPPot | D kas, K rekening potongan |
| 9 | 2 | SPJBukti + SPJPot | D kas, K rekening potongan |
| 10 | 3 | Pajak/rinci | D rekening pajak, K kas/bank menurut cara bayar |
| 11 | 1 | JurnalUmum/rinci, Posted=1 | Ambil D/K dan nilai dari detail jurnal |
| 12 | 4 | Mutasi Kd_Mutasi 3/4 | Pasangan bank dan rekening lawan, arah mengikuti jenis |
| 13 | 2 | TBP/rinci, KdBayar=3 | D uang muka, K rekening penerimaan |
| 14 | 4 | SPP/pencairan non-UM serta SPJ, Ref_Korolari | D Kd_RekDB, K Kd_RekKD berdasarkan mapping rekening |

Pada contoh historis kode kas 1.1.1.01., bank 1.1.1.02., uang muka 1.1.2.07.; kode dan interpretasi harus diverifikasi terhadap referensi tahun aktif, bukan hardcode pada adapter. SPP/pajak potongan biasanya menggunakan tanggal pencairan Tgl_Cek, SPJ Tgl_SPJ, setor pajak Tgl_SSP, jurnal umum Tanggal; periksa versi aktual. Jurnal disusun dari transaksi, bukan hanya jurnal manual. UNION ALL mempertahankan multiplikitas. Jangan menghapus baris identik secara otomatis.

## Risiko dan fixture
- Historis source 4/8/14 menggabungkan jumlah rincian dengan pencairan menurut No_SPP. Jika terdapat dua pencairan untuk satu SPP Rp1 juta, penggabungan penuh dapat menghasilkan debit dan kredit Rp2 juta walau yang dibayar Rp1 juta. Simulasi aritmetika, bukan hasil SQL produksi. Balance debit-kredit tetap 0 sehingga rekonsiliasi dokumen sumber wajib.
- Historis source 11 join NoBukti saja, sedangkan 2026 unique key JurnalUmum=(Tahun,NoBukti). Join mengikuti kunci aktual; jangan menyimpulkan versi 2026 mempunyai JOIN salah dari SQL historis.
- Piutang/uang muka, pajak, mutasi dan korolari dipisah dari belanja biasa. Contoh sintetis uang muka 1 juta, SPJ 800 ribu dan refund 200 ribu menghasilkan saldo 0. Belum mereplikasi proses yang sebenarnya.
- Nominal mentah float dan jurnal money (4 desimal); preserve nilai, tipe, pembulatan, status, periode dan raw provenance. Untuk perbandingan output view/function gunakan multiset semua 9 kolom + count, bukan EXCEPT sederhana yang menghapus duplikat.
- Rekonsiliasi resmi: tiap dokumen dan kategori sumber, per akun/tahun/desa/periode, per jenis transaksi; cek debit dan kredit secara terpisah. Bandingkan juga neraca dan LRA melalui ekspor resmi, bukan mengeksekusi procedure terenkripsi dengan nilai parameter tebakan.

Kontrak 2026: Fn_SPJurnal tanpa parameter, QrSP_Jurnal merujuknya; sembilan kolom identik (lihat README). Kedua objek dapat dipelajari pada salinan lokal yang berizin dengan fixture sintetis; jangan scan seluruh produksi. Definisi terenkripsi tidak diperoleh.
