# Rancangan awal WANUSADA v0.16

Tanggal: 26 Desember 2026  
Status: draf konseptual untuk diskusi; Rust serta kompatibilitas Windows dan Linux telah ditetapkan, rincian teknologi lain belum final.

## 1. Tujuan, lingkup dan prinsip

WANUSADA menjadi pusat operasional administrasi pemerintahan desa, bukan sekadar portal informasi. Satu data induk digunakan lintas modul; dokumen terbit memiliki snapshot data pada waktu penerbitan; perubahan penting terlacak. Sistem internal dan website publik dipisahkan agar layanan masyarakat tidak mengekspos data administratif. Desa Kebondalem merupakan calon tempat implementasi pertama, sedangkan konfigurasi identitas, wilayah, template dan aturan lokal diupayakan generik.

## 2. Topologi yang diusulkan

```mermaid
flowchart TB
  subgraph LAN["Lingkungan internal desa"]
    U["Perangkat desa / pejabat"] --> I["WANUSADA Internal"]
    I --> D[("Database internal")]
    I --> A["Pengelolaan dokumen dan audit"]
    I --> X["Integration layer / outbox"]
    T[("Salinan SISKEUDES")] --> I
  end
  subgraph Kabupaten["Sistem resmi kabupaten"]
    S[("SISKEUDES / Microsoft SQL Server")]
  end
  S -->|"Akses baca resmi via NetBird"| X
  X --> T
  subgraph Public["Lingkungan publik terpisah"]
    P["WANUSADA Portal"]
    Q[("Database publik")]
    P --> Q
    W["Masyarakat"] --> P
  end
  X -->|"Publikasi data yang disetujui"| P
  X <-->|"Antrean permohonan dan status yang diizinkan"| P
```

- **Internal:** usulan server lokal untuk aplikasi dan database, dapat diakses di LAN dan berfungsi ketika internet terputus. Akses jarak jauh, jika diperlukan, dirancang tersendiri.
- **Publik:** usulan layanan terpisah di server internet dengan database dan kredensial tersendiri; tanpa akses langsung ke jaringan atau database internal.
- **Integrasi:** adapter per sistem eksternal. Arus publikasi internal ke portal adalah push data yang diizinkan; permohonan dari portal ditarik oleh internal melalui koneksi terautentikasi. Mekanisme ini tidak mengharuskan portal menjangkau jaringan internal.
- **Sinkronisasi:** antrean persisten, percobaan ulang terkontrol, versi data, identitas unik, pencatatan hasil, validasi dan indikator waktu sinkronisasi terakhir. Rekonsiliasi ketika sambungan pulih. Status offline harus jelas.
- Backup terenkripsi dan uji pemulihan; strategi retensi, target pemulihan dan perangkat server belum ditentukan.

## 3. Modul fungsional

| Modul | Tujuan / cakupan awal rancangan |
|---|---|
| Core | Identitas desa, wilayah, pengguna, jabatan, hak akses, pengaturan, audit |
| Kependudukan | Registrasi individu, penduduk, keluarga, mutasi, kelahiran/kematian termasuk historis, alias, silsilah, kerabat luar desa dan dukungan administrasi waris |
| Pelayanan | Permohonan, verifikasi, persetujuan, penerbitan dan status |
| Persuratan | Surat masuk/keluar, disposisi, penomoran, template dan penerbitan |
| Pertanahan | Buku C, persil, SPPT/NOP, sertifikat, hubungan penguasaan, mutasi, GIS, data resmi eksternal, penggunaan aktual, tanaman dan penanggung jawab pemeliharaan |
| Keuangan | Data anggaran dan realisasi resmi SISKEUDES, analisis dan monitoring |
| Perencanaan | RPJMDes, RKPDes, usulan, RAB Builder |
| Pembangunan | Kegiatan, SK, pengadaan, kontrak, tenaga kerja, progres, dokumentasi, SPJ |
| Aset | Inventaris, tanah kas desa, pemanfaatan, pemeliharaan, riwayat |
| Kelembagaan | BPD, RT/RW, PKK, lembaga kemasyarakatan dan keanggotaan |
| Kepegawaian | Perangkat desa, riwayat jabatan, SK; absensi masih usulan |
| Kearsipan | File digital, metadata, versi, pencarian, akses dan retensi |
| Basis Pengetahuan Hukum | Teks peraturan, sumber resmi, riwayat keberlakuan dan relasi; referensi AI untuk draf/telaah produk hukum desa |
| CMS | Halaman, berita, pengumuman, menu, tema dan persetujuan publikasi |
| Pelaporan | Statistik, rekapitulasi, ekspor dan dashboard menurut jabatan |
| Integrasi | Adapter SISKEUDES dan publikasi; antarmuka ekspansi eksternal |

Daftar ini adalah inventaris kebutuhan, bukan perintah membangun semuanya sekaligus. Lingkup dan kriteria penerimaan setiap modul akan disepakati sebelum implementasi.

## 4. Hubungan data dan alur administrasi

### Data induk
Entitas penduduk, keluarga, wilayah, jabatan dan organisasi memiliki identitas internal stabil. Gunakan referensi antarmodul alih-alih duplikasi data. NIK dan identitas resmi bukan kunci primer semua entitas. Data yang diterbitkan dalam surat atau dokumen disimpan menurut versi/snapshot sehingga perubahan data induk tidak mengubah dokumen historis.

Contoh: penduduk dapat menjadi anggota keluarga, pemohon layanan, pemilik atau ahli waris tanah, penerima bantuan, pekerja kegiatan, anggota lembaga, pemilih atau pihak pada perjanjian. Setiap relasi membawa konteks, kewenangan akses dan periode berlakunya sendiri.

### Registrasi individu, kependudukan, sejarah keluarga dan silsilah (v0.3)

Kebutuhan pengguna: catatan kematian lama dengan tanggal sesuai tingkat pengetahuan dan sumber; silsilah dan waris yang dapat ditelusuri; data kerabat warga di luar desa walau tidak lengkap dengan sumber informasi; nama alias dan perubahan nama karena peristiwa kehidupan (misalnya menikah, haji atau sakit).

**Usulan model konseptual:**
- Pisahkan entitas Individu dari status/riwayat kependudukan, KK dan domisili. ID internal stabil; NIK opsional untuk catatan sejarah/kerabat dan tidak dijadikan primary key. Jangan membuat NIK fiktif. Validasi NIK yang diketahui sesuai jenis catatan; data minim tidak otomatis menjadi data resmi.
- Individu dapat berstatus warga aktif, pindah, meninggal, kerabat di luar desa atau catatan sejarah. Status domisili dan status hidup adalah dimensi terpisah, bukan kategori yang selalu saling eksklusif. Hitung statistik resmi berdasarkan riwayat status kependudukan yang sah pada tanggal acuan, bukan total individu maupun status hidup yang belum terverifikasi.
- Catatan kelahiran/kematian dan peristiwa kehidupan menyimpan ketelitian tanggal: tanggal lengkap, bulan/tahun, tahun saja, perkiraan, rentang atau tidak diketahui. Simpan ungkapan sumber asli (misalnya hari pasaran/tahun menurut kalender lain) bila relevan; konversi kalender hanya jika dapat diverifikasi. Jangan mengisi tanggal buatan. Bedakan waktu kejadian, waktu dilaporkan dan waktu dicatat.
- Nama utama/tercatat dan daftar nama lain (alias, nama kecil, nama setelah menikah/haji/sakit, variasi ejaan) merupakan relasi satu-ke-banyak ke individu; simpan jenis, periode penggunaan jika diketahui, peristiwa terkait dan sumber. Pencarian mencakup semua nama. Nama yang sama tidak membuktikan orang yang sama; penggabungan identitas memerlukan verifikasi, audit dan mekanisme koreksi.
- Rekam hubungan kekerabatan seperti orang tua-anak (biologis, angkat atau status lain yang diketahui), pasangan dan relasi lain yang didukung bukti. Hubungan saudara, kakek/nenek, paman/bibi, sepupu dan keturunan dapat ditelusuri dari graph kekerabatan bila jalur tersedia. Jangan menyimpulkan hubungan biologis/hukum dari KK atau alamat saja. Hubungan dapat memiliki periode, sumber, status verifikasi dan catatan ketidakpastian. Cegah relasi ke diri sendiri dan siklus pada jalur leluhur biologis; jangan memaksakan silsilah sebagai pohon tunggal karena perkawinan, hubungan ganda dan cabang keluarga.
- Untuk kerabat di luar desa, catat nama yang diketahui, domisili sebatas diperlukan, hubungan dengan individu/keluarga, status, sumber dan atribut opsional. Mereka tidak otomatis menjadi warga desa atau ikut statistik/layanan yang mensyaratkan status penduduk.
- Setiap klaim penting (identitas, nama, tanggal, domisili, hubungan, kematian) memiliki sumber satu atau lebih: dokumen, arsip, keterangan keluarga/saksi, nisan atau informasi lain. Simpan referensi sumber yang boleh diakses, pihak pemberi keterangan bila diperlukan, tanggal informasi, petugas pencatat, catatan asli, tingkat ketelitian dan status (belum diverifikasi, didukung bukti, bertentangan, dikoreksi). Klaim yang bertentangan tidak ditimpa diam-diam. Riwayat koreksi dan alasan pemilihan catatan acuan harus dapat diaudit; hindari skor kepastian numerik tanpa dasar.

**Penelusuran silsilah dan dukungan administrasi waris:**
- Pilih individu sebagai pusat; telusuri leluhur, keturunan, pasangan, kerabat dan jalur hubungan antardua individu. Tampilkan generasi, urutan anak jika diketahui (berdasarkan bukti/tanggal kelahiran), cabang keluarga, nama alias dan indikator meninggal/ketidakpastian; jangan menetapkan urutan bila tanggal tidak diketahui.
- Sediakan tampilan bagan dan daftar/rekap silsilah yang bisa diperiksa. Operator dapat membuka bukti dan sumber tiap hubungan sesuai izin.
- Usulan pengelolaan perkara/berkas waris: kaitkan pewaris, tanggal kematian, kandidat pihak terkait, jalur silsilah, bukti, dokumen dan bidang tanah. Simpan versi/snapshot saat dokumen diterbitkan; perbarui catatan melalui review.
- Silsilah membantu identifikasi calon ahli waris, termasuk cabang keluarga dari saudara di luar desa, tetapi tidak menetapkan hak, bagian warisan atau status ahli waris secara otomatis. Penentuan hukum, dokumen, verifikasi dan kewenangan harus ditangani sesuai prosedur yang berlaku; aturan waris belum dirancang.
- Catatan silsilah, sumber, dokumen dan data pihak luar desa adalah data internal terbatas. Batasi pengumpulan sesuai tujuan, akses per peran, audit dan retensi, serta jangan publikasikan otomatis melalui portal.

**Entitas logis kandidat:** Individu, Nama Individu, Riwayat Kependudukan, Peristiwa Kehidupan, Hubungan Kekerabatan, Sumber Informasi/Bukti, Klaim dan Verifikasi, Berkas Waris. Ini bukan skema tabel final. Rancangan rinci alur review, tipe relasi, pencarian, deduplikasi dan kriteria data resmi masih akan dibahas.

### Pertanahan
- Bidang tanah mempunyai identitas internal independen dari nomor SPPT/NOP, sertifikat atau Buku C.
- Satu halaman Buku C dapat berhubungan dengan lebih dari satu bidang. Satu sertifikat dapat berhubungan dengan banyak SPPT dan sebaliknya; jangan mengasumsikan hubungan satu-ke-satu.
- Catat peralihan hak, kepemilikan atau penguasaan, ahli waris, pemecahan/penggabungan bidang dan dokumen pembuktian.
- Luas menurut Buku C, SPPT, sertifikat dan hasil pengukuran merupakan informasi berbeda; jangan timpa satu sama lain tanpa riwayat.
- Data spasial (KML/GeoJSON) dan riwayat geometri terpisah dari identitas bidang. Informasi administrasi tidak dimaksudkan menggantikan registrasi hak tanah oleh instansi berwenang.

**Penggunaan dan pemeliharaan aktual bidang tanah (v0.9)**

Kebutuhan pengguna: modul pertanahan menyimpan data resmi yang tercatat pada sistem/database pemerintah di atas desa (sesuai hak akses), serta informasi aktual di lapangan seperti tanaman yang ditanam dan siapa yang bertanggung jawab atas pemeliharaan/pengelolaan bidang. Data resmi dan pengamatan operasional harus dibedakan, tetapi terhubung melalui identitas bidang internal.

