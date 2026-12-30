# WANUSADA — Rancangan database keuangan v0.1

Tanggal: 2026-12-30. Status: desain logis awal M0.5, untuk review; bukan migrasi SQL atau otorisasi implementasi. M1.5 tetap berjalan terpisah.

## 1. Tujuan dan batas

- Mengelola RKPDes, APBDes, RAB, RAK, pelaksanaan, bukti, penatausahaan, pajak dan rekonsiliasi tanpa ketergantungan terhadap tanggal peluncuran SISKEUDES tahunan.
- Dokumen legal yang sah menentukan kewenangan belanja. Draft WANUSADA bukan APBDes sah; SISKEUDES tetap sistem keuangan resmi dalam fase interoperabilitas sekarang. Perbedaan data resmi dan lokal harus tampak, tidak diselesaikan dengan menimpa salah satu.
- Adaptasi tahunan aturan sumber dana, rekening, SSH, pajak, pengadaan dan otorisasi; tidak hardcode tahun atau tarif. Peraturan dan kebijakan lokal mesti diverifikasi sebelum diaktifkan. Tidak ada transfer bank, penulisan SISKEUDES kabupaten, atau otomatisasi Coretax yang diasumsikan tersedia.
- Menggunakan PostgreSQL/Rust, satu database per desa, lintas seluruh tahun anggaran. Tidak membuat database, schema, ataupun set tabel baru per tahun. Referensi stabil ke fondasi M1: village_profile.id, organizations.id, organization_positions.id, position_assignments.id (migrasi 0001–0004 dalam crates/core/migrations). Tabel penduduk/person/user yang belum tersedia bukan FK fisik baru pada tahap ini. Integrasi activity, planning, document, asset dirinci sebelum DDL; jangan menduplikasi tabel yang sudah dibuat M1.
- Rujukan: docs/RANCANGAN_AWAL.md; legacy/siskeudes/2026-audit/schema/README.md dan inventaris metadata 2026; legacy/siskeudes/2018-r1.06 hanya referensi kompatibilitas, bukan skema target. Tidak ada data nyata desa lain, kredensial atau isi dokumen pribadi pada repo.

### 1.1 Keputusan pemilik: satu database lintas tahun

- Tahun anggaran adalah entitas data fin_year, bukan database fisik. Tahun baru dibuat dengan INSERT root tahun dan master/version yang relevan; tidak perlu clone DB, restore DB tahun lalu, atau mengganti koneksi aplikasi. Satu kumpulan tabel yang sama untuk semua tahun.
- Master stabil desa, orang/pihak, organisasi, supplier dan rekening bank dipakai lintas tahun; aturan, kode rekening, SSH, alokasi, pagu, RKPDes, RAB, RAK dan transaksi punya scope tahun atau masa berlaku yang eksplisit. Jangan copy master stabil tahunan. Identitas/kode historis dipertahankan; jangan join ke versi terbaru secara implisit.
- Beberapa tahun dapat hidup bersamaan: tahun lalu closed/read-only, tahun berjalan open, tahun depan planning/draft. Tahun closing hanya menerima operasi yang sah dan terotorisasi; tahun closed tidak dapat dimutasi diam-diam. Transaksi normal tidak berpindah tahun karena default pilihan UI berubah.
- Pergantian tahun: buat tahun berikut idempotent, siapkan master dan draft, rekonsiliasi dan sahkan saldo awal/SILPA per sumber dari tahun sebelumnya setelah penutupan. Saldo awal adalah fakta carry-forward berprovenance; tidak menyalin transaksi lama atau mengakui kembali pendapatan. Koreksi/retur lintas tahun memiliki tahun posting sendiri serta tautan historis ke transaksi asal, sesuai treatment rule yang diverifikasi.
- FK tahun yang sama untuk transaksi biasa; tautan lintas tahun hanya secara eksplisit untuk carry-forward, koreksi yang sah, riwayat kegiatan dan aset. Gunakan query/view/filter tahun untuk laporan dan otorisasi; dashboard multi-tahun menggunakan data yang sama tanpa membuka DB lama.
- SISKEUDES boleh menggunakan database eksternal tahunan; adapter memilih koneksi/edisi sumber sesuai tahun dan menjaga mapping terpisah, tetapi semua hasil import masuk DB WANUSADA yang sama. DB dev/test/backup terpisah karena lingkungan/keamanan, bukan tahun fiskal.
- Jangan melakukan partisi tabel per tahun sebagai default. Evaluasi pengindeksan dan partisi hanya berdasarkan ukuran/EXPLAIN/benchmark gabungan; sekalipun dipakai tetap satu DB dan logical table yang sama. Backup/restore mencakup keseluruhan sejarah dan manifest dokumen; uji pemulihan laporan tahun terdahulu.

## 2. Identitas, tipe data, dan aturan umum

Nama berikut adalah kandidat tabel logis, snake_case Inggris. Prefix domain menghindari bentrok dengan tabel M1 di schema yang sudah digunakan. Pilihan schema fisik final ditunda sampai inspeksi lengkap. PK entitas bisnis UUIDv7 dari aplikasi; detail tanpa identitas mandiri boleh PK komposit. INTEGER/SMALLINT untuk ID referensi numerik, urutan dan tahun/bulan; kode eksternal tetap TEXT bila mengandung titik, nol awal, atau arti format. Tahun SMALLINT, month SMALLINT 1–12, DATE untuk tanggal hukum/akuntansi; TIMESTAMPTZ UTC untuk audit, antarmuka WIB/setempat. Nilai uang awal NUMERIC(20,4), kuantitas/harga satuan NUMERIC(20,6), tidak float. Pembulatan dibakukan per rule version; nilai resmi dan selisih pembulatan diverifikasi terhadap SISKEUDES. BIGINT rupiah dapat dipertimbangkan jika bukti menunjukkan seluruh nilai posting bulat dan konversi lossless.

Tiap tabel mutable memakai audit created_at/by, updated_at/by menurut konvensi foundation. Keputusan penting mempunyai actor, role pada saat keputusan, timestamp, alasan, dan dokumen dasar. Data approved/posted immutable, koreksi lewat peristiwa baru. ID lintas dokumen stabil; nomor dokumen bukan PK. Kolom year/domain key redundan hanya untuk integritas FK komposit, filter dan indeks yang nyata; JANGAN menyalin seluruh nama atau saldo pada setiap baris tanpa kebutuhan. ON DELETE RESTRICT untuk data legal/keuangan dan catatan induk yang sudah dipakai. Hapus draft anak yang belum pernah dipakai hanya via transaksi yang terkontrol.

