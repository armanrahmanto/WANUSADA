# Status proyek WANUSADA

Checkpoint: 19 Desember 2026 — rancangan awal v0.12.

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

## Usulan yang belum final
- Kandidat lisensi: PolyForm Noncommercial 1.0.0 dengan izin tambahan eksplisit untuk jasa berbayar, atau lisensi khusus yang sesuai. Naskah LICENSE, rincian batas teknis hosting/SaaS dan biaya pengembangan khusus, cakupan distribusi, hak atas kontribusi pihak lain dan mekanisme izin belum ditetapkan. Belum ada pemberian lisensi formal.
- Model penggunaan/pemeliharaan/tanaman per bidang atau area, periode dan sumber, tampilan GIS, akses/import data resmi serta lingkup minimum pilot. Analitik pertanian luas tetap kandidat ekspansi.
- Batas MVP/rilis fungsi pokok, alur kerja prioritas dan kriteria penerimaan belum dipilih. Backlog ekspansi tidak menetapkan urutan atau kewajiban implementasi.
- Desain katalog/struktur pasal, mekanisme pengumpulan dan review sumber resmi, pemantauan perubahan dan konsolidasi, pencarian/RAG, pilihan model AI dan prioritas pengembangan pustaka hukum. Belum ada korpus yang dikumpulkan atau status keberlakuan yang diverifikasi.
- Registry adapter/pemetaan versi SISKEUDES, identitas sumber, arsip/snapshot, proyeksi model APBDes stabil, aturan berversi dan prosedur migrasi. Versi aktual, struktur SQL Server, mapping dan aturan resmi belum diidentifikasi; jangan mengklaim kompatibilitas versi yang belum diuji.
- Skema metadata, audit append-only transaksional, versi profil/jabatan, aktor layanan dan kebijakan retensi rinci belum ditetapkan; referensi historis tidak boleh hilang akibat penonaktifan akun.
- Model konseptual individu terpisah dari status kependudukan, relasi silsilah berbasis graph, sumber per klaim dan review berkas waris; skema, alur verifikasi dan UI belum disepakati. Tidak ada penetapan hak waris otomatis.
- Topologi server lokal + server publik, Axum/Tokio, UI server-rendered/HTMX, PostgreSQL/PostGIS, driver SQL Server, Cargo workspace, Docker opsional; semua kandidat selain Rust dan target Windows/Linux belum final. Versi minimum OS, arsitektur CPU, dependensi dan packaging juga belum ditentukan.
- Lingkup rinci setiap modul, alur kerja jabatan, skema data, diagram final, prioritas iterasi, akses read-only produksi, jadwal sinkronisasi, kriteria penerimaan dan identitas visual.
- Batas pengamanan awal: akses produksi hanya baca dengan izin resmi; konektor menggunakan lingkungan percobaan sampai pemetaan dan pengujian selesai. Tidak ada akses atau transaksi perbankan dalam tahap awal.

## Kondisi aktual
- Belum ada kode, schema/migration, deployment, pengujian aplikasi atau connector yang telah diimplementasikan.
- Belum ada hasil audit SQL Server, bukti akses produksi, atau spesifikasi resmi API pembayaran.
- Rancangan konseptual: [docs/RANCANGAN_AWAL.md](docs/RANCANGAN_AWAL.md).
- Repository publik tidak menjadi tempat penyimpanan data administratif nyata.

## Titik lanjut
Diskusikan kebutuhan fungsional dan prioritas tiap modul, alur kerja perangkat desa, batas data internal/publik dan pemetaan data SISKEUDES. Tentukan satu unit kerja dengan definisi selesai sebelum implementasi. Jangan menganggap usulan dalam rancangan sebagai persetujuan untuk coding atau deployment.
