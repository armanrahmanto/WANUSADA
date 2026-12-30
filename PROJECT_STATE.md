# Status proyek WANUSADA

Checkpoint: 27 Desember 2026 — M1.5 aktif; lihat status aktual terakhir di akhir dokumen. Bagian sebelumnya merupakan riwayat keputusan.

## Disepakati dalam diskusi
- Nama WANUSADA: Wahana Administrasi Nusantara — Sistem Administrasi dan Data. Filosofi desa, kelapa dan lidi yang disatukan.
- Repository publik `armanrahmanto/WANUSADA`.
- Sistem informasi internal dan website publik merupakan dua aplikasi terpisah; konten publik dikelola melalui internal.
- Subsistem keuangan perlu sinkronisasi database SISKEUDES kabupaten. Kabupaten menggunakan NetBird; tersedia lingkungan SQL Server percobaan untuk penelitian.
- SISKEUDES Link/Bank Jateng dan payment gateway HIMBARA di luar lingkup implementasi awal; siapkan kemungkinan ekspansi.
- Rust ditetapkan untuk backend dan komponen inti; Windows dan Linux wajib didukung secara native. Antarmuka web, pemisahan internal/publik dan batas integrasi tetap berlaku.
- Kependudukan mencakup kematian historis walau tanpa NIK dengan sumber dan ketelitian tanggal, silsilah/waris yang dapat ditelusuri, kerabat luar desa dengan data parsial dan sumber, serta nama alias/perubahan nama.
- Setiap record bisnis/master pada database WANUSADA wajib mencatat waktu dan pelaku pembuatan serta modifikasi terakhir; identitas user permanen dan profil administratif lengkap/riwayatnya dipertahankan ketika akun dinonaktifkan, bukan dihapus. Audit historis dapat ditelusuri; kredensial dan sesi bukan bagian dari profil historis.
- Pengembangan awal SISKEUDES menggunakan versi aktual saat pengembangan. Wajib memfasilitasi perubahan skema dan prosedur yang tidak kompatibel lintas tahun, serta penyimpanan APBDes multi-tahun dan riwayat revisi yang tidak merusak data lama.
- Setelah sistem berjalan, rencanakan analisis reklasifikasi objek anggaran yang berpindah bidang/hierarki agar data lama dapat dibandingkan menurut struktur acuan aktif saat program/laporan dibuka. Ini ekspansi, bukan implementasi awal. Simpan struktur historis asli sejak awal dan jangan mengubah data resmi.
- Pustaka hukum menghimpun teks peraturan yang berlaku dan relevan untuk yurisdiksi desa sebagai referensi AI dalam menyusun/telaah produk hukum agar menghindari pertentangan dengan ketentuan yang berlaku dan lebih tinggi. Sumber resmi, status keberlakuan, riwayat versi dan review diperlukan; AI tidak mengesahkan produk hukum.
- Dahulukan fungsi pokok administrasi desa yang dapat dipakai. Workflow Engine, kalender kewajiban, Document Engine, kesejahteraan sosial, Pilkades, BUMDes, PBB, infrastruktur, pengaduan, migrasi/pertukaran data luas, pencarian universal dan rekonstruksi temporal merupakan kandidat ekspansi setelah fungsi pokok berjalan; bukan syarat rilis pertama. Kemampuan dasar yang memang diperlukan fungsi pokok tetap dapat diimplementasikan pada lingkup yang disetujui.
- Pertanahan mencakup data resmi dari pemerintah di atas desa sesuai akses sah, serta kondisi/pemanfaatan aktual, tanaman yang ditanam dan penanggung jawab pemeliharaan/pengelolaan. Pisahkan informasi lapangan dari status hak/kepemilikan resmi; pertahankan sumber dan histori.
- Kebijakan lisensi (klarifikasi): Penggunaan, distribusi gratis dan modifikasi untuk kepentingan desa sendiri dimaksudkan bebas. Pihak ketiga boleh menerima pembayaran jasa nyata (instalasi, konfigurasi, pelatihan, pendampingan dan pemeliharaan) tanpa meminta izin pemegang hak, sepanjang biaya tersebut bukan penjualan atau biaya lisensi WANUSADA maupun versi turunannya yang disamarkan sebagai jasa. Penjualan aplikasi atau versi modifikasinya oleh pihak ketiga tetap memerlukan izin tertulis pemegang hak. Tujuan pembatasan adalah mencegah desa dibebani harga aplikasi yang mahal, bukan melarang tenaga profesional dibayar. Repo tetap publik; model source-available, bukan open source menurut OSI.
- Sekarang hanya dokumentasi konseptual; pengembangan selanjutnya dibahas kemudian.

