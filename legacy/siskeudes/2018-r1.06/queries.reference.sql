-- Access SQL: reference only; do not execute as a migration.
-- Sample embedded transaction/village literals replaced with placeholders.

-- ===== Cek_Rincian_Null =====
-- Reference reconstruction from Jet catalog; not executed or guaranteed equivalent.
SELECT B.Kd_Desa,
       B.Kd_Keg,
       B.Kd_Rincian,
       B.Kd_SubRinci,
       B.Uraian,
       A.Kd_SubRinci
FROM (Ta_RABRinci AS B
 LEFT JOIN Ta_RABSub AS A ON (B.Kd_Keg = A.Kd_Keg) AND (B.Kd_Desa = A.Kd_Desa) AND (B.Tahun = A.Tahun) AND (B.Kd_Rincian = A.Kd_Rincian) AND (B.Kd_SubRinci = A.Kd_SubRinci))
WHERE ((((B.Kd_Desa)="<VILLAGE_CODE>") AND ((B.Kd_Rincian) Like "5.2.3.%") AND ((A.Kd_SubRinci) Is Null)));

-- ===== QrBKUBank =====
-- Original SELECT/UNION fragments, in recorded order. Outer union boundary not inferred.
SELECT A.Tahun, A.Tgl_Bukti, 1 AS Kode, A.No_Bukti, A.Uraian, D.Nilai AS Debet, 0 AS Kredit, 0 AS Bunga, 0 AS Pajak, 0 AS Admin, B.Kd_Desa, B.Nama_Desa, C.Nm_Bendahara, C.Jbt_Bendahara, C.Nm_Kades, C.Jbt_Kades
FROM ((Ta_TBP AS A INNER JOIN Ref_Desa AS B ON A.Kd_Desa = B.Kd_Desa) INNER JOIN Ta_Desa AS C ON B.Kd_Desa = C.Kd_Desa) INNER JOIN Ta_TBPRinci AS D ON A.No_Bukti = D.No_Bukti
WHERE (((A.KdBayar)=2))
UNION ALL
SELECT A.Tahun, A.Tgl_Bukti, 2 AS Kode, A.No_Bukti,  A.Uraian,  A.Jumlah AS Debet, 0 AS Kredit,  0 AS Bunga, 0 AS Pajak, 0 AS Admin, B.Kd_Desa, B.Nama_Desa, C.Nm_Bendahara, C.Jbt_Bendahara, C.Nm_Kades, C.Jbt_Kades
FROM Ta_STS AS A INNER JOIN (Ref_Desa AS B INNER JOIN Ta_Desa AS C ON B.Kd_Desa = C.Kd_Desa) ON A.Kd_Desa = B.Kd_Desa
UNION ALL
SELECT A.Tahun, A.Tgl_Bukti, 3 AS Kode, A.No_Bukti,  A.Keterangan AS Uraian, 0 AS Debet, A.Nilai AS Kredit, 0 AS Bunga, 0 AS Pajak, 0 AS Admin, B.Kd_Desa, B.Nama_Desa, C.Nm_Bendahara, C.Jbt_Bendahara, C.Nm_Kades, C.Jbt_Kades 
FROM (Ta_Mutasi AS A INNER JOIN Ref_Desa AS B ON A.Kd_Desa = B.Kd_Desa) INNER JOIN Ta_Desa AS C ON B.Kd_Desa = C.Kd_Desa
WHERE (((A.Kd_Mutasi)=1))
UNION ALL
SELECT A.Tahun, A.Tgl_Bukti, 4 AS Kode, A.No_Bukti, A.Keterangan AS Uraian,  A.Nilai AS Debet, 0 AS Kredit,  0 AS Bunga, 0 AS Pajak, 0 AS Admin, B.Kd_Desa, B.Nama_Desa, C.Nm_Bendahara, C.Jbt_Bendahara, C.Nm_Kades, C.Jbt_Kades 
FROM (Ta_Mutasi AS A INNER JOIN Ref_Desa AS B ON A.Kd_Desa = B.Kd_Desa) INNER JOIN Ta_Desa AS C ON B.Kd_Desa = C.Kd_Desa
WHERE (((A.Kd_Mutasi)=2))
UNION ALL 
SELECT A.Tahun, A.Tgl_Bukti, 5 AS Kode, A.No_Bukti, A.Keterangan AS Uraian,  0 AS Debet, 0 AS Kredit,  A.Nilai AS Bunga, 0 AS Pajak, 0 AS Admin, B.Kd_Desa, B.Nama_Desa, C.Nm_Bendahara, C.Jbt_Bendahara, C.Nm_Kades, C.Jbt_Kades 
FROM (Ta_Mutasi AS A INNER JOIN Ref_Desa AS B ON A.Kd_Desa = B.Kd_Desa) INNER JOIN Ta_Desa AS C ON B.Kd_Desa = C.Kd_Desa
WHERE (((A.Kd_Mutasi)=3))
UNION ALL
SELECT A.Tahun, A.Tgl_Bukti, 6 AS Kode, A.No_Bukti, A.Keterangan AS Uraian,  0 AS Debet, 0 AS Kredit,  0 AS Bunga, 0 AS Pajak, A.Nilai AS Admin, B.Kd_Desa, B.Nama_Desa, C.Nm_Bendahara, C.Jbt_Bendahara, C.Nm_Kades, C.Jbt_Kades 
FROM (Ta_Mutasi AS A INNER JOIN Ref_Desa AS B ON A.Kd_Desa = B.Kd_Desa) INNER JOIN Ta_Desa AS C ON B.Kd_Desa = C.Kd_Desa
WHERE (((A.Kd_Mutasi)=4) AND (A.Kd_Rincian Like '5*'))
UNION ALL
SELECT A.Tahun, A.Tgl_Bukti, 7 AS Kode, A.No_Bukti, A.Keterangan AS Uraian,  0 AS Debet, 0 AS Kredit,  0 AS Bunga, A.Nilai AS Pajak, 0 AS Admin, B.Kd_Desa, B.Nama_Desa, C.Nm_Bendahara, C.Jbt_Bendahara, C.Nm_Kades, C.Jbt_Kades 
FROM (Ta_Mutasi AS A INNER JOIN Ref_Desa AS B ON A.Kd_Desa = B.Kd_Desa) INNER JOIN Ta_Desa AS C ON B.Kd_Desa = C.Kd_Desa
WHERE (((A.Kd_Mutasi)=4) AND (A.Kd_Rincian Like '7*'))
UNION ALL
SELECT A.Tahun, A.Tgl_Cek AS Tgl_Bukti, 8 AS Kode, A.No_Cek AS No_Bukti, A.Keterangan AS Uraian,  0 AS Debet, A.Jumlah-A.Potongan AS Kredit, 0 AS Bunga, 0 AS Pajak, 0 AS Admin, B.Kd_Desa, B.Nama_Desa, C.Nm_Bendahara, C.Jbt_Bendahara, C.Nm_Kades, C.Jbt_Kades
FROM (Ta_Pencairan AS A INNER JOIN Ref_Desa AS B ON A.Kd_Desa = B.Kd_Desa) INNER JOIN Ta_Desa AS C ON B.Kd_Desa = C.Kd_Desa
WHERE (((A.KdBayar)=2))
UNION ALL SELECT A.Tahun, A.Tgl_Bukti AS Tgl_Bukti, 9 AS Kode, A.No_SPP AS No_Bukti, F.Nama_Obyek AS Uraian, E.Nilai AS Debet, 0 AS Kredit, 0 AS Bunga, 0 AS Pajak, 0 AS Admin, B.Kd_Desa, B.Nama_Desa, C.Nm_Bendahara, C.Jbt_Bendahara, C.Nm_Kades, C.Jbt_Kades
FROM ((((Ta_SPPBukti AS A INNER JOIN Ref_Desa AS B ON A.Kd_Desa = B.Kd_Desa) INNER JOIN Ta_Pencairan AS D ON A.No_SPP = D.No_SPP) INNER JOIN Ta_Desa AS C ON B.Kd_Desa = C.Kd_Desa) INNER JOIN Ta_SPPPot AS E ON A.No_Bukti = E.No_Bukti) INNER JOIN Ref_Rek4 AS F ON E.Kd_Rincian = F.Obyek WHERE (((D.KdBayar)=2));

SELECT A.Tahun, A.Tgl_SSP AS Tgl_Bukti, 10 AS Kode, A.No_SSP AS No_Bukti, A.Keterangan AS Uraian,  0 AS Debet, A.Jumlah AS Kredit,  0 AS Bunga, 0 AS Pajak, 0 AS Admin, B.Kd_Desa, B.Nama_Desa, C.Nm_Bendahara, C.Jbt_Bendahara, C.Nm_Kades, C.Jbt_Kades 
FROM (Ta_Pajak AS A INNER JOIN Ref_Desa AS B ON A.Kd_Desa = B.Kd_Desa) INNER JOIN Ta_Desa AS C ON B.Kd_Desa = C.Kd_Desa
WHERE (((A.KdBayar)=2));