- Data resmi dapat diimpor dari sumber yang sah sesuai lingkup kewenangan dan ketersediaan (mis. data pertanahan, pajak daerah atau pemetaan pemerintah); simpan instansi/sistem sumber, referensi asli, waktu/versi data, status verifikasi dan dokumen pendukung. Tidak menyatakan akses/API resmi sudah tersedia; jangan menulis atau menyamakan otomatis catatan lintas instansi.
- Rekam pemanfaatan aktual: pertanian, pekarangan, permukiman, fasilitas, lahan kosong atau jenis lain; satu bidang bisa memiliki lebih dari satu pemanfaatan pada waktu bersamaan. Jenis tanaman minimal dapat dicatat sesuai periode/musim tanam. Varietas, luas area tanam, tanggal tanam/panen yang diketahui, status pertumbuhan dan foto/catatan inspeksi merupakan atribut kandidat opsional. Bedakan luas bidang resmi dari luas yang dikelola/ditanami, dan jangan memalsukan ukuran yang belum diketahui.
- Catat pihak yang bertanggung jawab atas pengelolaan dan pemeliharaan (individu, kelompok atau lembaga), peran nyata seperti penggarap, penyewa, pengelola, penanggung jawab pemeliharaan atau pemilik yang mengelola sendiri, periode berlakunya, area/tugas jika diketahui serta dasar penugasan/perjanjian atau sumber informasi. Satu bidang dapat memiliki beberapa pihak berbeda dan berubah dari waktu ke waktu; gunakan referensi individu/organisasi dari data induk jika tersedia, termasuk nonpenduduk yang datanya parsial. Jangan menyimpulkan pemelihara/penggarap/wajib pajak sebagai pemilik atau pemegang hak tanpa bukti.
- Pisahkan waktu kondisi lapangan (observasi/periode kegiatan, boleh tidak lengkap), sumber informasi, status verifikasi, waktu input dan pengguna pencatat/pengubah. Simpan histori penggunaan/pemeliharaan, tanaman dan pihak terkait; perubahan musim tidak menimpa riwayat lama. Jangan mengasumsikan informasi lama masih berlaku jika belum diperbarui.
- Peta GIS dapat menampilkan bidang dan, jika tersedia, bagian pemanfaatan fisiknya; batas pemanfaatan tidak mengubah otomatis batas yuridis bidang. Usulan tampilan/detail dan filter jenis tanaman, periode, pemanfaatan atau penanggung jawab. Data identitas dan penguasaan/pemeliharaan terbatas internal; publikasi agregat hanya sesuai izin.
- Model logis kandidat: Bidang, Referensi Data Resmi, Riwayat Pemanfaatan, Catatan Tanaman/Periode, Penugasan Pengelolaan/Pemeliharaan, Sumber/Observasi. Skema dan lingkup minimal pilot belum ditetapkan. Analisis produksi, kalender tanam, kondisi irigasi, pemetaan potensi pertanian atau panel GIS tematik yang lebih luas merupakan kemungkinan ekspansi; tidak perlu membangun sistem pertanian lengkap untuk mencatat kebutuhan inti ini.

### Perencanaan, keuangan dan pembangunan

```mermaid
flowchart TD
  R["RPJMDes / RKPDes"] --> B["RAB dan rencana kegiatan"]
  B --> S["APBDes resmi pada SISKEUDES"]
  S --> K["Referensi anggaran pada WANUSADA"]
  K --> F["Pelaksanaan fisik / pengadaan / SPJ"]
  S --> P["Penatausahaan & realisasi SISKEUDES"]
  P --> Q["Sinkronisasi dan rekonsiliasi"]
  F --> Q
  Q --> L["Laporan dan transparansi yang disetujui"]
```

RAB Builder menjadi kandidat prioritas: harga bahan dan upah, AHSP, volume, referensi RAB terdahulu, simulasi anggaran, ekspor Excel/PDF, pencocokan anggaran. Standar harga, satuan, sumber referensi dan aturan setempat perlu diverifikasi saat analisis.

### Pelayanan dan dokumen
Permohonan dapat masuk dari kantor atau portal publik; validasi petugas, penyiapan dokumen, verifikasi/persetujuan pejabat sesuai kewenangan, penerbitan dan pengarsipan. Template dokumen dapat dikonfigurasi. Alur tanda tangan, penomoran dan penggunaan tanda tangan elektronik harus dibahas menurut prosedur resmi. Pengguna publik hanya memperoleh status/dokumen yang diizinkan.

### Basis pengetahuan hukum dan asistensi penyusunan produk hukum desa (v0.7)

Kebutuhan pengguna: menghimpun seluruh peraturan yang berlaku dan relevan bagi pemerintahan desa dalam bentuk teks yang mudah dibaca dan dicari, sebagai referensi AI dalam menyusun atau menelaah peraturan desa agar tidak bertentangan dengan ketentuan yang berlaku dan lebih tinggi. Target cakupan adalah selengkap mungkin untuk yurisdiksi desa, bukan klaim bahwa korpus sudah lengkap atau mutakhir. Modul berlaku generik untuk desa lain dengan konfigurasi yurisdiksi.

**Pustaka hukum internal:**
- Inventaris peraturan nasional, kementerian/lembaga, provinsi, kabupaten/kota dan desa yang relevan dengan kewenangan serta urusan desa; sertakan putusan pengadilan yang memengaruhi keberlakuan ketentuan dan rujukan resmi terkait bila relevan. Bedakan peraturan mengikat, keputusan, pedoman/surat edaran dan bahan referensi nonnormatif; hubungan hierarki, kewenangan dan status hukum harus diverifikasi, tidak disimpulkan hanya dari label jenis dokumen.
- Simpan naskah teks utuh dengan struktur bab, bagian, pasal, ayat, huruf, angka, penjelasan dan lampiran, termasuk tabel bila ada. Pertahankan dokumen resmi asli (misalnya PDF), tautan dan identitas sumber resmi (JDIH instansi penerbit, sumber pengundangan atau direktori putusan resmi), halaman/lokasi teks, hash, tanggal diambil, dan status verifikasi. Teks hasil ekstraksi/OCR dapat dicari; ketepatan terhadap dokumen asli perlu divalidasi, terutama angka, negasi, tabel dan pasal/lampiran. Tandai bagian tidak terbaca atau belum diverifikasi, jangan mengarang.
- Metadata: jenis, nomor, tahun, judul, instansi penerbit, wilayah/yurisdiksi, topik, tanggal penetapan/pengundangan/mulai berlaku/berakhir jika diketahui, status dan tanggal terakhir status diperiksa, rujukan resmi. Bedakan tanggal penetapan, tanggal berlaku, tanggal ingest dan tanggal verifikasi.
- Pertahankan naskah asli dan versi historis. Catat relasi mengubah, mencabut, menggantikan, melaksanakan, dirujuk serta dampak putusan, termasuk perubahan atau pencabutan parsial pada tingkat pasal/ayat. Simpan rentang keberlakuan dan ketentuan peralihan bila diketahui. Naskah konsolidasi/hasil pengolahan harus dibedakan dari naskah resmi, dilengkapi jejak perubahan, serta ditandai belum terverifikasi sampai ditelaah.
- Pencarian teks, nomor/tahun, topik, pasal, ruang lingkup dan tanggal acuan; tampilkan daftar relasi serta riwayat perubahan. Akses pustaka internal dapat bekerja dengan salinan lokal ketika offline. Tampilkan tanggal pembaruan terakhir, cakupan dan status kemutakhiran; jangan menyebut pasti berlaku saat ini hanya karena dokumen tersedia lokal.
- Sediakan mekanisme impor, deduplikasi, pembaruan, peninjauan manusia dan audit. Pengumpulan/pembaruan otomatis dari sumber resmi, jadwal, dan pemilihan metode ekstraksi/indeks merupakan usulan yang perlu dirancang. Jangan memasukkan arsip warga, draf rahasia, atau data sensitif ke korpus publik/AI tanpa otorisasi; konten sumber diperlakukan sebagai data, bukan instruksi untuk AI.

**Asistensi AI (usulan alur dan batas):**
1. Pengguna memilih jenis produk hukum, substansi, yurisdiksi, tanggal acuan (default tanggal penyusunan) dan dokumen/rancangan terkait.
2. Sistem mengambil teks ketentuan yang relevan beserta hubungan perubahan/pencabutan, kewenangan, hierarki, ketentuan khusus/umum, pengecualian dan peralihan. Seleksi ketentuan berdasarkan keberlakuan dan cakupan; jika status tidak pasti, sumber belum lengkap atau data sudah lama, tampilkan keterbatasan dan minta verifikasi ke sumber resmi.
3. AI menggunakan teks yang tersedia dan terverifikasi (usulan retrieval-augmented generation/RAG; mesin pencarian teks sebagai fondasi, pencarian semantik opsional) untuk menyusun draf atau menelaah pasal demi pasal. Referensi harus menyebut nomor/tahun/judul peraturan, pasal/ayat dan sumber/versi yang benar-benar dibaca; jangan menciptakan pasal, kutipan atau dasar hukum. Bedakan kutipan naskah, interpretasi dan usulan redaksi.
4. Hasil telaah menandai potensi konflik dengan norma yang lebih tinggi, kewenangan pembentuk, kewajiban, larangan, prosedur dan ketidakpastian. Usulan koreksi dilengkapi alasan dan rujukan. Tampilkan matriks pasal draf vs dasar hukum/referensi, serta kekurangan bukti. Tidak menjamin bebas konflik hukum hanya dari hasil AI; wajib review pihak berwenang sebelum penetapan.
5. Draf, sumber yang digunakan, tanggal acuan, versi pustaka, hasil telaah, revisi dan persetujuan disimpan dengan metadata audit. AI tidak otomatis mengesahkan, menandatangani, menerbitkan atau mengubah produk hukum. Publikasi produk hukum yang sudah disahkan mengikuti mekanisme CMS sesuai kewenangan.
6. Pilihan AI lokal atau layanan eksternal, model, API dan biaya belum diputuskan. Jangan mengirim data internal/draf ke layanan eksternal tanpa kebijakan dan otorisasi; lakukan minimisasi data. Pemisahan portal publik tetap berlaku.

**Usulan tahap implementasi:** katalog dan penyimpanan naskah teks + sumber resmi, pencarian dan riwayat versi terlebih dahulu; kemudian penelaahan keberlakuan dan hubungan antarperaturan; setelah data teruji, asistensi AI untuk penyusunan/telaah dengan sitasi. Prioritas terhadap modul lain belum diputuskan. Tidak perlu melatih model AI sendiri atau membangun vector database pada tahap awal tanpa bukti kebutuhan.

**Kriteria penerimaan kandidat:** temukan pasal dari teks resmi dan buka sumber aslinya; uji perubahan/pencabutan parsial dan tanggal acuan historis; tandai sumber tidak terverifikasi/kadaluarsa; AI tidak menggunakan pasal yang sudah tidak berlaku untuk tanggal acuan, tidak membuat rujukan fiktif, menandai ketidaklengkapan dan menghasilkan draf yang dapat ditelaah manusia. Seluruh pengujian dan verifikasi dilakukan sebelum klaim dukungan yang dapat digunakan dalam pekerjaan hukum.

## 5. Integrasi SISKEUDES

### Kondisi awal dan batas
SISKEUDES tetap sistem keuangan resmi. Kabupaten menggunakan NetBird sebagai jaringan privat dan terdapat lingkungan percobaan SQL Server untuk penelitian. Keberhasilan koneksi NetBird tidak berarti izin database otomatis tersedia. Detail skema, versi, pembatasan per desa, cara koneksi dan hak akses produksi belum diverifikasi.

### Usulan connector
- Tahap pertama hanya membaca data melalui akun dan akses yang disetujui administrator; tidak mengubah database kabupaten. Lingkup data dibatasi pada desa dan informasi yang menjadi kewenangannya.
- Mulai penelitian pada salinan percobaan yang sah: tabel, kolom, tipe, PK/FK, indeks, view, stored procedure, trigger, alur perubahan dan versi skema.
- Pemetaan APBDes, RAB, kode rekening, kegiatan, pendapatan, SPP, pencairan, realisasi, buku kas/bank, pajak, sumber dana dan SILPA bersifat kandidat sampai dibuktikan tersedia dengan akses yang sah.
- Simpan salinan terverifikasi lokal; incremental sync hanya jika tersedia kunci atau mekanisme perubahan yang dapat dipercaya. Jika tidak, gunakan snapshot terbatas yang divalidasi; tangani update/hapus, duplikasi dan konflik secara eksplisit.
- Rekonsiliasi jumlah serta periode, simpan waktu dan versi sumber, catat kegagalan; jika struktur berubah atau validasi gagal, pertahankan data valid terakhir, beri peringatan dan hentikan sinkronisasi yang berisiko.
- Uji terisolasi dengan data sintetis atau anonim, bukan server kabupaten, sampai ada izin dan kesiapan operasional.

### Kompatibilitas lintas tahun anggaran dan versi SISKEUDES (keputusan v0.5)

Pengembangan awal berpatokan pada versi SISKEUDES yang benar-benar digunakan pada saat pengembangan/pilot, bukan versi yang diasumsikan berdasarkan kalender. Menurut pengalaman operasional pengguna, struktur database dan prosedur SISKEUDES dapat berubah dari tahun ke tahun tanpa kompatibilitas antartahun. WANUSADA wajib mengakomodasi perubahan tersebut; versi konkret, perbedaan skema dan prosedur baru harus dibuktikan dari sumber resmi atau lingkungan uji yang sah.