- Kebijakan hosting/SaaS yang disepakati: Hosting biasa (penyediaan infrastruktur server, penyimpanan, backup dan jasa teknis bagi instalasi WANUSADA yang dikelola untuk desa) boleh berbayar tanpa izin khusus, tanpa pembatasan tarif/keuntungan jasa nyata. Sebaliknya, pihak ketiga yang menawarkan WANUSADA atau turunannya sebagai layanan Software as a Service (SaaS) wajib memperoleh izin tertulis pemegang hak, termasuk apabila tarifnya disebut biaya hosting atau jasa. Pembeda: hosting menyediakan infrastruktur untuk instalasi desa; SaaS menawarkan aplikasi WANUSADA yang dioperasikan penyedia sebagai layanan kepada pelanggan. Biaya aplikasi/lisensi harus dipisahkan secara transparan dari jasa; pungutan lisensi tanpa izin dilarang. Desa harus dapat memperoleh salinan data miliknya secara aman dan memindahkan sistem ke server sendiri atau penyedia lain; vendor lock-in yang sengaja menghambat perpindahan dilarang. Hak akses data dan perlindungan kerahasiaan tetap berlaku.

- Status proyek dan pengecualian pemerintah (keputusan pengguna): Arman Rahmanto menyatakan WANUSADA adalah proyek pribadinya yang disumbangkan untuk kepentingan pemerintahan. Instansi pemerintah pada semua tingkat boleh menggunakan dan mengembangkan WANUSADA untuk penyelenggaraan tugas pemerintahan tanpa izin individual atau biaya lisensi, termasuk layanan yang benar-benar diselenggarakan instansi pemerintah untuk pemerintah lain atau masyarakat. Pengecualian ini tidak menjadi izin otomatis bagi penyedia SaaS pihak ketiga hanya karena pelanggannya adalah pemerintah. Sumbangan manfaat/penggunaan tidak diasumsikan sebagai pengalihan hak cipta; status dan dokumentasi hak tetap perlu diverifikasi khususnya sebelum menerima kontribusi atau menerbitkan izin komersial atas hak pihak lain.
- Publikasi modul tambahan (keputusan pengguna): Modul tambahan yang dikembangkan khusus sebagai bagian, perluasan atau modul integrasi WANUSADA di luar repositori utama wajib mempublikasikan kode sumbernya pada repositori publik GitHub atau platform repositori publik setara. Tidak wajib menggabungkannya ke repositori utama. Kewajiban berlaku juga untuk modul yang dibuat untuk penggunaan internal instansi/desa; tidak ada pengecualian publikasi hanya karena pemakaian belum didistribusikan. Publikasi tidak mencakup data warga, data keuangan nonpublik, rahasia, kredensial atau konfigurasi sensitif; gunakan data sintetis/contoh. WCL v1.0 Pasal 6 menetapkan publikasi sebelum penggunaan operasional atau distribusi pertama, mana yang lebih dahulu, dan untuk setiap versi berikutnya; gunakan WCL v1.0 atau lisensi kompatibel yang disetujui tertulis. Perubahan inti internal yang bukan modul tambahan tidak wajib dipublikasi, tetapi distribusi eksternal mewajibkan publikasi kode sumber terkait. Dependensi atau perangkat lunak generik independen tidak otomatis tercakup.

- Pemilik proyek menyetujui penggunaan lisensi khusus WANUSADA Community License (WCL) v1.0. Naskah LICENSE diterbitkan dengan ketentuan implementasi publikasi, distribusi, hosting/SaaS, hak data, izin komersial dan pengakhiran; versi ini belum ditelaah penasihat hukum.

- Portal pelayanan terbuka bagi penduduk maupun nonpenduduk; verifikasi identitas dilakukan operator desa dan tidak mensyaratkan status penduduk. Akun, Individu, status kependudukan dan kewenangan layanan dipisahkan. Pemohon dapat berbeda dari subjek surat; silsilah membantu verifikasi hubungan keluarga, tetapi bukan pemberian hak otomatis. Portal memfasilitasi login beberapa penyedia media sosial; satu akun WANUSADA dapat ditautkan ke beberapa penyedia secara aman. Rincian tercatat dalam bagian Portal Publik v0.15 pada rancangan awal.