## 3. Data dictionary — fondasi dan master tahunan

Notasi FK mengacu ID tabel induk; nama tabel adalah kandidat, kolom audit umum tidak diulang. Semua data anggaran memiliki scope desa dan fiscal_year; FK komposit memastikan lineage scope sama, bukan sekadar FK UUID. Scope tersimpan langsung pada root dan pada child utama yang memerlukan verifikasi/indeks, child lain diturunkan melalui induknya.

| Tabel | Kolom utama dan relasi | Integritas |
|---|---|---|
| fin_year | id, village_id FK, year, status, effective_budget_revision_id nullable | unique(village_id,year); pointer hanya revisi efektif milik tahun sama; lock root untuk posting/revisi |
| fin_rule_version | id, rule_kind, jurisdiction, applicable_year, effective_from/to, source_title, citation, version, status, verified_by/at, parameters | append-only setelah verified; konflik rule scope tidak boleh diam-diam dipilih; parameter typed saat DDL |
| fin_ref_release | id, fin_year_id, dataset_kind, jurisdiction, version_no, source_ref, effective_from/to, status, previous_id nullable, content_hash | unique(year,dataset,scope,version); immutable setelah verified/published; provisional terpisah; tidak mengaktifkan otomatis |
| fin_ref_bundle | id, fin_year_id, version_no, status | snapshot set referensi yang dipilih untuk dokumen; immutable setelah used/approved |
| fin_ref_bundle_release | bundle_id, dataset_kind, release_id | PK(bundle_id,dataset_kind); release sesuai jenis, tahun dan scope; versi katalog lain boleh dipakai hanya dengan validasi |
| fin_activity_ref | id integer, release_id, parent_id nullable, node_kind, code text, name, selectable, display_order | hierarki bidang/subbidang/kegiatan sesuai edisi; unique(release_id,node_kind,code) jika kode penuh memang unik, alternatif unique parent+local_code bila diperlukan; FK parent seversi; no cycles; level rules berversi |
| fin_account | id integer, release_id, code text, name, parent_id nullable, account_kind, selectable, display_order | unique(release_id,code) untuk kode penuh; parent seversi; no cycles; jenis/level mengikuti edisi |
| fin_activity_account_rule | id, release_id, activity_ref_id, account_id, allowed, condition_rule_id nullable, evidence_ref | hubungan aktivitas–rekening eksplisit, bukan inferensi prefix; link ke release kegiatan/rekening yang ditetapkan pada bundle; state unknown blokir approval kecuali jalur exception yang terverifikasi |
| fin_fund_source_ref | id integer, release_id, fund_source_id nullable, code text, name, selectable | kode/nama eksternal per release; stable fund_source_id hanya bila equivalence terverifikasi; unknown tidak di-merge otomatis |
| fin_fund_source | id integer, code, name | kode resmi dipetakan per edisi, bukan PK eksternal |
| fin_fund_bucket | id, fin_year_id, fund_source_ref_id, restriction_rule_id, allocation_limit, opening_balance_ref, label | distinct bucket untuk pembatasan penggunaan/asal dana; limit sah bukan prediksi kas |
| fin_catalog_item | id, item_code, name, unit_id, item_kind | identitas item standar; varian/spesifikasi terpisah bila material |
| fin_unit | id integer, code, name | unik; konversi satuan eksplisit bila tersedia |
| fin_price_version | id, fin_year_id, rule_version_id, source_type, published_on, status | SSH resmi vs survei/patokan lokal vs draft; bukan status aktif SISKEUDES |
| fin_price_item | price_version_id, catalog_item_id, location_or_spec, unit_price, tax_included | uniqueness versi/item/spesifikasi; harga historis tidak ditimpa |
| fin_external_edition | id, system, fiscal_year, schema_fingerprint, verified_at, status | edition dapat belum tersedia; jangan mengarang kode baru |
| fin_code_mapping | id, edition_id, release_id, internal_namespace, internal_code, external_code, verification_status | mapping versi; hanya master/code mapping, bukan generic FK transaksi; scope release/year wajib |

Paket pembiayaan dibedakan dari paket pengadaan fisik. Satu kegiatan dapat memiliki banyak paket anggaran, satu paket anggaran memiliki satu bucket sumber dana. Satu pengadaan dapat menyentuh beberapa paket lewat alokasi yang dapat diaudit; jangan memecah pengadaan untuk menghindari aturan. Sumber dana dapat berubah ketentuannya tiap tahun; versi rule tertentu disimpan bersama keputusan serta evaluasi ulang ketika aturan baru efektif.

### 3.1 Referensi resmi berversi, hierarki dan perpindahan rekening

Keputusan pemilik: REF, pembagian bidang/subbidang, kode/nama/posisi kegiatan dalam hierarki, rekening dan hubungan rekening yang boleh digunakan pada kegiatan dapat berubah setiap tahun, bahkan dalam tahun yang sama. Satu database lintas tahun tidak berarti satu REF global yang ditimpa. Setiap dataset menyimpan release sumber dan masa berlaku sendiri, dengan FK identitas internal integer yang tidak mengandung makna kode eksternal. Kode eksternal dipertahankan persis termasuk nol awal; urutan dan hierarchy snapshot dipertahankan.

