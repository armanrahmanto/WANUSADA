# WANUSADA

<p align="center">
  <img src="assets/branding/wanusada-ai-emblem.png" alt="Konsep logo WANUSADA AI" width="280">
  <img src="assets/branding/wanusada-ai-coconut.png" alt="Logo WANUSADA AI pohon kelapa berbuah" width="280">
</p>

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
- Website publik terpisah, dikendalikan dari sistem internal; dirancang untuk publikasi, partisipasi masyarakat, buku tamu, integrasi media sosial dan permohonan surat online. Akun portal terbuka bagi penduduk maupun nonpenduduk melalui verifikasi operator dan login multi-provider; pelayanan dapat diajukan oleh keluarga/perwakilan sesuai kewenangan dengan dukungan silsilah. Hosting gratis/ekonomis seperti Cloudflare merupakan kandidat, belum keputusan deployment.
- Integrasi data keuangan SISKEUDES melalui koneksi yang sah dan terbatas, berpatokan pada versi aktual saat pengembangan dengan adaptasi lintas versi serta riwayat APBDes multi-tahun/revisi.
- Arsitektur Modular Monolith Rust: satu Core dan database operasional per desa, modul internal tanpa microservices, Media Server dan portal publik independen; operasi internal tetap berjalan tanpa internet.
- Backend dan komponen inti menggunakan Rust, dengan dukungan deployment native pada Windows dan Linux. Antarmuka web dapat diakses melalui browser.
- Registrasi individu, termasuk sejarah kematian, alias, silsilah dan kerabat di luar desa, dengan sumber informasi dan dukungan administrasi waris.
- Metadata pencipta/perubahan dan audit lintas modul, dengan identitas pengguna historis yang dipertahankan meskipun akun dinonaktifkan.
- Basis pengetahuan hukum berupa naskah peraturan yang dapat dicari, riwayat keberlakuan dan referensi untuk asistensi penyusunan/telaah produk hukum desa oleh AI.
- Pertanahan menghubungkan catatan resmi bidang dengan informasi lapangan, penggunaan, tanaman dan penanggung jawab pemeliharaan beserta riwayat dan sumber.
- Ruang ekspansi untuk SISKEUDES Link dan integrasi perbankan; tidak termasuk implementasi tahap awal.

- Media Server independen secara logis, dapat berjalan bersama Core pada satu laptop dan dipindahkan kemudian; Android offline, OCR, dokumentasi aktivitas dan federasi merupakan pengembangan bertahap. AI dan koneksi internet tidak menjadi prasyarat fungsi pokok.

## Dokumentasi

- [Rancangan awal v0.16](docs/RANCANGAN_AWAL.md): arsitektur, modul, alur data, integrasi, keamanan dan rencana pekerjaan.
- [Status proyek](PROJECT_STATE.md): keputusan yang sudah disepakati, hal yang masih diusulkan, dan checkpoint.
- [Pedoman pengembangan](AGENTS.md): batas kewenangan, konsistensi pekerjaan, dan keamanan repo publik.
- [Referensi kompatibilitas SISKEUDES V209](legacy/siskeudes/README.md): penelitian offline codec legacy (Python).

**Status:** tahap konseptual, belum ada aplikasi yang berjalan. Prioritas pertama adalah fungsi pokok administrasi desa yang dapat dipakai; kandidat ekspansi tercatat dalam backlog dan bukan syarat rilis awal. Rancangan teknis belum final dan perubahan dilakukan setelah pembahasan dengan pemilik proyek.

Repo ini bersifat publik. Jangan menyimpan data pribadi warga, data keuangan nonpublik, database operasional, kredensial, atau dokumen rahasia. Status publik tidak dengan sendirinya memberikan lisensi penggunaan kode.

## Lisensi

[WANUSADA Community License (WCL) v1.0](LICENSE), diterbitkan 19 Desember 2026. Ringkasan ini bukan pengganti naskah LICENSE.