## Usulan yang belum final
- Hosting portal murah/gratis (Cloudflare Pages/Workers + Static Assets, D1, Turnstile dan opsi penyimpanan/cache); tetap terpisah dari internal dan menjaga deployment/migrasi alternatif. Kuota, syarat, biaya, regulasi pemerintah dan lokasi data belum diverifikasi untuk pilot. Usulan fitur aspirasi/usulan, pengaduan, buku tamu digital/QR, integrasi Facebook Page, permohonan surat online dan status; urutan implementasi belum ditetapkan. Provider login, pemulihan akun, model verifikasi operator, dasar perwakilan per layanan, penyimpanan data minimum, desain antrean offline, API dan kriteria penerimaan rinci perlu dipilih sebelum implementasi.
- Tindak lanjut lisensi: telaah hukum Indonesia dan pencatatan lisensi bila relevan; verifikasi kepemilikan hak atas kontribusi, mekanisme izin komersial dan CLA terpisah jika diperlukan. Kasus managed hosting yang meragukan dapat dimintakan klarifikasi. Jangan menganggap kepemilikan kontribusi atau kewenangan komersial otomatis.
- Model penggunaan/pemeliharaan/tanaman per bidang atau area, periode dan sumber, tampilan GIS, akses/import data resmi serta lingkup minimum pilot. Analitik pertanian luas tetap kandidat ekspansi.
- Batas MVP/rilis fungsi pokok, alur kerja prioritas dan kriteria penerimaan belum dipilih. Backlog ekspansi tidak menetapkan urutan atau kewajiban implementasi.
- Desain katalog/struktur pasal, mekanisme pengumpulan dan review sumber resmi, pemantauan perubahan dan konsolidasi, pencarian/RAG, pilihan model AI dan prioritas pengembangan pustaka hukum. Belum ada korpus yang dikumpulkan atau status keberlakuan yang diverifikasi.
- Registry adapter/pemetaan versi SISKEUDES, identitas sumber, arsip/snapshot, proyeksi model APBDes stabil, aturan berversi dan prosedur migrasi. Versi aktual, struktur SQL Server, mapping dan aturan resmi belum diidentifikasi; jangan mengklaim kompatibilitas versi yang belum diuji.
- Skema metadata, audit append-only transaksional, versi profil/jabatan, aktor layanan dan kebijakan retensi rinci belum ditetapkan; referensi historis tidak boleh hilang akibat penonaktifan akun.
- Model konseptual individu terpisah dari status kependudukan, relasi silsilah berbasis graph, sumber per klaim dan review berkas waris; skema, alur verifikasi dan UI belum disepakati. Tidak ada penetapan hak waris otomatis.
- Topologi server lokal + server publik, Axum/Tokio, UI server-rendered/HTMX, PostgreSQL/PostGIS, driver SQL Server, Cargo workspace, Docker opsional; semua kandidat selain Rust dan target Windows/Linux belum final. Versi minimum OS, arsitektur CPU, dependensi dan packaging juga belum ditentukan.
- Lingkup rinci setiap modul, alur kerja jabatan, skema data, diagram final, prioritas iterasi, akses read-only produksi, jadwal sinkronisasi, kriteria penerimaan dan identitas visual.
- Batas pengamanan awal: akses produksi hanya baca dengan izin resmi; konektor menggunakan lingkungan percobaan sampai pemetaan dan pengujian selesai. Tidak ada akses atau transaksi perbankan dalam tahap awal.

## Kondisi historis sebelum M1
- Belum ada kode, schema/migration, deployment, pengujian aplikasi atau connector yang telah diimplementasikan.
- Belum ada hasil audit SQL Server, bukti akses produksi, atau spesifikasi resmi API pembayaran.
- Rancangan konseptual: [docs/RANCANGAN_AWAL.md](docs/RANCANGAN_AWAL.md).
- Repository publik tidak menjadi tempat penyimpanan data administratif nyata.

## Titik lanjut
Diskusikan kebutuhan fungsional dan prioritas tiap modul, alur kerja perangkat desa, batas data internal/publik dan pemetaan data SISKEUDES. Tentukan satu unit kerja dengan definisi selesai sebelum implementasi. Jangan menganggap usulan dalam rancangan sebagai persetujuan untuk coding atau deployment.


