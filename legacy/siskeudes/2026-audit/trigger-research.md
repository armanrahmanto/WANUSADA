# Penelitian trigger: kontrak teramati dan kandidat algoritma audit independen

**Batas bukti:** 92 trigger terenkripsi; isi, urutan, transaksi internal, kondisi status, operasi lanjut, pesan error dan efek aktual tidak tersedia. Jangan menebak kode asli, jangan menonaktifkan trigger atau menguji perubahan di produksi. Semua contoh berikut adalah usulan untuk validator WANUSADA; bukan ekstraksi algoritma trigger SISKEUDES dan bukan DDL siap pakai.

## Pola yang teramati
- 90 trigger trgCek* AFTER INSERT, UPDATE, DELETE; 2 trgPost_Upd* AFTER UPDATE pada bukti SPP/SPJ. Semua enabled. AFTER dapat berjalan di dalam transaksi statement yang sama; rollback/commit runtime tidak diteliti.
- Grup referensi/master, aset, perencanaan RPJM/RAB, anggaran, SPP/pencairan, SPJ/panjar, penerimaan, mutasi, pajak, jurnal. Nama trigger adalah petunjuk pengelompokan, bukan isi rule. Daftar lengkap dan tanggal ada di triggers.csv.
- Tidak ada bukti trgPost_Upd menghitung ulang nominal, mengubah status, atau cara tertentu; kandidat pemeriksaan adalah perubahan nilai, potongan, total header/rinci dan status posting. Tidak menyimpulkan mekanisme akun/akses.

## Algoritma audit non-mutating (usulan)
Input: snapshot konsisten berizin, identitas sumber, versi skema dan mapping, tahun/desa, revisi/posting, master dan transaksi. Output: temuan dengan rule_id, grain sumber, expected, observed, severity, evidence, versi; tidak membuat koreksi otomatis.

```text
validate_snapshot(source, version, scope)
  reject unknown version or inconsistent snapshot
  retain raw values and row multiplicity
  validate actual keys, nullability and referenced master for scoped records
  reconcile header/detail by full documented key; record missing/duplicate rows
  reconcile disbursements against SPP totals, using payment grain (not repeated full amount)
  reconcile advances disbursed, settled and refunded without double counting
  reconcile tax withheld versus remitted by valid period and account
  compare journal by source, year, village, date, document, account, side and amounts
  separately compare source document totals, official report balances and status
  emit findings; never modify official source
```

| Area | Kandidat pemeriksaan (bukan rule resmi) |
|---|---|
| Master rekening/kegiatan | Kunci unik sesuai skema, referensi tidak yatim, preserve kode asli dan konteks versi |
| RAB / output | Tahun/desa/kegiatan/rekening/subrincian/sumber dana sesuai grain; tidak menyamakan NO_ID lintas sumber |
| Anggaran | Revisi dan posting resmi tidak boleh disimpulkan dari MAX kode; bandingkan tanggal, status dan laporan |
| SPP / pencairan | Dokumen dan detail cocok; agregasi pencairan per No_Cek,No_SPP; deteksi fan-out |
| SPJ / sisa | Contoh panjar Rp1 juta, SPJ Rp800 ribu, sisa Rp200 ribu => saldo 0; status dan aturan sumber perlu validasi |
| Pajak | Potongan dan setor per referensi bukti/akun/periode; jangan menganggap seluruh pajak langsung jatuh tempo |
| Jurnal | Debit-kredit seimbang per scope relevan; keseimbangan bukan bukti nominal benar; preserve multiset |
| Mutasi dan kas | Mutasi internal tidak otomatis pendapatan/belanja; cocokkan akun sumber/tujuan dengan output resmi |
| Bukti SPP/SPJ | Observasi UPDATE dan kaitan header/rinci/potongan, bukan klaim efek trgPost |

## Rencana uji lokal
Pada lingkungan uji terisolasi yang berisi data sintetis dan schema berizin, lakukan lewat aplikasi resmi satu tindakan bisnis per skenario, dengan snapshot sebelum/sesudah. Jangan mengubah trigger, konfigurasi kontrol akses, ataupun kode asli. Catat hasil sukses/tolak, perubahan jumlah baris dan nilai menurut tabel bisnis, dan rekonsiliasi dengan view/laporan. Gunakan fixture yang meliputi SPP satu dan beberapa pencairan, panjar dengan sisa, pajak, posting, mutasi kas, jurnal penyesuaian, pembatalan dan perubahan periode. Rekam hanya data uji yang tidak sensitif; ulangi pada setiap versi. Perbedaan hasil bisa berasal dari logika aplikasi, constraint, trigger atau prosedur; jangan mengatribusikan pada satu trigger tanpa bukti terisolasi.

Status: belum dieksekusi; belum ada algoritma trigger asli yang diperoleh, belum ada trigger PostgreSQL atau adapter operasional.