-- ===== QrBKU_Tunai =====
-- Original SELECT/UNION fragments, in recorded order. Outer union boundary not inferred.
SELECT A.Tahun, A.Tgl_Bukti, 1 AS Kode, A.No_Bukti, A.Uraian, D.Kd_Rincian, Ref_Rek4.Nama_Obyek AS Nama_Rincian, D.Nilai AS Debet, 0 AS Kredit, B.Kd_Desa, B.Nama_Desa, C.Nm_Bendahara, C.Jbt_Bendahara, C.Nm_Kades, C.Jbt_Kades
FROM (((Ta_TBP AS A INNER JOIN Ref_Desa AS B ON A.Kd_Desa = B.Kd_Desa) INNER JOIN Ta_Desa AS C ON B.Kd_Desa = C.Kd_Desa) INNER JOIN Ta_TBPRinci AS D ON A.No_Bukti = D.No_Bukti) INNER JOIN Ref_Rek4 ON D.Kd_Rincian = Ref_Rek4.Obyek
WHERE (((A.KdBayar)=1))
UNION ALL
SELECT A.Tahun, A.Tgl_Bukti, 2 AS Kode, A.No_Bukti,  A.Uraian,  '1.1.1.01.' AS Kd_Rincian, 'Kas di Bendahara' AS Nama_Rincian, 0 AS Debet, A.Jumlah AS Kredit,  B.Kd_Desa, B.Nama_Desa, C.Nm_Bendahara, C.Jbt_Bendahara, C.Nm_Kades, C.Jbt_Kades
FROM Ta_STS AS A INNER JOIN (Ref_Desa AS B INNER JOIN Ta_Desa AS C ON B.Kd_Desa = C.Kd_Desa) ON A.Kd_Desa = B.Kd_Desa
UNION ALL
SELECT A.Tahun, A.Tgl_Bukti, 3 AS Kode, A.No_Bukti,  A.Keterangan AS Uraian,  '1.1.1.01.' AS Kd_Rincian, 'Kas di Bendahara' AS Nama_Rincian, A.Nilai AS Debet, 0 AS Kredit, B.Kd_Desa, B.Nama_Desa, C.Nm_Bendahara, C.Jbt_Bendahara, C.Nm_Kades, C.Jbt_Kades 
FROM (Ta_Mutasi AS A INNER JOIN Ref_Desa AS B ON A.Kd_Desa = B.Kd_Desa) INNER JOIN Ta_Desa AS C ON B.Kd_Desa = C.Kd_Desa
WHERE (((A.Kd_Mutasi)=1))
UNION ALL
SELECT A.Tahun, A.Tgl_Bukti, 4 AS Kode, A.No_Bukti, A.Keterangan AS Uraian,  '1.1.1.01.' AS Kd_Rincian, 'Kas di Bendahara' AS Nama_Rincian, 0 AS Debet, A.Nilai AS Kredit,  B.Kd_Desa, B.Nama_Desa, C.Nm_Bendahara, C.Jbt_Bendahara, C.Nm_Kades, C.Jbt_Kades 
FROM (Ta_Mutasi AS A INNER JOIN Ref_Desa AS B ON A.Kd_Desa = B.Kd_Desa) INNER JOIN Ta_Desa AS C ON B.Kd_Desa = C.Kd_Desa
WHERE (((A.Kd_Mutasi)=2))
UNION ALL 
SELECT A.Tahun, A.Tgl_Cek AS Tgl_Bukti, 5 AS Kode, A.No_Cek AS No_Bukti, A.Keterangan AS Uraian,  '1.1.1.01.' AS Kd_Rincian, 'Kas di Bendahara' AS Nama_Rincian, 0 AS Debet, A.Jumlah-A.Potongan AS Kredit, B.Kd_Desa, B.Nama_Desa, C.Nm_Bendahara, C.Jbt_Bendahara, C.Nm_Kades, C.Jbt_Kades
FROM (Ta_Pencairan AS A INNER JOIN Ref_Desa AS B ON A.Kd_Desa = B.Kd_Desa) INNER JOIN Ta_Desa AS C ON B.Kd_Desa = C.Kd_Desa
WHERE (((A.KdBayar)=1))
UNION ALL SELECT A.Tahun, A.Tgl_Bukti AS Tgl_Bukti, 1 AS Kode, A.No_Bukti, A.Keterangan AS Uraian, E.Kd_Rincian, F.Nama_Obyek AS Nama_Rincian, E.Nilai AS Debet, 0 AS Kredit, B.Kd_Desa, B.Nama_Desa, C.Nm_Bendahara, C.Jbt_Bendahara, C.Nm_Kades, C.Jbt_Kades
FROM ((((Ta_SPPBukti AS A INNER JOIN Ref_Desa AS B ON A.Kd_Desa = B.Kd_Desa) INNER JOIN Ta_Pencairan AS D ON A.No_SPP = D.No_SPP) INNER JOIN Ta_Desa AS C ON B.Kd_Desa = C.Kd_Desa) INNER JOIN Ta_SPPPot AS E ON A.No_Bukti = E.No_Bukti) INNER JOIN Ref_Rek4 AS F ON E.Kd_Rincian = F.Obyek WHERE (((D.KdBayar)=1))
UNION ALL SELECT A.Tahun, A.Tgl_Bukti AS Tgl_Bukti, 1 AS Kode, A.No_Bukti, A.Keterangan AS Uraian, E.Kd_Rincian, F.Nama_Obyek AS Nama_Rincian, E.Nilai AS Debet, 0 AS Kredit, B.Kd_Desa, B.Nama_Desa, C.Nm_Bendahara, C.Jbt_Bendahara, C.Nm_Kades, C.Jbt_Kades
FROM ((Ta_SPJBukti AS A INNER JOIN Ref_Desa AS B ON A.Kd_Desa = B.Kd_Desa) INNER JOIN Ta_Desa AS C ON B.Kd_Desa = C.Kd_Desa) INNER JOIN (Ta_SPJPot AS E INNER JOIN Ref_Rek4 AS F ON E.Kd_Rincian = F.Obyek) ON A.No_Bukti = E.No_Bukti;

SELECT A.Tahun, A.Tgl_Bukti AS Tgl_Bukti, 1 AS Kode, A.No_Bukti, A.Keterangan AS Uraian, '' AS Kd_Rincian, 'Pengambalian Panjar' AS Nama_Rincian, A.Nilai AS Debet, 0 AS Kredit, B.Kd_Desa, B.Nama_Desa, C.Nm_Bendahara, C.Jbt_Bendahara, C.Nm_Kades, C.Jbt_Kades
FROM (Ta_SPJSisa AS A INNER JOIN Ref_Desa AS B ON A.Kd_Desa = B.Kd_Desa) INNER JOIN Ta_Desa AS C ON B.Kd_Desa = C.Kd_Desa;

-- ===== QrBuktiPencairan =====
-- Reference reconstruction from Jet catalog; not executed or guaranteed equivalent.
SELECT A.Tahun,
       G.Kd_Desa,
       G.Nama_Desa,
       A.No_SPP,
       A.Tgl_SPP,
       A.Jn_SPP,
       C.No_Cek,
       C.Tgl_Cek,
       A.Keterangan,
       Sum(A.Jumlah) AS [Total],
       Sum(A.Potongan) AS [JmlPot],
       '<SAMPLE_AMOUNT_TEXT>' AS [Terbilang],
       B.Kd_Rincian,
       H.Nama_Obyek AS [Nama_Rincian],
       Sum(B.Nilai) AS [Jumlah],
       C.KdBayar,
       E.Kd_Bid,
       E.Nama_Bidang,
       D.Kd_Keg,
       D.Nama_Kegiatan,
       F.Nm_Bendahara,
       F.Nm_Kades,
       D.Nm_PPTKD,
       I.Ibukota
FROM (((Ref_Desa AS G
 INNER JOIN ((Ta_SPP AS A
 INNER JOIN Ta_Desa AS F ON (A.Kd_Desa = F.Kd_Desa) AND (A.Tahun = F.Tahun))
 INNER JOIN Ta_Pemda AS I ON (A.Tahun = I.Tahun)) ON (G.Kd_Desa = F.Kd_Desa))
 INNER JOIN Ta_Pencairan AS C ON (A.No_SPP = C.No_SPP))
 INNER JOIN (Ta_Bidang AS E
 INNER JOIN ((Ta_SPPRinci AS B
 INNER JOIN Ta_Kegiatan AS D ON (B.Tahun = D.Tahun) AND (B.Kd_Keg = D.Kd_Keg))
 INNER JOIN Ref_Rek4 AS H ON (B.Kd_Rincian = H.Obyek)) ON (E.Tahun = D.Tahun) AND (E.Kd_Bid = D.Kd_Bid)) ON (A.No_SPP = B.No_SPP))