## Konsolidasi M0.1 (26 Desember 2026)
- Issue #1–#3 telah dihimpun dalam rancangan v0.16; tetap terbuka sebagai backlog implementasi.
- Persyaratan fundamental: offline-standalone, server/database mandiri per desa, AI dan akses online opsional; federasi tidak perlu dibangun sekarang.
- Media Server independen secara logis, awalnya satu laptop bersama Core/database; file UUID stabil, filesystem, volume bertahap, kompresi dokumen tetap berwarna dan menjaga bukti asli.
- ActivityID, Android offline, OCR, perencanaan, regulasi, pelaporan dan MCP merupakan cakupan lanjutan; detail teknologi dan MVP belum final.
- Titik lanjut: M0.3, pemilihan teknologi dan database. Belum ada implementasi.


## M0.2 — Disepakati
- Modular Monolith Rust, satu Core dan satu database operasional per desa; modul internal memanggil fungsi Rust langsung.
- Media Server dan portal publik independen; adapter SISKEUDES internal, Android client offline, MCP opsional. Portal memiliki database terpisah.
- Deployment satu laptop dahulu, Media Server/database dapat dipindah bertahap. Kapasitas belum diuji. Tidak perlu Kubernetes, Redis, broker eksternal atau distributed database pada awalnya.
- Framework, database dan detail implementasi belum final. Titik lanjut M0.3.


## M0.3 — Keputusan database (26 Desember 2026)
Pemilik proyek menetapkan PostgreSQL sebagai database utama operasional WANUSADA, satu database mandiri per desa, mendukung operasi offline. Keputusan ini menggantikan status kandidat PostgreSQL pada bagian sebelumnya. PostGIS untuk GIS tetap kandidat penambahan saat diperlukan; SQL Server SISKEUDES tetap sumber resmi dengan adapter baca sesuai izin. Framework, driver, versi PostgreSQL, konfigurasi dan teknologi lain belum ditetapkan. M0.3 masih berlangsung; belum ada implementasi.


## M0.3 — Frontend disepakati (26 Desember 2026)
Pemilik proyek menyetujui HTML + CSS + HTMX + Askama dengan server-side rendering dan partial HTML update. Pisahkan template presentasi, gaya CSS terpusat (CSS Variables), JavaScript bersama, logika domain Rust dan data PostgreSQL. Layout/header/sidebar tetap; navigasi, pencarian, pagination dan formulir memperbarui fragmen yang diperlukan. Aset CSS/JS/font/ikon lokal, cache HTTP dengan versi aset, tanpa CDN atau internet wajib. JavaScript tambahan hanya untuk kebutuhan khusus seperti GIS/grafik. Tidak perlu SPA React/Vue/Angular atau Node.js sebagai prasyarat build awal. Template Askama dikompilasi bersama Rust. Struktur frontend/templates (layout, pages, partials) dan static (app.css, app.js, htmx, ikon) merupakan acuan, dibuat sesuai kebutuhan. Otorisasi dan validasi tetap di server untuk setiap permintaan, termasuk fragmen; navigasi mendukung URL langsung dan riwayat browser. Belum ada implementasi atau benchmark. Axum, Tokio, SQLx, Tiberius dan dependensi lain masih kandidat sampai ditetapkan. Titik lanjut M0.3: framework backend dan driver database.


## M0.3 — Stack backend ditetapkan; tahap selesai (26 Desember 2026)
Pemilik proyek menyetujui Axum, Tokio, SQLx untuk PostgreSQL (SQL langsung, tanpa ORM), Tiberius untuk SQL Server SISKEUDES, Serde dan Cargo. Bersama Rust, PostgreSQL dan HTML/CSS/HTMX/Askama yang telah disepakati, ini menjadi stack dasar. Tidak mewajibkan Redis, Kubernetes, Node.js atau broker eksternal pada tahap awal. Query dipisahkan dari presentasi dan logika domain; gunakan parameter binding dan transaksi sesuai kebutuhan. Versi dependensi, kompatibilitas lisensi, driver dengan versi aktual SISKEUDES, build native Windows/Linux dan performa belum diverifikasi; lakukan sebelum/ketika implementasi terkait disetujui. PostGIS, OCR, multimedia tetap kandidat sesuai kebutuhan. Tidak ada implementasi. M0.3 selesai pada tingkat pemilihan teknologi dasar. Titik lanjut M0.4: model data induk dan relasi antarmodul.


