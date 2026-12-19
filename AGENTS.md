# Pedoman kerja WANUSADA

## Sebelum bekerja
1. Baca README.md, PROJECT_STATE.md, serta docs/RANCANGAN_AWAL.md. Periksa kondisi aktual repo dan perubahan terbaru.
2. Bedakan keputusan pengguna, usulan, dan hal yang belum diverifikasi. Bila tidak jelas, minta keputusan; jangan menetapkan arsitektur berdasarkan asumsi.
3. Saat ini hanya dokumentasi konseptual yang diizinkan. Jangan memulai implementasi atau ekspansi tanpa instruksi lanjutan dari pemilik proyek.

## Konsistensi
- Kerjakan satu unit kecil dengan sasaran dan kriteria penerimaan yang jelas. Pertahankan bagian yang sudah benar.
- Utamakan fungsi pokok yang dapat dipakai di kantor desa. Backlog kemungkinan pengembangan bukan perintah coding, bukan syarat rilis awal, dan tidak boleh menghambat pekerjaan inti. Hindari engine generik atau modul kosong yang belum diperlukan. Lakukan ekspansi hanya setelah fungsi pokok berjalan dan pemilik proyek menyetujui unit kerja berikutnya; kemampuan minimum yang benar-benar diperlukan fungsi inti tetap dilaksanakan sesuai lingkup yang disetujui.
- Jangan menambahkan fitur di luar lingkup atau melakukan perubahan arsitektur tanpa persetujuan.
- Rust dan dukungan native Windows/Linux adalah keputusan proyek. Jangan beralih bahasa backend atau memperkenalkan ketergantungan khusus OS ke logika bisnis tanpa persetujuan. Ketika implementasi dimulai, verifikasi build dan tes pada kedua OS; Docker/WSL tidak boleh menjadi satu-satunya cara menjalankan sistem di Windows.
- Jika implementasi telah disetujui, jalankan pengujian yang relevan dan catat bukti hasil aktual; jangan mengklaim keberhasilan dari asumsi. Perbarui checkpoint yang ringkas setelah tahap selesai.
- Jika konteks tidak konsisten, temuan bertentangan atau pekerjaan akan berulang, hentikan perubahan, rekam fakta aktual dan usulkan pembahasan/sesi baru.
- Jangan menyentuh repository lain.

## Batas keamanan
- Repo ini publik. Jangan commit data pribadi, kredensial, konfigurasi produksi sensitif, database asli, dokumen rahasia atau data transaksi nonpublik. Gunakan data sintetis/anonim yang sah.
- Jangan mengakses SISKEUDES produksi tanpa izin resmi dan lingkup yang terverifikasi; jangan menulis ke database SISKEUDES dalam tahap awal.
- SISKEUDES: mulai dari versi aktual yang terverifikasi, gunakan adapter/pemetaan berversi dan jangan mengasumsikan kompatibilitas antar tahun/versi. Tahun anggaran, revisi APBDes, versi aplikasi/skema dan mapping merupakan dimensi berbeda. Perubahan skema tak dikenal harus gagal aman; jangan timpa arsip/revisi valid atau menyamakan kode lintas versi tanpa bukti. Uji rekonsiliasi dan regresi sebelum mengaktifkan versi baru.
- Reklasifikasi historis anggaran ke struktur acuan aktif adalah fitur tahap lanjutan; jangan implementasikan pada tahap awal. Pertahankan kode, nama, hierarki sumber dan konteks tahun/versi sejak awal; hasil analitis nantinya tidak boleh menggantikan APBDes historis resmi.
- Jangan mengimplementasikan, menguji secara live, atau mengeksekusi pembayaran atau transfer bank pada tahap awal.
- Setiap record bisnis/master yang dapat berubah wajib memiliki metadata waktu dan aktor pembuatan/perubahan terakhir, serta audit tindakan yang relevan. Identitas pengguna historis tidak boleh hilang ketika akun dinonaktifkan; jangan hard-delete akun, daur ulang ID atau cascade-delete histori. Jangan simpan rahasia autentikasi dalam audit. Uji invariants ini pada setiap modul yang terkait.
- Pustaka hukum/AI: pertahankan naskah, versi, sumber resmi dan tanggal keberlakuan; jangan mengarang sitasi atau menyatakan peraturan mutakhir tanpa verifikasi. Tandai status tidak pasti dan hasil interpretasi; AI hanya membantu penyusunan/telaah, bukan mengesahkan atau mempublikasikan otomatis. Jangan mengirim konten internal ke AI eksternal tanpa otorisasi.
- Pertanahan: pisahkan sumber resmi dan observasi penggunaan aktual, tanaman, penggarap/pemelihara; jangan menyimpulkan hak atas tanah dari pemanfaatan, pembayaran pajak atau peran pemeliharaan. Pertahankan periode, sumber, identitas dan audit.
- Pertahankan isolasi internal/publik serta otorisasi, audit, validasi sinkronisasi dan pemulihan sebagai bagian dari definisi selesai jika fitur terkait kelak diimplementasikan.