- Import REF baru ke release staging; validasi parent, siklus, key, referential integrity, eligibility, penambahan/penghapusan/perpindahan kode. Hasil comparison menampilkan code/name/parent/level/eligibility change; aktivasi melalui review dan policy yang disahkan. Tidak mengganti parent, label, kode, atau permission pada release terpakai.
- Ref bundle mengikat dataset release yang diperlukan (bidang/subbidang/kegiatan, rekening, sumber, aturan hubungan kegiatan–rekening, dan katalog/ref lain yang relevan). Dokumen planning/budget mengacu bundle yang tepat. Draft tahun baru boleh memakai referensi provisional berdasarkan versi terdahulu dengan status jelas; tidak memakai label resmi tahun baru sebelum verifikasi. Mapping ke release resmi saat tersedia dengan review diff. Bundle allowance bukan izin anggaran; validasi legal dan binding masih terpisah.
- Kegiatan internal activity_year tetap stabil; klasifikasi resmi ditautkan melalui plan_activity dan fin_budget_line pada versi/binding saat dokumen berlaku. Perpindahan kegiatan/rekening dari satu parent ke parent lain dalam tahun berjalan membuat release baru; transaksi lama tetap menautkan line/binding/fund asli, sedangkan pergeseran resmi dengan kewenangan menggunakan line baru bila klasifikasi berubah. Snapshot baru mempertahankan line historis terpakai untuk traceability dan protected amount; tidak menggabungkan line dengan kode sama di versi berbeda.
- Ref yang tidak lagi tersedia tetap dapat dibaca untuk laporan lama dan penyelesaian kewajiban historis jika aturan mengizinkan; tidak selectable untuk penganggaran/pengadaan baru. Resolusi report historis mengambil release dari binding yang direkam, bukan versi terbaru atau tahun UI. Laporan resmi per tanggal mengikuti treatment dan output SISKEUDES terverifikasi.
- Crosswalk analitik lintas tahun wajib tersedia untuk pelaporan multi-tahun dengan REF tahun berjalan sebagai klasifikasi standar (keputusan pemilik); reviewed dan versioned. Kandidat typed fin_activity_ref_crosswalk, fin_account_ref_crosswalk, dan mapping sumber dana bila relevan, dengan from_ref_id, to_ref_id, relation_kind (equivalent, renamed, moved, split, merged, replaced), status, evidence_ref, reviewed_by/at. Kode identik lintas release belum tentu meaning identik. Hubungan 1:N/N:1 tidak membuktikan equivalence nilai; tidak melakukan alokasi historis tanpa dasar dan metode eksplisit. Crosswalk untuk laporan analitik terpisah, bukan update FK transaksi/rekonstruksi APBDes.

### 3.2 Pelaporan multi-tahun — basis REF tahun berjalan

- Default target klasifikasi adalah bundle REF resmi terverifikasi yang berlaku pada tahun anggaran berjalan pada tanggal laporan, bukan tahun terakhir yang dipilih dalam filter atau REF provisional tahun berikutnya. Pin target bundle, tanggal laporan, versi crosswalk dan mode laporan pada metadata hasil supaya laporan dapat direproduksi setelah REF berubah. Jika bundle resmi belum tersedia, beri status tidak siap/klasifikasi sementara berlabel jelas; tidak menganggap REF lama sebagai resmi tahun berjalan.
- Ambil fakta dan nilai dari tahun/versi asli, petakan bidang/subbidang/kegiatan, akun dan sumber yang relevan ke target melalui crosswalk yang disetujui, lalu agregasi dengan mempertahankan dimensi tahun, jenis nilai (pagu/realisasi), sumber dan asal transaksi. Jangan mengubah transaksi, referensi lama, pagu, atau snapshot legal.
- Mapping 1:1 (rename/move) memindahkan klasifikasi tanpa mengubah jumlah; N:1 (merge) menjumlah nilai sumber tepat sekali. 1:N (split) memerlukan bukti detail atau metode alokasi terverifikasi dan versi yang disetujui; jika tidak ada dasar, tempatkan nilai pada kelompok 'belum terpetakan/ambigu' dengan asal dan alasannya. Kode yang dihapus/tidak punya padanan tetap ditampilkan dalam kelompok tersebut, bukan dihilangkan atau dipaksakan. Jangan fan-out join yang menggandakan nominal. Total per tahun, jenis nilai dan sumber asal harus sama sebelum/sesudah mapping, termasuk unresolved.
- Tampilan laporan menyertakan basis REF target, versi, ringkasan nilai yang terpetakan/belum terpetakan dan drill-down ke kode/nama/hierarki tahun asli. Laporan legal satu tahun tetap memakai REF historis resmi saat dokumen/transaksi berlaku. Analitik multi-tahun menggunakan klasifikasi saat ini tanpa dianggap revisi APBDes atau pelaporan resmi historis.
- Referensi lain (jenis belanja, satuan, jenis pengadaan, pajak, BPJS, parameter, dll.) menggunakan release/validity yang sesuai; typed table/domain ditentukan setelah audit actual REF. Master internal stabil hanya untuk konsep yang terbukti sama. Jangan mengasumsikan daftar REF SISKEUDES lengkap atau aturan eligibility dari nama tabel saja.

## 4. RKPDes dan kegiatan tahunan sebelum SISKEUDES tersedia

| Tabel | Kolom utama | Integritas |
|---|---|---|
| plan_year | id, fin_year_id, planning_status | satu root rencana per tahun; tidak mensyaratkan edisi eksternal |
| plan_revision | id, plan_year_id, ref_bundle_id, previous_id, sequence, status, approved_at/by, legal_ref | revisi disetujui immutable; previous scope sama |
| activity_year | id, fin_year_id, internal_activity_code, organizational_unit_id, carry_forward_activity_id nullable | identitas stabil, FK ke activity/master planning setelah modul tersedia |
| plan_activity | plan_revision_id, activity_year_id, activity_ref_id nullable (provisional draft only), priority, proposed_amount, output_target, unit_id, location_ref, notes | snapshot; activity_ref sesuai bundle ketika approved, kecuali dasar provisional yang sah diverifikasi; kegiatan internal tetap sama |
| fin_funding_package | id, activity_year_id, fin_fund_bucket_id, package_no, label | unique per kegiatan/no paket; scope tahun sama; sumber paket tidak bisa diganti setelah dipakai |

RKPDes, perkiraan pagu pendapatan dan belanja tahun berikutnya bisa disiapkan bahkan sebelum database kabupaten tersedia. Kode internal tidak memerlukan kode SISKEUDES. Edisi tersedia -> impor master -> lakukan mapping dengan daftar perbedaan dan review -> ekspor/entry resmi sesuai otorisasi -> reconcile. RKPDes/APBDes final tidak otomatis sah akibat tombol 'sync'. Hubungkan ke RPJMDes dan carry-forward tahun terdahulu tanpa mengubah histori tahun terdahulu.

## 5. APBDes — stable identity dan versioned budget