## M0.4.1 — Standar database disepakati (26 Desember 2026)
- UUIDv7 untuk identitas entitas bisnis utama; integer/kode tetap boleh untuk referensi sederhana. NIK bukan primary key. Nama tabel/kolom/source code bahasa Inggris snake_case, istilah resmi Indonesia dipertahankan; UI Indonesia.
- PostgreSQL UUID, VARCHAR(16) untuk NIK/KK, TEXT untuk nama, DATE untuk tanggal lengkap, TIMESTAMPTZ untuk waktu, NUMERIC untuk luas/volume, BOOLEAN untuk status biner, JSONB hanya metadata fleksibel. Tanggal historis parsial memiliki ketelitian tersendiri.
- Nilai moneter menggunakan NUMERIC tanpa typmod presisi/skala tetap (dalam batas PostgreSQL), bukan FLOAT/DOUBLE/MONEY. BigDecimal melalui SQLx; desimal API sebagai string. Referensi core.units_of_value: id UUID, code TEXT, name TEXT, category TEXT, decimal_places INTEGER; identitas aset tidak hanya simbol (crypto dapat memerlukan jaringan/kontrak). Pisahkan kuantitas/nilai asli dan satuan dari valuasi historis, mata uang acuan, kurs/harga, waktu, sumber dan metode. IDR default administrasi desa; pertahankan angka resmi SISKEUDES. Fleksibilitas penyimpanan bukan izin transaksi crypto atau aset lain. Mesin kurs realtime dan akuntansi multi-currency bukan syarat MVP.
- Satu database operasional, schema domain core, population, land, finance, planning, activity, document, asset, legal, integration, audit, media (referensi administratif file; Media Server tetap mengelola file). Buat sesuai kebutuhan, bukan semua sekaligus. JOIN/FK/transaksi lintas schema diperbolehkan.
- Metadata created_at/by, updated_at/by pada record bisnis/master yang berubah; audit tindakan penting, akun nonaktif tetap tersimpan, snapshot dokumen terbit, kebijakan penghapusan per domain. Pertahankan sumber dan histori.
- M0.4.1 selesai secara konseptual; belum ada DDL, kode atau pengujian. Titik lanjut M0.4.2 individu, kependudukan dan silsilah.


M0.4.2: keputusan konseptual individu, alamat KTP/KK vs aktual dan histori, jam lahir, silsilah, redundansi terkendali lintas domain, pemilihan berbasis aturan/snapshot, profil opsional pendidikan/pekerjaan/skill/disabilitas dicatat dalam RANCANGAN_AWAL. Tidak ada implementasi. Lanjut M0.4.3 wilayah, organisasi dan jabatan.


M0.4.3 disetujui: wilayah hierarkis, organisasi generik, jabatan/keanggotaan temporal, ringkasan terkendali dan validasi rangkap jabatan berbasis regulasi. Lanjut M0.4.4 pengguna, kewenangan dan audit. Belum implementasi.


M0.4.4 disetujui: RBAC bercakupan, autentikasi lokal offline, delegasi temporal, audit selektif, cache izin lokal dan pemulihan administrator lokal. Lanjut M0.4.5 pertanahan dan aset. Belum implementasi.


M0.4.5 disetujui: pertanahan/aset, budidaya, satuan, peta multisumber historis, rekonsiliasi dan PostGIS saat modul pemetaan diimplementasikan. Lanjut M0.4.6 aktivitas, persuratan dan dokumen. Belum implementasi.


M0.4.6 disetujui: ActivityID, aktivitas temporal, persuratan, penomoran berbasis regulasi berversi, snapshot, arsip fisik/digital, OCR dan Android offline. Lanjut M0.4.7 relasi antarmodul. Belum implementasi.


M0.4.7 disetujui; M0.4 struktur data konseptual selesai. Lanjut M0.5 integrasi SISKEUDES. Belum implementasi.