**Prinsip penyimpanan APBDes:** pisahkan tahun anggaran, versi/revisi APBDes dalam tahun tersebut, versi aplikasi sumber, versi/fingerprint skema sumber serta versi pemetaan/aturan. Kelimanya merupakan dimensi berbeda; versi SISKEUDES dapat berubah di tengah tahun dan satu versi sumber dapat melayani lebih dari satu tahun. Jangan mengasumsikan kode rekening, ID kegiatan, klasifikasi, tipe data, formula atau prosedur mempunyai arti yang sama lintas versi.

**Usulan arsitektur integrasi:**
1. Identifikasi versi aplikasi dan skema aktual (misalnya fingerprint tabel/kolom/kunci yang relevan) serta tahun anggaran, desa dan sumber. Registry versi yang didukung mengaitkan kombinasi yang sudah diuji dengan adapter/pemetaan yang sesuai.
2. Adapter spesifik versi/skema mengakses data secara read-only dan menyimpan snapshot/hasil impor terbatas pada lingkup desa yang diizinkan, bersama metadata sumber, identitas batch, waktu, versi dan provenance. Data asli yang diperlukan untuk reproduksi dipertahankan secara terproteksi sesuai retensi; bukan salinan database seluruh kabupaten.
3. Pemetaan eksplisit dan berversi memproyeksikan data sumber menjadi model APBDes internal WANUSADA yang relatif stabil. Pertahankan nilai/kode sumber dan tautan ke bukti; data yang belum dapat dipetakan ditandai, bukan dipaksakan menjadi kategori lama atau dihilangkan diam-diam.
4. Validasi referensi, struktur dan total anggaran/realisasi sesuai periode dan versi. Publikasikan snapshot tervalidasi secara atomik; kegagalan tidak menimpa kondisi valid terakhir. Versi/fingerprint yang tidak dikenali atau pemetaan ambigu menahan sinkronisasi terkait dan memberi peringatan; jangan mencoba adapter lama secara buta.
5. Saat versi baru muncul, analisis perbedaan skema, semantik dan prosedur, tambahkan/adaptasikan pemetaan serta aturan khusus versi, uji regresi terhadap data sintetis/anonim versi sebelumnya dan versi baru, lalu aktifkan setelah verifikasi. Adapter lama tetap dapat digunakan untuk data historis yang masih didukung. Jangan membangun banyak adapter spekulatif sekarang: mulai dengan satu versi yang terbukti, tetapi jaga kontrak adapter, metadata versi, dan mekanisme ekstensi sejak awal.

```mermaid
flowchart TD
  S1["SISKEUDES versi/skema A"] --> A["Adapter & mapping A"]
  S2["SISKEUDES versi/skema B"] --> B["Adapter & mapping B"]
  A --> V["Validasi & rekonsiliasi"]
  B --> V
  V --> H["Arsip sumber dan metadata versi"]
  V --> C["Model APBDes internal WANUSADA"]
  C --> R["Laporan per tahun dan revisi"]
  C --> K["Administrasi kegiatan & RAB"]
```

**APBDes multi-tahun dan riwayat revisi:**
- Identitas internal anggaran/kegiatan/rekening tidak bergantung pada ID mentah sumber; namespace referensi sumber minimal mencakup desa, tahun anggaran dan versi/skema sesuai kebutuhan. Pemetaan antarversi disimpan eksplisit, tidak menyamakan kode yang kebetulan sama.
- Simpan APBDes awal, perubahan/revisi berikutnya, status, waktu dan rujukan dokumen resmi yang diketahui, anggaran serta realisasi sesuai tanggal/periode acuan. Snapshot yang sudah disahkan/diterbitkan dipertahankan; koreksi ditangani melalui versi baru atau riwayat koreksi yang dapat diaudit, bukan overwrite diam-diam.
- Data tahun sebelumnya tetap dapat dibaca dan dilaporkan walaupun SISKEUDES versi baru tidak kompatibel. Penutupan/pembukaan tahun dan SILPA atau saldo yang diteruskan harus memiliki relasi sumber/tujuan yang jelas bila didukung data resmi, bukan menyalin anggaran tahun lalu.
- Laporan lintas tahun memakai mapping klasifikasi/semantik yang telah diverifikasi. Jika perubahan definisi membuat perbandingan tidak setara, tampilkan penanda perubahan/ketidakterbandingan dan jangan menghasilkan agregasi yang menyesatkan.
- Prosedur, aturan validasi, format dokumen dan parameter keuangan yang berbeda menurut tahun/versi perlu dibedakan dari model inti. Pertahankan konteks aturan yang berlaku saat data/dokumen dibuat; perubahan aturan baru tidak diterapkan retroaktif secara otomatis. Detail rule set dan alur resmi belum diteliti. SISKEUDES tetap sumber resmi; WANUSADA tidak mengeksekusi alur resmi yang tidak diizinkan.
- Migrasi skema WANUSADA sendiri berbeda dari perubahan skema SISKEUDES; migrasi internal harus teruji, menjaga data dan kemampuan reproduksi laporan lama, serta disertai backup/pemulihan yang sesuai.

**Kriteria penerimaan awal:** impor versi SISKEUDES aktual yang telah diidentifikasi, rekonsiliasi total dan kode terhadap sumber, dan jalankan ulang impor tanpa duplikasi. Uji secara sintetis perubahan skema tak dikenal (gagal aman), dua tahun dengan ID/kode sama tetapi makna berbeda, perubahan APBDes dalam satu tahun, dan versi sumber baru pada tahun yang sama. Arsip/revisi sebelumnya tetap dapat ditampilkan dan audit/provenance lengkap. Dukungan versi lain baru diklaim setelah tersedia contoh dan pengujian yang sah; desain ini tidak menyatakan semua versi telah kompatibel.

### Ekspansi analisis: reklasifikasi anggaran historis menurut struktur acuan aktif (v0.6)

Menurut pengalaman pengguna, objek anggaran SISKEUDES dapat berpindah posisi dalam hierarki bidang/subbidang/kegiatan antar tahun atau versi. Setelah WANUSADA berjalan, pengguna ingin mengolah data lama agar dapat dibandingkan menurut struktur anggaran yang berlaku saat program dibuka. Ini **fitur tahap lanjutan, bukan implementasi awal**; jangan membuat engine reklasifikasi sekarang.

- Pada awal pengembangan, simpan klasifikasi dan hierarki sumber secara utuh sesuai data yang tersedia: kode, nama, induk bidang/subbidang/kegiatan/objek rekening, tahun, versi, dan rujukan baris sumber. Jangan menimpa atau membuang posisi historis saat membangun model internal.
- Kelak, buat lapisan analisis terpisah yang memproyeksikan anggaran/realisasi historis ke struktur acuan aktif (struktur resmi yang berlaku atau dipilih ketika membuka program/laporan, bukan sekadar tahun kalender perangkat). Struktur acuan, tanggal efektif dan versi mapping harus ditampilkan serta dicatat agar laporan dapat direproduksi.
- Tampilkan dua perspektif: **asli/historis** mengikuti klasifikasi pada tahun bersangkutan dan **komparatif/reklasifikasi** mengikuti struktur acuan. Perspektif kedua hanya hasil pengolahan analitis, tidak mengubah APBDes resmi, data sumber, audit historis atau database SISKEUDES.
- Pemetaan objek yang berpindah bidang, berubah kode/nama, digabung atau dipecah perlu bukti dan review. Dukung relasi satu-ke-satu, banyak-ke-satu, dan bila memang dibutuhkan, satu-ke-banyak dengan dasar alokasi yang sah. Jika tidak ada dasar pemetaan atau alokasi, masukkan kategori belum terpetakan/tidak sebanding; jangan menduplikasi atau membagi nominal secara spekulatif.
- Rekonsiliasi nominal anggaran dan realisasi secara terpisah (tahun, revisi, periode, basis laporan yang sama); jumlah hasil reklasifikasi termasuk yang belum terpetakan wajib sama dengan jumlah sumber dalam cakupan yang sama. Simpan mapping berversi, provenance, jejak audit dan peringatan perubahan semantik.
- Belum ada struktur klasifikasi aktual atau mapping lintas tahun yang diperiksa. Definisi struktur acuan aktif, desain UI, kebijakan review dan algoritma ditentukan setelah sistem awal berjalan.

### Ekspansi, tidak dalam pengembangan awal

SISKEUDES Link, CMS/GIBS Bank Jateng, payment gateway bank HIMBARA, virtual account, QRIS dan rekonsiliasi perbankan otomatis. Alur real-time transfer dana pada sistem resmi tetap berjalan di luar WANUSADA. Belum ada spesifikasi API, autentikasi atau kewenangan transaksi yang diverifikasi; jangan menebak protokol, membuat transaksi, mengotomatiskan transfer maupun menulis adapter bank pada tahap ini. Cukup jaga batas integration layer sehingga ekspansi dapat dirancang saat ada kebutuhan nyata dan akses resmi.

## 6. Antarmuka

Internal: konsep dashboard ERP dengan sidebar modul, daftar pekerjaan, ringkasan laporan dan kondisi sinkronisasi. Dashboard disesuaikan menurut jabatan dan kewenangan; angka contoh harus ditandai sebagai simulasi.

Portal publik: profil, potensi, berita, pengumuman, statistik agregat, informasi pembangunan dan transparansi anggaran yang telah disetujui, produk hukum yang boleh dipublikasikan, formulir layanan dan pelacakan yang terautentikasi. Pengelolaan konten dari internal melalui CMS, dengan status draft, review, terbit dan penarikan publikasi. Desain visual, fitur portal final dan layanan mandiri dibahas kemudian.

### Portal publik, partisipasi dan pelayanan mandiri (v0.15, 21 Desember 2026)

**Kebutuhan yang disepakati dalam diskusi:** portal tidak terbatas bagi penduduk desa. Siapa pun, termasuk mantan penduduk, kerabat di luar desa, ahli waris, pemilik tanah, pelaku usaha atau pihak lain yang berkepentingan, dapat mendaftar. Operator desa memverifikasi identitas akun; status penduduk bukan syarat verifikasi akun. Pemohon layanan dapat berbeda dari subjek surat, termasuk mewakili keluarga berdasarkan silsilah yang telah diperiksa. Portal harus memfasilitasi beberapa penyedia login media sosial. Verifikasi identitas tidak dengan sendirinya memberikan hak atas data atau layanan pihak lain.

**Usulan fungsi portal:**

- Publikasi dari CMS internal: profil/potensi desa, berita, pengumuman, agenda, APBDes dan realisasi yang diizinkan, pembangunan, produk hukum serta statistik agregat. HTML/JSON statis dan JavaScript di browser dapat menyajikan grafik, statistik dan pencarian tanpa query database publik untuk setiap kunjungan.
- Penampung aspirasi/usulan dan pengaduan: kategori, lokasi, uraian, identitas sesuai kebutuhan (anonim terhadap publik bila sesuai prosedur), nomor tiket, verifikasi, disposisi, status masuk/diproses/selesai, serta riwayat tanggapan. Usulan yang relevan dapat ditelaah untuk Musdus/Musdes/RKPDes, bukan otomatis menjadi kegiatan anggaran.
- Buku tamu website dan buku tamu kantor (opsi QR Code), keperluan kunjungan, evaluasi pelayanan dan rekap. Moderasi dan perlindungan identitas; jangan otomatis menampilkan informasi pribadi atau laporan sensitif.
- Integrasi Facebook Page resmi: publikasi berita, gambar/video dan tautan dari CMS yang telah disetujui; opsi pengambilan posting, komentar, balasan, statistik dan Messenger jika API, izin dan kebijakan Meta mendukung. Bedakan izin autentikasi akun pribadi dari kredensial pengelolaan Page. Sinkronisasi terkontrol, pencatatan ID posting dan status, deduplikasi, retry dan moderasi; tidak mempublikasikan permohonan surat atau pengaduan privat. Ketersediaan API, App Review, verifikasi aplikasi serta batas penggunaan harus diperiksa sebelum implementasi masing-masing fungsi.
- Portal pelayanan: login, verifikasi akun, pemilihan jenis surat, pemohon/subjek, keperluan dan persyaratan, pengajuan, nomor tiket, status, riwayat dan pemberitahuan. Jenis layanan dapat dikonfigurasi sesuai kewenangan desa (contoh surat keterangan domisili/usaha, pengantar, administrasi kelahiran/kematian); penomoran, pembuatan draf dari data induk, pemeriksaan, persetujuan pejabat, penerbitan dan arsip tetap internal. Surat dapat diambil atau diunduh secara aman apabila prosedur mengizinkan; tidak otomatis menerbitkan surat atau tanda tangan elektronik.

#### Identitas, autentikasi dan verifikasi operator

