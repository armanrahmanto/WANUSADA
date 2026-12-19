# WANUSADA

**Wahana Administrasi Nusantara — Sistem Administrasi dan Data**

> Berakar pada Desa, Tumbuh dalam Kesatuan.

WANUSADA adalah gagasan sistem informasi terpadu pemerintahan desa. Tujuannya adalah mengurangi penginputan berulang, menertibkan administrasi, menghubungkan data dan dokumen, serta memudahkan pelayanan masyarakat.

## Filosofi nama

- **WANU**: Wahana Administrasi Nusantara; wanu juga bermakna desa dalam bahasa Jawa.
- **SADA**: Sistem Administrasi dan Data; sada (lidi) mengingatkan pada pohon kelapa yang akrab dengan kehidupan pedesaan Nusantara.
- Lidi yang dihimpun dan diikat melambangkan modul-modul mandiri yang bekerja sebagai satu sistem. Pohon kelapa menginspirasi kemandirian, ketangguhan dan manfaat bagi masyarakat.

Sistem dirancang agar dapat digunakan berbagai desa, dengan Desa Kebondalem, Kecamatan Kutoarjo, Kabupaten Purworejo sebagai calon implementasi pertama. Identitas desa tidak boleh dikunci dalam kode.

## Gambaran sistem

- Sistem internal Pemerintah Desa, dengan akses sesuai kewenangan.
- Website publik terpisah, dikendalikan dari sistem internal.
- Integrasi data keuangan SISKEUDES melalui koneksi yang sah dan terbatas, berpatokan pada versi aktual saat pengembangan dengan adaptasi lintas versi serta riwayat APBDes multi-tahun/revisi.
- Arsitektur modular, dengan dukungan operasi internal pada saat internet terputus.
- Backend dan komponen inti menggunakan Rust, dengan dukungan deployment native pada Windows dan Linux. Antarmuka web dapat diakses melalui browser.
- Registrasi individu, termasuk sejarah kematian, alias, silsilah dan kerabat di luar desa, dengan sumber informasi dan dukungan administrasi waris.
- Metadata pencipta/perubahan dan audit lintas modul, dengan identitas pengguna historis yang dipertahankan meskipun akun dinonaktifkan.
- Basis pengetahuan hukum berupa naskah peraturan yang dapat dicari, riwayat keberlakuan dan referensi untuk asistensi penyusunan/telaah produk hukum desa oleh AI.
- Pertanahan menghubungkan catatan resmi bidang dengan informasi lapangan, penggunaan, tanaman dan penanggung jawab pemeliharaan beserta riwayat dan sumber.
- Ruang ekspansi untuk SISKEUDES Link dan integrasi perbankan; tidak termasuk implementasi tahap awal.

## Dokumentasi

- [Rancangan awal v0.13](docs/RANCANGAN_AWAL.md): arsitektur, modul, alur data, integrasi, keamanan dan rencana pekerjaan.
- [Status proyek](PROJECT_STATE.md): keputusan yang sudah disepakati, hal yang masih diusulkan, dan checkpoint.
- [Pedoman pengembangan](AGENTS.md): batas kewenangan, konsistensi pekerjaan, dan keamanan repo publik.

**Status:** tahap konseptual, belum ada aplikasi yang berjalan. Prioritas pertama adalah fungsi pokok administrasi desa yang dapat dipakai; kandidat ekspansi tercatat dalam backlog dan bukan syarat rilis awal. Rancangan teknis belum final dan perubahan dilakukan setelah pembahasan dengan pemilik proyek.

Repo ini bersifat publik. Jangan menyimpan data pribadi warga, data keuangan nonpublik, database operasional, kredensial, atau dokumen rahasia. Status publik tidak dengan sendirinya memberikan lisensi penggunaan kode.

## Kebijakan lisensi (arah yang disepakati)