| Tabel | Kolom utama | Integritas |
|---|---|---|
| fin_budget_revision | id, fin_year_id, ref_bundle_id, parent_revision_id, revision_no, status, change_kind, reason, recorded_at, effective_on, rule_version_id | unique(year,revision_no); parent scope sama; hanya satu pointer efektif |
| fin_legal_instrument | id, fin_year_id, type, number, signed_on, effective_on, amendment_ordinal nullable, exceptional_basis, document_id | nomor dan jenis dokumen scoped; tipe Perdes/Perkades dll; instrumen pendukung tidak selalu perubahan pagu |
| fin_revision_instrument | revision_id, instrument_id, relation_kind | typed join; aturan menentukan dokumen wajib dan scope; tidak semua revisi internal membutuhkan instrumen |
| fin_budget_line | id, fin_year_id, origin_ref_bundle_id, line_kind, account_id, fund_bucket_id, activity_year_id nullable, activity_ref_id nullable, funding_package_id nullable, parent_line_id nullable | identitas stabil; leaf posting, parent grouping; account/source/activity classification immutable setelah dipakai; pendapatan/pembiayaan bisa tanpa kegiatan; historical bindings ditahan meski bundle revisi terbaru berbeda |
| fin_budget_line_version | revision_id, budget_line_id, description, authorized_amount, active, quantity nullable, unit_price nullable | PK(revision_id,budget_line_id); snapshot lengkap; nonnegative authorized_amount; parent pagu derived, bukan saldo kedua |
| fin_budget_change_review | id, revision_id, budget_line_id, prior_amount, proposed_amount, protected_amount, rule_outcome, reason | hasil validasi historis; dihitung ulang pada publikasi, bukan sumber saldo |
| fin_revision_approval | id, revision_id, actor_id, position_ref, decision, decided_at, notes | peran sah/segregasi tugas diperiksa; immutable |
| fin_allocation_ledger | id, fin_year_id, budget_line_id, event_kind, amount, obligation_id nullable, posting_id nullable, effective_on, idempotency_key | event typed; satu efek anggaran sekali; immutable; FK terkait dipertegas sebelum DDL |

Detail pagu berupa snapshot lengkap untuk setiap revisi approved, ukuran desa mendukung strategi ini; draft dapat diedit sampai diajukan. Pagu yang berlaku tidak diubah ketika sekadar RAB pelaksanaan berubah. Anggaran legal dan RAB pelaksanaan dua versi yang berbeda. Transaksi selalu merujuk stable budget_line_id serta revision_id yang berlaku ketika disetujui; tidak ikut pindah bila rekening/sumber baru ditetapkan. Perubahan rekening/sumber yang diperbolehkan menciptakan line baru dan tidak menghapus line lama.

Status revisi: draft -> submitted -> verified -> approved -> effective -> superseded. Rejected/cancelled hanya sebelum efektif dengan audit. Revisi lama tetap bisa dilaporkan sesuai tanggal efektif; satu revisi efektif pada suatu saat untuk satu desa/tahun. Backdating bukan operasi biasa, perlu otorisasi dan analisis rekonsiliasi.

**Aturan perubahan:** Perdes penetapan, perubahan Perdes, pergeseran Perkades sebelum perubahan Perdes, pergeseran sesudah perubahan Perdes, revisi administratif nonpagu dan pengecualian masing-masing policy scope. Kebijakan pengguna: perubahan Perdes normal sekali, konsolidasikan Perkades sebelumnya di akhir tahun sejauh tenggat dan ketentuan yang sah, minimalkan perubahan sesudahnya. Batas, keadaan luar biasa, tenggat dan ruang lingkup antar rekening/sumber harus disahkan dari peraturan berlaku dan kebijakan kabupaten; belum diklaim diverifikasi dalam dokumen ini. Jadwal sistem memberi warning bukan memblokir pengecualian sah.

**Invarian pagu:** Net budget consumption diambil dari event yang diklasifikasikan menurut aturan akuntansi, bukan jumlah SPP dan pencairan sekaligus. Protected amount = konsumsi pagu diakui + sisa komitmen yang belum diakui (termasuk exposure panjar yang belum diselesaikan sejauh belum termasuk konsumsi). SPP -> pencairan -> LPJ memindahkan exposure, tidak menambah dua kali. Setiap leaf/paket/sumber/kegiatan diproteksi terhadap batas masing-masing; sumber terikat tidak dapat dipinjam otomatis. Line yang pernah cair atau ada bukti transaksi wajib tetap tercatat pada snapshot efektif; boleh turun hanya sampai protected amount dan jika aturan mengizinkan. Penerimaan kembali tidak menghapus riwayat transaksi dan hanya membebaskan pagu jika perlakuan yang sah menetapkan demikian.

Publikasi revisi dan reservasi/pengeluaran mengunci root fin_year dan stable budget_line yang relevan dengan urutan konsisten dalam transaksi PostgreSQL. Baca ulang pointer dan protected amount setelah lock; cek aggregate package/bucket/activity dan keselarasan legal; commit atomik. Jangan mengandalkan CHECK lintas tabel maupun angka cache. Tahun yang sedang closing tidak menerima transaksi normal.

## 6. RAB, survei harga, perubahan teknis dan pengadaan

| Tabel | Kolom utama | Integritas |
|---|---|---|
| fin_cost_estimate | id, activity_year_id, funding_package_id nullable, estimate_kind (budget/execution), revision_no, previous_id, budget_revision_id, status, reason | approved immutable; pelaksanaan dapat direvisi sebelum/selama kegiatan sesuai kewenangan |
| fin_cost_item | id, estimate_id, catalog_item_id nullable, description, unit_id, quantity, unit_price, extended_amount, price_item_ref nullable | sumber SSH/survei/manual dan alasan; snapshot nilai, formula/rounding |
| fin_cost_allocation | cost_item_id, budget_line_id, amount | satu item dapat split alokasi; total tepat dengan nilai item dan scope sama; akun/sumber valid |
| fin_price_survey | id, activity_year_id, surveyed_on, performed_by, method, notes | detail dan dokumen sumber |
| fin_price_offer | id, survey_id, catalog_item_id nullable, supplier_id nullable, specification, unit_id, quoted_price, tax_included, evidence_ref | bandingkan spesifikasi/satuan/tanggal; pemilihan beralasan |
| fin_procurement | id, activity_year_id, procurement_method, status, rule_version_id, supplier_id nullable | paket pengadaan fisik terpisah dari paket sumber dana; approval sesuai metode |
| fin_order | id, procurement_id, order_number, order_date, status, supplier_id, order_doc_ref | surat pemesanan/dokumen bila diperlukan |
| fin_order_item | id, order_id, cost_item_id nullable, quantity, unit_price, amount | partial delivery, tidak melebihi batas tanpa perubahan sah |
| fin_obligation | id, fin_year_id, budget_line_id, order_item_id nullable, amount, status, originated_on | reservasi yang memiliki provenance typed; biaya sudah diakui tidak lagi menjadi open commitment |