GROUP BY A.Tahun, G.Kd_Desa, G.Nama_Desa, A.No_SPP, A.Tgl_SPP, A.Jn_SPP, C.No_Cek, C.Tgl_Cek, A.Keterangan, B.Kd_Rincian, H.Nama_Obyek, C.KdBayar, E.Kd_Bid, E.Nama_Bidang, D.Kd_Keg, D.Nama_Kegiatan, F.Nm_Bendahara, F.Nm_Kades, D.Nm_PPTKD, I.Ibukota;

-- ===== QrKuitansi =====
-- Reference reconstruction from Jet catalog; not executed or guaranteed equivalent.
SELECT A.Tahun,
       A.Kd_Desa,
       F.Nama_Desa,
       A.No_Bukti,
       A.Tgl_Bukti,
       '<SAMPLE_AMOUNT_TEXT>' AS [Terbilang],
       C.Kd_Keg,
       C.Nama_Kegiatan,
       A.Kd_Rincian,
       D.Nama_Obyek AS [Nama_Rincian],
       A.Keterangan,
       A.Nm_Penerima,
       A.Nilai AS [Jumlah],
       B.Kd_Rincian AS [Kd_Potongan],
       B.Nilai,
       E.Jbt_Bendahara,
       E.Nm_Bendahara,
       E.Nm_Kades,
       C.Nm_PPTKD,
       G.Ibukota,
       A.Sumberdana
FROM ((Ref_Desa AS F
 INNER JOIN ((((Ta_SPPBukti AS A
 INNER JOIN Ref_Rek4 AS D ON (A.Kd_Rincian = D.Obyek))
 INNER JOIN Ta_Kegiatan AS C ON (A.Kd_Keg = C.Kd_Keg))
 INNER JOIN Ta_Desa AS E ON (A.Kd_Desa = E.Kd_Desa) AND (A.Tahun = E.Tahun))
 INNER JOIN Ta_Pemda AS G ON (A.Tahun = G.Tahun)) ON (F.Kd_Desa = E.Kd_Desa))
 LEFT JOIN Ta_SPPPot AS B ON (A.No_Bukti = B.No_Bukti));

-- ===== QrLapDD_PMK50 =====
-- Reference reconstruction from Jet catalog; not executed or guaranteed equivalent.
SELECT C.Kd_Kec,
       C.Nama_Kecamatan,
       B.Kd_Desa,
       B.Nama_Desa,
       '2.' AS [Akun],
       E.Kd_Bid,
       E.Nama_Bidang,
       D.Kd_Keg,
       D.Nama_Kegiatan,
       A.SumberDana,
       Sum(A.Anggaran) AS [JmlAnggaran],
       Sum(0) AS [JmRealisasi],
       '00' AS [IDOutput],
       '' AS [Uraian_Output],
       '' AS [Pola_Kegiatan],
       Sum(0) AS [Target_Ouput],
       '' AS [Satuan_Output],
       '' AS [Real_Output]
FROM (Ta_Bidang AS E
 INNER JOIN (Ref_Kecamatan AS C
 INNER JOIN (((Ta_RABRinci AS A
 INNER JOIN Ref_Desa AS B ON (A.Kd_Desa = B.Kd_Desa))
 INNER JOIN Ta_Desa AS F ON (A.Tahun = F.Tahun) AND (A.Kd_Desa = F.Kd_Desa))
 INNER JOIN Ta_Kegiatan AS D ON (A.Tahun = D.Tahun) AND (A.Kd_Keg = D.Kd_Keg)) ON (C.Kd_Kec = B.Kd_Kec)) ON (E.Tahun = D.Tahun) AND (E.Kd_Bid = D.Kd_Bid))
GROUP BY C.Kd_Kec, C.Nama_Kecamatan, B.Kd_Desa, B.Nama_Desa, E.Kd_Bid, E.Nama_Bidang, D.Kd_Keg, D.Nama_Kegiatan, A.SumberDana, '00', '', '', '', ''
HAVING (((A.SumberDana)="DDS"))
ORDER BY C.Kd_Kec, B.Kd_Desa, E.Kd_Bid, D.Kd_Keg;

-- ===== QrLapDD_PMK50Output =====
-- Reference reconstruction from Jet catalog; not executed or guaranteed equivalent.
SELECT C.Kd_Kec,
       C.Nama_Kecamatan,
       B.Kd_Desa,
       B.Nama_Desa,
       E.Kd_Bid,
       E.Nama_Bidang,
       D.Kd_Keg,
       D.Nama_Kegiatan,
       A.Kd_Sumber AS [SumberDana],
       Sum((0)) AS [JmlAnggaran],
       Sum(0) AS [JmRealisasi],
       A.Kode_Output,
       A.Uraian_Output,
       A.Pola_Kegiatan,
       A.Volume AS [Target_Ouput],
       A.Satuan AS [Satuan_Output],
       A.FisikS1 AS [Real_Output]
FROM (Ta_Bidang AS E
 INNER JOIN (Ref_Kecamatan AS C
 INNER JOIN (Ref_Desa AS B
 INNER JOIN ((Ta_KegiatanOutput AS A
 INNER JOIN Ta_Kegiatan AS D ON (A.Kd_Keg = D.Kd_Keg) AND (A.Tahun = D.Tahun))
 INNER JOIN Ta_Desa AS F ON (A.Kd_Desa = F.Kd_Desa) AND (A.Tahun = F.Tahun)) ON (B.Kd_Desa = F.Kd_Desa)) ON (C.Kd_Kec = B.Kd_Kec)) ON (E.Kd_Bid = D.Kd_Bid) AND (E.Tahun = D.Tahun))
GROUP BY C.Kd_Kec, C.Nama_Kecamatan, B.Kd_Desa, B.Nama_Desa, E.Kd_Bid, E.Nama_Bidang, D.Kd_Keg, D.Nama_Kegiatan, A.Kd_Sumber, A.Kode_Output, A.Uraian_Output, A.Pola_Kegiatan, A.Volume, A.Satuan, A.FisikS1
HAVING (((A.Kd_Sumber)="DDS"))
ORDER BY C.Kd_Kec, B.Kd_Desa, E.Kd_Bid, D.Kd_Keg;

-- ===== QrPerdes =====
-- Reference reconstruction from Jet catalog; not executed or guaranteed equivalent.
SELECT A.Tahun,
       A.Kd_Desa,
       D.Nama_Desa,
       H.NoLap,
       H.Akun,
       H.Nama_Akun,
       J.Kd_Bid,
       J.Nama_Bidang,
       I.Kd_Keg,
       I.Nama_Kegiatan,
       G.Kelompok,
       G.Nama_Kelompok,
       F.Jenis,
       F.Nama_Jenis,
       E.Obyek,
       E.Nama_Obyek,
       Sum(B.Anggaran*F.Formula) AS [JmlAnggaran],
       Sum([B.AnggaranStlhPAK]*[Formula]) AS [JmlAnggaranPAK],
       B.SumberDana AS [Sumber],
       C.Nm_Kades,
       C.Jbt_Kades,
       C.No_Perdes,
       C.Tgl_Perdes,
       C.No_Perdes_PB,
       C.Tgl_Perdes_PB
FROM ((Ta_Bidang AS J
 RIGHT JOIN (Ref_Desa AS D
 INNER JOIN ((Ta_RAB AS A
 INNER JOIN Ta_Desa AS C ON (A.Tahun=C.Tahun) AND (A.Kd_Desa=C.Kd_Desa))
 LEFT JOIN Ta_Kegiatan AS I ON (A.Tahun=I.Tahun) AND (A.Kd_Keg=I.Kd_Keg)) ON (D.Kd_Desa=C.Kd_Desa)) ON (J.Kd_Bid=I.Kd_Bid) AND (J.Tahun=I.Tahun))
 INNER JOIN ((Ref_Rek1 AS H
 INNER JOIN Ref_Rek2 AS G ON (H.Akun=G.Akun))
 INNER JOIN (Ref_Rek3 AS F
 INNER JOIN (Ta_RAB_Rinci AS B
 INNER JOIN Ref_Rek4 AS E ON (B.Kd_Rincian=E.Obyek)) ON (F.Jenis=E.Jenis)) ON (G.Kelompok=F.Kelompok)) ON (A.Kd_Rincian=B.Kd_Rincian) AND (A.Kd_Keg=B.Kd_Keg) AND (A.Kd_Desa=B.Kd_Desa) AND (A.Tahun=B.Tahun))
