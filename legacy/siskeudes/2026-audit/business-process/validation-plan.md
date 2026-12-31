# Rencana verifikasi batch dan kriteria penerimaan

Tanggal: 30 Desember 2026. Pendamping [peta bisnis](README.md) dan [matriks integritas](integrity-and-model.md). Semua skenario di bawah **NOT RUN**; bukan test suite operasional dan tidak ada benchmark baru. Angka contoh sintetis, bukan transaksi desa. Keluaran SISKEUDES lokal berizin harus menjadi pembanding; manual, metadata dan dokumen resmi harus dicocokkan. Query historis 2018 dikecualikan sebagai oracle TA 2026.

## 1. Evidence gate

| Gate | Bukti yang dibutuhkan | Status / keputusan |
|---|---|---|
| G0 | Patch aplikasi aktual (version/build/hash), TA, jenis DB/compatibility level, schema fingerprint, konfigurasi kebijakan RAK, scope, hak akses; catat keduanya terpisah dari versi database | Belum teridentifikasi patch secara deterministik; metadata 2026 dan DFM V21 tersedia |
| G1 | DDL referensi pada SQL Server uji kosong, bandingkan katalog dengan CSV, identifikasi deviasi yang sebenarnya | Validasi statis sebelumnya PASS; koreksi collation pada main 75e23fd; eksekusi DDL belum dibuktikan pada sesi ini |
| G2 | Pengamatan langkah aplikasi untuk skenario sintetis, query/dataset/event yang benar-benar terjadi, before/after, transaksi dan lock | NOT RUN; harus pada instalasi dan database lokal berizin dengan versi yang cocok; jangan menjalankan EXE atau mengeksekusi procedure tebakan |
| G3 | Sampel resmi (boleh simulasi) tiap report; template yang legal diakses, parameter, data filter, versi/revisi dan cutoff | NOT RUN; laporan/template belum tersedia lengkap; jangan mengekstrak data nyata ke repo |
| G4 | Profil data pada salinan berizin; orphan, mismatch, nilai float/raw dan leading zero, distribusi/PK/unique, collation, cardinality | NOT RUN; tidak membutuhkan scan database seluruh kabupaten; sanitasi hanya hitungan |
| G5 | Kontrak domain dan mapping yang disetujui, regresi dan rekonsiliasi lokal, kandidat PostgreSQL dibanding baseline | NOT RUN; belum ada implementasi keuangan |
| G6 | Benchmark batch bersamaan untuk query dan storage yang telah divalidasi; review biaya maintenance/index | NOT RUN; tidak diperlukan selama dokumentasi |
| G7 | Otorisasi implementasi/runtime, review privasi, rollback, test native Windows/Linux, fail closed untuk schema baru | Belum diotorisasi (M0.5 hanya riset) |

Pengujian berarti database uji kosong/fixture sintetis atau salinan yang secara eksplisit diotorisasi dan dipisahkan dari jaringan produksi. Jika butuh bukti nilai laporan sungguhan, pemilik menyediakan data simulasi atau keluaran yang telah disanitasi. Jangan menyalin kredensial, profil autentikasi, token, data individu, atau data transaksi nonpublik. Template asli tidak dipublikasikan; simpan metadata/kontrak dan hasil perbandingan yang sah.

## 2. Katalog skenario dan hasil kandidat

Pemicu/ekspektasi merupakan kriteria fungsi yang diusulkan, bukan hasil SISKEUDES yang sudah diketahui; catat penyimpangan sebagai temuan, bukan langsung memodifikasi source. Seluruh kelompok B01–B20 harus memiliki kasus positif, kasus batas dan negatif sebelum penerapan.