SSH lokal tetap berjalan walau master SSH SISKEUDES dinonaktifkan. Default harga otomatis pada draft berdasarkan versi yang berlaku; manual override disertai alasan dan otorisasi; harga draft berikutnya tidak menimpa RAB lama. RAB pelaksanaan menunjukkan variasi harga/volume dan dampak saldo per akun/sumber, misalnya tenda/bendungan sementara saat hujan. Item tambahan memerlukan alokasi sah, survei/approval bila diwajibkan, tidak melewati pagu kegiatan, rekening atau sumber. Kekurangan pagu -> usulan perubahan legal, bukan bypass. AHSP, minimum pembelian, pembulatan HOK, sisa material dan inventaris merupakan modul lanjutan yang terhubung; sisa fisik bukan otomatis SILPA.

Auto-split paket: masukan biaya, eligibility akun/item/sumber, sisa batas legal, prediksi kas, deadline/rule; penyelesaian deterministic dengan constraint, prioritas dan alasan. Jika infeasible -> daftar bagian yang tidak terdanai, bukan sumber dana palsu. Hasil hanya draft sampai disetujui; simpan versi policy dan input/hasil keputusan, bukan keputusan AI tidak terlacak.

## 7. RAK dan forecast kas

| Tabel | Kolom utama | Integritas |
|---|---|---|
| fin_cash_plan_revision | id, fin_year_id, budget_revision_id, revision_no, plan_kind (official/forecast), status, rule_version_id | RAK resmi berbeda dari prediksi; RKA/RAB anggaran adalah view/proyeksi snapshot, bukan pagu duplikat |
| fin_cash_plan_line | revision_id, budget_line_id, month, amount | PK(revision_id,budget_line_id,month), bulan 1–12; aggregate sesuai pagu/aturan |
| fin_receipt_forecast | id, fund_bucket_id, expected_on, expected_amount, likelihood, source, forecast_version_id | prediksi tidak menambah saldo aktual |
| fin_recurring_template | id, activity_year_id, budget_line_id, frequency, schedule_policy, amount_basis, effective_from/to | SILTAP dan rutin; referensi data jabatan/pegawai nanti; generated draft |
| fin_recurring_occurrence | id, template_id, due_date, amount, related_obligation_id nullable, status | unique(template_id,due_date); generate idempotent |

RAK mengalokasikan rencana per bulan dan per source/line, dapat ditampilkan triwulanan. Forecast tambahan memperhitungkan perkiraan pendapatan masuk, kas nyata, kewajiban, keterlambatan transfer dan musim. Sistem mengingatkan bulan defisit, tidak menjadikan forecast sebagai persetujuan pembayaran. Pengecekan ketersediaan kas per sumber terikat terpisah dari cek pagu. Istilah dan ekspor RAK/RKA tepat mengikuti edisi SISKEUDES dan formulir resmi setelah verifikasi.

## 8. Bukti, pembayaran definitif, panjar, HOK, BPJS

| Tabel | Kolom utama | Integritas |
|---|---|---|
| fin_supplier | id, name, party_ref nullable, tax_identity_ref nullable, status | minimum data; NPWP/rekening dibatasi akses; reuse master pihak bila tersedia |
| fin_receiving | id, activity_year_id, order_id nullable, supplier_id nullable, accepted_on, receiver_ref, status | bukti penerimaan barang/jasa atau pelaksanaan; required menurut jenis |
| fin_receiving_item | id, receiving_id, order_item_id nullable, cost_item_id nullable, quantity, amount, acceptance_status | partial acceptance; per item terlacak |
| fin_claim | id, receiving_id nullable, supplier_id/payee_ref, document_number, claimed_on, gross_amount, status | kuitansi/tagihan, tidak otomatis bukti pembayaran; duplicate candidate review |
| fin_claim_allocation | id, claim_id, budget_line_id, amount, obligation_id nullable | split sumber/paket; total sama dengan gross amount |
| fin_spp | id, fin_year_id, spp_number, spp_kind (definitive/advance), submitted_on, status, requester_ref, prepared_by, approved_budget_revision_id, rule_version_id | kewenangan per posisi, nomor unik scoped; approved immutable; posting tidak sama dengan approval |
| fin_spp_line | id, spp_id, budget_line_id, claim_allocation_id nullable, obligation_id nullable, gross_amount | kumulatif alokasi klaim tidak melebihi nilai sah; no double reserve |
| fin_disbursement | id, spp_id, paid_on, amount, payment_method, bank_event_id nullable, external_reference, status | satu SPP dapat beberapa pencairan; transaksi settled immutable |
| fin_disbursement_allocation | id, disbursement_id, spp_line_id, amount | total = nilai pencairan; batas nilai SPP, gross/net/tax reconciliation |
| fin_advance | id, spp_id, accountable_person_ref, due_policy_id, due_on, status | due date dari event awal yang sah; pelunasan/LPJ partial; 15 hari sebagai kebijakan lokal yang harus diverifikasi |
| fin_advance_settlement | id, advance_id, submitted_on, approved_on, status, returned_cash_event_id nullable | partial LPJ, bukti dan pengembalian dana |
| fin_advance_settlement_item | id, settlement_id, claim_allocation_id, disbursement_allocation_id, amount | tidak lebih dari exposure; LPJ tidak melakukan pencairan kedua |
| fin_work_attendance | id, activity_year_id, worker_ref, work_date, work_kind, work_quantity, unit_rate, verified_by | HOK, aturan perhitungan dan bukti kehadiran; data pekerja sensitif |
| fin_worker_payment | id, attendance_id, claim_allocation_id, amount | mencegah bayar HOK yang sama dua kali; split bila diperlukan |
| fin_worker_coverage | id, activity_year_id, worker_ref, rule_version_id, coverage_from/to, premium_amount, enrollment_ref, claim_allocation_id nullable | BPJS Ketenagakerjaan: coverage/daftar pekerja dan biaya/premi terhubung; aturan, tarif, kewajiban bayar harus diverifikasi |

