# Peta proses bisnis SISKEUDES TA 2026 — riset interoperabilitas WANUSADA

Tanggal kajian: 30 Desember 2026. Baseline repositori: 75e23fd1ffbe754a4337d2833258ecfa56c6880e.
Status: analisis dokumenter, bukan spesifikasi final aplikasi, bukan hasil trace runtime dan bukan instruksi transaksi. M0.5 implementasi tetap ditunda; M1.5 tidak berubah.

## 1. Metode dan tingkat kepastian

- **M**: perilaku yang dijelaskan materi 2026 (bukan eksekusi atau uji instalasi lokal).
- **S**: struktur dari katalog SQL Server 2026 (kolom, PK, FK, dependensi). Snapshot pemilik, tidak otomatis identik dengan setiap patch nasional.
- **F**: korelasi inventaris DFM/ADO statis executable V21; nomor rilis persis belum dibuktikan. Form yang membaca tabel tidak membuktikan jalur commit, urutan validasi atau FK.
- **P**: usulan independen WANUSADA atau hipotesis untuk diuji. Tidak diklaim sebagai implementasi SISKEUDES.
- **N**: dasar normatif nasional; aturan kabupaten, tahun anggaran, pengecualian dan kewenangan aktual tetap harus dikonfirmasi.

Prioritas: dokumentasi TA 2026 → schema aktual → form/objek dan output laporan aktual → catatan rilis. Manual 2.0.7 (2025) hanya petunjuk navigasi jika belum tersedia manual lengkap 2026, bukan bukti fitur identik. **SQL historis 2018 R1.06 hanya catatan backward compatibility/migrasi, tidak dipakai menurunkan aturan bisnis 2026, algoritma jurnal baru atau skema fisik WANUSADA.** Belum ada template RTM mentah atau output resmi lengkap yang diperiksa pada batch ini; path dan komponen laporan hanya petunjuk.

### Sumber eksternal (akses 30 Desember 2026)