GROUP BY A.Tahun, A.Kd_Desa, D.Nama_Desa, H.NoLap, H.Akun, H.Nama_Akun, J.Kd_Bid, J.Nama_Bidang, I.Kd_Keg, I.Nama_Kegiatan, G.Kelompok, G.Nama_Kelompok, F.Jenis, F.Nama_Jenis, E.Obyek, E.Nama_Obyek, B.SumberDana, C.Nm_Kades, C.Jbt_Kades, C.No_Perdes, C.Tgl_Perdes, C.No_Perdes_PB, C.Tgl_Perdes_PB
ORDER BY A.Tahun, A.Kd_Desa, H.Akun, J.Kd_Bid, I.Kd_Keg, F.Jenis, E.Obyek;

-- ===== QrPilihRekeningSPP =====
-- Original SELECT/UNION fragments, in recorded order. Outer union boundary not inferred.
SELECT A.Tahun, A.Kd_Desa, A.Kd_Keg, A.Kd_Rincian, B.Nama_Obyek AS Nama_Rincian, A.SumberDana, Sum(A.Anggaran) AS JmlAnggaran, C.Tgl_Perdes
FROM (Ta_RAB_Rinci AS A INNER JOIN Ref_Rek4 AS B ON A.Kd_Rincian = B.Obyek) INNER JOIN Ta_Desa AS C ON (A.Tahun = C.Tahun) AND (A.Kd_Desa = C.Kd_Desa)
GROUP BY A.Tahun, A.Kd_Desa, A.Kd_Keg, A.Kd_Rincian, B.Nama_Obyek, A.SumberDana, C.Tgl_Perdes;

SELECT A.Tahun, A.Kd_Desa, A.Kd_Keg, A.Kd_Rincian, B.Nama_Obyek AS Nama_Rincian, A.SumberDana, Sum(A.AnggaranPAK) AS JmlAnggaran, C.Tgl_Perdes_PB
FROM (Ta_RAB_Rinci AS A INNER JOIN Ref_Rek4 AS B ON A.Kd_Rincian = B.Obyek) INNER JOIN Ta_Desa AS C ON (A.Tahun = C.Tahun) AND (A.Kd_Desa = C.Kd_Desa)
GROUP BY A.Tahun, A.Kd_Desa, A.Kd_Keg, A.Kd_Rincian, B.Nama_Obyek, A.SumberDana, C.Tgl_Perdes_PB;

-- ===== QrRABKegiatan =====
-- Reference reconstruction from Jet catalog; not executed or guaranteed equivalent.
SELECT A.Tahun,
       A.Kd_Desa,
       D.Nama_Desa,
       H.NoLap,
       H.Akun,
       H.Nama_Akun,
       J.Kd_Bid,
       J.Nama_Bidang,
       I.Kd_Keg,
       I.Nama_Kegiatan,
       G.Kelompok,
       G.Nama_Kelompok,
       F.Jenis,
       F.Nama_Jenis,
       E.Obyek,
       E.Nama_Obyek,
       B.No_Urut,
       B.Uraian,
       B.JmlSatuan,
       B.Satuan,
       B.HrgSatuan,
       B.Anggaran,
       B.JmlSatuanPAK,
       B.HrgSatuanPAK,
       B.AnggaranStlhPAK,
       B.AnggaranPAK,
       B.SumberDana AS [Sumber],
       C.Nm_Kades,
       C.Jbt_Kades,
       C.Nm_Sekdes,
       C.Jbt_Sekdes,
       I.Nm_PPTKD,
       I.Waktu,
       I.Lokasi,
       I.Keluaran
FROM ((Ta_Bidang AS J
 INNER JOIN (Ref_Desa AS D
 INNER JOIN ((Ta_RAB AS A
 INNER JOIN Ta_Desa AS C ON (A.Kd_Desa=C.Kd_Desa) AND (A.Tahun=C.Tahun))
 INNER JOIN Ta_Kegiatan AS I ON (A.Kd_Keg=I.Kd_Keg) AND (A.Tahun=I.Tahun)) ON (D.Kd_Desa=C.Kd_Desa)) ON (J.Tahun=I.Tahun) AND (J.Kd_Bid=I.Kd_Bid))
 INNER JOIN ((Ref_Rek1 AS H
 INNER JOIN Ref_Rek2 AS G ON (H.Akun=G.Akun))
 INNER JOIN (Ref_Rek3 AS F
 INNER JOIN (Ta_RAB_Rinci AS B
 INNER JOIN Ref_Rek4 AS E ON (B.Kd_Rincian=E.Obyek)) ON (F.Jenis=E.Jenis)) ON (G.Kelompok=F.Kelompok)) ON (A.Tahun=B.Tahun) AND (A.Kd_Desa=B.Kd_Desa) AND (A.Kd_Keg=B.Kd_Keg) AND (A.Kd_Rincian=B.Kd_Rincian))
ORDER BY A.Tahun, A.Kd_Desa, H.Akun, J.Kd_Bid, I.Kd_Keg, F.Jenis, E.Obyek, B.No_Urut;

-- ===== QrRptLRAPeriode =====
-- Original SELECT/UNION fragments, in recorded order. Outer union boundary not inferred.
SELECT A.Tahun, A.Kd_Desa, A.Kd_Keg, A.Kd_Rincian, Sum(B.Anggaran) AS JAnggaran, Sum(0) AS JRealLalu, Sum(0) AS JRealIni
FROM Ta_RAB AS A INNER JOIN Ta_RABRinci AS B ON (A.Kd_Rincian = B.Kd_Rincian) AND (A.Kd_Keg = B.Kd_Keg) AND (A.Kd_Desa = B.Kd_Desa) AND (A.Tahun = B.Tahun)
GROUP BY A.Tahun, A.Kd_Desa, A.Kd_Keg, A.Kd_Rincian
UNION ALL
SELECT A.Tahun, A.Kd_Desa, B.Kd_Keg, B.Kd_Rincian, Sum(0) AS JAnggaran, Sum(B.Nilai) AS JRealLalu, Sum(0) AS JRealIni
FROM Ta_TBP AS A INNER JOIN Ta_TBPRinci AS B ON ((A.Kd_Desa = B.Kd_Desa) AND (A.Tahun = B.Tahun) AND (A.No_Bukti=B.No_Bukti))
GROUP BY A.Tahun, A.Kd_Desa, B.Kd_Keg, B.Kd_Rincian
UNION ALL
SELECT A.Tahun, A.Kd_Desa, B.Kd_Keg, B.Kd_Rincian, Sum(0) AS JAnggaran, Sum(-B.Nilai) AS JRealLalu, Sum(0) AS JRealIni
FROM Ta_SPP AS A INNER JOIN Ta_SPPRinci AS B ON ((A.Kd_Desa = B.Kd_Desa) AND (A.Tahun = B.Tahun) AND (A.No_SPP=B.No_SPP))
WHERE(A.Jn_SPP<>'UM')
GROUP BY A.Tahun, A.Kd_Desa, B.Kd_Keg, B.Kd_Rincian
UNION ALL
SELECT A.Tahun, A.Kd_Desa, B.Kd_Keg, B.Kd_Rincian, Sum(0) AS JAnggaran, Sum(-B.Nilai) AS JRealLalu, Sum(0) AS JRealIni
FROM Ta_SPJ AS A INNER JOIN Ta_SPJRinci AS B ON ((A.Kd_Desa = B.Kd_Desa) AND (A.Tahun = B.Tahun) AND (A.No_SPJ=B.No_SPJ))
GROUP BY A.Tahun, A.Kd_Desa, B.Kd_Keg, B.Kd_Rincian
UNION ALL
SELECT A.Tahun, A.Kd_Desa, A.Kd_Keg, A.Kd_Rincian, Sum(0) AS JAnggaran, Sum(A.Nilai) AS JRealLalu, Sum(0) AS JRealIni
FROM Ta_Mutasi AS A 
WHERE(A.Kd_Rincian Like '4*')
GROUP BY A.Tahun, A.Kd_Desa, A.Kd_Keg, A.Kd_Rincian
UNION ALL
SELECT A.Tahun, A.Kd_Desa, A.Kd_Keg, A.Kd_Rincian, Sum(0) AS JAnggaran, Sum(-A.Nilai) AS JRealLalu, Sum(0) AS JRealIni
FROM Ta_Mutasi AS A 
WHERE(A.Kd_Rincian Like '5*')
GROUP BY A.Tahun, A.Kd_Desa, A.Kd_Keg, A.Kd_Rincian;

SELECT A.Tahun, A.Kd_Desa, B.Kd_Keg, B.Kd_Rincian, Sum(0) AS JAnggaran, Sum(B.Kredit-B.Debet) AS JRealLalu, Sum(0) AS JRealIni
FROM Ta_JurnalUmum AS A INNER JOIN Ta_JurnalUmumRinci AS B ON ((A.Kd_Desa = B.Kd_Desa) AND (A.Tahun = B.Tahun) AND (A.NoBukti=B.NoBukti))
GROUP BY A.Tahun, A.Kd_Desa, B.Kd_Keg, B.Kd_Rincian;