| ID | Kelompok | Fixture/kasus | Kriteria/pertanyaan |
|---|---|---|---|
| T01 | B01–B02 | Dua desa, dua TA, master rekening/sumber versi berbeda; kegiatan RPJM 8 tahun | Import scope benar; kode sama tidak mencampur versi; identitas rencana/individu dan tahun lengkap |
| T02 | B02–B03 | Satu kegiatan beberapa sumber, masing-masing paket/target; RAB detail dengan volume pecahan, harga pecahan | Total per sumber dan kegiatan cocok, precision dan pembulatan sesuai laporan |
| T03 | B03–B04 | RAB Rp10 juta; jadwal RAK Rp4 juta bulan 4 dan Rp6 juta bulan 5; uji RAK sama/lebih/kurang, toggle konfigurasi | Bedakan formula RAK kumulatif/periodik, syarat posting, penerimaan sebelum RAK, SPP sebelum/tepat/sesudah alokasi |
| T04 | B05 | Posting awal; draft perubahan; posting perubahan, perubahan berikut sesuai otorisasi; revisi ditolak | Arsip awal tetap bisa dicetak, versi efektif benar, tidak memilih kode terbesar, approval dan tanggal terpelihara |
| T05 | B05/B07 | Anggaran direvisi di bawah transaksi/komitmen yang sudah tercatat | Tidak ada transaksi sah hilang; mekanisme aktual dicatat, kandidat menolak/mengarahkan koreksi resmi |
| T06 | B06 | Penerimaan tunai Rp1 juta, setoran Rp600 ribu dan Rp400 ribu ke bank, penerimaan bank Rp2 juta | Pendapatan total Rp3 juta, setoran hanya perpindahan internal; tidak menghitung Rp4 juta. Cocokkan TBP/STS, buku kas, buku bank; uji gabungan setoran |
| T07 | B06/B18 | Saldo awal kas dan kewajiban, penerimaan pembiayaan SILPA per sumber, koreksi SILPA | Tidak mengakui arus kas baru dua kali; rekonsiliasi sumber; saldo akhir kas bukan otomatis SILPA |
| T08 | B07/B09 | SPP definitif Rp1 juta, potongan Rp100 ribu, pembayaran net Rp900 ribu | Bedakan bruto/net/potongan/kewajiban pajak; pengakuan realisasi sesuai output aktual; satu pencairan tanpa SPJ panjar |
| T09 | B07/B10 | Panjar Rp1 juta, bukti penggunaan Rp800 ribu, pengembalian sisa Rp200 ribu; variasi sebagian SPJ, sisa nol dan selisih tidak sah | Rekonsiliasi panjar; pastikan tanggal pengakuan belanja sesuai aturan aktual; tidak menggandakan Rp1 juta dan Rp800 ribu |
| T10 | B07/B09 | SPP pembiayaan penyertaan modal sintetis | Tidak masuk belanja operasional, alur approval dan rekening sesuai versi |
| T11 | B08 | Dua penerima nominatif pada satu bulan, satu orang berubah jabatan kemudian; DN tidak terpakai vs terpakai | Referensi IdDN/IdDNR tepat; rincian tidak terpakai bisa dihapus sesuai hasil uji; terpakai tetap ada; tidak mencetak jabatan terbaru pada bukti lama |
| T12 | B09 | Satu SPP dengan dua No_Cek (skenario apakah parsial diizinkan), pembayaran retry atau duplicate | Jika bisnis menolak parsial, catat. Jika menerima, alokasi dan total tidak digandakan; status dan referensi payment idempotent |
| T13 | B11 | Pengembalian belanja Rp100 ribu; bedakan pengembalian sisa panjar | Tautkan bukti asal; realisasi/arus kas bersih sesuai hasil SISKEUDES; sumber dana tidak pindah |
| T14 | B12 | Potongan dari SPP dan SPJ, setoran gabungan/parsial jika diizinkan, bukti ganda, periode berbeda | Kewajiban = potong dikurangi setoran sah sesuai klasifikasi; tidak cross-link nomor identik; aturan namespace bukti diverifikasi |
| T15 | B12/B20 | XML bukti pajak dibuat dua kali dari bukti sama, satu versi koreksi | Output dan mapping schema konsisten; tidak membuat transaksi keuangan kedua; tanpa upload atau integrasi Coretax operasional |
| T16 | B13 | Pemindahbukuan internal Rp500 ribu dan biaya bank Rp5 ribu (angka sintetis) | Transfer tidak mengubah kas total; biaya eksternal mengubah kas dan klasifikasi yang sesuai; cocokkan bank vs buku kas |
| T17 | B14 | Dua paket dengan No_ID sama pada sumber berbeda, realisasi tahap 0,1,2; duplikasi tahap | Join grain lengkap, tidak fan-out; volume tidak dijumlahkan lintas satuan; uji representasi RealisasiS0/S1/S2 vs Ta_KegiatanRealOutput |
| T18 | B15 | April ditutup, Januari masih terbuka; admin lock; transaksi baru April, revisi Jan→Apr dan Apr→Mei, undo | Catat hasil tiap jenis per konfigurasi; tidak mengira penutupan kumulatif; lock menutup kedua jalur perubahan tanggal; audit pembukaan |
| T19 | B16 | Jurnal penyesuaian dengan dua detail identik yang sah; nomor bukti sama pada TA berbeda | Cocokkan multiplicity, saldo, scope, cutoff dan status; jangan dedup legitimate |
| T20 | B17 | Laporan awal/perubahan, realisasi bulan/semester, tanggal berbeda, transaksi dengan status berbeda | Cocokkan baris dan subtotal per akun/kegiatan/sumber, header, cutoff, revisi; final/draft dibedakan; tanpa default parameter tebakan |
| T21 | B18 | Tutup akhir tahun; ekspor saldo akhir, impor awal tahun berikut, lakukan dua kali | Saldo awal cocok setelah mapping; tidak menggandakan saldo atau SILPA; manifest unik dan idempotensi |
| T22 | B19 | Sisa kegiatan tahun sebelumnya, perubahan DPAL, 3 bulan awal dan lebih dari itu jika diizinkan | Catat domain dan tanggal, realisasi lama tidak pindah; tautan lintas TA, jangan anggap Jan–Mar aturan universal |
| T23 | B20 | Impor file/snapshot sama dua kali, data cacat, versi tidak dikenal | Tidak duplikasi; reject/quarantine versi tidak dikenal, lineage lengkap; tidak tulis sumber |
| T24 | I01/I10 | Hapus header draft beranak; hapus induk dengan transaksi aktif/posted; orphan dan cross-scope sintetis | Tidak ada record tertinggal; larang hapus yang historis; benchmark bukan alasan cascade |
| T25 | I02/I13 | Kode teks '01' vs '1', trailing blank, variasi case, kode hierarki, nomor dokumen berbeda TA, value negatif/NULL | No collision/truncation, hasil sesuai collation sumber; kategori nilai tidak diubah jadi boolean/integer tanpa bukti |
| T26 | I03/I05 | Dua worker secara bersamaan menambah SPP masing-masing Rp700 ribu dengan sisa pagu Rp1 juta; paralel close dan update | Hanya transaksi yang memenuhi batas diterima; tidak overspend/race; rollback atomik |
| T27 | I04/I09 | Raw float nominal berbeda pada digit kecil, laporan dengan rounding dan NULL | Simpan raw, audit beda per baris dan agregat; skala/rounding disetujui per output; tidak silent rounding |
| T28 | I08/I12 | Pengulangan extraction, posting ulang, reversal, terputus sebelum publish | Atomic snapshot; versi lama tetap berlaku; retry tidak gandakan jurnal dan cash event |
| T29 | B17/I13 | RptRekapDesa laporan gabungan dua desa/sumber/tahun (sintetis) dan filter tanggal | Jumlah kompilasi konsisten dengan jumlah masing-masing scope; tidak ada cross join Ta_Pemda atau fan-out |
| T30 | B16/B17 | Fn_SPJurnal dan view QrSP_Jurnal pada DB uji, RptNeraca dan RptRekapDesa dengan parameter yang sudah dipastikan | Kontrak hasil aktual, multiset baris, sisi D_K, debit/kredit, sign, totals dan cross-report; jangan hanya cek jurnal seimbang |