## Status M0.5 — Ditunda (26 Desember 2026)
Atas keputusan pengguna, penyesuaian SISKEUDES dan sistem keuangan ditunda sampai database aktual di laptop tersedia. Pertahankan rancangan sebelumnya; jangan mengasumsikan nama tabel, kolom, relasi atau query sumber. M0.5 belum selesai dan bukan dibatalkan. Lanjut M0.6 penetapan lingkup MVP modul non-keuangan; belum ada persetujuan implementasi.


M0.6 disetujui 26 Desember 2026. MVP M1–M4; M7 pemilihan dapat dipercepat setelah M2 untuk Pilkades, sesuai dependensi aktual. M0.5 tetap ditunda. Lanjut M0.7 finalisasi konseptual; implementasi belum disetujui.


M0.7 disetujui 26 Desember 2026. Rancangan konseptual selesai kecuali M0.5 yang ditunda. Berikutnya M1 fondasi; sebelum coding sesuaikan AGENTS.md dengan otorisasi implementasi eksplisit. Belum ada implementasi.

## M1.1 — Fondasi awal (26 Desember 2026)
Pemilik mengotorisasi M1; AGENTS diperbarui b5ce9e1. Workspace Cargo, crate wanusada-core, entry point versi dan .gitignore dibuat hingga 409b09b. Belum ada backend HTTP/database. Build belum dijalankan karena toolchain lokal tidak tersedia. Berikutnya verifikasi build native Linux/Windows dan lanjut konfigurasi backend. Effort Instant sampai izin eksplisit Medium; gunakan MCP Memory secara selektif. M0.5 tetap ditunda.

## M1.5 — Rekonsiliasi 27 Desember 2026
- Baseline kode 751567491da29a8fb5821049833b1c6acbc1b0e2 (26 Desember); Native build #38 success, run 51921876207. Runtime PostgreSQL belum diverifikasi dalam rekonsiliasi ini.
- Migration 0006: periode organisasi, alokasi keterwakilan, keanggotaan dan relasi jabatan. Migration 0007: validasi periode keanggotaan terhadap periode organisasi serta jabatan terhadap keanggotaan.
- Temuan terbuka: perubahan periode induk atau persyaratan jabatan dapat membuat relasi anak yang sudah ada tidak konsisten; validasi 0007 hanya berjalan pada perubahan record anak. Perlu audit constraint, migration tambahan dan tes regresi PostgreSQL sebelum M1.5 dinyatakan selesai.
- M0.5 tetap ditunda; M1.5 belum selesai. Effort Instant, unit kerja kecil. Tidak ada perubahan kode pada rekonsiliasi ini.