Pelaksana kegiatan mengunggah bukti sebelum SPP definitif; penerimaan, barang/jasa, kuitansi draft/dokumen supplier dan surat pemesanan terhubung. Bendahara/Kaur Keuangan menyiapkan sesuai kewenangan; verifikasi & persetujuan sah tetap dilakukan. Kuitansi pembayaran ditandai statusnya dan tidak dianggap lunas sebelum konfirmasi pencairan. Kelengkapan supplier optional kecuali policy mewajibkan. SPP Panjar untuk pembayaran sebelum bukti lengkap termasuk praktik HOK Kebondalem; tanggal jatuh tempo dihitung berdasarkan rule yang telah divalidasi, 15 hari kebijakan lokal, jenis hari dan titik awal belum dipastikan. Reminder dan daftar overdue; pengajuan berikutnya sesuai aturan lokal; jangan menghapus panjar overdue. Pengeluaran dan LPJ saling menutup exposure, tidak menghitung dua kali.

## 9. Pajak, kas, pengembalian dan rekonsiliasi

| Tabel | Kolom utama | Integritas |
|---|---|---|
| fin_tax_assessment | id, claim_id, tax_rule_version_id, tax_kind, basis_amount, rate, withholding_amount, rounding, calculation_snapshot, status | kalkulasi incremental dari dokumen; evaluasi agregat transaksi/threshold supplier sesuai aturan sebelum final |
| fin_tax_spp_allocation | id, tax_assessment_id, spp_line_id, amount | alokasi pemotongan ke SPP; no duplicate withholding |
| fin_tax_remittance | id, paid_on, external_billing_ref, ntpn_ref, amount, status, evidence_ref | status resmi dari bukti; data akses terbatas |
| fin_tax_remittance_item | remittance_id, tax_spp_allocation_id, amount | partial payment; jumlah tidak melebihi kewajiban |
| fin_cash_account | id, village_id, account_kind (bank/cash), financial_institution_ref, opened_on, closed_on nullable, status | identitas rekening stabil lintas tahun; saldo derived dari cash events dan saldo awal yang sah; detail rekening terbatas |
| fin_cash_event | id, fin_year_id, account_id, event_kind, occurred_on, amount, direction, reference, source, idempotency_key, status | immutable posted; saldo derived dari event resmi; incoming/outgoing arah eksplisit |
| fin_cash_event_allocation | id, cash_event_id, fund_bucket_id, budget_line_id nullable, amount | atribusi sumber dan rekening yang sah; jumlah = cash event |
| fin_income_receipt | id, fin_year_id, received_on, payer_ref, budget_line_id, amount, cash_event_id, evidence_ref | pendapatan tunai dicatat bila diterima, tidak sama dengan setoran |
| fin_internal_transfer | id, outbound_cash_event_id, inbound_cash_event_id, status | dua kaki satu transaksi, setoran tunai ke RKD bukan pendapatan kedua; rekonsiliasi in transit |
| fin_refund | id, original_disbursement_id, cash_event_id, returned_on, reason, amount, treatment_rule_version_id | tidak membatalkan transfer settled; batas refund; beda tahun ditangani dengan rule terverifikasi |
| fin_refund_allocation | id, refund_id, disbursement_allocation_id, amount | total refund, akun/sumber asli; koreksi tax/asset bila diperlukan |
| fin_statement_import | id, cash_account_id, period_from/to, file_checksum, imported_at, source | idempotent batch import |
| fin_statement_line | id, import_id, bank_reference, value_date, direction, amount, line_no | duplicate detection lintas batch; raw reference dipertahankan |
| fin_reconciliation | id, statement_line_id, cash_event_id, matched_amount, method, approved_by/at, status | split/aggregate match, amount cap; AI hanya menyarankan |
| fin_journal_entry | id, fin_year_id, accounting_date, typed_origin_kind, status, reversal_of_id nullable, rule_version_id | kandidat internal shadow ledger; typed origin FK per jenis melalui tabel relasi, bukan polymorphic orphan |
| fin_journal_line | id, entry_id, account_id, fund_bucket_id nullable, debit, credit | debit/credit eksklusif; total debit=credit saat posting, immutable |

Jurnal bukan sistem laporan resmi pengganti SISKEUDES saat ini. Template posting dan adjustment harus diverifikasi terhadap transaksi/report resmi sebelum implementasi; koreksi deterministik dengan trace ke asal, bukan jurnal penyesuaian otomatis tanpa dasar. Pencairan yang sudah settled tidak bisa dihapus ataupun diubah; refund punya bank event terpisah. Refund tahun kini/terdahulu bisa berbeda perlakuannya, tidak otomatis menambah pagu tahun ini. Penerimaan cash harus ditindaklanjuti setoran dan dipantau batas waktu/nominal menurut ketentuan daerah (belum ditetapkan dalam dokumen). 

Tax engine tidak memakai tarif tetap. Simpan faktur/tanggal subjek objek, jenis transaksi, status wajib pajak, basis, agregasi, pembulatan dan hasil aturan yang berlaku, dengan pengecualian yang sah; final validation berdasarkan dokumen dan rule resmi. Pembayaran pajak memakai alur SISKEUDES/SiskeudesTNT/SiskeudesLink yang sudah berjalan, bukan membuat payment gateway baru. Coretax: panduan pengguna/supplier per jenis transaksi, daftar dokumen, simulasi dan ekspor hanya jika format resmi tervalidasi; tidak berasumsi ada API/akses. Tidak mengirim kredensial supplier ke AI.

## 10. Dokumen, luar APBDes, dan MCP

| Tabel | Kolom utama | Integritas |
|---|---|---|
| doc_evidence | id, kind, original_name, mime_type, captured_at, uploaded_by, current_version_id | metadata core; integrasi document domain, jangan duplikasi bila sudah tersedia |
| doc_evidence_version | id, evidence_id, version_no, sha256, file_size, local_compact_key, original_storage_key, original_sha256, storage_status | versi immutable; compact readable offline; signed original jangan diubah |
| doc_receiving_link / doc_claim_link / doc_order_link / doc_spp_link / doc_settlement_link / doc_tax_link / doc_legal_link | typed target_id, evidence_version_id, purpose | FK target nyata, bukan target_type+UUID tanpa integritas; dokumen legal perlu versi asli |
| activity_contribution | id, activity_year_id, contribution_kind, date, quantity, unit_id, valuation_estimate nullable, contributor_ref nullable, notes | swadaya di luar APBDes; terpisah dari fin ledger, anggaran dan SILPA; HOK nonpaid |
| activity_contribution_evidence | contribution_id, evidence_version_id | typed FK |