## 3. Rekonsiliasi operasional yang direncanakan

1. Rekam identitas versi dan konfigurasi fixture, daftar event dan expected values independen. Lakukan satu aksi bisnis terotorisasi per skenario; before/after tabel spesifik dan output laporan. Gunakan perekaman yang sesuai kemampuan SQL Server lokal dan izin, jangan tangkap rahasia atau query DB produksi.
2. Per tiap laporan simpan nama laporan, pilihan menu, template identifier/hash bila diizinkan, filter input/parameter (domain terverifikasi), revisi, tanggal as-of, locale/format, kategori transaksi, versi data/aturan, daftar field dan expected values sintetis. Tetapkan key/multiplicity setiap baris; jangan menyamakan baris laporan dengan baris tabel.
3. Rekonsiliasi nominal per dokumen dan rincian, akun/kegiatan/sumber/revisi/periode, subtotal dan grand total. Laporan anggaran, realisasi, kas, panjar, kewajiban pajak dan neraca memiliki basis/definisi berbeda; perbedaan yang sah harus dijelaskan, bukan dipaksa nol.
4. Jurnal: buktikan jenis record dan akun lawan setiap skenario lewat hasil aktual, pertahankan baris duplikat sah, cocokkan tanggal/nomor/nilai; audit bukan hanya kesamaan jumlah debit dan kredit. Fn_SPJurnal tanpa parameter hanya diuji di salinan kecil terisolasi.
5. Profil data type: jumlah NULL, nilai bukan angka, range, distinct count, code collision setelah cast, leading zero, case/trailing spaces, precision aktual, nominal mismatch, scope mismatch, orphan dan duplicate. Hasil berbentuk agregat aman; jangan publish contoh data asli.
6. Tiap perubahan aturan harus disertai sumber dan regression fixture, terutama anomali rilis M4/M5 (PK, RAK, SPP sebelumnya, penghapusan nominatif, laporan gabungan, cutoff).