Arman Rahmanto menyatakan WANUSADA adalah proyek pribadinya yang disumbangkan untuk kepentingan pemerintahan. Instansi pemerintah pada semua tingkat boleh menggunakan dan mengembangkan WANUSADA untuk penyelenggaraan tugas pemerintahan tanpa izin individual atau biaya lisensi, termasuk layanan yang benar-benar diselenggarakan instansi pemerintah untuk pemerintah lain atau masyarakat. Pengecualian ini tidak menjadi izin otomatis bagi penyedia SaaS pihak ketiga hanya karena pelanggannya adalah pemerintah. Sumbangan manfaat/penggunaan tidak diasumsikan sebagai pengalihan hak cipta; status dan dokumentasi hak yang sebenarnya tetap perlu diverifikasi sebelum naskah lisensi final.

Penggunaan, distribusi gratis dan modifikasi untuk kepentingan desa sendiri dimaksudkan bebas. Pihak ketiga boleh menerima pembayaran jasa nyata (instalasi, konfigurasi, pelatihan, pendampingan dan pemeliharaan) tanpa meminta izin pemegang hak, sepanjang biaya tersebut bukan penjualan atau biaya lisensi WANUSADA maupun versi turunannya yang disamarkan sebagai jasa. Penjualan aplikasi atau versi modifikasinya oleh pihak ketiga tetap memerlukan izin tertulis pemegang hak. Tujuan pembatasan adalah mencegah desa dibebani harga aplikasi yang mahal, bukan melarang tenaga profesional dibayar.

Hosting biasa (penyediaan infrastruktur server, penyimpanan, backup dan jasa teknis bagi instalasi WANUSADA yang dikelola untuk desa) boleh berbayar tanpa izin khusus, tanpa pembatasan tarif/keuntungan jasa nyata. Sebaliknya, pihak ketiga yang menawarkan WANUSADA atau turunannya sebagai layanan Software as a Service (SaaS) wajib memperoleh izin tertulis pemegang hak, termasuk apabila tarifnya disebut biaya hosting atau jasa. Pembeda: hosting menyediakan infrastruktur untuk instalasi desa; SaaS menawarkan aplikasi WANUSADA yang dioperasikan penyedia sebagai layanan kepada pelanggan. Biaya aplikasi/lisensi harus dipisahkan secara transparan dari jasa; pungutan lisensi tanpa izin dilarang. Desa harus dapat memperoleh salinan data miliknya secara aman dan memindahkan sistem ke server sendiri atau penyedia lain; vendor lock-in yang sengaja menghambat perpindahan dilarang. Hak akses data dan perlindungan kerahasiaan tetap berlaku.

Modul tambahan yang dikembangkan khusus sebagai bagian, perluasan atau modul integrasi WANUSADA di luar repositori utama wajib mempublikasikan kode sumbernya pada repositori publik GitHub atau platform repositori publik setara. Tidak wajib menggabungkannya ke repositori utama. Kewajiban berlaku juga untuk modul yang dibuat untuk penggunaan internal instansi/desa; tidak ada pengecualian publikasi hanya karena pemakaian belum didistribusikan. Publikasi tidak mencakup data warga, data keuangan nonpublik, rahasia, kredensial atau konfigurasi sensitif; gunakan data sintetis/contoh. Ketentuan lisensi kompatibel untuk modul tambahan, waktu publikasi, cakupan perubahan inti/fork dan pemisahan modul khusus WANUSADA dari dependensi atau perangkat lunak generik independen perlu dirumuskan.

Model yang diusulkan adalah source-available, bukan open source menurut definisi OSI. Kandidat lisensi khusus lebih sesuai untuk menampung izin jasa berbayar, pengecualian pemerintah, pembatasan penjualan/SaaS dan kewajiban publikasi modul; PolyForm Noncommercial 1.0.0 tanpa ketentuan tambahan tidak mencakup seluruh kebijakan tersebut. Naskah LICENSE, rincian batas teknis hosting/SaaS dan pengaturan kontribusi belum ditetapkan; pernyataan arah ini bukan pemberian lisensi formal.