Core server menyimpan foto/PDF ringkas keterbacaan cukup dan metadata lokal; berkas asli tetap disimpan sesuai retensi, lokal sampai verifikasi salinan media server; signed original tersedia untuk audit sesuai kebutuhan. Akses LPJ tetap berfungsi saat media server mati. Tidak menyimpan file besar sebagai BLOB default. Backup konsisten DB + blob manifest, hash, recovery test dan status file pending/missing; dilarang menganggap dokumen berhasil tersimpan bila file belum durable. Akses dokumen mengikuti kegiatan dan peran, bukan public URL.

Swadaya di luar APBDes tidak masuk ekspor SISKEUDES, tidak memengaruhi realisasi resmi/saldo/SILPA; bila suatu penerimaan harus diakui resmi, kasus tersebut ditinjau terpisah dan tidak diperlakukan sebagai swadaya luar anggaran. Inventaris bahan sisa dan aset mengikuti modul inventory/asset dengan link ke penerimaan/aktivitas dan pengeluaran.

MCP hanyalah antarmuka tambahan; operator dapat memakai AI di HP sesuai role, scope desa, dan kegiatan. Semua akses melalui domain service Rust dengan validasi yang sama seperti UI; read query scoped, propose action draft, approval manusia untuk transaksi material. Tidak memberikan raw SQL, unrestricted file access, kredensial, atau pembayaran langsung. Audit tool call, actor, perubahan, dan hasil minimal; pembatasan PII. AI API internal opsional bila ada biaya, tidak menjadi dependency aplikasi. Deterministic calculation/validation remains in Rust/PostgreSQL.

## 11. SISKEUDES mapping awal dan batas kepastian

Metadata tabel 2026 yang telah diaudit adalah bukti struktur, bukan bukti perilaku stored procedure atau validasi runtime. Kolom detail dan key harus dicocokkan dengan CSV per edisi sebelum mapping final.

| Domain WANUSADA | Referensi struktur SISKEUDES 2026 | Catatan |
|---|---|---|
| activity_year / funding_package | Ta_Kegiatan, Ta_KegiatanOutput | output/paket scoped tahun, desa, kegiatan, sumber dan No_ID; verifikasi aturan unik |
| budget snapshot / RAB | Ta_RAB, Ta_RABSub, Ta_RABRinci, Ta_AnggaranLog | key rinci memiliki Tahun/Kd_Desa/Kd_Keg/Kd_Rincian/Kd_SubRinci/No_Urut pada level rincian; SumberDana bukan bagian PK Ta_RABRinci; jangan menganggap KdPosting ordinal |
| RAK | Ta_Triwulan, Ta_TriwulanArsip | Jan–Des di kolom sumber; target row per bulan; KURincianSD/Tahun dan KdPosting untuk arsip; jangan menebak mapping subrincian arsip tanpa bukti |
| SPP / supplier evidence / tax withholding | Ta_SPP, Ta_SPPRinci, Ta_SPPBukti, Ta_SPPPot | verifikasi jenis SPP dan hubungan dokumen |
| pencairan | Ta_Pencairan | PK No_Cek + No_SPP; multiple payout wajib dimodelkan, tidak merge berdasar SPP saja |
| LPJ panjar | Ta_SPJ, Ta_SPJRinci, Ta_SPJBukti, Ta_SPJPot, Ta_SPJSisa | semantics panjar dan sisa diverifikasi terhadap form/report |
| penerimaan/setor/mutasi | Ta_TBP, Ta_TBPRinci, Ta_STS, Ta_STSRinci, Ta_Mutasi | jangan menduplikasi setoran sebagai pendapatan |
| pajak | Ta_Pajak, Ta_PajakRinci, Ref_Potongan, Ref_MAP_Pajak | aturan, basis dan kode perlu katalog versi |

Adapter candidate: integration_import_batch (edition, scope, source fingerprint, started_at, status), integration_raw_record (batch, table_key, source_pk_canonical, payload, checksum, status), integration_entity_link typed per domain (edition, scoped external PK, internal ID, checksum/last_seen), integration_difference (batch, kind, reference, proposed action, status). Raw staging retensi dibatasi, akses dibatasi, tidak menyalin data desa lain melebihi izin. Mapping unique edition + source table + canonical key dengan null/format handling. Import idempotent: data sama tidak menambah transaksi; data berubah -> diff, validasi manual; transaksi resmi tidak ditimpa otomatis. Export hanya ke file/draft/checklist pada tahap awal, integrasi tulis menunggu persetujuan dan validasi. Tidak mengubah koneksi/aktivasi/kontrol akses SISKEUDES. SILPA dan laporan resmi yang sudah difasilitasi SISKEUDES dipertahankan, rekonsiliasi per sumber dan tahun. Saldo awal/akhir dan laporan resmi bukan angka yang direkonstruksi tanpa pembuktian.

## 12. Performance, integrity and testing

- Indeks awal: index FK yang dipakai join/update, unique keys di atas, (fin_year_id,status), (budget_line_id,effective_on), (activity_year_id,status), (fund_bucket_id,month via appropriate table), (account_id,occurred_on), partial index overdue advance/open obligation. Jangan buat semua kombinasi sebelum EXPLAIN.
- Saldo/pagu/realization query atas fakta ledger. Cache atau summary terkontrol hanya jika terbukti perlu; rebuildable, versioned, transactional invalidation, tidak jadi sumber kebenaran. Snapshot approved adalah fakta historis, bukan cache.
- Data domain dinormalisasi terlebih dahulu. Redundansi year/source yang membantu filtering harus divalidasi FK komposit atau diturunkan; tidak ada double-entry ganda tanpa reconciliation.
- Lock fin_year untuk konsistensi awal pada skala desa, urutan deterministic di child. Jika load memerlukan, optimasi granular lock setelah uji. Seluruh jalur termasuk API/MCP/import wajib memakai service transaksi yang sama. RLS/otorisasi scoped dan least privilege; role DB produksi berbeda dari migrator.
- Batch benchmark ketika beberapa modul sudah siap, tidak benchmark tiap commit. Uji SQL di PostgreSQL dev/test terisolasi, fixture sintetis saja.

### Acceptance cases sebelum migrasi dinyatakan siap

