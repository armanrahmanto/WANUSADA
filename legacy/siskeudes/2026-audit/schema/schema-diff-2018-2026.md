# Perbandingan nama schema SISKEUDES 2018 R1.06 vs snapshot 2026

Sumber 2018: [tables.csv](../../2018-r1.06/tables.csv), [columns.csv](../../2018-r1.06/columns.csv). Sumber 2026: [tables.csv](tables.csv), [columns.csv](columns.csv). Perbandingan nama tabel dan pasangan nama tabel-kolom secara exact (case-sensitive), bukan ekuivalensi tipe, FK, semantik, ataupun hasil.

| Ukuran | 2018 | 2026 |
|---|---:|---:|
| Tabel fisik | 70 | 112 (termasuk dtproperties berstatus is_ms_shipped) |
| View pada inventaris SQL Server | tidak dibandingkan (query Access terpisah) | 1 |
| Kolom tabel | 577 | 1016 |
| Kolom termasuk view | tidak dibandingkan | 1025 |
| Nama tabel historis masih ada | | 70/70 (100%) |
| Pasangan tabel-kolom historis masih ada | | 564/577 (97,75%) |
| Nama kolom baru pada 70 tabel historis | | 149 |
| Kolom pada 42 tabel tambahan + 1 view | | 312 |

## 13 nama kolom historis yang tidak ditemukan persis

- `Ref_Kegiatan.Kd_Bid`
- `Ref_Setting.AppVer`
- `Ta_Kegiatan.Kd_Bid`
- `Ta_Mutasi.Kd_Bank`
- `Ta_RPJM_Kegiatan.Kd_Bid`
- `Ta_Triwulan.Tw1Rinci`
- `Ta_Triwulan.Tw2Rinci`
- `Ta_Triwulan.Tw3Rinci`
- `Ta_Triwulan.Tw4Rinci`
- `Ta_TriwulanArsip.Tw1Rinci`
- `Ta_TriwulanArsip.Tw2Rinci`
- `Ta_TriwulanArsip.Tw3Rinci`
- `Ta_TriwulanArsip.Tw4Rinci`

Jangan menganggap kolom ini dihapus vs diganti nama tanpa bukti. Misalnya Kd_Sub terdapat pada skema kegiatan 2026, tetapi tidak membuktikan mapping otomatis dari Kd_Bid.

## 42 tabel fisik yang tidak ada dalam inventaris 2018

- `Ref_Bayar`
- `Ref_Evaluasi1`
- `Ref_Evaluasi2`
- `Ref_KegiatanDN`
- `Ref_Kode_Obyek_Pajak`
- `Ref_MAP_Pajak`
- `Ref_PerangkatDesa`
- `Ref_Peraturan`
- `Ref_Query_CekDB`
- `Ref_Query_SIKD`
- `Ref_StatusSPP`
- `Ref_SubBidang`
- `Ref_Tagging`
- `Ref_TaggingKegiatan`
- `Ref_Tipologi`
- `Rek_Asset1`
- `Rek_Asset2`
- `Rek_Asset3`
- `Rek_Asset4`
- `Rek_Asset5`
- `Ta_Aset_Desa`
- `Ta_DaftarNominatif`
- `Ta_DaftarNominatifRinci`
- `Ta_KegiatanRealOutput`
- `Ta_Lanj_Kegiatan`
- `Ta_Lanj_RAB`
- `Ta_Lanj_RABRinci`
- `Ta_Pelaksana`
- `Ta_PenutupanKas`
- `Ta_Peraturan`
- `Ta_Pesan`
- `Ta_Pesan_Desa`
- `Ta_RPJM_SubBidang`
- `Ta_SaldoAkhir`
- `Ta_SubBidang`
- `Ta_Swadaya`
- `Ta_SwadayaRinci`
- `Ta_Tagging`
- `Ta_UserGroup`
- `Ta_XML`
- `Ta_XMLRinci`
- `dtproperties`

`dtproperties` adalah tabel tooling yang tercatat dalam katalog fisik, bukan penambahan domain bisnis. Sisanya tidak otomatis fitur baru; sumber 2018 merupakan file Access satu versi.

## Implikasi adapter
Mapping harus berversi. Simpan kode/nama asli, tahun, konfigurasi sumber, desa, revisi/posting, key dan provenance; fail closed pada perubahan kolom/constraint yang tidak dikenal. Kesamaan nama tidak mengizinkan translasi tipe Jet→SQL Server→PostgreSQL otomatis atau rekonstruksi hasil yang tidak teruji. Jangan membaca data rahasia atau menulis produksi. Lihat [audit 2026](../README.md).