-- ===== QrRptRKPTahun =====
-- Reference reconstruction from Jet catalog; not executed or guaranteed equivalent.
SELECT "<SAMPLE_PLACE_DATE>" AS [Footer],
       A.Kd_Kec,
       A.Nama_Kecamatan,
       B.Kd_Desa,
       B.Nama_Desa,
       C.Kd_Bid,
       Right([C].[Kd_Bid],2) AS [ID_Bid],
       C.Nama_Bidang,
       D.Kd_Keg,
       D.Nama_Kegiatan,
       E.Lokasi_Spesifik,
       D.Sasaran,
       E.Kd_Tahun,
       E.Volume,
       E.Satuan,
       E.Biaya,
       E.Kd_Sumber,
       E.Waktu,
       E.Pola_Kegiatan,
       E.Pelaksana,
       F.TahunA
FROM (((Ref_Kecamatan AS A
 INNER JOIN ((Ta_RPJM_Bidang AS C
 INNER JOIN Ref_Desa AS B ON (C.Kd_Desa = B.Kd_Desa))
 INNER JOIN Ta_RPJM_Visi AS F ON (B.Kd_Desa = F.Kd_Desa)) ON (A.Kd_Kec = B.Kd_Kec))
 INNER JOIN Ta_RPJM_Kegiatan AS D ON (C.Kd_Bid = D.Kd_Bid))
 INNER JOIN Ta_RPJM_Pagu_Tahunan AS E ON (D.Kd_Keg = E.Kd_Keg))
ORDER BY A.Kd_Kec, B.Kd_Desa, C.Kd_Bid, D.Kd_Keg, E.Kd_Tahun;

-- ===== QrRptRPJMDesa =====
-- Reference reconstruction from Jet catalog; not executed or guaranteed equivalent.
SELECT "<SAMPLE_PLACE_DATE>" AS [Footer],
       A.Kd_Kec,
       A.Nama_Kecamatan,
       B.Kd_Desa,
       B.Nama_Desa,
       C.Kd_Bid,
       Right([C].[Kd_Bid],2) AS [ID_Bid],
       C.Nama_Bidang,
       D.Kd_Keg,
       D.Nama_Kegiatan,
       D.Lokasi,
       D.Sasaran,
       E.Kd_Tahun,
       E.Volume,
       E.Satuan,
       E.Biaya,
       E.Kd_Sumber,
       E.Pola_Kegiatan,
       F.TahunA,
       F.TahunN,
       D.Tahun1,
       D.Tahun2,
       D.Tahun3,
       D.Tahun4,
       D.Tahun5,
       D.Swakelola,
       D.Kerjasama,
       D.Pihak_Ketiga
FROM (((Ref_Kecamatan AS A
 INNER JOIN ((Ta_RPJM_Bidang AS C
 INNER JOIN Ref_Desa AS B ON (C.Kd_Desa = B.Kd_Desa))
 INNER JOIN Ta_RPJM_Visi AS F ON (B.Kd_Desa = F.Kd_Desa)) ON (A.Kd_Kec = B.Kd_Kec))
 INNER JOIN Ta_RPJM_Kegiatan AS D ON (C.Kd_Bid = D.Kd_Bid))
 INNER JOIN Ta_RPJM_Pagu_Tahunan AS E ON (D.Kd_Keg = E.Kd_Keg))
ORDER BY A.Kd_Kec, B.Kd_Desa, C.Kd_Bid, D.Kd_Keg, E.Kd_Tahun;

-- ===== QrSPP1 =====
-- Reference reconstruction from Jet catalog; not executed or guaranteed equivalent.
SELECT F.Kd_Desa,
       F.Nama_Desa,
       A.Tahun,
       A.No_SPP,
       A.Tgl_SPP,
       A.Keterangan,
       Sum(B.Nilai) AS [Jumlah],
       '<SAMPLE_AMOUNT_TEXT>' AS [Terbilang],
       B.Kd_Keg,
       C.Nama_Kegiatan,
       D.Kd_Bid,
       D.Nama_Bidang,
       E.No_Perdes,
       E.No_Perdes_PB,
       E.Tgl_Perdes,
       E.Tgl_Perdes_PB,
       E.Status,
       G.Ibukota,
       C.Nm_PPTKD,
       E.Nm_Bendahara,
       E.Nm_Sekdes,
       E.Nm_Kades
FROM (((((Ta_SPP AS A
 INNER JOIN (Ref_Desa AS F
 INNER JOIN Ta_Desa AS E ON (F.Kd_Desa=E.Kd_Desa)) ON (A.Kd_Desa=E.Kd_Desa) AND (A.Tahun=E.Tahun))
 INNER JOIN Ta_SPPRinci AS B ON (A.No_SPP=B.No_SPP))
 INNER JOIN (Ta_Bidang AS D
 INNER JOIN Ta_Kegiatan AS C ON (D.Kd_Bid=C.Kd_Bid) AND (D.Tahun=C.Tahun)) ON (B.Tahun=C.Tahun) AND (B.Kd_Keg=C.Kd_Keg))
 INNER JOIN Ta_Pemda AS G ON (A.Tahun=G.Tahun))
 INNER JOIN Ref_Rek4 AS H ON (B.Kd_Rincian=H.Obyek))
GROUP BY F.Kd_Desa, F.Nama_Desa, A.Tahun, A.No_SPP, A.Tgl_SPP, A.Keterangan, B.Kd_Keg, C.Nama_Kegiatan, D.Kd_Bid, D.Nama_Bidang, E.No_Perdes, E.No_Perdes_PB, E.Tgl_Perdes, E.Tgl_Perdes_PB, E.Status, G.Ibukota, C.Nm_PPTKD, E.Nm_Bendahara, E.Nm_Sekdes, E.Nm_Kades
ORDER BY F.Kd_Desa, F.Nama_Desa, A.Tahun, A.No_SPP;

-- ===== QrSPP2 =====
-- Reference reconstruction from Jet catalog; not executed or guaranteed equivalent.
SELECT F.Kd_Desa,
       F.Nama_Desa,
       '<SAMPLE_SPP>' AS [No_SPP],
       '<SAMPLE_DATE>' AS [Tgl_SPP],
       A.Kd_Keg,
       C.Nama_Kegiatan,
       A.Kd_Rincian,
       [Kd_Rincian]+[Sumberdana] AS [RincianSD],
       B.Nama_Obyek AS [Nama_Rincian],
       Sum(A.Anggaran) AS [JmlAnggaran],
       Sum(0) AS [JmlLalu],
       Sum(0) AS [JmlIni],
       D.Kd_Bid,
       D.Nama_Bidang,
       C.Waktu,
       C.Nm_PPTKD,
       E.Nm_Bendahara,
       E.Nm_Sekdes,
       E.Nm_Kades,
       G.Ibukota
FROM ((Ta_Bidang AS D
 INNER JOIN (Ref_Desa AS F
 INNER JOIN (((Ta_RAB_Rinci AS A
 INNER JOIN Ref_Rek4 AS B ON (A.Kd_Rincian=B.Obyek))
 INNER JOIN Ta_Kegiatan AS C ON (A.Tahun=C.Tahun) AND (A.Kd_Keg=C.Kd_Keg))
 INNER JOIN Ta_Desa AS E ON (A.Tahun=E.Tahun) AND (A.Kd_Desa=E.Kd_Desa)) ON (F.Kd_Desa=E.Kd_Desa)) ON (D.Tahun=C.Tahun) AND (D.Kd_Bid=C.Kd_Bid))
 INNER JOIN Ta_Pemda AS G ON (D.Tahun=G.Tahun))
GROUP BY F.Kd_Desa, F.Nama_Desa, A.Kd_Keg, C.Nama_Kegiatan, A.Kd_Rincian, [Kd_Rincian]+[Sumberdana], B.Nama_Obyek, D.Kd_Bid, D.Nama_Bidang, C.Waktu, C.Nm_PPTKD, E.Nm_Bendahara, E.Nm_Sekdes, E.Nm_Kades, G.Ibukota
ORDER BY F.Kd_Desa, A.Kd_Keg, A.Kd_Rincian;

-- ===== QrSPP2b =====
-- Reference reconstruction from Jet catalog; not executed or guaranteed equivalent.
SELECT F.Kd_Desa,
       F.Nama_Desa,
       A.No_SPP,
       H.Tgl_SPP,
       A.Kd_Keg,
       C.Nama_Kegiatan,
       A.Kd_Rincian,
       [Kd_Rincian]+[Sumberdana] AS [RincianSD],
       B.Nama_Obyek AS [Nama_Rincian],
       Sum(0) AS [JmlAnggaran],
       Sum(0) AS [JmlLalu],
       Sum(A.Nilai) AS [JmlIni],
       D.Kd_Bid,
       D.Nama_Bidang,
       C.Waktu,
       C.Nm_PPTKD,
       E.Nm_Bendahara,
       E.Nm_Sekdes,
       E.Nm_Kades,
       G.Ibukota