## M0.5 — Referensi codec legacy V209 (29 Desember 2026)
- Pemilik mengotorisasi referensi Python khusus kolom Password; lihat [legacy/siskeudes](legacy/siskeudes/README.md). Bukan integrasi runtime atau perubahan stack Rust. Offset aktual tetap di luar repo publik, hanya melalui profil lokal berizin.
- Pengujian lokal: 8 unit test sintetik lulus; aritmetika byte cocok dengan sumber JavaScript untuk 258 input sintetis. Kecocokan database/driver aktual belum teruji. Tidak ada akses produksi atau penulisan data SISKEUDES. M0.5 lainnya tetap ditunda.
## M0.5 — Audit interoperabilitas SISKEUDES 2026 (30 Desember 2026)
- Referensi penelitian: [legacy/siskeudes/2026-audit](legacy/siskeudes/2026-audit/README.md). Baseline main 9dbf1decd94f3dd643df870247bca5d1735f2d62 (merge PR #8). Bukti: metadata pemilik, arsip query 2018 dan analisis statis V21; 92 trigger aktif pada 90 tabel, 16 parameter procedure, 83 dependensi. Fn_SPJurnal tanpa parameter memiliki 19 tabel sumber identik dengan jurnal historis, QrSP_Jurnal merujuknya; keluaran 2026 identik secara struktur, belum diuji nilainya.
- Query pemeriksaan read-only dan dokumentasi algoritma historis/kandidat validator tersedia; kode trigger asli terenkripsi tidak diperoleh. Tidak ada data operasi/kredensial, kode runtime, migrasi, akses DB langsung, pembongkaran kontrol, maupun uji SQL produksi. M0.5 implementasi tetap ditunda; M1.5 tidak berubah.
- Verifikasi berikutnya: salinan SQL Server lokal berizin dan fixture sintetis; uji keluaran jurnal sebagai multiset, rekonsiliasi per dokumen/akun/sumber dana dan laporan resmi, lalu validasi aturan bisnis serta perilaku trigger. Workspace VPS inspect tidak tersedia (CONTEXT_UNAVAILABLE); publikasi dokumentasi melalui PR terpisah tanpa sinkronisasi runtime. Jangan mengeksekusi procedure dengan parameter tebakan atau memindai function seluruh DB produksi.

## M0.5 — Snapshot schema referensi 2026 (30 Desember 2026)
- Pemilik menyetujui arsip [schema metadata dan DDL referensi](legacy/siskeudes/2026-audit/schema/README.md) setelah merge PR #10 (baseline main b47751f6e3dd2770bff1f30faf2173548146a798). Hasil: 112 tabel + 1 view; 1025 kolom (1016 tabel + 9 view); 96 PK, 3 UNIQUE, 59 FK/77 pasangan, 155 entri index (139 index + 16 heap), 3 IDENTITY. Metadata sys_columns, sys_identity_columns, sys_foreign_key_columns memverifikasi pasangan dan posisi kolom. Nilai identity terakhir dan data sensitif tidak diarsipkan.
- Validasi lokal `python3 validate_reference.py` PASS (struktur/relasi/count DDL). DDL rekonstruksi guarded untuk DB uji kosong; belum dieksekusi SQL Server, tidak mencakup view/function/trigger/procedure asli, opsi fisik lengkap, data/izin. Tidak ada perubahan runtime, migrasi PostgreSQL, atau penulisan DB resmi; M0.5 implementasi tetap ditunda, M1.5 tidak berubah.
- Next: uji schema pada SQL Server terisolasi berizin, bandingkan katalog hasil dengan CSV, pakai fixture sintetis dan rekonsiliasi laporan. Inspect workspace VPS CONTEXT_UNAVAILABLE; tidak melakukan mutasi workspace, kompilasi Rust tidak diperlukan untuk dokumentasi ini.

## M0.5 — Analisis template laporan V21 (30 Desember 2026)
- Pemilik menyetujui arsip metadata [template laporan](legacy/siskeudes/v21-report-analysis/README.md). Baseline main 75e23fd1ffbe754a4337d2833258ecfa56c6880e; 129 RTM, 9 XLSX, 1.634 kandidat Source RAP (809 OnCalc), 51 query internal Ta_Pemda dengan predikat placeholder selalu salah; 318 nama field unik ter-normalisasi (193 cocok nama kolom snapshot, 125 tidak). Versi sama dengan executable menurut pemilik, belum diverifikasi independen.
- 12 unit test Python lokal PASS (konsistensi CSV/schema dan fixture aritmetika sintetis); belum menguji eksekusi RAP/Excel, runtime, database atau hasil laporan resmi. DDL lokal berhasil dijalankan menurut pemilik (jumlah objek dilaporkan cocok; detail katalog belum dibandingkan). Tidak ada template/binary asli, kode RAP/SQL mentah, data sensitif, akun, token, perubahan Rust atau migrasi. Tidak ada kompilasi Rust karena dokumentasi/static-only. M0.5 implementasi tetap ditunda.
- Berikutnya: verifikasi dataset dan query runtime di salinan SQL Server terisolasi berizin, uji kontrak field/kelompok/reset/rekonsiliasi laporan. Tidak melakukan mutasi workspace VPS; inspeksi baca PROJECT_STATE berhasil. Jangan mengeksekusi Fn_SPJurnal tanpa parameter pada produksi.

## M0.5 — Peta proses bisnis SISKEUDES TA 2026 (30 Desember 2026)
- Baseline main `75e23fd1ffbe754a4337d2833258ecfa56c6880e` (koreksi DDL collation); Native build #88 `52606205023` success. [Peta bisnis](legacy/siskeudes/2026-audit/business-process/README.md), [integritas dan model kandidat](legacy/siskeudes/2026-audit/business-process/integrity-and-model.md), [30 skenario uji batch](legacy/siskeudes/2026-audit/business-process/validation-plan.md): 20 kelompok proses, 14 invariants, peta alur, mapping form/schema dan laporan kandidat; sumber BPKP TA 2026, panduan 2.0.8, tutorial Lahat dan catatan patch. Query 2018 khusus backward compatibility/migrasi, bukan aturan bisnis 2026. Manual lengkap 2026, patch executable persis, template dan hasil laporan aktual belum terverifikasi.
- Pemeriksaan dokumenter: CSV katalog 112 tabel/1 view, 1.025 kolom; semua 64 nama tabel eksplisit yang diperiksa cocok (notasi grup Ta_RPJM_* bukan nama tabel); 59 FK NO ACTION; kandidat relasi implisit dan tipe data diarsipkan. Semua uji bisnis/SQL dan benchmark NOT RUN; tidak ada coding, build tambahan, migrasi, akses bank atau DB produksi. Workspace inspect isi file berhasil, Git status gagal (internal error); workspace tidak disinkronkan atau dimutasi.
- Kebijakan sementara pemilik: jangan gunakan MCP Memory WANUSADA agar scope TradingSystem tidak terganggu; gunakan GitHub dan PROJECT_STATE.md sebagai checkpoint. Medium diizinkan untuk analisis kompleks. M0.5 implementasi masih ditunda, M1.5 tidak berubah. Next: konfirmasi versi dan template/output laporan simulasi, uji DDL di SQL Server terisolasi berizin, batch fixture anggaran dan penatausahaan, rekonsiliasi laporan; baru usulkan kontrak model PostgreSQL.

## 2026-12-30 — M0.5 finance database design v0.1 (review)

- User authorized starting design; canonical candidate model: [docs/FINANCE_DATABASE_DESIGN.md](docs/FINANCE_DATABASE_DESIGN.md). Stable IDs, immutable effective budget/RAB snapshots, protected realization/commitment, funding package and annual rules; RKPDes/SSH before SISKEUDES release, monthly RAK/forecast, evidence/SPP/panjar, tax/refund/reconciliation, swadaya and scoped MCP.
- References: existing foundation migrations 0001–0004 and SISKEUDES 2026 schema metadata; 2018 history only. Proposed logical tables/decimal scales and rule scope await review; legal limits and official posting/form semantics must be verified before DDL.
- Validation: design review and reference inspection only; 26 acceptance fixtures specified, not executed. VPS MCP-SSH CONTEXT_UNAVAILABLE; no runtime change, migration, Rust compilation, or official DB write. M1.5 status unchanged.
- Next: physical ERD + DDL candidate for annual masters, activities/funding and budget revisions after review; run isolated fixture tests only after implementation authorization. No merge or deployment assumed.

- Owner decision (same review): one PostgreSQL database per village for all fiscal years (no annual DB/schema/table cloning); year lifecycle, stable cross-year master, versioned annual reference, explicit carry-forward/refund lineage and year-scoped imports. Added F19–F21. No migration executed.

- Owner requirement: REF and activity/account hierarchy/eligibility may vary annually or within the year. Added immutable reference releases/bundle, versioned classification and eligibility binding, reviewed crosswalk and provisional-to-official mapping in finance design section 3.1, F22–F24 and AGENTS policy. Logical proposal only; official REF/data-level mapping and SQL constraints await verification/DDL.

- Owner decision: multi-year analytical reports use the verified official REF of the current fiscal year as default target, not latest filtered year/provisional next year. Pin bundle/crosswalk/report date; preserve source totals and unresolved classification, original official yearly reporting unchanged. F25–F26 specified, not executed; no runtime/migration change.

## 2026-12-30 — Checkpoint pause: finance design v0.1 merged

- PR #15 merged by owner instruction into main: `3b5710cdea005b90961c6cc53fc22ef5f59bf251` (reviewed head `1c9afe615f6282e27fc275275c4c15364052cf71`). Native build CI run 52712893458 on PR head: SUCCESS. No financial migrations, runtime/deployment or official database writes; 26 financial acceptance cases specified, NOT RUN.
- Decisions: one PostgreSQL DB per village across years; immutable annual/in-year REF releases and hierarchy/eligibility bindings; analytical multi-year reporting uses verified current-year REF with pinned crosswalk, original annual legal classifications preserved. RKPDes/SSH independent of annual SISKEUDES availability; approved budget history and realized/committed amounts protected.
- Pause requested by owner. M1.5 unchanged; M0.5 logical design recorded, implementation not authorized by this checkpoint. Next: reconcile workspace/HEAD, verify current REF and official legal/posting semantics, then physical ERD and staged DDL candidate for annual masters, RKPDes, activities/funding and APBDes after owner resumes. No MCP Memory scope changes or workspace mutation in this session.