| ID | Sumber dan status | Penggunaan |
|---|---|---|
| N1 | [Permendagri 20/2018, JDIH BPK](https://peraturan.bpk.go.id/Details/139714/permendagri-no-20-tahun-2018); [naskah](https://peraturan.bpk.go.id/Download/131060/Permendagri%20Nomor%2020%20Tahun%202018.pdf) | Kerangka wewenang (Pasal 3–8), siklus (29–30), perencanaan (31 dst.), penatausahaan (63–67), pelaporan/pertanggungjawaban (68–72). Bukan sumber SQL atau aturan daerah. |
| M1 | [BPKP, Laporan Kinerja 2025, hlm. 45](https://www.bpkp.go.id/assets/laporanberkala/5/3096/202603021114LK_D4_TW4_2025-Copy.pdf#page=47) | BPKP/Kemendagri meluncurkan 2.0.8 pada Nov 2025 untuk TA 2026; daftar perubahan resmi (nominal perangkat, pembiayaan perencanaan, kendali kas, tutup bulanan, monitoring, XML pajak). |
| M2 | [Materi SISKEUDES 2.0.8, 12 Jan 2026](https://www.slideshare.net/slideshow/materi-siskeudes-2-0-8-12_januari_26-pdf/285749946) | Salinan materi presentasi, bukan distribusi resmi terverifikasi; contoh konfigurasi RAK, posting, SILPA, penutupan, DN, ekspor pajak; slide 20–36 khususnya. |
| M3 | [Bina Desa Lahat — tutorial 2026](https://binadesa.lahatkab.go.id/kategori/siskeudes) | Indeks delapan tutorial; ringkasan portal diperiksa, video lengkap tidak ditonton. Jalur tunai/non-tunai, SILPA, rollover dan rekonsiliasi. Integrasi bank spesifik Lahat bukan acuan Purworejo. |
| M4 | [Portal SISKEUDES Nganjuk, catatan rilis](https://siskeudes.nganjukkab.go.id/) | Cuplikan pencarian menunjukkan rilis 2.0.9.1 19 Nov 2026, kompatibilitas database 2025–2027, koreksi RAK/SPP/laporan/DN. Halaman penuh gagal dibuka; detail harus dicek ulang dari distribusi aktual. |
| M5 | [Bimtek Buleleng 2.0.9.1](https://kubutambahan.bulelengkab.go.id/informasi/detail/berita/91_kecamatan-kubutambahan-ikuti-bimtek-update-siskeudes-versi-2091-tahun-anggaran-2027) | Konfirmasi bahwa patch tersebut juga dipersiapkan untuk TA 2027; perubahan pagu SPP, RAK perubahan, laporan gabungan dan tanggal laporan. Tidak mengidentifikasi patch terpasang di kabupaten pilot. |
| H1 | [Modul Operasional 2.0.7, 2025](https://updesa.com/wp-content/uploads/2024/12/Buku-Panduan-Penggunaan-Siskeudes-2025.pdf) | Pendukung saja: struktur menu dan jenis SPP, bab III–IV. Tidak menjadi baseline 2026. |

Sumber internal: [S1 katalog schema](../schema/README.md), [S2 audit objek SQL](../README.md), [F1 inventaris statis](../../v21-static-analysis/README.md), [F2 CSV form/objek](../../v21-static-analysis/sql-inventory.csv).
Dokumen menyajikan parafrasa dan model sendiri, tidak menyalin manual, DFM, executable, template cetak atau data transaksi. Peraturan lokal Purworejo TA 2026 dan kontrak tiap patch perlu review tersendiri sebelum menjadikan peta ini aturan operasional.

## 2. Peta siklus dan hubungan lintas tahun

```mermaid
flowchart TD
  M[Parameter dan identitas tahun/desa] --> P[RPJM Desa]
  P --> R[RKP Desa tahun berjalan]
  R --> A[APB Desa dan RAB]
  A --> K[RAK per bulan dan sumber]
  K --> V{Evaluasi dan pengesahan}
  V -->|Koreksi| A
  V -->|Sah| POST[Posting anggaran berversi]
  POST --> S[Pelaksanaan: pendapatan dan belanja/pembiayaan]
  S --> T[Penatausahaan transaksi dan bukti]
  T --> C[Rekonsiliasi kas dan pajak]
  C --> CL[Penutupan kas per bulan]
  T --> J[Pembukuan dan jurnal penyesuaian]
  CL --> J
  J --> L[Pelaporan periodik dan akhir tahun]
  POST --> L
  L --> G[Pertanggungjawaban dan arsip]
  G --> B[Saldo akhir dan SILPA per sumber]
  B --> N[Saldo awal dan penerimaan pembiayaan tahun berikut]
  POST -->|Perlu perubahan| A2[Usulan revisi dengan alasan]
  A2 --> V2[Verifikasi dan penetapan revisi]
  V2 --> POST
```

Peta hubungan logis, bukan urutan layar wajib: saldo awal perlu dipersiapkan sejak fase penganggaran/posting, penerimaan tidak menunggu SPP, dan pembukuan berlangsung selama tahun berjalan. APBDes terdiri atas pendapatan, belanja dan pembiayaan; jangan menyetarakan pendapatan dengan penerimaan pembiayaan. SILPA bukan saldo kas bank. RKP merupakan turunan rencana jangka menengah; RAB dan RAK menentukan nilai kegiatan dan jadwal kas. Anggaran berjalan dan transaksi harus dibedakan dari versi snapshot yang telah disahkan.

## 3. Aktor dan batas peran

| Aktor bisnis (N/P) | Tanggung jawab yang dipetakan | Bukti/artefak | Batas model WANUSADA |
|---|---|---|---|
| Kepala Desa | Otorisasi pengelolaan anggaran, keputusan dan persetujuan | APBDes/penjabaran, dokumen persetujuan | Identitas, jabatan waktu kejadian, keputusan, bukan operator otomatis |
| Sekretaris Desa | Koordinasi, verifikasi rencana dan dokumen pelaksanaan/pembayaran | DPA/DPPA/DPAL, RAK, hasil verifikasi | Verifikasi terpisah dari input; delegasi berversi sesuai aturan |
| Kaur/Kasi pelaksana kegiatan | Menyiapkan kegiatan, RAB, permintaan dana, bukti dan pertanggungjawaban | SPP, SPJ, output, bukti | Tautkan aktivitas, keluaran, penerima dan sumber dana |
| Kaur Keuangan | Fungsi kebendaharaan, pembayaran/penerimaan, buku kas dan rekonsiliasi | BKU, buku pembantu, pajak, bukti bank | Tidak menyetarakan otorisasi, verifikasi, pencairan dan bukti settlement |
| BPD | Pembahasan dan kesepakatan rancangan APBDes, pengawasan | Dokumen kesepakatan | Bukan asumsi hak tulis ke SPP/jurnal |
| Kabupaten/kecamatan sesuai kewenangan | Evaluasi, pembinaan, kompilasi dan pengendalian | log posting, status kunci, evaluasi | Tidak mengasumsikan admin kabupaten selalu berlaku sama di semua daerah |
| Pihak ketiga/warga | Penerima, penyedia, pekerja, penyetor | bukti transaksi dan nominatif | Akses minimum, data identitas tidak dipublikasikan |

Jabatan bisnis berbeda dari user/login dan hak aplikasi. Matrix otorisasi aktual belum diverifikasi. Penyimpanan approval memerlukan tanggal/waktu, tahap, aktor, versi dokumen, alasan koreksi dan audit. Tidak merancang payment gateway pada M0.5.

## 4. Katalog proses: pemicu, keluaran, pengendalian dan bukti

| ID | Tahap dan alur kerja | Sumber/objek SQL 2026 dan form kandidat | Kontrol kandidat WANUSADA (P) |
|---|---|---|---|
| B01 | Inisialisasi desa/tahun, kode rekening/sumber, perangkat, bank, penanggung jawab; cek saldo awal | S: Ref_Desa, Ref_Rek1–4, Ref_Sumber, Ref_PerangkatDesa, Ref_Bank_Desa, Ta_Desa, Ta_Pemda, Ta_Pelaksana, Ta_SaldoAwal. F: FormDataUmumDesa, FormSaldoAwal. | Scope desa/tahun, kode master sesuai versi, jabatan temporal dan data saldo tervalidasi; jangan menyalin rahasia atau data akun |
| B02 | Rumuskan tujuan, sasaran, kegiatan RPJM dan alokasi tahunan, turunkan RKP; masukkan rencana pembiayaan bila berlaku (M1) | S: Ta_RPJM_Visi/Misi/Tujuan/Sasaran, Ta_RPJM_Bidang/SubBidang/Kegiatan/Pagu_Tahunan. F: FormRKPKegiatan, FormLapRPJMDesa. | Identitas rencana & periode, revisi/dasar hukum, kaitan kegiatan dan sumber; jangan mengasumsikan seluruh delapan tahun memakai kolom lama |
| B03 | Bentuk kegiatan tahunan dan RAB, akun/subrincian, satuan kuantitas harga, sumber dana dan target output | S: Ta_Bidang, Ta_SubBidang, Ta_Kegiatan, Ta_RAB, Ta_RABSub, Ta_RABRinci, Ta_KegiatanOutput. F: FormRKegiatan/FormRAB/FormRABKeg. | Detail menjadi dasar total; presisi eksplisit; sumber dana per rincian; cek akun/versi dan ruang lingkup; hindari agregasi ganda |
| B04 | RAK berdasarkan jadwal kas; cek kesiapan posting sesuai konfigurasi | S: Ta_Triwulan, Ta_TriwulanArsip. F: FormMenuRAK. M1/M2: pengendalian kas opsional. M4 indikasi cek RAK vs RAB saat posting. | Pembatasan per kebijakan tahunan, jumlah alokasi bulanan vs pagu yang sah; simpan konfigurasi dan snapshot |
| B05 | Evaluasi/pengesahan dan posting APBDes serta revisi | S: Ta_AnggaranLog, Ta_Anggaran, Ta_AnggaranRinci, Ta_Peraturan, Ta_TriwulanArsip. F: FormPostingAPBDes, FormMPosting. | Satu versi efektif per tanggal dan scope, dokumen sah immutable; validasi atomik; jangan memilih MAX(KdPosting) |
| B06 | Pendapatan diterima tunai atau bank, atau SILPA sebelumnya (pembiayaan); setoran tunai ke bank dan bukti | F: FormPenerimaan, S: Ta_TBP/TBPRinci, Ta_STS/STSRinci, Ta_JurnalBukti/Rinci (kaitan SILPA belum teruji). M3: menu SILPA terdokumentasi. | Tipe aliran ekonomi berbeda dari kanal kas; setoran internal bukan pendapatan kedua; cek identitas bukti, nominal, sumber dan tanggal |
| B07 | SPP panjar, definitif, atau pembiayaan; rincian, bukti/potongan menurut jenis, verifikasi, finalisasi | F: FormSPPKegiatan. S: Ta_SPP/SPPRinci/SPPBukti/SPPPot, Ref_StatusSPP, RAB. M2/M3: SPP definitif DN, panjar tunai, non-tunai. | Pagu/RAK/komitmen/sisa, otorisasi, status/kunci; hindari overspending serentak; tidak menggunakan kode status tebakan |
| B08 | Daftar nominatif untuk pembayaran penghasilan, diambil ke SPP dan bukti | F: FormDaftarNominatif, FormSPPKegiatan. S: Ta_DaftarNominatif/Rinci, Ta_SPPBukti.IdDNR, Ta_SPPRinci.No_DN. M1/M2/M3. | ID penerima stabil, periode, jabatan snapshot, rincian tidak boleh hilang jika terpakai, satu alokasi tidak dipakai dua kali tanpa alasan |
| B09 | Pencairan SPP setelah syarat terpenuhi; tanggal dan metode, referensi bank/bukti | F: FormPencairanSPP. S: Ta_Pencairan, Ref_Bank_Desa. M3: alur panjar tunai dan jalur verifikasi non-tunai sebagai konteks | Pisahkan status SPP dari pencairan; dukung beberapa pencairan bila terbukti; cek settlement, saldo dan nominal; bukan instruksi transfer |
| B10 | SPJ panjar: catat hasil penggunaan, bukti, pajak dan pengembalian sisa | F: FormSPJKegiatan, FormSPJSwadaya. S: Ta_SPJ/SPJRinci/SPJBukti/SPJPot/SPJSisa. | Hitung pertanggungjawaban per panjar/rincian, cek alokasi pencairan dan sisa, cegah pengakuan kas/belanja kedua |
| B11 | Pengembalian belanja / koreksi realisasi, berbeda dari sisa panjar | F: FormPengembalian. S: Ta_TBP/TBPRinci dan relasi yang terlihat di form dengan SPP/SPJ. | Tautkan bukti asli dan klasifikasi; gunakan transaksi koreksi yang dapat diaudit; jangan reset histori |
| B12 | Potongan pajak pada bukti, penyetoran dan rekonsiliasi; output XML pajak (M1) | F: FormPajak, FormMPajak. S: Ta_SPPPot, Ta_SPJPot, Ta_Pajak/PajakRinci, Ta_XML/XMLRinci, Ref_MAP_Pajak, Ref_Potongan. | Kewajiban pajak tidak sama dengan pendapatan; pisah basis/tarif, potong/setor, status bukti, validasi; aturan tarif tidak ditebak |
| B13 | Mutasi kas: bank–tunai, biaya bank/bunga dan transaksi terkait | F: FormMutasiKas. S: Ta_Mutasi, Ref_Bank_Desa. M3: penarikan bank untuk panjar. | Klasifikasi internal vs eksternal, kedua sisi mutasi, bukti bank dan akun yang tepat; tidak gandakan pendapatan belanja |
| B14 | Output kegiatan/Dana Desa, capaian per paket/tahap | F: FormMenuOutputDD, FormRKegiatan. S: Ta_KegiatanOutput, Ta_KegiatanRealOutput, Ta_Tagging. | Nilai finansial dan fisik terpisah, satuan yang kompatibel, key mencakup desa/tahun/sumber/paket/tahap |
| B15 | Rekonsiliasi rekening, buku kas dan penutupan tiap bulan; kontrol perubahan | F: FormPenutupanKas, FormMPenutupanKas. S: Ta_PenutupanKas. M1–M3. | State terbuka/ditutup/dikunci menurut hasil verifikasi; alasan pembukaan resmi; jangan otomatis mengunci bulan sebelumnya |
| B16 | Pembukuan saldo, jurnal operasional dan penyesuaian | F: FormSaldoAwal, FormJurnalUmum, FormLapPembukuan. S: Ta_SaldoAwal/Akhir, Ta_JurnalUmum/Rinci, Ta_JurnalBukti/Rinci, Fn_SPJurnal, QrSP_Jurnal. | Posting idempoten, keseimbangan dan grain, jurnal resmi vs proyeksi; aturan debit/kredit per versi diuji, bukan dari 2018 |
| B17 | Pelaporan anggaran, penatausahaan, realisasi, neraca, kompilasi/pengawasan | F: FormLapAnggaran, FormLapPenatausahaan, FormLapPembukuan/FormLapGabungan. S: RptNeraca, RptRekapDesa, SP_Situwassa. | Reproduksi nilai dan filter laporan dari bukti resmi; snapshot versi, bukan meniru desain template |
| B18 | Akhir tahun: pertanggungjawaban, saldo akhir; rollover saldo awal dan penerimaan SILPA menurut sumber | F: FormEksporSaldoAkhir, FormEksporSaldoAwal. S: Ta_SaldoAkhir, Ta_SaldoAwal; M3: ekspor/impor 2025 ke 2026. | Rekonsiliasi akun dan sumber, versi mapping/laporan; saldo awal bukan arus kas baru; tidak membuat SILPA kedua |
| B19 | Anggaran lanjutan bila sah; rencana dan sisa fisik pekerjaan dari tahun lalu | F: FormRABL/FormRAKL. S: Ta_Lanj_Kegiatan/RAB/RABRinci. H1: bab IV; semantik actual masih terbuka. | Pisahkan DPAL/revisi dari pembukaan tahun; tautan kegiatan lama, sisa kewajiban/anggaran dan verifikasi aturan daerah |
| B20 | Pertukaran dan pengawasan (kompilasi, SIKD, XML) | F: FormKirimSIKD, form ekspor/impor; S: Ref_Query_SIKD, Ref_Query_CekDB, Ta_XML/Rinci. M1/M4. | Snapshot terkontrol, skema berversi, tidak menjalankan query dinamis tak dikenal, bukan koneksi operasional atau pengiriman bank |

## 5. Alur rinci anggaran dan revisi

```mermaid
flowchart LR
  R[RKP tahunan] --> K[Kegiatan dan paket]
  K --> D[RAB item per akun dan sumber]
  D --> A[Agregat pagu]
  A --> C[RAK bulanan]
  C --> E{Validasi dan dokumen sah}
  E -->|Belum| D
  E -->|Ya| S[Snapshot posting APBDes]
  S --> T[Transaksi terhadap versi efektif]
  S --> R2[Draft perubahan]
  R2 --> E
  S --> H[Arsip versi asli]
```

S: Ta_RAB menyimpan total dengan Ta_RABRinci sebagai rincian; Ta_RABSub punya identitas komposit sama dengan Ta_RAB. Ta_Triwulan berisi Januari–Desember; Ta_TriwulanArsip memasukkan kode posting, memperlihatkan arsip jadwal per posting. Ta_AnggaranLog menyimpan nomor Perdes/Perkades, tanggal posting dan kunci. Ta_Anggaran dan Ta_AnggaranRinci memiliki nilai awal/perubahan/hasil perubahan. Jangan menafsirkan kolom AnggaranPAK sebagai delta atau nilai akhir sebelum uji. RAK dikendalikan secara konfigurasional dalam materi 2.0.8; contoh menunjukkan penerimaan lebih awal masih dapat dilaksanakan sementara SPP pada bulan sebelumnya ditolak/opsi pagu tidak muncul. Ini bukan bukti formula sisa RAK atau larangan semua transaksi di luar RAK. Uji carry-forward alokasi, kumulatif bulanan, perubahan sesudah transaksi, batas per jenis pembiayaan dan konfigurasi off/on.

Usulan versi WANUSADA: ID revisi unik, predecessor, status, tanggal berlaku/pengesahan, dasar legal, waktu/aktor posting, snapshot per item. Versi resmi tidak diubah atau dihapus; versi perubahan baru merujuk pendahulu. Versi transaksi ditentukan oleh kebijakan waktu dan bukti, bukan kode terbesar. Perubahan pagu di bawah realisasi/komitmen membutuhkan jalur penanganan sesuai aturan, tidak menghapus transaksi. Revisi setelah perubahan pertama dan jenis luar biasa tidak di-hardcode sampai dasar lokal terverifikasi. Pagu dan laporan awal maupun perubahan tetap dapat dihasilkan as-of.

## 6. Alur penatausahaan — pembayaran, penerimaan, kas, pajak

```mermaid
flowchart TD
  A[Anggaran efektif] --> B{Jenis permintaan}
  B -->|Panjar| P[SPP panjar]
  B -->|Definitif| D[SPP dengan rincian dan bukti]
  B -->|Pembiayaan| F[SPP pembiayaan]
  DN[Daftar nominatif jika relevan] --> D
  P --> V[Verifikasi dan finalisasi]
  D --> V
  F --> V
  V --> G{Layak sesuai pagu dan status?}
  G -->|Tidak| R[Perbaiki atau tolak]
  R --> B
  G -->|Ya| C[Bukti pencairan]
  C --> X{Panjar?}
  X -->|Ya| J[SPJ dan bukti]
  J --> S[Pengembalian sisa jika ada]
  X -->|Tidak| K[Rekonsiliasi bukti pembayaran]
  J --> K
  S --> K
  D --> PT[Potongan pajak jika ada]
  J --> PT
  PT --> T[Setoran dan bukti pajak]
  T --> K
```

Contoh tunai M3: SPP panjar → penarikan bank dicatat pada mutasi → pencairan tunai → SPJ dan sisa panjar jika ada. Non-tunai pada tutorial Lahat menjelaskan finalisasi SPP lalu verifikasi portal bank; itu konteks interoperabilitas, bukan tahapan wajib seluruh kabupaten. Definitif tidak dipaksa melalui SPJ panjar. Pembiayaan tidak dikelompokkan sebagai belanja operasional. Draft, final, approval, paid, reversed adalah kandidat state konseptual; kode Ref_StatusSPP dan transisi aktual belum diperoleh. Uji perubahan setelah final, penguncian pencairan, void/refund, potongan dan retry tanpa pencairan ganda. FK pencairan ke SPP memungkinkan lebih dari satu No_Cek; multiplicity fisik tidak membuktikan bisnis mengizinkan partial payment.

```mermaid
flowchart LR
  E[Penerimaan eksternal] --> K{Kanal}
  K -->|Tunai| T[Kas tunai]
  K -->|Bank| B[Rekening desa]
  T -->|Setoran internal| B
  B -->|Mutasi internal| T
  T --> C[Pencocokan kas]
  B --> C
  X[Bukti arus kas, pajak, pengembalian] --> C
  C --> M{Saldo dan dokumen cocok?}
  M -->|Tidak| D[Daftar selisih dan koreksi sah]
  D --> C
  M -->|Ya| L[Penutupan bulanan]
  L --> P[Arsip laporan dan berita acara]
```

Pisahkan event ekonomi dari pergerakan antar-rekening. Setoran kas tunai ke bank tidak menambah pendapatan dan mutasi internal tidak menambah belanja. Pengembalian sisa panjar, pengembalian belanja, dan SILPA adalah kejadian berbeda. Pajak dipotong berdasarkan bukti dan disetor; uji setoran sebagian/gabungan, potongan pajak dari dua dokumen berbeda, penyesuaian/reversal, status bukti pajak dan cutoff. XML merupakan format hasil ekspor, bukan sumber utama kewajiban. Untuk penutupan kas 2.0.8, materi memperlihatkan pemilihan bulan April mengunci April tanpa otomatis mengunci Januari–Maret; kunci admin merupakan langkah terpisah yang perlu diuji. Kandidat alur tutup: bandingkan buku pembantu bank dengan rekening koran, hitung kas tunai/panjar, pastikan pajak terutang, dokumentasikan selisih sah, buat laporan/berita acara, tutup bulan, simpan bukti dan identitas penutup. Periksa cakupan lock atas setiap jenis transaksi dan perubahan tanggal lama ke baru (dua periode).

## 7. Peta laporan dan kontrak rekonsiliasi

| Laporan/keluaran (kebutuhan riset) | Grain yang harus dipertahankan | Sumber kandidat dan bukti |
|---|---|---|
| RPJM/RKP | Desa, periode rencana, tahun sasaran, kegiatan, sumber | FormLapRPJMDesa; Ta_RPJM_* |
| APBDes/penjabaran, RAB awal/perubahan, DPA/DPPA/DPAL | Desa, TA, revisi, hierarki akun/kegiatan, sumber, item | FormLapAnggaran; Ta_AnggaranLog/Anggaran/Rinci, RAB/Rinci, Lanj_* |
| RAK awal/perubahan | Revisi, bulan, akun, kegiatan, sumber | Ta_Triwulan/Arsip; FormMenuRAK; M4/M5 perubahan hasil RAK |
| SPP, SPP-2, SPTB, bukti dan nominatif | No_SPP/rincian/jenis, penerima, dokumen, status dan tanggal | FormSPPKegiatan, DaftarNominatif; M2 tanda draft; patch M4 |
| Buku kas umum, pembantu bank/pajak/panjar; bukti kas | Desa, periode, rekening, sumber dana bila relevan, transaksi dan bukti | FormLapPenatausahaan, transaksi B06–B13; N1 Pasal 63–64; M3 |
| Realisasi APBDes/per sumber, laporan semester dan akhir tahun | Cutoff, revisi pembanding, rekening, kegiatan, sumber, desa | RptRekapDesa dan dependensi; struktur aktual laporan perlu sampel |
| Neraca/laporan aset dan saldo | Akun, jenis, tanggal akhir, cakupan desa | RptNeraca; Ta_SaldoAwal, Ta_Aset_Desa; ada path RTM RptNeraca_Desa pada F1, bukan template yang sudah dianalisis |
| Jurnal/buku besar dan saldo akhir | Baris jurnal, sumber event, akun, tanggal, nomor bukti, sisi nominal | Fn_SPJurnal → QrSP_Jurnal; 9 kolom keluaran S2; RptNeraca tidak terbukti memanggil jurnal tersebut |
| Capaian output dan pengawasan/kompilasi | Kegiatan, paket, sumber, tahap, desa dan TA | Ta_KegiatanOutput/RealOutput, SP_Situwassa (fungsi laporan belum dipastikan) |
| CaLK dan pertanggungjawaban/arsip | Dokumen, versi resmi, periode, angka yang direkonsiliasi | N1 dan keluaran finansial; isi format daerah dan formula menunggu sampel |

Kontrak Fn_SPJurnal pada metadata 2026: Kd_Source, Tahun, Kd_Desa, Tgl_Bukti, No_Bukti, Kd_Rincian, D_K, Debet, Kredit. Nilai money (19,4) di keluaran tidak membuktikan presisi seluruh sumber. Jangan hardcode Kd_Source, akun lawan, aturan korolari, filter posted, parameter RptNeraca/RptRekapDesa, atau formula SILPA berdasarkan query 2018. Ambil contoh output legal dari instansi uji, cocokkan multiset baris (termasuk duplikasi sah), debit/kredit per dokumen, agregat per akun/desa/tahun/sumber, perbedaan periode, dan total tiap subtotal laporan. Jangan hanya mencocokkan grand total.

## 8. Handoff

- [Matriks integritas dan tipe data](integrity-and-model.md) — kontrol dan rancangan kandidat.
- [Rencana uji batch](validation-plan.md) — skenario, bukti lulus, dan daftar kebutuhan verifikasi.
- Jangan menjalankan SQL Server kabupaten, memperbarui data resmi, memodifikasi Rust, membuat skema PostgreSQL baru, membuka koneksi bank, atau menggunakan MCP Memory pada batch riset ini.