FROM (Ta_SPP AS H
 INNER JOIN ((Ta_Bidang AS D
 INNER JOIN Ta_Pemda AS G ON (D.Tahun=G.Tahun))
 INNER JOIN (Ref_Desa AS F
 INNER JOIN (((Ta_SPPRinci AS A
 INNER JOIN Ref_Rek4 AS B ON (A.Kd_Rincian=B.Obyek))
 INNER JOIN Ta_Kegiatan AS C ON (A.Kd_Keg=C.Kd_Keg) AND (A.Tahun=C.Tahun))
 INNER JOIN Ta_Desa AS E ON (A.Kd_Desa=E.Kd_Desa) AND (A.Tahun=E.Tahun)) ON (F.Kd_Desa=E.Kd_Desa)) ON (D.Tahun=C.Tahun) AND (D.Kd_Bid=C.Kd_Bid)) ON (H.No_SPP=A.No_SPP) AND (H.Tahun=A.Tahun))
GROUP BY F.Kd_Desa, F.Nama_Desa, A.No_SPP, H.Tgl_SPP, A.Kd_Keg, C.Nama_Kegiatan, A.Kd_Rincian, [Kd_Rincian]+[Sumberdana], B.Nama_Obyek, D.Kd_Bid, D.Nama_Bidang, C.Waktu, C.Nm_PPTKD, E.Nm_Bendahara, E.Nm_Sekdes, E.Nm_Kades, G.Ibukota
ORDER BY F.Kd_Desa, A.Kd_Keg, A.Kd_Rincian;

-- ===== QrSPPPanjar =====
-- Reference reconstruction from Jet catalog; not executed or guaranteed equivalent.
SELECT A.Tahun,
       A.Kd_Desa,
       E.Nama_Desa,
       B.No_SPP,
       A.Tgl_SPP,
       A.Keterangan,
       A.Jumlah AS [Total],
       '<SAMPLE_AMOUNT_TEXT>' AS [Terbilang],
       B.Kd_Rincian,
       C.Nama_Obyek AS [Nama_Rincian],
       Sum(B.Nilai) AS [Jumlah],
       F.Kd_Keg,
       F.Nama_Kegiatan,
       G.Kd_Bid,
       G.Nama_Bidang,
       F.Nm_PPTKD,
       D.Nm_Bendahara,
       D.Nm_Sekdes,
       D.Nm_Kades,
       H.Ibukota
FROM (((((Ta_SPPRinci AS B
 INNER JOIN Ta_SPP AS A ON (B.No_SPP=A.No_SPP))
 INNER JOIN Ref_Rek4 AS C ON (B.Kd_Rincian=C.Obyek))
 INNER JOIN (Ref_Desa AS E
 INNER JOIN Ta_Desa AS D ON (E.Kd_Desa=D.Kd_Desa)) ON (A.Kd_Desa=D.Kd_Desa) AND (A.Tahun=D.Tahun))
 INNER JOIN (Ta_Bidang AS G
 INNER JOIN Ta_Kegiatan AS F ON (G.Tahun=F.Tahun) AND (G.Kd_Bid=F.Kd_Bid)) ON (B.Kd_Keg=F.Kd_Keg) AND (B.Tahun=F.Tahun))
 INNER JOIN Ta_Pemda AS H ON (A.Tahun=H.Tahun))
GROUP BY A.Tahun, A.Kd_Desa, E.Nama_Desa, B.No_SPP, A.Tgl_SPP, A.Keterangan, A.Jumlah, B.Kd_Rincian, C.Nama_Obyek, F.Kd_Keg, F.Nama_Kegiatan, G.Kd_Bid, G.Nama_Bidang, F.Nm_PPTKD, D.Nm_Bendahara, D.Nm_Sekdes, D.Nm_Kades, H.Ibukota
ORDER BY A.Tahun, A.Kd_Desa, B.No_SPP;

-- ===== QrSPTB =====
-- Reference reconstruction from Jet catalog; not executed or guaranteed equivalent.
SELECT A.Tahun,
       A.Kd_Desa,
       E.Nama_Desa,
       B.No_SPP,
       A.Tgl_SPP,
       A.Keterangan,
       A.Penerima,
       A.Nm_Penerima,
       A.Rek_Bank,
       A.Nm_Bank,
       A.Jumlah AS [Total],
       Sum(B.Nilai) AS [Jumlah],
       F.Kd_Keg,
       F.Nama_Kegiatan,
       G.Kd_Bid,
       G.Nama_Bidang,
       F.Nm_PPTKD,
       H.Ibukota
FROM (Ta_Bidang AS G
 INNER JOIN (Ref_Desa AS E
 INNER JOIN (((Ta_SPP AS A
 INNER JOIN Ta_Desa AS D ON (A.Kd_Desa=D.Kd_Desa) AND (A.Tahun=D.Tahun))
 INNER JOIN Ta_Pemda AS H ON (A.Tahun=H.Tahun))
 INNER JOIN ((Ta_SPPBukti AS B
 INNER JOIN Ref_Rek4 AS C ON (B.Kd_Rincian=C.Obyek))
 INNER JOIN Ta_Kegiatan AS F ON (B.Kd_Keg=F.Kd_Keg) AND (B.Tahun=F.Tahun)) ON (A.No_SPP=B.No_SPP)) ON (E.Kd_Desa=D.Kd_Desa)) ON (G.Kd_Bid=F.Kd_Bid) AND (G.Tahun=F.Tahun))
GROUP BY A.Tahun, A.Kd_Desa, E.Nama_Desa, B.No_SPP, A.Tgl_SPP, A.Keterangan, A.Penerima, A.Nm_Penerima, A.Rek_Bank, A.Nm_Bank, A.Jumlah, F.Kd_Keg, F.Nama_Kegiatan, G.Kd_Bid, G.Nama_Bidang, F.Nm_PPTKD, H.Ibukota
ORDER BY A.Tahun, A.Kd_Desa, B.No_SPP;