## Kebijakan lisensi
- Repo tetap publik; Penggunaan, distribusi gratis dan modifikasi untuk kepentingan desa sendiri dimaksudkan bebas. Pihak ketiga boleh menerima pembayaran jasa nyata (instalasi, konfigurasi, pelatihan, pendampingan dan pemeliharaan) tanpa meminta izin pemegang hak, sepanjang biaya tersebut bukan penjualan atau biaya lisensi WANUSADA maupun versi turunannya yang disamarkan sebagai jasa. Penjualan aplikasi atau versi modifikasinya oleh pihak ketiga tetap memerlukan izin tertulis pemegang hak. Tujuan pembatasan adalah mencegah desa dibebani harga aplikasi yang mahal, bukan melarang tenaga profesional dibayar. Jangan menamai model ini open source berstandar OSI.
- Hosting biasa (penyediaan infrastruktur server, penyimpanan, backup dan jasa teknis bagi instalasi WANUSADA yang dikelola untuk desa) boleh berbayar tanpa izin khusus, tanpa pembatasan tarif/keuntungan jasa nyata. Sebaliknya, pihak ketiga yang menawarkan WANUSADA atau turunannya sebagai layanan Software as a Service (SaaS) wajib memperoleh izin tertulis pemegang hak, termasuk apabila tarifnya disebut biaya hosting atau jasa. Pembeda: hosting menyediakan infrastruktur untuk instalasi desa; SaaS menawarkan aplikasi WANUSADA yang dioperasikan penyedia sebagai layanan kepada pelanggan. Biaya aplikasi/lisensi harus dipisahkan secara transparan dari jasa; pungutan lisensi tanpa izin dilarang. Desa harus dapat memperoleh salinan data miliknya secara aman dan memindahkan sistem ke server sendiri atau penyedia lain; vendor lock-in yang sengaja menghambat perpindahan dilarang. Hak akses data dan perlindungan kerahasiaan tetap berlaku.
- Saat desain dan implementasi disetujui, pertahankan kemampuan backup/ekspor dan pemulihan/migrasi data desa tanpa ketergantungan pemasok, dengan otorisasi dan pengamanan yang sesuai.
- Jangan menerbitkan LICENSE, memberikan izin komersial, mengubah syarat lisensi, atau mengklaim hak atas kontribusi pihak lain tanpa persetujuan dan verifikasi hak dari pemilik proyek. Naskah lisensi masih dibahas; izin jasa berbayar yang nyata harus eksplisit dalam naskah final dan tidak boleh disamakan dengan penjualan aplikasi. Saat implementasi dimulai, periksa kompatibilitas lisensi dependensi dan catat pemberitahuan yang diwajibkan.

## Dokumentasi
- README menjelaskan tujuan dan tautan dokumen.
- Rancangan awal merupakan referensi konseptual, bukan spesifikasi final.
- PROJECT_STATE.md mencatat keputusan, status aktual, batas dan titik lanjut; jangan membuat banyak file status yang tumpang-tindih.