### Template catatan hasil

| Field | Isi |
|---|---|
| Fixture ID / versi schema & aplikasi | ... |
| Dokumen/aturan referensi | ... |
| Input sintetis, konfigurasi, periode | ... |
| Bukti hasil SISKEUDES (sanitized) | ... |
| Hasil kandidat WANUSADA | ... |
| Perbedaan, penyebab dan keputusan | ... |
| Status PASS/FAIL/NOT RUN | ... |
| Revision/aktor/waktu | ... |

## 4. Benchmark batch (ditunda)

Tujuan bukan sekadar mengukur satu query yang cepat, tetapi menentukan biaya ruang, latency dan integritas. Setelah kandidat DDL disetujui dan fixture correctness lulus:
- Satu dataset reproducible dengan seed, cardinality nyata yang telah diagregasi/sintetis (misalnya beberapa TA, berbagai jumlah kegiatan, bukti dan sumber), volume kecil/menengah/besar sesuai target desa.
- Batch workload: posting awal/perubahan, RAK bulanan, remaining budget, join SPP/SPJ, buku kas range tanggal, pajak outstanding, output per tahap, laporan per source/cutoff, import ulang dan query orphan. Ukur query yang setara hasil, bukan membandingkan query salah dengan query benar.
- Bandingkan varian: teks composite vs referensi integer, normalisasi monthly row vs wide, agregasi detail vs projection terkontrol. Uji storage heap/index, median/p95 latency, buffer read/hit, rows, plan, waktu rebuild, penulisan/transaksi, ukuran backup/restore bila relevan. Jangan mengubah UUIDv7 utama tanpa persetujuan. Gunakan EXPLAIN (ANALYZE, BUFFERS) hanya pada DB lokal yang aman; query mutatif diuji dengan rollback/snapshot.
- Jalankan warm/cold cache dengan metodologi dicatat, urutan random/repeat secukupnya, bukan cargo build per edit. Jangan membebani VPS bersama TradingSystem. Kelompokkan benchmark setelah beberapa rancangan berhasil dan persetujuan resource; tidak ada benchmark atau kompilasi berat pada PR ini.
- Acceptance: seluruh invariants dan rekonsiliasi lulus dahulu, tidak ada kehilangan histori/collision/cross-scope, DB alternatif memberikan manfaat terukur terhadap workload dengan biaya pemeliharaan wajar. Target persentase performa ditetapkan setelah baseline, bukan dikarang.

## 5. Prioritas berikutnya

1. Konfirmasi patch executable dan aturan lokal serta dapatkan contoh template/hasil cetak resmi **dengan data simulasi**, utamakan APBDes awal dan perubahan, RAK, SPP-2, BKU/bank/pajak/panjar, realisasi per sumber dan saldo akhir/SILPA.
2. Jalankan G1 pada lingkungan SQL Server terisolasi berizin; jangan mencampur database asli atau credentials.
3. Lakukan batch T01–T07 (anggaran/penerimaan) lalu T08–T18 (pengeluaran, pajak, penutupan), kemudian T19–T30 (jurnal, laporan, konsistensi, migrasi). Hasil harus terdokumentasi dengan PASS/FAIL/NOT RUN.
4. Sesudah bukti cukup, susun rancangan adapter berversi dan skema domain PostgreSQL untuk review pemilik; tidak mengimpor desain database lama secara mentah.
5. Backward compatibility 2018 menjadi test migrasi terpisah: preserve raw field, mapping historis, compare laporan periode sendiri; tidak menjadi expected value 2026.

Tidak ada perubahan runtime, DDL, trigger asli, database operasional, MCP Memory, akses bank, atau deployment. Tidak ada klaim telah mendapatkan manual 2026 lengkap maupun template laporan aktual.