-- ===== QrSP_Jurnal =====
-- Original stored derived SELECT; ORDER BY reconstructed from metadata.
SELECT * FROM (
SELECT 1 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti, '1.1.1.01.' AS Kd_Rincian, 'D' AS D_K, Sum(B.Nilai) AS Debet, Sum(0) AS Kredit
FROM Ta_TBP AS A INNER JOIN Ta_TBPRinci AS B ON A.No_Bukti = B.No_Bukti
WHERE (((A.KdBayar)=1))
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti
UNION ALL
SELECT 1 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti, B.Kd_Rincian, 'K' AS D_K, Sum(0) AS Debet, Sum(B.Nilai) AS Kredit
FROM Ta_TBP AS A INNER JOIN Ta_TBPRinci AS B ON A.No_Bukti = B.No_Bukti
WHERE (((A.KdBayar)=1))
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti, B.Kd_Rincian
UNION ALL
SELECT 2 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti, '1.1.1.02.' AS Kd_Rincian, 'D' AS D_K, Sum(B.Nilai) AS Debet, Sum(0) AS Kredit
FROM Ta_TBP AS A INNER JOIN Ta_TBPRinci AS B ON A.No_Bukti = B.No_Bukti
WHERE (((A.KdBayar)=2))
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti
UNION ALL
SELECT 2 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti, B.Kd_Rincian, 'K' AS D_K, Sum(0) AS Debet, Sum(B.Nilai) AS Kredit
FROM Ta_TBP AS A INNER JOIN Ta_TBPRinci AS B ON A.No_Bukti = B.No_Bukti
WHERE (((A.KdBayar)=2))
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti, B.Kd_Rincian
UNION ALL
SELECT 3 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti, '1.1.1.02.' AS Kd_Rincian, 'D' AS D_K, Sum(B.Nilai) AS Debet, Sum(0) AS Kredit
FROM Ta_STS AS A INNER JOIN Ta_STSRinci AS B ON A.No_Bukti = B.No_Bukti
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti
UNION ALL
SELECT 3 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti, '1.1.1.01.' AS Kd_Rincian, 'K' AS D_K, Sum(0) AS Debet, Sum(B.Nilai) AS Kredit
FROM Ta_STS AS A INNER JOIN Ta_STSRinci AS B ON A.No_Bukti = B.No_Bukti
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti
UNION ALL
SELECT 4 AS Kd_Source, A.Tahun, A.Kd_Desa, C.Tgl_Cek AS Tgl_Bukti, A.No_SPP AS No_Bukti, B.Kd_Rincian, 'D' AS D_K, Sum(B.Nilai) AS Debet, Sum(0) AS Kredit
FROM (Ta_SPP AS A INNER JOIN Ta_SPPRinci AS B ON A.No_SPP = B.No_SPP) INNER JOIN Ta_Pencairan AS C ON A.No_SPP = C.No_SPP
WHERE (((A.Jn_SPP)<>'UM'))
GROUP BY A.Tahun, A.Kd_Desa, C.Tgl_Cek, A.No_SPP, B.Kd_Rincian
UNION ALL
SELECT 4 AS Kd_Source, A.Tahun, A.Kd_Desa, C.Tgl_Cek AS Tgl_Bukti, A.No_SPP AS No_Bukti, '1.1.2.07.' AS Kd_Rincian, 'D' AS D_K, Sum(B.Nilai) AS Debet, Sum(0) AS Kredit
FROM (Ta_SPP AS A INNER JOIN Ta_SPPRinci AS B ON A.No_SPP = B.No_SPP) INNER JOIN Ta_Pencairan AS C ON A.No_SPP = C.No_SPP
WHERE (((A.Jn_SPP)='UM'))
GROUP BY  A.Tahun, A.Kd_Desa, C.Tgl_Cek, A.No_SPP
UNION ALL
SELECT 4 AS Kd_Source, A.Tahun, A.Kd_Desa, C.Tgl_Cek AS Tgl_Bukti, A.No_SPP AS No_Bukti, '1.1.1.01.' AS Kd_Rincian, 'K' AS D_K, Sum(0) AS Debet, Sum(B.Nilai) AS Kredit
FROM (Ta_SPP AS A INNER JOIN Ta_SPPRinci AS B ON A.No_SPP = B.No_SPP) INNER JOIN Ta_Pencairan AS C ON A.No_SPP = C.No_SPP
WHERE(C.KdBayar=1)
GROUP BY A.Tahun, A.Kd_Desa, C.Tgl_Cek, A.No_SPP
UNION ALL
SELECT 4 AS Kd_Source, A.Tahun, A.Kd_Desa, C.Tgl_Cek AS Tgl_Bukti, A.No_SPP AS No_Bukti, '1.1.1.02.' AS Kd_Rincian, 'K' AS D_K, Sum(0) AS Debet, Sum(B.Nilai) AS Kredit
FROM (Ta_SPP AS A INNER JOIN Ta_SPPRinci AS B ON A.No_SPP = B.No_SPP) INNER JOIN Ta_Pencairan AS C ON A.No_SPP = C.No_SPP
WHERE(C.KdBayar=2)
GROUP BY A.Tahun, A.Kd_Desa, C.Tgl_Cek, A.No_SPP
UNION ALL
SELECT 5 AS Kd_Source, A.Tahun, A.Kd_Desa,  A.Tgl_Bukti, A.No_Bukti, '1.1.1.01.' AS Kd_Rincian, 'D' AS D_K, Sum(A.Nilai) AS Debet, Sum(0) AS Kredit
FROM Ta_Mutasi AS A
WHERE (((A.Kd_Mutasi)=1))
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti, A.Kd_Rincian
UNION ALL
SELECT 5 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti, A.Kd_Rincian, 'K' AS D_K, Sum(0) AS Debet, Sum(A.Nilai) AS Kredit
FROM Ta_Mutasi AS A
WHERE (((A.Kd_Mutasi)=1))
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti, A.Kd_Rincian
UNION ALL
SELECT 5 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti, A.Kd_Rincian, 'D' AS D_K, Sum(A.Nilai) AS Debet, Sum(0) AS Kredit
FROM Ta_Mutasi AS A
WHERE (((A.Kd_Mutasi)=2))
GROUP BY A.Tgl_Bukti, A.Tahun, A.Kd_Desa, A.No_Bukti, A.Kd_Rincian
UNION ALL
SELECT 5 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti, '1.1.1.01.' AS Kd_Rincian, 'K' AS D_K, Sum(0) AS Debet, Sum(A.Nilai) AS Kredit
FROM Ta_Mutasi AS A
WHERE (((A.Kd_Mutasi)=2))
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti
UNION ALL
SELECT 6 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_SPJ AS Tgl_Bukti, A.No_SPJ AS No_Bukti, B.Kd_Rincian, 'D' AS D_K, Sum(B.Nilai) AS Debet, Sum(0) AS Kredit
FROM (Ta_SPJ AS A INNER JOIN Ta_SPJRinci AS B ON A.No_SPJ = B.No_SPJ) 
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_SPJ, A.No_SPJ, B.Kd_Rincian
UNION ALL
SELECT 6 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_SPJ AS Tgl_Bukti, A.No_SPJ AS No_Bukti, '1.1.2.07.' AS Kd_Rincian, 'K' AS D_K, Sum(0) AS Debet, Sum(B.Nilai) AS Kredit
FROM (Ta_SPJ AS A INNER JOIN Ta_SPJRinci AS B ON A.No_SPJ = B.No_SPJ) 
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_SPJ, A.No_SPJ
UNION ALL
SELECT 7 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti, '1.1.1.01.' AS Kd_Rincian, 'D' AS D_K, Sum(A.Nilai) AS Debet, Sum(0) AS Kredit
FROM Ta_SPJSisa AS A
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti
UNION ALL
SELECT 7 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti, '1.1.2.07.' AS Kd_Rincian, 'K' AS D_K, Sum(0) AS Debet, Sum(A.Nilai) AS Kredit
FROM Ta_SPJSisa AS A
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti
UNION ALL
SELECT 8 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_Cek AS Tgl_Bukti, B.No_Bukti, '1.1.1.01.' AS Kd_Rincian, 'D' AS D_K, Sum(B.Nilai) AS Debet, Sum(0) AS Kredit
FROM Ta_Pencairan AS A INNER JOIN Ta_SPPPot AS B ON A.No_SPP = B.No_SPP
WHERE(A.KdBayar=1)
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_Cek, B.No_Bukti
UNION ALL
SELECT 8 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_Cek AS Tgl_Bukti, B.No_Bukti, '1.1.1.01.' AS Kd_Rincian, 'D' AS D_K, Sum(B.Nilai) AS Debet, Sum(0) AS Kredit
FROM Ta_Pencairan AS A INNER JOIN Ta_SPPPot AS B ON A.No_SPP = B.No_SPP
WHERE(A.KdBayar=2)
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_Cek, B.No_Bukti
UNION ALL
SELECT 8 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_Cek AS Tgl_Bukti, B.No_Bukti, B.Kd_Rincian, 'K' AS D_K, Sum(0) AS Debet, Sum(B.Nilai) AS Kredit
FROM Ta_Pencairan AS A INNER JOIN Ta_SPPPot AS B ON A.No_SPP = B.No_SPP
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_Cek, B.No_Bukti, B.Kd_Rincian
UNION ALL
SELECT 9 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_Bukti, B.No_Bukti, '1.1.1.01.' AS Kd_Rincian, 'D' AS D_K, Sum(B.Nilai) AS Debet, Sum(0) AS Kredit
FROM Ta_SPJBukti AS A INNER JOIN Ta_SPJPot AS B ON A.No_Bukti = B.No_Bukti
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_Bukti, B.No_Bukti, B.Kd_Rincian
UNION ALL
SELECT 9 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_Bukti, B.No_Bukti, B.Kd_Rincian, 'K' AS D_K, Sum(0) AS Debet, Sum(B.Nilai) AS Kredit
FROM Ta_SPJBukti AS A INNER JOIN Ta_SPJPot AS B ON A.No_Bukti = B.No_Bukti
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_Bukti, B.No_Bukti, B.Kd_Rincian
UNION ALL
SELECT 10 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_SSP AS Tgl_Bukti, B.No_SSP AS No_Bukti, B.Kd_Rincian, 'D' AS D_K, Sum(B.Nilai) AS Debet, Sum(0) AS Kredit
FROM Ta_Pajak AS A INNER JOIN Ta_PajakRinci AS B ON A.No_SSP = B.No_SSP
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_SSP, B.No_SSP, B.Kd_Rincian
UNION ALL
SELECT 10 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_SSP AS Tgl_Bukti, B.No_SSP AS No_Bukti, '1.1.1.01.' AS Kd_Rincian, 'K' AS D_K, Sum(0) AS Debet, Sum(B.Nilai) AS Kredit
FROM Ta_Pajak AS A INNER JOIN Ta_PajakRinci AS B ON A.No_SSP = B.No_SSP
WHERE (A.KdBayar=1) 
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_SSP, B.No_SSP, B.Kd_Rincian
UNION ALL
SELECT 10 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_SSP AS Tgl_Bukti, B.No_SSP AS No_Bukti, '1.1.1.02.' AS Kd_Rincian, 'K' AS D_K, Sum(0) AS Debet, Sum(B.Nilai) AS Kredit
FROM Ta_Pajak AS A INNER JOIN Ta_PajakRinci AS B ON A.No_SSP = B.No_SSP
WHERE (A.KdBayar=2) 
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_SSP, B.No_SSP, B.Kd_Rincian
UNION ALL
SELECT 11 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tanggal AS Tgl_Bukti, B.NoBukti AS No_Bukti, B.Kd_Rincian, B.DK AS  D_K, B.Debet, B.Kredit
FROM Ta_JurnalUmum AS A INNER JOIN Ta_JurnalUmumRinci AS B ON A.NoBukti = B.NoBukti
WHERE (A.Posted=1) 
UNION ALL
SELECT 12 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti, '1.1.1.02.' AS Kd_Rincian, 'D' AS D_K, Sum(A.Nilai) AS Debet, Sum(0) AS Kredit
FROM Ta_Mutasi AS A
WHERE (((A.Kd_Mutasi)=3))
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti
UNION ALL
SELECT 12 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti, A.Kd_Rincian, 'K' AS D_K, Sum(0) AS Debet, Sum(A.Nilai) AS Kredit
FROM Ta_Mutasi AS A
WHERE (((A.Kd_Mutasi)=3))
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti, A.Kd_Rincian
UNION ALL
SELECT 12 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti, '1.1.1.02.' AS Kd_Rincian, 'K' AS D_K, Sum(0) AS Debet, Sum(A.Nilai) AS Kredit
FROM Ta_Mutasi AS A
WHERE (((A.Kd_Mutasi)=4))
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti
UNION ALL
SELECT 12 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti, A.Kd_Rincian, 'D' AS D_K, Sum(A.Nilai) AS Debet, Sum(0) AS Kredit
FROM Ta_Mutasi AS A
WHERE (((A.Kd_Mutasi)=4))
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti, A.Kd_Rincian
UNION ALL
SELECT 13 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti, '1.1.2.07.' AS Kd_Rincian, 'D' AS D_K, Sum(B.Nilai) AS Debet, Sum(0) AS Kredit
FROM Ta_TBP AS A INNER JOIN Ta_TBPRinci AS B ON A.No_Bukti = B.No_Bukti
WHERE (((A.KdBayar)=3))
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti
UNION ALL
SELECT 13 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti, B.Kd_Rincian, 'K' AS D_K, Sum(0) AS Debet, Sum(B.Nilai) AS Kredit
FROM Ta_TBP AS A INNER JOIN Ta_TBPRinci AS B ON A.No_Bukti = B.No_Bukti
WHERE (((A.KdBayar)=3))
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_Bukti, A.No_Bukti, B.Kd_Rincian
UNION ALL
SELECT 14 AS Kd_Source, A.Tahun, A.Kd_Desa, C.Tgl_Cek AS Tgl_Bukti, A.No_SPP AS No_Bukti, D.Kd_RekDB AS Kd_Rincian, 'D' AS D_K, Sum(B.Nilai) AS Debet, Sum(0) AS Kredit
FROM ((Ta_SPP AS A INNER JOIN Ta_Pencairan AS C ON A.No_SPP = C.No_SPP) INNER JOIN Ta_SPPRinci AS B ON A.No_SPP = B.No_SPP) INNER JOIN Ref_Korolari AS D ON B.Kd_Rincian = D.Kd_Rincian
WHERE (((A.Jn_SPP)<>'UM'))
GROUP BY A.Tahun, A.Kd_Desa, C.Tgl_Cek, A.No_SPP, D.Kd_RekDB
UNION ALL
SELECT 14 AS Kd_Source, A.Tahun, A.Kd_Desa, C.Tgl_Cek AS Tgl_Bukti, A.No_SPP AS No_Bukti, D.Kd_RekKD AS Kd_Rincian, 'K' AS D_K, Sum(0) AS Debet, Sum(B.Nilai) AS Kredit
FROM ((Ta_SPP AS A INNER JOIN Ta_Pencairan AS C ON A.No_SPP = C.No_SPP) INNER JOIN Ta_SPPRinci AS B ON A.No_SPP = B.No_SPP) INNER JOIN Ref_Korolari AS D ON B.Kd_Rincian = D.Kd_Rincian
WHERE (((A.Jn_SPP)<>'UM'))
GROUP BY A.Tahun, A.Kd_Desa, C.Tgl_Cek, A.No_SPP, D.Kd_RekKD
UNION ALL
SELECT 14 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_SPJ AS Tgl_Bukti, A.No_SPJ AS No_Bukti, C.Kd_RekDB AS Kd_Rincian, 'D' AS D_K, Sum(B.Nilai) AS Debet, Sum(0) AS Kredit
FROM (Ta_SPJ AS A INNER JOIN Ta_SPJRinci AS B ON A.No_SPJ = B.No_SPJ) INNER JOIN Ref_Korolari AS C ON B.Kd_Rincian = C.Kd_Rincian
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_SPJ, A.No_SPJ, C.Kd_RekDB
UNION ALL
SELECT 14 AS Kd_Source, A.Tahun, A.Kd_Desa, A.Tgl_SPJ AS Tgl_Bukti, A.No_SPJ AS No_Bukti, C.Kd_RekKD AS Kd_Rincian, 'K' AS D_K, Sum(0) AS Debet, Sum(B.Nilai) AS Kredit
FROM (Ta_SPJ AS A INNER JOIN Ta_SPJRinci AS B ON A.No_SPJ = B.No_SPJ) INNER JOIN Ref_Korolari AS C ON B.Kd_Rincian = C.Kd_Rincian
GROUP BY A.Tahun, A.Kd_Desa, A.Tgl_SPJ, A.No_SPJ, C.Kd_RekKD
) AS DrvA
ORDER BY DrvA.Tahun, DrvA.Kd_Desa, DrvA.Kd_Source, DrvA.Tgl_Bukti, DrvA.No_Bukti, DrvA.D_K;