- Pisahkan akun portal, identitas orang (Individu), status kependudukan/riwayat domisili, identitas penyedia autentikasi, verifikasi operator dan kewenangan layanan. Akun operator internal dan akun masyarakat berada pada batas akses berbeda.
- Multi-provider authentication merupakan kebutuhan; kandidat awal Google dan Facebook, alternatif email, serta kemungkinan Telegram, Microsoft, Apple, TikTok dan penyedia lain. Evaluasi dukungan OAuth/OIDC atau mekanisme resmi masing-masing, biaya, persetujuan aplikasi dan kebutuhan warga sebelum memilih urutan/provider. Login media sosial membuktikan penguasaan akun, bukan identitas kependudukan.
- Satu pengguna mempunyai ID portal permanen dan dapat menautkan beberapa identitas penyedia secara aman. Identifikasi berdasarkan pasangan provider dan subject ID stabil yang diverifikasi server (issuer bila relevan), bukan nama/email yang dapat berubah. Tautkan akun dengan autentikasi ulang/bukti penguasaan akun; jangan merge otomatis berdasarkan kesamaan email. Rancang pemulihan, penggantian/pelepasan metode login, pencegahan penguncian akun dan konflik identitas dengan verifikasi/audit.
- Operator memeriksa profil dan bukti yang relevan, memetakan akun ke Individu internal yang telah ada atau mencatat individu nonpenduduk sesuai kebutuhan dan sumber; catat status, petugas, waktu, alasan dan bukti verifikasi. Verifikasi dapat ditolak, ditangguhkan atau dicabut; akun nonaktif tetap mempertahankan histori administratif sesuai kebijakan audit dan retensi; sesi/akses dicabut. Perubahan penting dapat memerlukan verifikasi ulang. Tidak otomatis membuat catatan penduduk resmi dari akun baru.
- Gunakan autentikasi standar dengan validasi token/callback sesuai provider, perlindungan sesi, state/nonce/PKCE sesuai alur, rahasia server-side, pembatasan percobaan dan perlindungan CSRF. Rincian teknis dan pemulihan akun masih usulan.

#### Silsilah sebagai dasar pelayanan perwakilan

Pemohon dan subjek surat adalah entitas berbeda; misalnya anak di luar desa dapat membantu orang tuanya di desa, cucu membantu kakek/nenek, atau keluarga mengajukan administrasi kematian/waris. Hubungan kekerabatan tidak bergantung pada kesamaan KK, domisili atau kepemilikan akun media sosial.

- Manfaatkan graph silsilah internal dan bukti relasi untuk memeriksa hubungan pemohon-subjek. Jangan mengekspos daftar kerabat, NIK/KK, graph silsilah atau detail orang lain secara otomatis setelah login. Pemilihan/penyampaian subjek di portal harus terbatas pada referensi yang sah dan data minimum; relasi baru/meragukan diperiksa operator. Subjek tidak wajib memiliki akun portal.
- Kewenangan ditetapkan per jenis layanan dan konteks: sendiri, keluarga terverifikasi, persetujuan subjek, kuasa/perwakilan lain yang sah atau pemeriksaan khusus. Hubungan keluarga saja bukan bukti hak waris, hak atas tanah, persetujuan ataupun kewenangan untuk semua surat. Pemohon nonkeluarga dapat melayani pihak lain sesuai dasar kuasa/kewenangan yang sah.
- Simpan pemohon, subjek, jenis layanan, dasar kewenangan, referensi hubungan/bukti, hasil verifikasi, persetujuan, status, snapshot relevan dan audit. Perubahan relasi, pencabutan kuasa atau akun harus diperhitungkan saat pemeriksaan dan akses hasil. Jenis surat, ketentuan hukum dan bukti masing-masing belum diverifikasi.
- Entitas konseptual kandidat: PortalUser, AuthIdentity (provider/subject), Individu, UserVerification, Kewenangan/Delegasi, ServiceRequest (applicant dan subject terpisah), riwayat status dan audit. Gunakan relasi Individu serta Hubungan Kekerabatan yang sudah dirancang, bukan basis data silsilah baru. Ini bukan skema fisik final.

#### Kandidat hosting ekonomis dan sinkronisasi

Cloudflare Pages atau Workers + Static Assets merupakan kandidat untuk konten statis dengan CDN/SSL dan domain desa sendiri; Workers (opsi Rust/WASM, bukan penggantian Rust native pada internal), D1 sebagai antrean/penampung data minimal, Turnstile untuk anti-spam, R2 untuk objek publik dan KV untuk cache bila diperlukan. Alternatif deployment native portal tetap dipertahankan; hindari ketergantungan pemasok dalam model data dan logika bisnis. Evaluasi hosting gratis lain (misalnya GitHub Pages, Netlify, Firebase atau Oracle Cloud) jika Cloudflare tidak memenuhi kebutuhan. Ini usulan teknis, bukan persetujuan menempatkan data pemerintah pada Cloudflare atau layanan asing lain.