| ID | Fixture sintetis / hasil wajib |
|---|---|
| F01 | Draft APBDes 2027 tanpa edisi SISKEUDES berjalan; tidak boleh posting tanpa kewenangan legal; mapping versi kemudian tidak menimpa draft |
| F02 | Pagu line Rp100 jt, konsumsi Rp60 jt + komitmen terbuka Rp10 jt: revisi Rp69 jt ditolak; Rp70 jt secara batas nilai lolos tetapi tetap cek scope legal; historical snapshot Rp100 jt utuh |
| F03 | Line pernah cair lalu full refund: ID/history tetap ada; net/available budget ditentukan treatment rule; tidak delete |
| F04 | Revisi Perkades lawful vs perubahan Perdes kedua ordinary vs exceptional; hasil sesuai ruleset terverifikasi, tidak hardcode exception |
| F05 | Talud tambah tenda Rp2 jt; satu skenario dalam pagu/akun/sumber sah, satu melampaui; hanya yang sah boleh reservasi |
| F06 | Satu kegiatan dua sumber dengan eligibility berlainan: split valid reproducible; infeasible menghasilkan alasan. Perubahan aturan tahun depan tidak mengubah history |
| F07 | SILTAP generate 12 periode idempotent; RAK forecast defisit tidak memberi kas fiktif |
| F08 | Definitif dengan missing mandatory receiving proof ditolak; partial receipt dan split settlement cumulative cap |
| F09 | Panjar HOK Rp10 jt, LPJ Rp8 jt dan refund Rp2 jt; exposure nol, konsumsi tidak ganda, due date rule verified |
| F10 | Penghitungan pajak beberapa bukti satu supplier, final aggregation, gross/net/withholding dan setoran tidak ganda; aturan tahun berganti tetap reconstructible |
| F11 | Cash receipt Rp1 jt lalu setoran Rp1 jt -> pendapatan Rp1 jt, bukan Rp2 jt; mutasi bank/cash balance reconcile |
| F12 | Bank transfer settled tidak dapat delete; refund Rp1 jt terpisah dan melebihi asli ditolak; beda tahun tidak otomatis release |
| F13 | Upload evidence compact readable saat server media off, signed original tersedia sesuai policy, restore checksum verified |
| F14 | Swadaya HOK/uang/barang luar APBDes tidak ada di export maupun SILPA |
| F15 | Dua transaksi bersamaan mencoba sisa pagu yang sama, satu saja berhasil; revisi konkuren dan payout konsisten |
| F16 | Duplicate import, partial payouts, 12-month mapping, sumber beda, mismatch official -> review, bukan overwrite |
| F17 | MCP user A tidak boleh baca bukti kegiatan B atau post di luar role; approval manusia tercatat |
| F18 | Rekonsiliasi statement split/multiple match tidak boleh melebihi nilai bank; journal posted balance, reversal traceable |
| F19 | Tahun 2026 open dan 2027 planning dalam satu DB; tutup 2026 tanpa merusak draft 2027; rollover berulang tidak menduplikasi tahun/master/transaksi |
| F20 | Carry-forward/SILPA terverifikasi per sumber; posting transfer/refund lintas tahun merujuk asal, tidak mengubah jurnal closed atau menambah pendapatan secara ganda |
| F21 | Impor edisi SISKEUDES dua tahun dengan kode PK yang sama tetap berbeda scope; laporan historis akurat walau SSH/kode/aturan tahun terbaru berubah |
| F22 | Kegiatan berubah bidang/subbidang atau kode sama beda makna: REF baru tidak mengubah laporan tahun lama; kode lama tidak otomatis dianggap ekuivalen |
| F23 | Kegiatan tidak lagi boleh memakai akun tertentu pada release baru: transaksi baru ditolak, transaksi lama tetap valid/historis; pergeseran sah membuat binding/line baru, protected amount diperiksa |
| F24 | Provisional draft tahun depan dipetakan ke release resmi setelah rilis; split/merge mapping memerlukan review, invalid parent/cycle/unknown eligibility gagal aman; laporan analitik terpisah dari laporan legal |
| F25 | Laporan 2024–2026 menggunakan REF resmi tahun berjalan, walaupun filter hanya 2024–2025; rerun dengan pinned bundle/crosswalk mereproduksi laporan; versi provisional berikutnya tidak terpilih |
| F26 | Mapping rename/move/merge/split/unmapped menjaga total pagu dan realisasi asli per tahun/sumber; split tanpa dasar tetap unresolved, tidak hilang/ganda; laporan legal historis tidak berubah |

### Urutan pengembangan

1. Review desain v0.1 dan identifikasi aktor/aturan. Inspect migration/actual keys lengkap; verifikasi schema audit + formulir SISKEUDES/aturan nasional dan Purworejo berlaku. Finalisasi physical model dan ERD untuk fiscal year, master versions, RKPDes, activity, funding bucket/package, budget revision/line. 
2. Susun DDL & fixture F01–F06,F15 pada PostgreSQL isolated setelah otorisasi implementasi; schema migrations berurutan, test FK/delete/rollback/locking. Tidak mengubah M1.5 tanpa keputusan.
3. RAB, SSH, procurement, RAK/prediksi; penerimaan bukti, SPP, panjar, HOK/BPJS; lanjut cash/tax/refund/shadow journal.
4. Mapping resmi field-by-field, reconcile sample desa yang diizinkan; laporan lintas periode, SILPA, closing dan integrasi asset/inventory; design rules engine dan role access. 
5. Uji end-to-end, audit dan benchmark gabungan, baru adapter write melalui otorisasi tersendiri.

Open decisions: exact legal scope Perdes/Perkades dan tenggat; formal document authority/signatures; panjar 15 hari titik awal/jenis hari dan blocking policy; batas saldo tunai; tax/BPJS/eligibility tahunan, SSH mandatory vs advisory; RAK official semantics; pengakuan realisasi/SPP/LPJ/refund beda tahun; mapping kode/rounding serta struktur akun dan relasi identity/organization/asset pending. Tidak ada migrasi atau pengujian runtime dijalankan pada v0.1.

## Compact decision log

- One database per village for all years; stable financial IDs + immutable budget/RAB versions; official authorization distinct.
- Exact decimals, typed FK, scope/locking guards; no deletion of realized expenditure; segregate non-budget contributions.
- Independent plans/SSH and evidence offline; SISKEUDES adapter read-only, MCP role scoped and deterministic approvals.
- Design only; review legal rules and fixture-based physical schema next; no production mutation.
