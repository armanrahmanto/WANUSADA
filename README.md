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

- [Rancangan awal v0.10](docs/RANCANGAN_AWAL.md): arsitektur, modul, alur data, integrasi, keamanan dan rencana pekerjaan.
- [Status proyek](PROJECT_STATE.md): keputusan yang sudah disepakati, hal yang masih diusulkan, dan checkpoint.
- [Pedoman pengembangan](AGENTS.md): batas kewenangan, konsistensi pekerjaan, dan keamanan repo publik.

**Status:** tahap konseptual, belum ada aplikasi yang berjalan. Prioritas pertama adalah fungsi pokok administrasi desa yang dapat dipakai; kandidat ekspansi tercatat dalam backlog dan bukan syarat rilis awal. Rancangan teknis belum final dan perubahan dilakukan setelah pembahasan dengan pemilik proyek.

Repo ini bersifat publik. Jangan menyimpan data pribadi warga, data keuangan nonpublik, database operasional, kredensial, atau dokumen rahasia. Status publik tidak dengan sendirinya memberikan lisensi penggunaan kode.

## Kebijakan lisensi (arah yang disepakati)

WANUSADA ditujukan untuk penggunaan dan modifikasi bebas bagi kepentingan administrasi desa sendiri. Pengembangan atau pemanfaatan komersial, termasuk menjual WANUSADA atau versi modifikasinya kepada desa lain, memerlukan persetujuan tertulis pemegang hak (Arman Rahmanto untuk hak yang dimilikinya). Model yang diusulkan adalah source-available nonkomersial dengan lisensi komersial terpisah; bukan lisensi open source menurut definisi OSI. Kandidat lisensi: [PolyForm Noncommercial 1.0.0](https://polyformproject.org/licenses/noncommercial/1.0.0). Naskah LICENSE, batas jasa berbayar dan pengaturan kontribusi belum disetujui; pernyataan arah ini bukan pemberian lisensi formal.