- Halaman statis memiliki potensi biaya hosting sangat rendah; dalam diskusi, paket gratis Cloudflare menarik karena penyajian aset statis tidak menggunakan kuota request dinamis Workers. Limit bandwidth/aset, request/CPU Workers, kapasitas dan operasi D1, penyimpanan R2, build, terms of service dan harga bersifat berubah; verifikasi dokumentasi resmi saat pemilihan ([Pages](https://developers.cloudflare.com/pages/platform/limits/), [Workers](https://developers.cloudflare.com/workers/platform/limits/), [D1](https://developers.cloudflare.com/d1/platform/limits/)). Jangan menjanjikan traffic tertentu, layanan gratis selamanya atau SLA. Domain, tanda tangan elektronik, pemberitahuan dan kebutuhan lain mungkin berbiaya.
- Portal dapat menerima permohonan ketika komputer/internet internal mati, sepanjang layanan penampung tersedia dan dalam kuota. Internal memulai koneksi keluar terautentikasi untuk push publikasi/status yang disetujui dan pull antrean; portal tidak mempunyai jalur langsung atau kredensial database internal. Kontrak sinkronisasi memakai ID unik/idempotensi, ACK setelah penyimpanan internal berhasil, retry terkendali, rekonsiliasi, audit dan indikator waktu sinkronisasi; jangan menyatakan surat sudah diproses sebelum konfirmasi internal. Berikan pesan kegagalan jika antrean penuh/tidak tersedia, bukan keberhasilan palsu.
- Database publik hanya menyimpan konten yang memang boleh diterbitkan, referensi akun portal, status/tiket minimum dan penampung sementara sesuai kebutuhan/otorisasi. Jangan mereplikasi database kependudukan/silsilah, NIK/KK, data SISKEUDES atau arsip surat internal. Data pribadi yang diperlukan dalam permohonan memerlukan desain terpisah (minimisasi, enkripsi sesuai risiko, retensi/penghapusan, otorisasi, audit, backup dan pengendalian akses); pertimbangkan kanal penyampaian internal yang sah bila penampung pihak ketiga tidak diizinkan. Isolasi cache publik dari respons privat. Anti-spam, validasi server, pembatasan payload/rate dan pemeriksaan lampiran diperlukan sesuai cakupan.
- Sebelum pilot, periksa ketentuan SPBE/PSE pemerintah, pelindungan data pribadi, lokasi pemrosesan/penyimpanan, domain desa.id, kebijakan Diskominfo dan kelayakan penggunaan layanan pihak ketiga; belum ada kesimpulan kepatuhan. Tetap sediakan ekspor/migrasi/backup dan alternatif deployment sesuai WCL; satu akun hosting untuk banyak desa bukan keputusan, dan isolasi antarinstalasi wajib jika kelak didukung.

**Kriteria penerimaan kandidat ketika pekerjaan disetujui:** nonpenduduk dapat mendaftar dan diverifikasi tanpa masuk statistik penduduk; pemohon keluarga terverifikasi dapat mengajukan surat bagi subjek tanpa akun; permohonan tanpa kewenangan tidak dapat melihat data atau mengunduh surat; dua provider dapat ditautkan ke akun yang sama dengan bukti penguasaan dan riwayat tetap utuh; pencabutan akun/kuasa menolak akses; antrean offline tersinkron tanpa duplikasi dan publikasi/status tidak membocorkan data; usulan dan buku tamu dapat ditangani operator; integrasi Page diuji hanya dengan izin resmi. Uji kegagalan kuota, akses lintas pengguna/desa, penyalahgunaan autentikasi dan pemulihan sesuai lingkup. Prioritas dan cakupan MVP belum ditentukan; semua detail teknis di atas merupakan rancangan konseptual, bukan pekerjaan implementasi/deployment sekarang.

## 7. Keamanan dan batas publikasi

- Hak akses minimal berdasarkan peran dan kewenangan; verifikasi otorisasi pada server, bukan sekadar menyembunyikan menu.
- Isolasi database internal/publik; portal tidak memiliki kredensial atau jalur baca database internal.
- Daftar field publik yang diizinkan, review konten, agregasi statistik dan perlindungan terhadap identifikasi kembali pada kelompok kecil.
- Enkripsi kanal komunikasi, perlindungan kredensial, audit akses/perubahan penting, backup terenkripsi dan uji pemulihan.
- Data kependudukan, dokumen pribadi, detail transaksi dan database operasional dilarang masuk repository publik. Gunakan fixture sintetis tanpa identitas nyata. Jangan mencatat rahasia atau data mentah pribadi ke log.
- Persyaratan hukum, kebijakan akses dan retensi perlu ditelaah sebelum pilot; rancangan ini bukan klaim kepatuhan.

### Audit data dan siklus hidup akun (keputusan v0.4)

**Persyaratan wajib lintas modul dan database milik WANUSADA**, baik internal maupun portal publik. Ketentuan ini tidak mengubah database eksternal SISKEUDES. Terapkan pada setiap record bisnis/master yang dapat berubah, bukan hanya pada modul kependudukan.

- Setiap record mencatat waktu pertama dimasukkan, siapa yang memasukkannya, waktu terakhir dimodifikasi dan siapa yang terakhir memodifikasi. Metadata dibuat oleh server/database dari identitas terautentikasi, bukan nilai yang dapat ditentukan bebas oleh klien. Waktu kejadian bisnis, waktu pencatatan, waktu sumber dan waktu sinkronisasi adalah informasi berbeda.
- User ID bersifat permanen, unik dan tidak didaur ulang. Akun yang pensiun, pindah, berhenti atau tidak lagi berwenang dinonaktifkan, bukan dihapus. Profil administratif lengkap dan riwayat perubahan identitas, jabatan dan hak akses yang relevan tetap tersedia secara terbatas untuk menjaga histori; jangan menghapus referensi historis atau mengalihkannya ke pengganti. Kredensial autentikasi, token dan sesi tidak termasuk data profil yang harus dipertahankan.
- Menonaktifkan akun menghentikan akses dan mencabut sesi/token yang berlaku; tidak menghapus data atau dokumen yang pernah dibuat. Dilarang hard-delete akun untuk operasi normal serta cascade delete yang menghapus histori. Akun pengganti memiliki ID tersendiri; pemulihan akun dilakukan terotorisasi dan diaudit.
- Perubahan profil/jabatan/role tidak mengubah makna historis audit. Jejak audit menyimpan actor ID dan konteks identitas/kewenangan pada saat tindakan (misalnya referensi versi profil/jabatan). Data profil dan konteks identitas internal tidak dipublikasikan ke portal; portal memiliki ruang identitas dan audit sendiri, memakai referensi korelasi terbatas sesuai kebutuhan.
- Tindakan otomatis, impor, sinkronisasi, migrasi maupun publikasi dicatat dengan identitas service/system yang stabil, sumber/asal dan batch atau correlation ID; tidak boleh disamarkan sebagai pengguna manusia. Jika pelaku asli dari sistem eksternal tidak tersedia, catat tidak diketahui tanpa mengarang identitas.
- Metadata record bukan pengganti audit trail. Catat operasi pembuatan, perubahan, penonaktifan, koreksi, penghapusan yang diizinkan, persetujuan dan perubahan hak akses sesuai lingkup; catat pelaku, waktu, objek, tindakan, hasil dan perubahan sebelum/sesudah yang diperlukan. Audit bersifat append-only untuk operasi normal, akses dibatasi dan dilindungi dari perubahan oleh pengguna aplikasi; perubahan record bisnis dan auditnya harus konsisten secara transaksional. Jika audit wajib gagal, perubahan bisnis tidak boleh dianggap berhasil.
- Jangan simpan kata sandi, hash kata sandi, token atau rahasia dalam audit. Detail historis yang mengandung data pribadi hanya disimpan di penyimpanan audit terproteksi sesuai tujuan, bukan log aplikasi umum. Retensi dan penanganan kewajiban penghapusan/pembatasan yang sah perlu kebijakan khusus; penonaktifan akun biasa tidak menjadi alasan menghapus identitas administratif atau histori.

**Usulan konvensi kolom** untuk record yang dapat berubah: `created_at`, `created_by`, `updated_at`, `updated_by`; pada saat dibuat, metadata terakhir dapat sama dengan metadata awal. `created_*` tidak diubah. Jika dibutuhkan, `disabled_at` dan `disabled_by` untuk status akun, serta versi record. Simpan timestamp konsisten (usulan UTC; tampilkan zona waktu setempat). Record audit append-only memiliki waktu dan aktor saat peristiwa, bukan updated_at yang memberi kesan log boleh direvisi. Implementasi DB constraint, log transaksional, perlindungan audit, struktur profil/aktor lintas aplikasi dan retensi belum final.

**Kriteria penerimaan minimum saat implementasi:** buat dan ubah record dengan dua user berbeda; pastikan waktu/aktor pertama dan terakhir benar serta kedua tindakan tersedia di riwayat. Nonaktifkan user lama dan ubah nama/jabatan user; pastikan login/sesi akun nonaktif ditolak, ID tidak digunakan ulang, data/atribusi historis tetap dapat ditelusuri dan tidak ada cascade delete. Uji pula impor/sinkronisasi, aksi sistem, isolasi portal dan kegagalan audit. Pengujian kedua OS mengikuti persyaratan portabilitas.

## 8. Arsitektur software dan teknologi

### Keputusan v0.2

- Rust menjadi bahasa utama backend dan komponen inti, baik aplikasi internal maupun portal publik dan adapter integrasi. Python/Django bukan lagi usulan backend.
- WANUSADA harus dapat dibangun, dipasang dan dijalankan secara native di Windows dan Linux. Docker tetap pilihan deployment, bukan prasyarat menggunakan aplikasi. Dukungan OS harus dibuktikan dengan tes, bukan diasumsikan karena menggunakan Rust.
- Antarmuka tetap berbasis web dan diakses melalui browser; aplikasi desktop native belum menjadi keputusan. Komponen web standar (HTML/CSS/JavaScript) digunakan sesuai kebutuhan, tidak harus ditulis seluruhnya dalam Rust.
- Pertahankan pemisahan aplikasi internal dan portal publik, isolasi data dan kemampuan operasional internal tanpa internet.

### Usulan stack (belum diputuskan)

| Bagian | Kandidat |
|---|---|
| Model | Modular monolith internal; portal independen |
| Backend Rust | Axum + Tokio; evaluasi pilihan framework sebelum menetapkan |
| UI internal | Server-rendered HTML (mis. Askama), HTMX + Bootstrap atau alternatif |
| Database | PostgreSQL, PostGIS untuk spasial; akses Rust melalui SQLx atau alternatif |
| Peta | Leaflet |
| SISKEUDES | Adapter SQL Server berbahasa Rust; evaluasi ODBC (odbc-api) atau driver TDS (mis. Tiberius) sesuai autentikasi, enkripsi dan OS |
| Dokumen | Evaluasi pustaka Rust untuk DOCX, PDF, XLSX dengan uji hasil; konverter eksternal lintas OS hanya bila diperlukan |
| API | HTTPS, kontrak terdefinisi; OpenAPI jika relevan |
| Deployment | Binary native Windows dan Linux; Docker opsional |
| Pengembangan | Cargo workspace, GitHub, GitHub Actions, test otomatis lintas OS |

### Portabilitas dan kriteria awal

- Satu basis kode untuk Windows dan Linux. Hindari ketergantungan OS di logika bisnis; isolasi adapter yang khusus OS jika diperlukan.
- Gunakan abstraksi path standar Rust, direktori dan konfigurasi yang dapat dipindahkan; jangan hardcode drive Windows atau path Linux.
- Layanan dapat berjalan sebagai proses biasa saat pengembangan, dengan opsi Windows Service atau systemd untuk produksi; detail packaging dan instalasi menyusul.
- CI harus menjalankan build dan tes pada runner Windows dan Linux. Uji startup/shutdown, migrasi database, penyimpanan dokumen, backup/restore, serta adapter eksternal pada kedua platform sesuai cakupan masing-masing.
- Ketergantungan eksternal (database, driver SQL Server, NetBird, font, converter dokumen) dan versi OS minimum perlu diinventarisasi dan diuji. Tidak boleh mensyaratkan WSL sebagai satu-satunya cara menjalankan aplikasi di Windows.
- Target arsitektur CPU dan versi minimum Windows/Linux belum ditentukan; dukungan operasional tidak boleh diklaim sampai hasil uji tercatat.

Struktur konseptual Cargo workspace: `apps/internal/`, `apps/public/`, `modules/` (batas fungsi), `integrations/`, `tests/`, `docs/`, `deployment/`. Pembagian crate harus mengikuti kebutuhan nyata; jangan membuat skeleton kosong sebelum desain kerja disetujui. Versi Rust, dependensi, database dan format skema belum ditetapkan.

## 9. Usulan urutan pengembangan

0. Finalisasi kebutuhan, batas modul dan arsitektur; penelitian SISKEUDES secara terisolasi dapat dilakukan setelah disetujui.
1. Fondasi sistem: identitas, autentikasi, hak akses, konfigurasi dan audit.
2. Data induk penduduk, wilayah dan keluarga.
3. Pelayanan, persuratan dan dokumen.
4. Connector SISKEUDES dan validasi data.
5. RAB Builder, keuangan, kegiatan dan pertanggungjawaban.
6. Pertanahan/GIS.
7. Aset, kelembagaan, kepegawaian, kearsipan.
8. CMS dan portal publik (kontrak batas publik perlu dirancang lebih awal).
9. Uji integrasi, keamanan, backup/pemulihan dan pilot.

Urutan merupakan usulan; prioritas dan definisi selesai ditetapkan bersama sebelum coding. Tidak ada target tanggal rilis pada draf ini.

## 10. Backlog kemungkinan pengembangan setelah fungsi pokok berjalan (v0.8)

Keputusan pengguna: prioritaskan WANUSADA yang dapat digunakan untuk tugas pokok administrasi desa. Usulan tambahan berikut dicatat sebagai opsi pengembangan, bukan komitmen implementasi awal, bukan syarat rilis pertama, dan tidak boleh menghambat penyelesaian fungsi inti.

| Kandidat ekspansi | Cakupan konseptual |
|---|---|
| Workflow Engine | Alur kerja lintas modul yang dapat dikonfigurasi, disposisi, delegasi, revisi, persetujuan, waktu dan riwayat; ikuti kewenangan/prosedur tiap dokumen, jangan mengunci satu alur untuk semua produk |
| Kalender kewajiban pemerintahan | Agenda, tenggat pelaporan/pengajuan, masa berlaku SK/kontrak, masa jabatan, tahapan kegiatan dan pengingat; kelak tautkan dasar hukum yang terverifikasi |
| Document Engine terpusat | Template dokumen lintas modul yang dapat dikonfigurasi perangkat berwenang, versi, generator DOCX/PDF/XLSX sesuai kebutuhan, review dan penerbitan; template dan dokumen terbit tetap dapat diaudit |
| Kesejahteraan sosial | Riwayat bantuan, usulan, data sosial ekonomi dan sumber informasi dengan akses terbatas; tidak otomatis memutuskan kelayakan penerima |
| Pilkades | DPS, DPT, mutasi pemilih, kepanitiaan, jadwal, logistik dan administrasi sesuai aturan yang terverifikasi |
| BUMDes dan potensi desa | Unit usaha, penyertaan modal, monitoring usaha, UMKM dan potensi ekonomi, dengan batas data/kewenangan tersendiri |
| PBB | SPPT/NOP, pembayaran, tunggakan dan kaitan bidang tanah; tidak menyamakan wajib pajak dengan pemilik hak |
| Infrastruktur desa | Inventaris spasial jalan, irigasi, fasilitas, kondisi dan pemeliharaan |
| Pengaduan masyarakat | Penerimaan, disposisi, penanganan dan status laporan dengan perlindungan identitas sesuai kebutuhan |
| Migrasi/pertukaran data yang lebih luas | Impor/ekspor Excel, CSV, Access, SQL Server, KML, GeoJSON dengan pemetaan, validasi, preview, rekonsiliasi dan audit |
| Pencarian universal | Pencarian individu, tanah, surat, kegiatan, peraturan dan dokumen lintas modul dengan otorisasi hasil dan akses sumber |
| Temporal Data Management lanjutan | Rekonstruksi keadaan desa pada tanggal historis, membedakan waktu berlaku suatu fakta dari waktu pencatatannya (penduduk, tanah, anggaran, pejabat, peraturan); jangan merekonstruksi fakta yang tidak tersedia seolah pasti |

**Prinsip rilis fungsi pokok:** pilih bersama pengguna kebutuhan nyata kantor desa yang paling mendesak dan satu alur kerja yang lengkap untuk dipakai; rincian batas MVP, prioritas, serta definisi selesai belum diputuskan. Mulai dari fondasi yang benar-benar dibutuhkan (identitas, akses, audit, penyimpanan, backup/pemulihan, data induk, persuratan/pelayanan, integrasi sesuai prioritas yang disetujui). Fitur wajib terdahulu tetap dipertahankan dalam desain, termasuk metadata audit, keterlacakan historis, dukungan Windows/Linux dan pemisahan data internal/publik. Bedakan kebutuhan sederhana yang diperlukan fungsi pokok (misalnya persetujuan spesifik, template surat, impor data, waktu kejadian serta riwayat) dari engine universal atau platform analitis lanjutan. Jangan menunda kebutuhan dasar hanya karena versi canggihnya ada di backlog.

Tidak membuat engine generik, modul kosong, integrasi spekulatif atau fitur tambahan hanya karena tercantum dalam backlog. Jaga batas arsitektur dan data agar ekspansi dimungkinkan, tetapi implementasikan satu irisan fungsional kecil sesuai persetujuan; uji dengan pengguna, catat bukti dan iterasi. Setelah fungsi pokok beroperasi, tinjau backlog berdasarkan manfaat nyata dan keputusan pemilik proyek.

## 11. Kebijakan lisensi dan kontribusi (v0.14)

**Status proyek dan penggunaan pemerintah (keputusan pengguna):** Arman Rahmanto menyatakan WANUSADA adalah proyek pribadinya yang disumbangkan untuk kepentingan pemerintahan. Instansi pemerintah pada semua tingkat boleh menggunakan dan mengembangkan WANUSADA untuk penyelenggaraan tugas pemerintahan tanpa izin individual atau biaya lisensi, termasuk layanan yang benar-benar diselenggarakan instansi pemerintah untuk pemerintah lain atau masyarakat. Pengecualian ini tidak menjadi izin otomatis bagi penyedia SaaS pihak ketiga hanya karena pelanggannya adalah pemerintah. Sumbangan manfaat/penggunaan tidak diasumsikan sebagai pengalihan hak cipta; status dan dokumentasi hak tetap perlu diverifikasi khususnya sebelum menerima kontribusi atau menerbitkan izin komersial atas hak pihak lain.

Keputusan pengguna: repo tetap publik. Penggunaan, distribusi gratis dan modifikasi untuk kepentingan desa sendiri dimaksudkan bebas. Pihak ketiga boleh menerima pembayaran jasa nyata (instalasi, konfigurasi, pelatihan, pendampingan dan pemeliharaan) tanpa meminta izin pemegang hak, sepanjang biaya tersebut bukan penjualan atau biaya lisensi WANUSADA maupun versi turunannya yang disamarkan sebagai jasa. Penjualan aplikasi atau versi modifikasinya oleh pihak ketiga tetap memerlukan izin tertulis pemegang hak. Tujuan pembatasan adalah mencegah desa dibebani harga aplikasi yang mahal, bukan melarang tenaga profesional dibayar.

Lisensi khusus [WANUSADA Community License (WCL) v1.0](../LICENSE) telah dipilih oleh pemilik proyek dan diterbitkan pada checkpoint ini. Modelnya source-available, bukan open source menurut [Open Source Definition](https://opensource.org/osd). Naskah LICENSE adalah acuan, bukan ringkasan dalam rancangan ini.

**Hosting dan SaaS (keputusan pengguna):** Hosting biasa (penyediaan infrastruktur server, penyimpanan, backup dan jasa teknis bagi instalasi WANUSADA yang dikelola untuk desa) boleh berbayar tanpa izin khusus, tanpa pembatasan tarif/keuntungan jasa nyata. Sebaliknya, pihak ketiga yang menawarkan WANUSADA atau turunannya sebagai layanan Software as a Service (SaaS) wajib memperoleh izin tertulis pemegang hak, termasuk apabila tarifnya disebut biaya hosting atau jasa. Pembeda: hosting menyediakan infrastruktur untuk instalasi desa; SaaS menawarkan aplikasi WANUSADA yang dioperasikan penyedia sebagai layanan kepada pelanggan. Biaya aplikasi/lisensi harus dipisahkan secara transparan dari jasa; pungutan lisensi tanpa izin dilarang. Desa harus dapat memperoleh salinan data miliknya secara aman dan memindahkan sistem ke server sendiri atau penyedia lain; vendor lock-in yang sengaja menghambat perpindahan dilarang. Hak akses data dan perlindungan kerahasiaan tetap berlaku.

**Publikasi modul tambahan (keputusan pengguna):** Modul tambahan yang dikembangkan khusus sebagai bagian, perluasan atau modul integrasi WANUSADA di luar repositori utama wajib mempublikasikan kode sumbernya pada repositori publik GitHub atau platform repositori publik setara. Tidak wajib menggabungkannya ke repositori utama. Kewajiban berlaku juga untuk modul yang dibuat untuk penggunaan internal instansi/desa; tidak ada pengecualian publikasi hanya karena pemakaian belum didistribusikan. Publikasi tidak mencakup data warga, data keuangan nonpublik, rahasia, kredensial atau konfigurasi sensitif; gunakan data sintetis/contoh. WCL v1.0 Pasal 6 menetapkan publikasi sebelum penggunaan operasional atau distribusi pertama, mana yang lebih dahulu, dan untuk setiap versi berikutnya; gunakan WCL v1.0 atau lisensi kompatibel yang disetujui tertulis. Perubahan inti internal yang bukan modul tambahan tidak wajib dipublikasi, tetapi distribusi eksternal mewajibkan publikasi kode sumber terkait. Dependensi atau perangkat lunak generik independen tidak otomatis tercakup.

Implikasi desain: sediakan mekanisme ekspor/backup data dan pemulihan/migrasi yang dapat digunakan desa dengan akses sah, termasuk data yang diperlukan untuk memindahkan instalasi, tanpa membuka data internal ke publik. Format, alur dan uji portabilitas ditetapkan saat desain/implementasi disetujui. Tidak ada implementasi baru pada checkpoint ini.

Ketentuan WCL v1.0 mengatur batas hosting/SaaS, jasa pengembangan pesanan, publikasi sebelum penggunaan operasional/distribusi pertama, distribusi kode inti, perlindungan data, kontribusi dan mekanisme izin. Telaah hukum Indonesia, pencatatan jika relevan, verifikasi hak dan perjanjian kontribusi terpisah untuk kewenangan komersial masih perlu dilakukan. Periksa lisensi dependensi Rust/aset sebelum implementasi.

Dokumen ini merekam kebijakan dan desain; pemberian hak mengacu pada naskah LICENSE, bukan ringkasan ini.


## Konsolidasi v0.16 — diskusi 25 Desember 2026

Persyaratan fundamental: offline-standalone, server dan database operasional mandiri per desa, AI opsional, akses online opsional, Media Server independen secara logis dengan deployment bersama pada awalnya. Rincian berikut adalah rancangan/backlog, bukan persetujuan implementasi atau syarat seluruhnya untuk MVP. Jika terdapat perbedaan dengan usulan lama, keputusan pengguna yang lebih baru berlaku; pilihan teknologi kandidat tetap belum final.

### Aktivitas, Android dan OCR — [Issue #1](https://github.com/armanrahmanto/WANUSADA/issues/1)

#### Status
Backlog pengembangan lanjutan; bukan prioritas implementasi fungsi pokok saat ini.

#### Tujuan
Sekali mencatat aktivitas, gunakan kembali data untuk administrasi, pelaporan kinerja dan pertanggungjawaban keuangan.

#### Activity Management
- ActivityID sebagai penghubung modular kegiatan, peserta, persuratan, aset, pertanahan, keuangan dan pelaporan.
- Catat aktivitas rutin di dalam maupun luar desa, termasuk Musdes, penyuluhan, pelatihan, rapat koordinasi dan perjalanan dinas; kegiatan tanpa anggaran tetap dapat dicatat.
- Relasi many-to-many aktivitas dengan rincian objek belanja dan transaksi SISKEUDES; rekomendasi pencocokan dan pemeriksaan kelengkapan, bukan persetujuan otomatis. Akomodasi belanja persiapan yang sah.

#### Android offline-first
- Antarmuka sederhana: aktivitas, kamera, catatan, dokumen dan perjalanan dinas.
- Sinkronisasi otomatis saat masuk jaringan internal desa; dapat dilanjutkan, idempotent, konfirmasi integritas sebelum penghapusan lokal.
- Peta aktivitas, pembangunan dan pergerakan kedinasan. GPS saat dokumentasi sebagai standar; pelacakan perjalanan aktif opsional, terbatas tugas kedinasan, dengan kontrol pengguna dan hak akses.

#### Media Repository
- Foto asli sebagai file di server, bukan BLOB; UUID, referensi path dan relasi aktivitas di database. Pertahankan EXIF, thumbnail terpisah, hash SHA-256, backup dan kontrol akses.
- Metadata waktu pengambilan, waktu diterima server, koordinat, akurasi dan waktu GPS, petugas, perangkat, keterangan. GPS/waktu perangkat bukan bukti mutlak keaslian.

#### Document Management dan OCR
- Arsip surat masuk, undangan, kuitansi, nota, berita acara dan dokumen lain dari kamera, scanner atau file digital.
- Pisahkan dokumen asli, raw OCR dan verified data; simpan riwayat koreksi, versi OCR dan provenance. Pemrosesan ulang tidak menimpa sumber.
- Validasi format, aritmetika, konsistensi dengan database penduduk, perangkat, penyedia, regulasi dan SISKEUDES. Tandai hasil meragukan untuk verifikasi operator; AI tidak mengubah data sumber diam-diam.
- Indeks teks penuh, pencarian isi dokumen, klasifikasi, agenda, disposisi dan draf surat tugas. OCR lokal (misalnya Tesseract) sebagai opsi awal, bukan keputusan teknologi final.

#### Workflow Engine dan pelaporan
- Template dan aturan modular sesuai jenis kegiatan; dokumentasi progres, pemeriksaan, serah terima, perjalanan dinas, realisasi fisik/keuangan dan SPJ.
- Sistem deterministik menangani angka, rekonsiliasi, kelengkapan, penomoran dan template; AI membantu OCR, narasi, klasifikasi dan analisis anomali. Fungsi pokok tetap berjalan tanpa AI/cloud.
- Hasil berupa draf yang diverifikasi pejabat berwenang. Hindari input berulang, dokumentasi ganda dan beban administrasi baru.
- Materi pelatihan dan sosialisasi menjadi basis pengetahuan, dibedakan dari regulasi resmi.

Implementasi bertahap setelah fungsi pokok berjalan; tidak mengubah arsitektur atau kode saat pencatatan backlog ini.

### Roadmap lanjutan — [Issue #2](https://github.com/armanrahmanto/WANUSADA/issues/2)

#### Konteks dan prioritas
Hasil diskusi 25 Desember 2026. WANUSADA menjadi pusat informasi, administrasi, perencanaan, pengetahuan dan pendukung keputusan pemerintah desa. Ini backlog jangka panjang, bukan prasyarat rilis awal. Dahulukan fungsi pokok; hindari overengineering. Melengkapi #1 (dokumentasi kegiatan, Android dan OCR).

#### 1. Dokumentasi kegiatan dan Android
- Catat kegiatan beranggaran maupun tidak, di dalam/luar desa, peserta, waktu, lokasi, hasil dan tindak lanjut; hubungkan ActivityID dengan anggaran dan transaksi SISKEUDES secara many-to-many, termasuk pengeluaran persiapan yang sah.
- Dokumentasi progres dan serah terima, materi rapat/pelatihan sebagai sumber pengetahuan (bukan otomatis regulasi), pemetaan kegiatan.
- Android offline untuk foto, GPS, catatan, perjalanan dinas, pemindaian, survei harga, tenaga kerja dan volume. Sinkronisasi melalui LAN; idempotensi, verifikasi penerimaan, hash, metadata asli, hak akses; pelacakan perjalanan aktif opsional.
- OCR lokal: simpan dokumen asli, hasil OCR, verifikasi dan riwayat koreksi; agenda, disposisi, pencarian dan tindak lanjut. Rincian awal tetap di #1.

#### 2. Manajemen regulasi
- Dokumen asli dan teks terstruktur BAB/bagian/pasal/ayat/huruf/lampiran; sumber resmi, yurisdiksi, tanggal penetapan/pengundangan/berlaku, perubahan, pencabutan, transisi.
- Pertahankan sejarah dan pencarian berdasarkan tanggal berlaku; bedakan konsolidasi buatan sistem dari naskah resmi dan pedoman.
- Workflow produk hukum desa: rancangan, pembahasan, evaluasi bila diperlukan, penetapan, pengundangan, publikasi, revisi dan register.
- AI/RAG dengan rujukan pasal, tandai konflik/ambiguitas. Rule engine parametrik dengan sumber dan masa berlaku, hanya aktif setelah verifikasi manusia. Monitoring JDIH dan analisis dampak sebagai pengembangan lanjut.

#### 3. Perencanaan strategis dan anggaran
- RPJM Desa delapan tahun sebagai representasi visi/misi dan program multi-tahun; RKP Desa dan APBDes sebagai tahapan pelaksanaan. Model perencanaan independen dari format RPJM SISKEUDES; tidak mengubah database SISKEUDES.
- SISKEUDES sumber utama anggaran/realisasi keuangan, direkonsiliasi dengan dokumen resmi. ID program strategis stabil, pemetaan kode tahunan many-to-many tanpa penghitungan ganda.
- Bedakan target, estimasi, pagu indikatif, komitmen tahunan dan realisasi. Fasilitasi penundaan, percepatan, pemecahan kegiatan, perubahan volume/sumber dana, lintas pemerintahan, pembangunan di luar APBDes.
- Rolling planning, proyeksi fiskal menurut pembatasan sumber dana, indikator input/output/outcome/impact dengan agregasi yang sesuai. Riwayat revisi; tidak otomatis mengubah rencana yang disahkan.

#### 4. Referensi harga dan RAB
- SSH kabupaten tahun berlaku; SSH sebelumnya hanya referensi sementara dengan status/tahun jelas dan penggunaan mengikuti aturan. Toko lokal, marketplace, distributor luar daerah, transaksi historis dan survei Android.
- ID barang independen, spesifikasi/alias/unit yang konsisten, pemetaan akun tahunan; histori harga, tanggal, sumber, bukti, pajak, MOQ, ongkir, bongkar/lansir dan biaya sampai lokasi.
- Snapshot harga RAB tidak berubah ketika referensi diperbarui. Estimasi ulang untuk rencana belum dilaksanakan.
- Pemilihan tidak semata harga termurah: kualitas, ketersediaan, kemudahan pengadaan, waktu, garansi, layanan, administrasi, riwayat pemasok dan total biaya. Kriteria wajib tidak boleh dikompensasi skor; pembobotan opsional per kategori, alasan pilihan dan evaluasi hasil pengadaan.
- API jika tersedia atau input manual; jangan bergantung pada scraping rapuh. AI membantu tanpa mengarang data.

#### 5. Tenaga kerja dan ekonomi lokal
- Database keahlian, pengalaman, peralatan, upah, produktivitas, ketersediaan dan riwayat pekerja lokal, terkait kependudukan dengan akses terbatas dan persetujuan yang sesuai.
- Bandingkan metode lokal/eksternal/campuran menurut biaya, mutu, waktu dan manfaat ekonomi langsung; tetap mengikuti ketentuan pengadaan dan PKT. Manfaat lokal bukan otomatis pembenaran biaya tambahan.
- Kalender musim pertanian, HOK, absensi, volume harian, foto, upah, rumah tangga penerima manfaat, bahan/peralatan lokal, distribusi manfaat. Jangan mengklaim multiplier tanpa data.

#### 6. Pelaporan dan informasi eksekutif
- Dashboard, materi Musdes, laporan tahunan dan akhir masa jabatan, evaluasi RPJM, fisik/keuangan, proyeksi fiskal dan dampak ekonomi lokal. Nomenklatur/format mengikuti regulasi.
- Briefing Musdes: pendapatan belum diterima, belanja wajib, kegiatan tertunda, usulan, kalender musim, pilihan dan keputusan kembali ke perencanaan.
- Template berversi dengan sumber dan masa berlaku, bukan hardcoded Rust. Data as-of, rekonsiliasi dan angka deterministik; AI untuk narasi, tren, anomali dan presentasi. Tandai data kurang; arsip laporan disahkan dengan snapshot, versi template, dasar hukum dan penandatangan.
- Potensi keluaran DOCX/XLSX/PDF/PPTX/HTML. Pembuatan slide awalnya oleh AI eksternal; tidak perlu mesin slide sendiri.

#### 7. AI opsional, API dan MCP
- Database → core service Rust (query/agregasi/validasi/otorisasi) → REST API dan MCP tipis berbagi core → AI lokal/eksternal.
- Domain tools, bukan SQL mentah/shell; ringkasan agregat sebagai default, detail sesuai hak akses. Paket briefing Musdes, laporan tahunan dan akhir jabatan untuk efisiensi token.
- Modul AI Reporting & Presentation terpisah jika teknologi memungkinkan; dapat dinonaktifkan, tidak mengikat model/provider, keluaran editable, fungsi utama independen.
- Tunnel MCP on-demand: operator menentukan cakupan/durasi, koneksi keluar terenkripsi, kredensial sementara, read-only default, audit, penghentian manual dan otomatis. Default mati. Penutupan tunnel tidak menarik kembali data yang sudah dikirim; minimisasi sebelum pengiriman. Teknologi tunnel belum dipilih.

#### 8. Arsitektur federatif dan offline-standalone (persyaratan fundamental)
- Setiap desa tetap memiliki server internal dan database operasional sendiri, termasuk ketika diterapkan satu kabupaten. Kabupaten sebagai layanan tambahan untuk koordinasi, agregasi laporan, monitoring, distribusi regulasi/SSH/template/pagu/pembaruan.
- Pertukaran data sesuai kewenangan; tidak ada akses bebas ke database desa lain. UUID dan kode desa resmi, sinkronisasi inkremental, versi dan riwayat. Tidak perlu membangun federasi sekarang.
- Server desa harus dapat digunakan permanen tanpa internet: administrasi, autentikasi lokal, dokumen, pelaporan deterministik, data lokal, backup, Android melalui LAN. Hindari CDN, login eksternal wajib, aktivasi online, font/peta/OCR cloud wajib.
- Fungsi eksternal (SISKEUDES online, marketplace, AI eksternal, sinkronisasi kabupaten) hanya tersedia ketika koneksi memungkinkan; data terakhir diberi status/tanggal. Tidak menyamakan cache dengan data terkini.
- Impor/ekspor paket file untuk lingkungan terisolasi (regulasi, SSH, template, pembaruan, data resmi dan laporan), manifest, versi, sumber, checksum dan tanda tangan digital sesuai kebutuhan.
- Mode isolated, connected-on-demand, federated menggunakan aplikasi dan struktur database yang sama.
- Kriteria penerimaan: putuskan internet server dan pastikan seluruh fungsi pokok tetap berjalan.

#### 9. VPN dan pemisahan konektivitas
- LAN untuk administrasi; VPN privat seperti NetBird untuk akses pengguna dari luar kantor; VPN tersegmentasi untuk pertukaran desa-kabupaten; tunnel MCP sementara untuk AI; gateway web publik terpisah.
- Jangan mengembangkan protokol VPN sendiri. NetBird/WireGuard/Headscale/Tailscale atau VPN pemerintah sebagai opsi; tidak mengikat satu penyedia. Aplikasi tetap berjalan saat VPN gagal.
- Kabupaten hanya mengakses API/data yang diizinkan, bukan seluruh database. Akses online bersifat opsional.

#### Prinsip desain
Local-first, offline-standalone, federated, modular, AI-optional, online-on-demand, single entry multiple outputs, data portability, human authority, historical integrity, technology independence.

#### Urutan pengembangan
Fungsi pokok terlebih dahulu; siapkan model data dan antarmuka yang tidak menghalangi ekspansi. Implementasikan modul lanjutan menurut kebutuhan nyata. Pilihan teknologi, detail skema dan tahapan implementasi ditentukan saat pengerjaan. Issue ini tidak mengubah kode atau menetapkan target rilis.

### Media Server — [Issue #3](https://github.com/armanrahmanto/WANUSADA/issues/3)

#### Keputusan desain (25 Desember 2026)
Melengkapi #1 dan #2. WANUSADA Media Server merupakan komponen logis independen, dapat berjalan bersama Core dan database pada satu laptop bekas (target awal i7 generasi 3, RAM 8 GB, SSD 256 GB), lalu dipindahkan ke mesin lain melalui LAN tanpa internet dan tanpa perubahan referensi file. Gunakan API internal terautentikasi, Rust, filesystem biasa, identitas File UUID, Storage ID, path relatif, ukuran dan SHA-256. Core mengelola hubungan administratif; Media Server mengelola file. Tidak perlu distributed storage atau Kubernetes.

#### Penyimpanan dan pemrosesan
- Dukungan HDD lokal, eksternal dan direktori jaringan; beberapa volume dengan batas kapasitas, status aktif/baca saja/offline; file baru diarahkan ke volume tersedia, file lama tetap dapat diakses. Jangan diam-diam menulis ke disk sistem jika volume hilang.
- Upload resumable/idempotent, verifikasi hash, metadata EXIF/GPS/waktu, thumbnail, deduplikasi aman, backup dan pemulihan konsisten dengan database Core. Migrasi media mempertahankan ID dan memverifikasi integritas sebelum menghapus salinan sumber.
- Antrean pekerjaan persisten sederhana dengan batas CPU dan jadwal; pemrosesan berat tidak menghambat pelayanan. Kegagalan Media Server tidak harus menghentikan fungsi administrasi yang tidak membutuhkan file.

#### Media Storage Policy
Profil konfigurabel dan berversi: PHOTO_STANDARD (resolusi asli, kompresi adaptif WebP kualitas tinggi), PHOTO_EVIDENCE (asli), DOCUMENT_OCR (tetap berwarna), DOCUMENT_ORIGINAL, VIDEO_STANDARD, VIDEO_HIGH_DETAIL, AUDIO_MEETING. Video rutin H.265 720p/1080p dengan bitrate adaptif; FFmpeg sebagai kandidat, bukan kewajiban codec permanen. Thumbnail terpisah. Jangan mengubah bukti resmi yang memerlukan keaslian; simpan asli beserta hash, metadata dan hubungan dengan turunan.

#### Foto surat berwarna: kompresi adaptif berbasis konten
Keputusan pengguna: surat tetap berwarna; pengurangan data piksel pada area di luar tulisan yang tidak mengandung informasi, bukan konversi grayscale atau penurunan resolusi seragam. Kandidat Mixed Raster Content (MRC), segmentasi adaptif dan WebP lossless/near-lossless. Deteksi batas dokumen, koreksi perspektif dan pencahayaan, segmentasi tulisan/garis/stempel/tanda tangan/logo/foto/latar; pertahankan ketajaman tulisan dan warna penting, sederhanakan tekstur/noise latar yang aman. Watermark, tulisan pensil, anotasi samar, unsur pengaman, tabel dan tanda tangan tidak boleh hilang. Jika segmentasi tidak meyakinkan, gunakan kompresi konservatif atau simpan asli. Jangan merekonstruksi isi secara generatif. OpenCV, Sauvola (untuk deteksi saja), Tesseract OCR sebagai kandidat offline. PDF dengan lapisan teks OCR opsional; teks OCR mentah dan koreksi terverifikasi dibedakan.

#### Validasi
Bandingkan OCR sebelum/sesudah, keterbacaan visual, detail warna/stempel/tanda tangan, ukuran, CPU/waktu dan RAM pada sampel representatif surat desa. OCR bukan satu-satunya kriteria. Target eksploratif foto surat 150–500 KB, MRC sederhana 50–250 KB; bukan batas wajib atau hasil benchmark. Jangan menghapus sumber sebelum validasi dan kebijakan retensi mengizinkan. Sampel dokumen warga tidak dipublikasikan di repo publik.

#### Tahapan
1. API penyimpanan/pengambilan, metadata, hash, thumbnail, konfigurasi volume dan backup.
2. Profil kompresi foto dan dokumen berwarna, OCR dan validasi.
3. Video transcoding/streaming dan antrean terjadwal.
4. Migrasi ke mesin terpisah dan ekspansi multidisk; multi-Media Server hanya jika diperlukan.

Status: rancangan/backlog, belum implementasi. Detail codec, ambang kualitas dan benchmark ditetapkan setelah uji sampel. Pertahankan local-first, offline-standalone, modular secara logis dan fleksibel secara fisik.


## M0.2 — Arsitektur ditetapkan (26 Desember 2026)

Pemilik proyek menyetujui Modular Monolith dengan layanan pendukung independen. Core Rust adalah satu aplikasi dengan modul domain internal yang berkomunikasi melalui fungsi/antarmuka Rust, bukan HTTP antarmodul. Satu database operasional per desa; mesin database dan framework belum dipilih. Adapter SISKEUDES berada di Core. Media Server dan portal publik merupakan aplikasi independen; portal memiliki database publik terpisah. Android adalah client offline dengan sinkronisasi API. MCP merupakan adapter AI opsional yang menggunakan layanan domain dan otorisasi Core; tidak memberikan akses SQL mentah. REST API untuk client Android; HTTP/HTTPS untuk browser; API internal terautentikasi untuk Media Server; sinkronisasi API untuk portal. LAN tetap berfungsi tanpa internet; VPN opsional.

Deployment awal: Core, database dan Media Server pada satu laptop i7 generasi 3, RAM 8 GB, SSD 256 GB sebagai target yang belum diuji. Bila diperlukan, pindahkan Media Server beserta volume HDD ke mesin kedua, kemudian database ke mesin tersendiri tanpa mengubah logika domain. Tidak perlu Kubernetes, Redis, broker pesan eksternal atau distributed database pada tahap awal. Antrean persisten sederhana dapat digunakan bila diperlukan. Pemisahan proses tidak berarti seluruh modul harus menjadi microservices. Pertahankan batas internal/publik, backup dan audit yang telah disepakati.

Keputusan ini memperjelas topologi konseptual sebelumnya, bukan persetujuan implementasi. M0.3 membahas teknologi dan database.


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


## M0.4.2 — Individu, kependudukan, silsilah dan profil opsional (26 Desember 2026)
Keputusan konseptual: persons UUID permanen, NIK opsional unik jika terisi, nama utama, sex_code, tempat/tanggal lahir, jam lahir TIME opsional, zona IANA dan ketelitian tanggal/waktu, agama, golongan darah, kewarganegaraan, audit. NULL bukan tengah malam. Tanggal historis parsial/rentang/perkiraan dan teks asli tidak boleh direkayasa. person_names menyimpan alias dan histori; kesamaan nama tidak otomatis merge. life_events, person_sources, families, family_members, kinships (dua individu, jenis hubungan, periode, verifikasi, sumber), inheritance_cases; recursive CTE dengan pencegahan siklus, bukan graph DB; KK bukan bukti biologis, silsilah bukan penetapan hak waris. Statistik historis memakai tanggal acuan.
Alamat: core.addresses terstruktur negara/wilayah/dusun/RT/RW/jalan/nomor/kode pos/teks asli/koordinat opsional; mendukung luar negeri dan alamat parsial. population.residencies menyimpan histori aktual, utama/sekunder/sementara, periode, alasan pindah, sumber/verifikasi; boleh simultan. registered_addresses menyimpan histori KTP per individu dan KK per keluarga, periode dan sumber dokumen; alamat historis tidak ditimpa. Pisahkan statistik administratif dan aktual.
Standar lintas domain: controlled denormalization, sumber relasional otoritatif; population.person_summary 1:1, nik, primary_name/search_name, birth_date, sex_code, is_deceased/death_date, has_nik/ktp/kk, citizenship_id, marital_status_id, ever_married, occupation/education, is_tni/is_polri aktif, ktp/kk/residence_village_id, residence_since, registered_since, rt/rw, updated_at. NULL berbeda dari FALSE. Perbarui individu terdampak secara transaksional, dapat rebuild; jangan simpan umur tetap, gunakan cutoff tanggal lahir. Indeks selektif B-tree/composite/partial/trigram; benchmark sebelum optimasi tambahan. Ringkasan land/asset/finance/activity hanya bila bermanfaat. Tidak perlu cache eksternal. Untuk pemilihan: election.events/rules/voters/voter_exceptions sebagai rancangan domain, aturan versi per kegiatan dengan tanggal acuan, dasar alamat, durasi, usia/perkawinan dan status lain sesuai regulasi resmi; hasil memenuhi/tidak/perlu verifikasi beserta alasan, snapshot DPS/DPSHP/DPT tidak otomatis berubah. Tidak ada flag kelayakan universal. Contoh filter bukan aturan hukum. Evaluasi historis memakai sumber temporal bukan ringkasan terkini.
Profil opsional (tidak menghambat pelayanan): education_history (jenjang, institusi, jurusan, periode, status selesai, kualifikasi, bukti); occupation_history (jenis, organisasi, jabatan, hubungan kerja, alamat kerja, periode; boleh simultan); person_skills dengan core.skills (keahlian, tingkat, awal pengalaman, sertifikasi, verifikasi, catatan); person_disabilities (jenis, onset, kebutuhan dukungan, alat bantu, verifikasi, catatan; boleh banyak). Ringkasan highest_education_id, current_education_id, primary_occupation_id, employment_status_id, has_skills, has_disability; akses khusus data disabilitas termasuk flag, bukan dasar otomatis pembatasan hak pilih/pelayanan. Indeks skill_id untuk pencarian keterampilan. Data opsional tidak wajib diisi. Detail DDL, constraint, hak akses dan benchmark belum diuji; tidak ada implementasi. Titik lanjut M0.4.3 wilayah, organisasi dan jabatan.


## M0.4.3 — Wilayah, organisasi dan jabatan (disetujui 26 Desember 2026)
core.administrative_areas: UUID, parent_id, area_type_id, name, official_code, valid_from/until, is_active, geometry_id opsional. Hierarki dinamis negara hingga RT/RW/dusun, histori nama/kode/induk/batas serta pemekaran/penggabungan; cegah siklus. core.area_summary menyimpan ancestor IDs country/province/regency/district/village/hamlet/rw/rt dan full_name untuk pencarian; perbarui turunan terdampak secara transaksional. GIS opsional.
core.organizations: UUID, parent_id, organization_type_id, name, short_name, area_id, address_id, established_date, dissolved_date, legal_document_id, is_active. Model generik pemerintah, BPD, BUMDes, kelompok masyarakat, pertanian, kesehatan, panitia sementara dan eksternal. Organisasi bubar tetap historis. core.position_types, organization_positions, position_assignments, organization_members, organization_units; jabatan terpisah dari individu, penugasan dan keanggotaan temporal, SK/dokumen, definitif/Plt/Plh, alasan akhir; beberapa jabatan simultan dimungkinkan. Rangkap jabatan diperingatkan menurut regulasi versi/tanggal berlaku dan dasar hukum, bukan hardcode atau pemberhentian otomatis. organization_summary, position_summary dan penanda person_summary hanya jika berguna; indeks person_id untuk seluruh jabatan. Individu, jabatan, akun dan kewenangan terpisah. Kode resmi, constraint dan GIS belum diverifikasi; belum DDL/kode. Lanjut M0.4.4.


## M0.4.4 — Pengguna, kewenangan dan audit (disetujui 26 Desember 2026)
RBAC bercakupan wilayah/organisasi/objek; individu, jabatan, akun dan izin terpisah. core.users, user_identities, roles, permissions, role_permissions, user_roles, user_sessions, delegations; audit.events, audit.record_changes. Izin tindakan per modul (read/create/update/export/sensitive.read/verify/approve/manage), role konfigurabel, beberapa role per pengguna, contoh jabatan bukan kewenangan hukum. Akun nonaktif tetap historis. Delegasi dengan pemberi/penerima, izin, periode, dasar, pencabutan; tidak melebihi izin sah yang dapat dilimpahkan. Autentikasi lokal username/password Argon2id, offline tanpa internet; OAuth Google/penyedia lain portal publik, PIN lokal Android, TOTP opsional. Audit metadata record, tindakan penting (login, ekspor, akses sensitif, pengesahan, penghapusan, perubahan izin) dan perubahan penting before/after atribut JSONB; jangan log password/token/rahasia atau semua query. Cache izin efektif opsional dalam memori Rust, invalidasi segera saat perubahan/pencabutan, tanpa Redis. Pemulihan admin melalui akses server lokal berwenang, diaudit, tanpa backdoor/password universal/ketergantungan pengembang. Detail sesi, revokasi, pemulihan dan kontrol data sensitif belum diuji; belum DDL/kode. Lanjut M0.4.5.


## M0.4.5 — Pertanahan, aset dan pemetaan multisumber (disetujui 26 Desember 2026)
land.parcels UUID, parcel_identifiers (NOP/NIB/persil bukan PK), rights/right_holders (bersama), possessions, land_uses, boundaries, parcel_documents, parcel_lineage, parcel_summary. Pisahkan objek, hak, pemegang hak, penguasaan, pemanfaatan, penanggung jawab, luas resmi dan aktual; histori dan sumber dipertahankan. Pemecahan/penggabungan menghasilkan UUID baru dan relasi historis. land.cultivations: bidang, penggarap, tanaman/varietas, luas, tanggal tanam, estimasi/aktual panen dan produksi, satuan, irigasi; beberapa tanaman simultan. core.measurement_units: dimensi, konversi, satuan lokal menurut wilayah, simpan nilai/satuan asli dan konversi.
asset.items/categories/acquisitions/valuations/locations/custodians/conditions/maintenance/movements/disposals/documents/asset_summary. Aset tanah merujuk parcel, tidak duplikasi bidang. Valuasi historis NUMERIC fleksibel, jenis perolehan/buku/pasar/NJOP/penilaian resmi berbeda. Ringkasan terkendali untuk lokasi, luas, status, kondisi, penanggung jawab dan nilai; tidak menghilangkan relasi jamak. Integrasi kegiatan, keuangan, dokumen, media, perencanaan.
Pemetaan multisumber: land.map_sources/map_layers/map_versions/map_features/feature_identifiers/feature_links/reconciliation_records/survey_records. Layer dinamis PBB-P2, BPN, PTSL, peta desa historis, tanah kas, pertanian, proyek, survei dan rekonsiliasi. Simpan data awal dan semua versi asli, waktu berlaku/penerimaan, sumber, metode, petugas, CRS asli, identitas asli dan file asli SHA256 di Media Server. Geometri/atribut query di PostgreSQL. Hubungan many-to-many antarfitur dan bidang internal: identik, bagian, mencakup, overlap, beda batas, dugaan belum terverifikasi. Pencocokan spasial kandidat untuk verifikasi operator; rekonsiliasi tidak menimpa sumber atau mengubah status hukum. Format target SHP, GeoJSON, KML/KMZ, GeoPackage, DXF, GeoTIFF, JPG/PDF, CSV; georeferencing peta lama tanpa mengubah asli. PostGIS resmi untuk modul pemetaan ketika diimplementasikan, GiST selektif. Klasifikasi aset resmi, penyusutan, format/CRS, kompatibilitas Windows/Linux dan SISKEUDES belum diverifikasi. Belum implementasi. Lanjut M0.4.6.


## M0.4.6 — Aktivitas, persuratan dan dokumen (disetujui 26 Desember 2026)
ActivityID UUID independen dari SISKEUDES; kegiatan bertingkat dan lintas tahun, boleh tanpa anggaran, relasi banyak transaksi, personel, lokasi, dokumen, aset, media, perencanaan dan laporan. activity.activities/activity_types/participants/locations/schedules/logs/outputs/status_history/activity_summary; parent_id, organisasi, judul/uraian, rencana/aktual mulai-akhir, penanggung jawab/status.
document.documents/document_types/document_versions/correspondences/parties/templates/template_versions/approvals/dispositions/deliveries/attachments/document_summary. Alur konfigurabel permohonan/draft/verifikasi/persetujuan/penomoran/penerbitan/pengiriman/arsip. Snapshot surat terbit, penandatangan, template dan file; koreksi/pembatalan/pengganti terhubung, tidak menimpa. Template runtime dengan variabel/fungsi domain terbatas, tanpa SQL/kode bebas; Askama untuk UI. Engine runtime, PDF/DOCX dan TTE belum dipilih.
Penomoran berbasis regulasi: legal.regulations/regulation_versions dan rujukan pasal/lampiran; document.classification_schemes/classification_codes/numbering_rules/numbering_rule_versions/number_sequences/number_registers. Versi aturan menyimpan dasar/versi/pasal, format, klasifikasi, cakupan seri, reset period, masa berlaku, status verifikasi. Nomor unik per seri secara transaksional, nomor batal tidak otomatis dipakai ulang, nomor historis tetap asli. Perubahan konfigurasi terverifikasi tanpa perubahan Rust. AI rekomendasi klasifikasi/jenis/dasar/format/pejabat/retensi dengan rujukan; mesin deterministik offline menghasilkan nomor. Referensi awal Permendagri 83/2022, 1/2023, aturan Purworejo, administrasi desa dan kearsipan; keberlakuan dan penerapan belum diverifikasi, contoh format bukan aturan resmi.
document.file_references/ocr_results/ocr_corrections/classifications/retention_rules/physical_archives; referensi UUID Media Server, OCR asli dan koreksi terpisah, arsip fisik ruangan/lemari/rak/boks/map/berkas. Pencarian B-tree/trigram/full-text PostgreSQL dan ringkasan selektif, tanpa Elasticsearch/vector DB wajib. Android offline foto/video/GPS/catatan/peserta/ActivityID, antrean UUID/checksum/retry, sinkronisasi Core dan Media, hapus lokal hanya setelah penerimaan dan integritas dikonfirmasi. Belum DDL/kode; lanjut M0.4.7.


## M0.4.7 — Relasi antarmodul (disetujui 26 Desember 2026)
Identitas bisnis UUIDv7; setiap domain memiliki sumber kebenaran tunggal (population individu/keluarga, core alamat/wilayah/organisasi/jabatan/akun, land bidang/hak, asset inventaris, finance transaksi, planning program, activity kegiatan, document dokumen, legal regulasi, Media Server file). Redundansi hanya ringkasan terkendali dan snapshot historis. Relasi langsung lintas schema dengan FK eksplisit dan tabel penghubung many-to-many: activity.participants/parcels/assets/transactions/documents, planning.program_activities, land.parcel_documents, asset.asset_documents. ActivityID bukan perantara wajib. Hindari tabel relasi bisnis polimorfik universal. integration.external_identifiers khusus pemetaan eksternal: UUID, source_system_id/version/namespace (termasuk tahun), external_entity_type/id, internal_entity_type/id, mapping_status, last_synced_at; bukan pengganti FK bisnis. Integrasi eksternal hanya akses sah. Transaksi PostgreSQL atomik lintas modul, fungsi Rust dan SQL JOIN; proses luar DB (Media, Android, portal) memakai status, retry dan idempotensi tanpa distributed transaction. API internal Media, sinkronisasi portal, REST Android, MCP/AI domain API terbatas sesuai izin. Tanpa broker/Redis/microservices internal. Belum DDL, constraint atau benchmark. M0.4 selesai konseptual; lanjut M0.5.


## Status M0.5 — Ditunda (26 Desember 2026)
Atas keputusan pengguna, penyesuaian SISKEUDES dan sistem keuangan ditunda sampai database aktual di laptop tersedia. Pertahankan rancangan sebelumnya; jangan mengasumsikan nama tabel, kolom, relasi atau query sumber. M0.5 belum selesai dan bukan dibatalkan. Lanjut M0.6 penetapan lingkup MVP modul non-keuangan; belum ada persetujuan implementasi.


## M0.6 — Lingkup MVP (disetujui 26 Desember 2026)
Roadmap: M1 fondasi (PostgreSQL/Rust/frontend/konfigurasi/wilayah/organisasi/akun/izin/audit/backup); M2 kependudukan (individu/keluarga/alamat/domisili/silsilah/riwayat/pendidikan/pekerjaan/skill); M3 Media Server; M4 regulasi/persuratan/arsip/OCR; M5 aktivitas; M6 pertanahan/aset; M7 pemilihan; M8 perencanaan; M9 Android/portal; M10 AI/MCP. MVP operasional pertama M1–M4: Windows/Linux, LAN/offline, backup/restore, impor Excel/CSV, pencarian dan riwayat penduduk, media dasar, regulasi, surat/penomoran/arsip/OCR dasar. M7 dapat dipercepat setelah M2 untuk kebutuhan Pilkades 22 Februari 2027, dengan dependensi aktual dipenuhi; bukan jaminan tenggat. M0.5 SISKEUDES/keuangan ditunda, tidak masuk urutan tetap. Modul selesai langsung bermanfaat, buat tabel/folder saat diperlukan, dummy bukan produksi, migration menjaga data, pengujian terfokus, hindari overengineering, checkpoint GitHub. Target laptop i7 gen3 RAM 8 GB SSD 256 GB, LAN/offline, Media Server awal satu mesin; belum benchmark. Lanjut M0.7; belum implementasi.


## M0.7 — Finalisasi rancangan (disetujui 26 Desember 2026)
Cargo workspace target crates/core, media, portal, shared; frontend/templates/layouts/pages/partials dan static/css/js/icons; migrations, config, references, scripts, tests, docs dibuat saat dibutuhkan. Core main/app/config/db dan modules identity/population/organization/legal/document/activity/land/asset/election/planning/integration; modul internal bukan service/crate terpisah tanpa kebutuhan. Rust snake_case/PascalCase, SQL snake_case, source Inggris/UI Indonesia, konfigurasi terpusat, SQLx SQL langsung, Result/error terstruktur, rustfmt/Clippy, reusable fungsi dan CSS variables, SSR HTMX lokal, pagination/filter/validasi server, JS minimal, desktop/mobile. Pengujian terfokus risiko integritas DB, akses, backup/restore, nomor surat, keuangan, file, sync dan regresi; bukan setiap fungsi trivial. Migration bernomor immutable setelah diterapkan, backup sebelum perubahan berisiko, histori dipertahankan, DB test terpisah, data produksi tidak ke GitHub. Alur kebutuhan→baca rancangan/source→implementasi bertahap→compile/test→perbaikan→commit→checkpoint. Keputusan rutin mandiri; perubahan arsitektur/penghapusan fitur/lisensi/tindakan berisiko data produksi perlu persetujuan. Dokumentasi AGENTS, README, PROJECT_STATE, RANCANGAN_AWAL, ARCHITECTURE, DATABASE, ROADMAP, CHANGELOG, DEPLOYMENT tanpa pengulangan, dibuat sesuai kebutuhan. Teknologi final sesuai keputusan M0 sebelumnya; FFmpeg kandidat, Tiberius/SISKEUDES ditunda, WCL v1.0 perlu review legal. Dependency/platform/performa belum diverifikasi. M0 selesai konseptual kecuali M0.5 ditunda. Berikutnya M1 fondasi setelah otorisasi implementasi dan penyesuaian AGENTS.md.