-- ===== RptBuktiPenerimaan =====
-- Reference reconstruction from Jet catalog; not executed or guaranteed equivalent.
SELECT D.Kd_Desa,
       D.Nama_Desa,
       A.Tahun,
       A.Tgl_Bukti,
       A.No_Bukti,
       A.Uraian,
       B.Kd_Rincian,
       F.Nama_Obyek,
       B.SumberDana,
       B.Nilai,
       A.Jumlah,
       '<SAMPLE_AMOUNT_TEXT>' AS [Terbilang],
       A.Nm_Penyetor,
       A.Alamat_Penyetor,
       A.TTD_Penyetor,
       C.Nm_Bendahara,
       C.Jbt_Bendahara,
       E.Ibukota,
       A.NoRek_Bank,
       A.Nama_Bank,
       A.KdBayar
FROM ((((Ta_TBP AS A
 INNER JOIN Ta_TBPRinci AS B ON (A.No_Bukti=B.No_Bukti))
 INNER JOIN (Ref_Desa AS D
 INNER JOIN Ta_Desa AS C ON (D.Kd_Desa=C.Kd_Desa)) ON (A.Kd_Desa=C.Kd_Desa) AND (A.Tahun=C.Tahun))
 INNER JOIN Ref_Rek4 AS F ON (B.Kd_Rincian=F.Obyek))
 INNER JOIN Ta_Pemda AS E ON (A.Tahun=E.Tahun))
ORDER BY D.Kd_Desa, A.Tahun, A.No_Bukti;

-- ===== RptBuktiPenyetoran =====
-- Reference reconstruction from Jet catalog; not executed or guaranteed equivalent.
SELECT A.Tahun,
       D.Kd_Desa,
       D.Nama_Desa,
       A.No_Bukti,
       A.Tgl_Bukti,
       A.Uraian AS [Keterangan],
       A.NoRek_Bank,
       A.Nama_Bank,
       A.Jumlah,
       '<SAMPLE_AMOUNT_TEXT>' AS [Terbilang],
       B.No_TBP,
       B.Uraian,
       B.Nilai,
       C.Nm_Bendahara,
       C.Jbt_Bendahara,
       C.Nm_Kades,
       C.Jbt_Kades,
       E.Ibukota
FROM (((Ref_Desa AS D
 INNER JOIN (Ta_STS AS A
 INNER JOIN Ta_Desa AS C ON (A.Tahun=C.Tahun) AND (A.Kd_Desa=C.Kd_Desa)) ON (D.Kd_Desa=C.Kd_Desa))
 INNER JOIN Ta_STSRinci AS B ON (A.No_Bukti=B.No_Bukti))
 INNER JOIN Ta_Pemda AS E ON (A.Tahun=E.Tahun))
ORDER BY A.Tahun, D.Kd_Desa, A.No_Bukti, B.No_TBP;