Arman Rahmanto menyatakan WANUSADA adalah proyek pribadinya yang disumbangkan untuk kepentingan pemerintahan. Instansi pemerintah pada semua tingkat boleh menggunakan dan mengembangkan WANUSADA untuk penyelenggaraan tugas pemerintahan tanpa izin individual atau biaya lisensi, termasuk layanan yang benar-benar diselenggarakan instansi pemerintah untuk pemerintah lain atau masyarakat. Pengecualian ini tidak menjadi izin otomatis bagi penyedia SaaS pihak ketiga hanya karena pelanggannya adalah pemerintah. Sumbangan manfaat/penggunaan tidak diasumsikan sebagai pengalihan hak cipta; status dan dokumentasi hak tetap perlu diverifikasi khususnya sebelum menerima kontribusi atau menerbitkan izin komersial atas hak pihak lain.

Penggunaan, distribusi gratis dan modifikasi untuk kepentingan desa sendiri dimaksudkan bebas. Pihak ketiga boleh menerima pembayaran jasa nyata (instalasi, konfigurasi, pelatihan, pendampingan dan pemeliharaan) tanpa meminta izin pemegang hak, sepanjang biaya tersebut bukan penjualan atau biaya lisensi WANUSADA maupun versi turunannya yang disamarkan sebagai jasa. Penjualan aplikasi atau versi modifikasinya oleh pihak ketiga tetap memerlukan izin tertulis pemegang hak. Tujuan pembatasan adalah mencegah desa dibebani harga aplikasi yang mahal, bukan melarang tenaga profesional dibayar.

Hosting biasa (penyediaan infrastruktur server, penyimpanan, backup dan jasa teknis bagi instalasi WANUSADA yang dikelola untuk desa) boleh berbayar tanpa izin khusus, tanpa pembatasan tarif/keuntungan jasa nyata. Sebaliknya, pihak ketiga yang menawarkan WANUSADA atau turunannya sebagai layanan Software as a Service (SaaS) wajib memperoleh izin tertulis pemegang hak, termasuk apabila tarifnya disebut biaya hosting atau jasa. Pembeda: hosting menyediakan infrastruktur untuk instalasi desa; SaaS menawarkan aplikasi WANUSADA yang dioperasikan penyedia sebagai layanan kepada pelanggan. Biaya aplikasi/lisensi harus dipisahkan secara transparan dari jasa; pungutan lisensi tanpa izin dilarang. Desa harus dapat memperoleh salinan data miliknya secara aman dan memindahkan sistem ke server sendiri atau penyedia lain; vendor lock-in yang sengaja menghambat perpindahan dilarang. Hak akses data dan perlindungan kerahasiaan tetap berlaku.

Modul tambahan yang dikembangkan khusus sebagai bagian, perluasan atau modul integrasi WANUSADA di luar repositori utama wajib mempublikasikan kode sumbernya pada repositori publik GitHub atau platform repositori publik setara. Tidak wajib menggabungkannya ke repositori utama. Kewajiban berlaku juga untuk modul yang dibuat untuk penggunaan internal instansi/desa; tidak ada pengecualian publikasi hanya karena pemakaian belum didistribusikan. Publikasi tidak mencakup data warga, data keuangan nonpublik, rahasia, kredensial atau konfigurasi sensitif; gunakan data sintetis/contoh. WCL v1.0 Pasal 6 menetapkan publikasi sebelum penggunaan operasional atau distribusi pertama, mana yang lebih dahulu, dan untuk setiap versi berikutnya; gunakan WCL v1.0 atau lisensi kompatibel yang disetujui tertulis. Perubahan inti internal yang bukan modul tambahan tidak wajib dipublikasi, tetapi distribusi eksternal mewajibkan publikasi kode sumber terkait. Dependensi atau perangkat lunak generik independen tidak otomatis tercakup.

WCL adalah lisensi source-available khusus, bukan open source menurut definisi OSI. Naskah LICENSE menjadi acuan resmi; telaah hukum, pencatatan yang relevan dan pengaturan kontribusi komersial tetap menjadi pekerjaan lanjutan.
