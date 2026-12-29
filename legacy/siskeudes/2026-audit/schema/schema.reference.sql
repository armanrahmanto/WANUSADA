-- SISKEUDES 2026: reference-only reconstruction from owner-supplied catalog metadata.
-- SQL Server 2008 R2 syntax target; NOT a backup, migration, official template or restoration.
-- Manually create a NEW EMPTY ISOLATED database named SISKEUDES_REFERENCE_2026 first.
-- Never use against a production or existing SISKEUDES database; no data or control logic included.
-- dtproperties was flagged is_ms_shipped=1, here reproduced as an ordinary reference table.
-- No view/function/procedure/trigger definitions; no grants, users, data, runtime code.
-- Column ANSI_PADDING/physical options are metadata only, not reproduced byte-for-byte.
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
IF DB_NAME() <> N'SISKEUDES_REFERENCE_2026'
BEGIN
    RAISERROR(N'Reference schema requires isolated SISKEUDES_REFERENCE_2026 database.',16,1);
    RETURN;
END;
IF EXISTS (SELECT 1 FROM sys.tables) OR EXISTS (SELECT 1 FROM sys.views)
BEGIN
    RAISERROR(N'Reference database must be empty.',16,1);
    RETURN;
END;
BEGIN TRY
BEGIN TRANSACTION;
-- 112 physical table definitions; view contract is in columns.csv.

CREATE TABLE [dbo].[dtproperties] (
    [id] int IDENTITY(1,1) NOT NULL,
    [objectid] int NULL,
    [property] varchar(64) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [value] varchar(255) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [uvalue] nvarchar(255) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [lvalue] image NULL,
    [version] int NOT NULL DEFAULT (0)
);

CREATE TABLE [dbo].[Ref_Bank_Desa] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Rincian] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [ID_Bank] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [NoRek_Bank] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nama_Bank] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kantor_Cabang] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nama_Pemilik] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Alamat_Pemilik] nvarchar(80) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_Identitas] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_Telepon] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ref_Bayar] (
    [KdBayar] real NULL,
    [uraian] varchar(10) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Rincian] varchar(10) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ref_Bel_Operasional] (
    [ID_Keg] nvarchar(10) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL
);

CREATE TABLE [dbo].[Ref_Bidang] (
    [Kd_Bid] nvarchar(6) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_Bidang] nvarchar(250) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ref_Bunga] (
    [Kd_Bunga] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Admin] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL
);

CREATE TABLE [dbo].[Ref_Desa] (
    [Kd_Kec] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_Desa] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ref_Evaluasi1] (
    [Kd_Aspek] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Uraian_Aspek] nvarchar(60) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ref_Evaluasi2] (
    [Kd_Aspek] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Sub] nvarchar(5) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Uraian_SubAspek] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Komponen] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Uraian_Komponen] nvarchar(250) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Alat_Verifikasi] nvarchar(250) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Keterangan] nvarchar(250) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ref_Kecamatan] (
    [Kd_Kec] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_Kecamatan] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ref_Kegiatan] (
    [Kd_Sub] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [ID_Keg] nvarchar(10) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_Kegiatan] nvarchar(200) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jns_Kegiatan] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL
);

CREATE TABLE [dbo].[Ref_KegiatanDN] (
    [ID_Keg] varchar(10) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_Kegiatan] varchar(200) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ref_Kode_Obyek_Pajak] (
    [Kode_Obyek_Pajak] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nama_Obyek_Pajak] nvarchar(200) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tarif] decimal(5,3) NULL
);

CREATE TABLE [dbo].[Ref_Korolari] (
    [Kd_Rincian] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_RekDB] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_RekKD] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jenis] float(53) NULL
);

CREATE TABLE [dbo].[Ref_MAP_Pajak] (
    [Obyek] varchar(10) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_MAP] varchar(11) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jenis_Setoran] varchar(255) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Keterangan] varchar(255) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ref_NeracaClose] (
    [Kd_Rincian] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kelompok] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL
);

CREATE TABLE [dbo].[Ref_Output] (
    [Kode] nvarchar(10) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [ID_Keg] nvarchar(10) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Uraian] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Satuan] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ref_Perangkat] (
    [Kode] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_Perangkat] nvarchar(35) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ref_PerangkatDesa] (
    [Tahun] varchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] varchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [NIK] varchar(16) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [NIPD] varchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nama] varchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_SK] varchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tgl_SK] datetime NULL,
    [No_Urut] float(53) NULL,
    [Jns_Jabatan] varchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jabatan] varchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Alamat] varchar(150) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [NPWP] varchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Bank] varchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nm_Bank] varchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Rek_Bank] varchar(25) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [phone] varchar(25) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Siltap] float(53) NULL,
    [Tunjangan] float(53) NULL,
    [Lainnya] float(53) NULL
);

CREATE TABLE [dbo].[Ref_Peraturan] (
    [Kd_Jenis] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Klausul] nvarchar(15) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [No_Urut] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Uraian] ntext COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ref_Potongan] (
    [Kd_Rincian] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Potongan] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL
);

CREATE TABLE [dbo].[Ref_Query_CekDB] (
    [Jenis] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nama_Query] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Query] nvarchar(max) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ref_Query_SIKD] (
    [Jenis] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nama_Query] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [namadata] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [kodedata] nvarchar(10) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Query] nvarchar(max) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ref_Rek1] (
    [Akun] nvarchar(3) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_Akun] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [NoLap] nvarchar(1) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ref_Rek2] (
    [Akun] nvarchar(3) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kelompok] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_Kelompok] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ref_Rek3] (
    [Kelompok] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Jenis] nvarchar(7) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_Jenis] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Formula] int NULL
);

CREATE TABLE [dbo].[Ref_Rek4] (
    [Jenis] nvarchar(7) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Obyek] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_Obyek] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Peraturan] nvarchar(200) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ref_SBU] (
    [Kd_Rincian] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kode_SBU] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [NoUrut_SBU] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nama_SBU] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nilai] float(53) NULL,
    [Satuan] nvarchar(15) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ref_Setting] (
    [ID] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Prov] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Kab] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [AutoSPD] bit NOT NULL,
    [AutoSPP] bit NOT NULL,
    [AutoSPM] bit NOT NULL,
    [AutoSP2D] bit NOT NULL,
    [AutoTBP] bit NOT NULL,
    [AutoSTS] bit NOT NULL,
    [AutoSPJ] bit NOT NULL,
    [AutoBukti] bit NOT NULL,
    [AutoSSP] bit NOT NULL,
    [FiturSBU] bit NOT NULL,
    [KunciBOP] bit NOT NULL,
    [SPPanjar] bit NOT NULL,
    [PajakDaerah] bit NOT NULL,
    [AppVer1] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [AutoJurnal] bit NULL,
    [SetSD] bit NULL,
    [SetPesan] bit NULL,
    [AnggKas] bit NULL,
    [SetPajak] bit NULL,
    [SetLink] bit NULL,
    [SetKecPosting] bit NULL
);

CREATE TABLE [dbo].[Ref_StatusSPP] (
    [ID_Status] nvarchar(1) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [uraian] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ref_SubBidang] (
    [Kd_Bid] nvarchar(6) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Sub] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_SubBidang] nvarchar(250) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ref_Sumber] (
    [Kode] nvarchar(3) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_Sumber] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Urut] int NULL
);

CREATE TABLE [dbo].[Ref_Tagging] (
    [ID_Tagging] nvarchar(3) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [uraian] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [keterangan] varchar(max) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ref_TaggingKegiatan] (
    [Id_Keg] varchar(10) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Id_Tagging] varchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [uraian] varchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ref_Tipologi] (
    [ID_Tipologi] varchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [nama_tipo] varchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ref_Version] (
    [Versi] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Tgl_Rilis] smalldatetime NULL
);

CREATE TABLE [dbo].[Rek_Asset1] (
    [KdRek1] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_Akun] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Rek_Asset2] (
    [KdRek1] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [KdRek2] nvarchar(5) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_Kelompok] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Rek_Asset3] (
    [KdRek2] nvarchar(5) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [KdRek3] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_Jenis] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Rek_Asset4] (
    [KdRek3] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [KdRek4] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_Obyek] nvarchar(150) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [KdRek13] nvarchar(13) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Rek_Asset5] (
    [KdRek4] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [KdRek5] nvarchar(15) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_Rincian] nvarchar(150) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_Anggaran] (
    [KdPosting] nvarchar(1) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [KURincianSD] nvarchar(40) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Rincian] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [RincianSD] nvarchar(16) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_SubRinci] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Anggaran] float(53) NULL,
    [AnggaranPAK] float(53) NULL,
    [AnggaranStlhPAK] float(53) NULL,
    [Belanja] nvarchar(5) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Keg] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [SumberDana] nvarchar(3) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [TglPosting] smalldatetime NULL
);

CREATE TABLE [dbo].[Ta_AnggaranLog] (
    [KdPosting] nvarchar(1) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [No_Perdes] nvarchar(40) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_Perkades] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [TglPosting] smalldatetime NULL,
    [Petugas] nvarchar(40) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [UserID] nvarchar(25) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tanggal] smalldatetime NULL,
    [Kunci] bit NOT NULL
);

CREATE TABLE [dbo].[Ta_AnggaranRinci] (
    [KdPosting] nvarchar(1) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Keg] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Rincian] nvarchar(13) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_SubRinci] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [No_Urut] nvarchar(3) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Uraian] nvarchar(54) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [SumberDana] nvarchar(3) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [JmlSatuan] float(53) NULL,
    [HrgSatuan] float(53) NULL,
    [Satuan] nvarchar(15) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Anggaran] float(53) NULL,
    [JmlSatuanPAK] float(53) NULL,
    [HrgSatuanPAK] float(53) NULL,
    [AnggaranStlhPAK] float(53) NULL,
    [AnggaranPAK] float(53) NULL,
    [upah_pktd] bit NULL,
    [tagging_pby] varchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_Aset_Desa] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Rincian] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Aset] nvarchar(15) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [No_ID] nvarchar(3) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_Aset] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kuantitas] float(53) NULL,
    [Satuan] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Harga_Satuan] float(53) NULL,
    [Nilai] float(53) NULL
);

CREATE TABLE [dbo].[Ta_Bidang] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Bid] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_Bidang] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_DaftarNominatif] (
    [Id] varchar(36) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Tahun] varchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Pemda] varchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] varchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Keg] varchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_SubRinci] varchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Rincian] varchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [No_DN] varchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Tgl_DN] datetime NULL,
    [uraian] varchar(200) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [jenis] varchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nama_Rincian] varchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [sumberdana] varchar(3) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [created_at] datetime NULL,
    [created_by] varchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [updated_at] datetime NULL,
    [updated_by] varchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_DaftarNominatifRinci] (
    [Id] varchar(36) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Tahun] varchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Pemda] varchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] varchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Keg] varchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_SubRinci] varchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Rincian] varchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Bulan] float(53) NULL,
    [NIK] varchar(16) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [NIPD] varchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nama] varchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jabatan] varchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nilai] float(53) NULL,
    [No_DN] varchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [uraian] varchar(200) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jns_Jabatan] varchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [jenis] varchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [IdDN] varchar(36) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [created_at] datetime NULL,
    [created_by] varchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [updated_at] datetime NULL,
    [updated_by] varchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_Desa] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nm_Kades] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jbt_Kades] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nm_Sekdes] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [NIP_Sekdes] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jbt_Sekdes] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nm_Kaur_Keu] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jbt_Kaur_Keu] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nm_Bendahara] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jbt_Bendahara] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_Perdes] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tgl_Perdes] smalldatetime NULL,
    [No_Perdes_PB] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tgl_Perdes_PB] smalldatetime NULL,
    [No_Perdes_PJ] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tgl_Perdes_PJ] smalldatetime NULL,
    [No_Perkades] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_Perkades_PB] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Alamat] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Ibukota] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Status] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [NPWP] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_RKPDes] varchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tgl_RKPDes] datetime NULL,
    [ID_Tipologi] varchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [TP_Kades] varchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [TP_Sekdes] varchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [TP_Kaur_Keu] varchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Status_IDM] varchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_JurnalBukti] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [KdSource] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_Bukti] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Tgl_Bukti] smalldatetime NULL,
    [Uraian] nvarchar(250) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Posted] bit NOT NULL
);

CREATE TABLE [dbo].[Ta_JurnalBuktiRinci] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [No_Bukti] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Rincian] nvarchar(13) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [NoID] nvarchar(3) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Sumberdana] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [D_K] nvarchar(1) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Debet] float(53) NULL,
    [Kredit] float(53) NULL
);

CREATE TABLE [dbo].[Ta_JurnalUmum] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [KdBuku] nvarchar(10) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Tanggal] smalldatetime NULL,
    [JnsBukti] nvarchar(5) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [NoBukti] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Keterangan] nvarchar(250) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [DK] nvarchar(1) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Debet] float(53) NULL,
    [Kredit] float(53) NULL,
    [Jenis] nvarchar(3) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Posted] bit NOT NULL,
    [ntpn] varchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [kd_billing] varchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [validasi] varchar(10) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [ket_validasi] varchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [validated_at] datetime NULL,
    [link_bukti] varchar(max) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_JurnalUmumRinci] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [NoBukti] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [RincianSD] nvarchar(16) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [NoID] nvarchar(3) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Akun] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Rincian] nvarchar(13) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Sumberdana] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [DK] nvarchar(1) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Debet] float(53) NULL,
    [Kredit] float(53) NULL,
    [Kd_SubRinci] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_Kegiatan] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Sub] nvarchar(14) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [ID_Keg] nvarchar(10) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nama_Kegiatan] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Pagu] float(53) NULL,
    [Pagu_PAK] float(53) NULL,
    [Nm_PPTKD] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [NIP_PPTKD] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jbt_PPTKD] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Lokasi] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Waktu] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Keluaran] nvarchar(80) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Sumberdana] nvarchar(120) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nilai] float(53) NULL,
    [NilaiPAK] float(53) NULL,
    [Satuan] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_KegiatanOutput] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Sumber] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [No_ID] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_Paket] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Pola_Kegiatan] nvarchar(25) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kode_Output] nvarchar(10) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Uraian_Output] nvarchar(80) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Satuan] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nilai] float(53) NULL,
    [Anggaran] float(53) NULL,
    [AnggaranPAK] float(53) NULL,
    [AnggaranStlhPAK] float(53) NULL,
    [RealisasiS1] float(53) NULL,
    [RealisasiS2] float(53) NULL,
    [Volume] float(53) NULL,
    [FisikS1] float(53) NULL,
    [FisikS2] float(53) NULL,
    [Jml_Tenaga1] float(53) NULL,
    [Jml_Tenaga2] float(53) NULL,
    [Durasi_Kerja1] float(53) NULL,
    [Durasi_Kerja2] float(53) NULL,
    [Nilai_Upah1] float(53) NULL,
    [Nilai_Upah2] float(53) NULL,
    [Sifat] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Lokasi] nvarchar(40) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Keterangan] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [RealisasiS0] float(53) NULL,
    [FisikS0] float(53) NULL,
    [Jml_Tenaga0] float(53) NULL,
    [Durasi_Kerja0] float(53) NULL,
    [Nilai_Upah0] float(53) NULL,
    [pktd] varchar(25) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_KegiatanRealOutput] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Sumber] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [No_ID] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Tahap] nvarchar(5) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Realisasi] float(53) NULL,
    [Volume] float(53) NULL,
    [Satuan] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jml_Tenaga] float(53) NULL,
    [Durasi_Kerja] float(53) NULL,
    [Nilai_Upah] float(53) NULL
);

CREATE TABLE [dbo].[Ta_Lanj_Kegiatan] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Sub] nvarchar(14) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_SubRinci] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_Paket] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Target_Fisik] float(53) NULL,
    [Real_Fisik] float(53) NULL,
    [Satuan] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Sisa_Hari] float(53) NULL,
    [Sumberdana] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_Lanj_RAB] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Rincian] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_SubRinci] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Anggaran] float(53) NULL,
    [Realisasi] float(53) NULL,
    [AnggLanjutan] float(53) NULL,
    [Jan] float(53) NULL,
    [Peb] float(53) NULL,
    [Mar] float(53) NULL
);

CREATE TABLE [dbo].[Ta_Lanj_RABRinci] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Rincian] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_SubRinci] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [No_Urut] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [SumberDana] nvarchar(3) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Uraian] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Satuan] nvarchar(15) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [JmlSatuan] float(53) NULL,
    [HrgSatuan] float(53) NULL,
    [Anggaran] float(53) NULL,
    [Kode_SBU] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_Mutasi] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_Bukti] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Tgl_Bukti] smalldatetime NULL,
    [Keterangan] nvarchar(200) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Rincian] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [ID_Bank] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Sumberdana] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Mutasi] real NULL,
    [Nilai] float(53) NULL,
    [Kd_SubRinci] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_Pajak] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_SSP] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Tgl_SSP] smalldatetime NULL,
    [Keterangan] nvarchar(250) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nama_WP] nvarchar(40) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Alamat_WP] nvarchar(40) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [NPWP] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_MAP] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nm_Penyetor] nvarchar(40) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jn_Transaksi] nvarchar(10) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [ID_Bank] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Rincian] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jumlah] float(53) NULL,
    [KdBayar] int NULL,
    [NTPN] varchar(16) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [NPWP2] varchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nama_WP2] varchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [validasi] varchar(10) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [ket_validasi] varchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [validated_at] datetime NULL,
    [Jenis_Setoran] varchar(255) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_PajakRinci] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_SSP] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [No_Bukti] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Rincian] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nilai] float(53) NULL
);

CREATE TABLE [dbo].[Ta_Pelaksana] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [NoID] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_Pelaksana] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jbt_Pelaksana] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_Pemda] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Prov] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Kab] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nama_Pemda] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nama_Provinsi] nvarchar(200) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Ibukota] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Alamat] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nm_Bupati] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jbt_Bupati] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Logo] image NULL,
    [C_Kode] nvarchar(200) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [C_Pemda] nvarchar(200) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [C_Data] nvarchar(200) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Pesan] varchar(255) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_Pencairan] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_Cek] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [No_SPP] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Tgl_Cek] smalldatetime NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Keterangan] nvarchar(250) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jumlah] float(53) NULL,
    [Potongan] float(53) NULL,
    [KdBayar] real NULL,
    [ID_Bank] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kunci] bit NOT NULL,
    [No_Ref] varchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tgl_Bayar] datetime NULL,
    [Validasi] varchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_PenutupanKas] (
    [Id] varchar(36) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Tahun] varchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Pemda] varchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] varchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Bulan] tinyint NOT NULL,
    [Uraian] varchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [link_bukti] varchar(max) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tgl_Penutupan] datetime NULL,
    [Kunci] bit NULL DEFAULT ((0)),
    [created_at] datetime NULL,
    [created_by] varchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [updated_at] datetime NULL DEFAULT (getdate()),
    [updated_by] varchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_Perangkat] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Jabatan] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_ID] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nama_Perangkat] nvarchar(40) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Alamat_Perangkat] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nomor_HP] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Rek_Bank] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nama_Bank] nvarchar(40) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_Peraturan] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jn_Aturan] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Posting] nvarchar(1) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nama_Desa] nvarchar(60) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_Peraturan] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tgl_Peraturan] smalldatetime NULL,
    [Nama_Kades] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jbt_Kades] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nama_Sekdes] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jbt_Sekdes] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_Lembaran] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tgl_Diundangkan] smalldatetime NULL,
    [Lokasi_Desa] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_Pesan] (
    [Id] int IDENTITY(1,1) NOT NULL,
    [Pengirim] varchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tgl_Pesan] datetime NULL,
    [Isi_Pesan] varchar(255) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Aktif] bit NULL
);

CREATE TABLE [dbo].[Ta_Pesan_Desa] (
    [Kd_Pesan] real NULL,
    [Kd_Desa] varchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nama_Desa] varchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tgl_Pesan] datetime NULL,
    [Pesan] varchar(255) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Pengirim] varchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Aktif] bit NULL,
    [Penerima] varchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tgl_baca] datetime NULL,
    [baca] bit NULL,
    [Judul] varchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Id] int IDENTITY(1,1) NOT NULL
);

CREATE TABLE [dbo].[Ta_RAB] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Rincian] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_SubRinci] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Anggaran] float(53) NULL,
    [AnggaranPAK] float(53) NULL,
    [AnggaranStlhPAK] float(53) NULL
);

CREATE TABLE [dbo].[Ta_RABRinci] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Rincian] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_SubRinci] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [No_Urut] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [SumberDana] nvarchar(3) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Uraian] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Satuan] nvarchar(15) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [JmlSatuan] float(53) NULL,
    [HrgSatuan] float(53) NULL,
    [Anggaran] float(53) NULL,
    [JmlSatuanPAK] float(53) NULL,
    [HrgSatuanPAK] float(53) NULL,
    [AnggaranStlhPAK] float(53) NULL,
    [AnggaranPAK] float(53) NULL,
    [Kode_SBU] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [upah_pktd] bit NULL,
    [tagging_pby] varchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_RABSub] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Rincian] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_SubRinci] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_SubRinci] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Anggaran] float(53) NULL,
    [AnggaranPAK] float(53) NULL,
    [AnggaranStlhPAK] float(53) NULL
);

CREATE TABLE [dbo].[Ta_RPJM_Bidang] (
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Bid] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_Bidang] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_RPJM_Kegiatan] (
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Sub] nvarchar(14) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [ID_Keg] nvarchar(10) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nama_Kegiatan] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Lokasi] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Keluaran] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Sas] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Sasaran] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tahun1] bit NOT NULL,
    [Tahun2] bit NOT NULL,
    [Tahun3] bit NOT NULL,
    [Tahun4] bit NOT NULL,
    [Tahun5] bit NOT NULL,
    [Tahun6] bit NOT NULL,
    [Swakelola] bit NOT NULL,
    [Kerjasama] bit NOT NULL,
    [Pihak_Ketiga] bit NOT NULL,
    [Sumberdana] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tahun7] bit NULL,
    [Tahun8] bit NULL
);

CREATE TABLE [dbo].[Ta_RPJM_Misi] (
    [ID_Misi] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [ID_Visi] nvarchar(10) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_Misi] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Uraian_Misi] nvarchar(250) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_RPJM_Pagu_Indikatif] (
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Sumber] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tahun1] float(53) NULL,
    [Tahun2] float(53) NULL,
    [Tahun3] float(53) NULL,
    [Tahun4] float(53) NULL,
    [Tahun5] float(53) NULL,
    [Tahun6] float(53) NULL,
    [Pola] nvarchar(5) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_RPJM_Pagu_Tahunan] (
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Sumber] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [No_ID] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Biaya] float(53) NULL,
    [Volume] float(53) NULL,
    [Satuan] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Lokasi_Spesifik] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jml_Sas_Pria] float(53) NULL,
    [Jml_Sas_Wanita] float(53) NULL,
    [Jml_Sas_ARTM] float(53) NULL,
    [Waktu] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Mulai] smalldatetime NULL,
    [Selesai] smalldatetime NULL,
    [Pola_Kegiatan] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Pelaksana] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_RPJM_Sasaran] (
    [ID_Sasaran] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [ID_Tujuan] nvarchar(16) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_Sasaran] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Uraian_Sasaran] nvarchar(250) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_RPJM_SubBidang] (
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Bid] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Sub] nvarchar(14) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_SubBidang] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_RPJM_Tujuan] (
    [ID_Tujuan] nvarchar(16) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [ID_Misi] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_Tujuan] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Uraian_Tujuan] nvarchar(250) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_RPJM_Visi] (
    [ID_Visi] nvarchar(10) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_Visi] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Uraian_Visi] nvarchar(250) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [TahunA] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [TahunN] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_RPJM] varchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tgl_RPJM] datetime NULL
);

CREATE TABLE [dbo].[Ta_SaldoAkhir] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Rincian] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Jenis] nvarchar(6) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Anggaran] float(53) NULL,
    [Debet] float(53) NULL,
    [Kredit] float(53) NULL,
    [Tgl_Bukti] smalldatetime NULL
);

CREATE TABLE [dbo].[Ta_SaldoAwal] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Rincian] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Jenis] nvarchar(6) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Anggaran] float(53) NULL,
    [Debet] float(53) NULL,
    [Kredit] float(53) NULL,
    [Tgl_Bukti] smalldatetime NULL
);

CREATE TABLE [dbo].[Ta_SPB] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_Bukti] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Tgl_Bukti] smalldatetime NULL,
    [Jn_SPB] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Uraian] nvarchar(250) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Sumberdana] nvarchar(3) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Jumlah] float(53) NULL,
    [Status] nvarchar(1) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_SPBRinci] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_Bukti] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Rincian] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [No_ID] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_Barang] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nilai] float(53) NULL
);

CREATE TABLE [dbo].[Ta_SPJ] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_SPJ] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Tgl_SPJ] smalldatetime NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_SPP] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Keterangan] nvarchar(250) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jumlah] float(53) NULL,
    [Potongan] float(53) NULL,
    [Status] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kunci] bit NOT NULL
);

CREATE TABLE [dbo].[Ta_SPJBukti] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_SPJ] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Keg] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Rincian] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_SubRinci] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_Bukti] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Tgl_Bukti] smalldatetime NULL,
    [Sumberdana] nvarchar(3) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Desa] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nm_Penerima] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Alamat] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Rek_Bank] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nm_Bank] nvarchar(40) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [NPWP] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Keterangan] varchar(255) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nilai] float(53) NULL,
    [Kd_Bank] varchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tgl_Bayar] datetime NULL,
    [Ref_Bayar] varchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Validasi] varchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [real_pktd] bit NULL,
    [link_bukti] varchar(max) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_SPJPot] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_SPJ] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [No_Bukti] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Rincian] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nilai] float(53) NULL,
    [Billing_Pajak] varchar(25) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_SPJRinci] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_SPJ] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Keg] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Rincian] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_SubRinci] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Sumberdana] nvarchar(3) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_SPP] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [JmlCair] float(53) NULL,
    [Nilai] float(53) NULL,
    [Sisa] float(53) NULL
);

CREATE TABLE [dbo].[Ta_SPJSisa] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_Bukti] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Tgl_Bukti] smalldatetime NULL,
    [No_SPJ] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tgl_SPJ] smalldatetime NULL,
    [No_SPP] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tgl_SPP] smalldatetime NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Keterangan] nvarchar(250) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nilai] float(53) NULL,
    [KdBayar] real NULL,
    [link_bukti] varchar(max) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_SPP] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_SPP] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Tgl_SPP] smalldatetime NULL,
    [Jn_SPP] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Keterangan] nvarchar(250) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jumlah] float(53) NULL,
    [Potongan] float(53) NULL,
    [Status] nvarchar(1) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nm_Penerima] nvarchar(40) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Rek_Bank] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nm_Bank] nvarchar(40) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Bank] varchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tgl_Bayar] datetime NULL,
    [Ref_Bayar] varchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Validasi] varchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [DN] varchar(5) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_SPPBukti] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_SPP] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Rincian] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_SubRinci] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Sumberdana] nvarchar(3) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [No_Bukti] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Tgl_Bukti] smalldatetime NULL,
    [Nm_Penerima] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Alamat] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Rek_Bank] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nm_Bank] nvarchar(40) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [NPWP] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Keterangan] varchar(255) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nilai] float(53) NULL,
    [Kd_Bank] varchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tgl_Bayar] datetime NULL,
    [Ref_Bayar] varchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Validasi] varchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [real_pktd] bit NULL,
    [tagging_pby] varchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [IdDNR] varchar(36) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [link_bukti] varchar(max) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_SPPPot] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_SPP] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [No_Bukti] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Rincian] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nilai] float(53) NULL,
    [Billing_Pajak] varchar(25) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_SPPRinci] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_SPP] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Rincian] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_SubRinci] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Sumberdana] nvarchar(3) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nilai] float(53) NULL,
    [No_DN] varchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_STS] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_Bukti] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Tgl_Bukti] smalldatetime NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Uraian] nvarchar(250) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [ID_Bank] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [NoRek_Bank] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nama_Bank] nvarchar(40) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jumlah] float(53) NULL,
    [Nm_Bendahara] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jbt_Bendahara] nvarchar(35) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_STSRinci] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [No_Bukti] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [No_TBP] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Uraian] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nilai] float(53) NULL
);

CREATE TABLE [dbo].[Ta_SubBidang] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Bid] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Sub] nvarchar(14) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_SubBidang] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_Swadaya] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_Bukti] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Tgl_Bukti] smalldatetime NULL,
    [Uraian] nvarchar(250) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Rincian] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jumlah] float(53) NULL,
    [Jenis] nvarchar(1) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_SwadayaRinci] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_Bukti] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Rincian] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [No_ID] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama_Barang] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Harga_Satuan] float(53) NULL,
    [Kuantitas] float(53) NULL,
    [Satuan] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nilai] float(53) NULL
);

CREATE TABLE [dbo].[Ta_Tagging] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [No_ID] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [ID_Tagging] nvarchar(3) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Uraian] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_TBP] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_Bukti] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Tgl_Bukti] smalldatetime NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Uraian] nvarchar(250) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nm_Penyetor] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Alamat_Penyetor] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [TTD_Penyetor] nvarchar(35) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [ID_Bank] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [NoRek_Bank] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Nama_Bank] nvarchar(40) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jumlah] float(53) NULL,
    [Nm_Bendahara] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Jbt_Bendahara] nvarchar(35) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Status] nvarchar(1) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [KdBayar] real NULL,
    [Ref_Bayar] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_TBPRinci] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_Bukti] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Rincian] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [RincianSD] nvarchar(16) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_SubRinci] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [SumberDana] nvarchar(3) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nilai] float(53) NULL,
    [link_bukti] varchar(max) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [tagging_pby] varchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_Triwulan] (
    [KURincianSD] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Sifat] nvarchar(6) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [SumberDana] nvarchar(3) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Rincian] nvarchar(14) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_SubRinci] nvarchar(2) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Anggaran] float(53) NULL DEFAULT (0),
    [AnggaranPAK] float(53) NULL DEFAULT (0),
    [Jan] float(53) NULL DEFAULT (0),
    [Peb] float(53) NULL DEFAULT (0),
    [Mar] float(53) NULL DEFAULT (0),
    [Apr] float(53) NULL DEFAULT (0),
    [Mei] float(53) NULL DEFAULT (0),
    [Jun] float(53) NULL DEFAULT (0),
    [Jul] float(53) NULL DEFAULT (0),
    [Agt] float(53) NULL DEFAULT (0),
    [Sep] float(53) NULL DEFAULT (0),
    [Okt] float(53) NULL DEFAULT (0),
    [Nop] float(53) NULL DEFAULT (0),
    [Des] float(53) NULL DEFAULT (0),
    [KunciData] float(53) NULL DEFAULT (1)
);

CREATE TABLE [dbo].[Ta_TriwulanArsip] (
    [KdPosting] nvarchar(1) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [KURincianSD] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Sifat] nvarchar(6) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [SumberDana] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Keg] nvarchar(18) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Rincian] nvarchar(14) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Anggaran] float(53) NULL,
    [AnggaranPAK] float(53) NULL,
    [Jan] float(53) NULL,
    [Peb] float(53) NULL,
    [Mar] float(53) NULL,
    [Apr] float(53) NULL,
    [Mei] float(53) NULL,
    [Jun] float(53) NULL,
    [Jul] float(53) NULL,
    [Agt] float(53) NULL,
    [Sep] float(53) NULL,
    [Okt] float(53) NULL,
    [Nop] float(53) NULL,
    [Des] float(53) NULL,
    [KunciData] float(53) NULL
);

CREATE TABLE [dbo].[Ta_UserDesa] (
    [UserID] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Kec] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL
);

CREATE TABLE [dbo].[Ta_UserGroup] (
    [GroupUser] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Keterangan] nvarchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_UserID] (
    [UserID] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Nama] nvarchar(25) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Password] nvarchar(15) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Level] nvarchar(15) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Keterangan] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [IDLevel] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [IDPassword] varchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [GroupUser] nvarchar(50) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_UserLog] (
    [TglLogin] smalldatetime NULL,
    [Komputer] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [UserID] nvarchar(15) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [AplVer] nvarchar(15) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [DbVer] nvarchar(15) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [data1] varchar(100) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_UserMenu] (
    [UserID] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [IDMenu] nvarchar(10) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Otoritas] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Validasi] varchar(10) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_XML] (
    [Tahun] varchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Kd_Desa] varchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [No_Dokumen] varchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NOT NULL,
    [Tgl_Dokumen] datetime NULL,
    [Keterangan] varchar(200) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [jenis] varchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

CREATE TABLE [dbo].[Ta_XMLRinci] (
    [Tahun] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Desa] nvarchar(8) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_Dokumen] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Masa_Pajak] float(53) NULL,
    [Tahun_Pajak] nvarchar(4) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [NPWP] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [ID_TKU_Penerima] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Fasilitas] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kode_Obyek_Pajak] nvarchar(12) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [DPP] float(53) NULL,
    [Tarif] decimal(5,3) NULL,
    [Kode_Dok] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_DokRef] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tgl_DokRef] datetime NULL,
    [ID_TKU_Pemotong] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Opsi_Pembayaran] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [No_SPP] nvarchar(30) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Tgl_Pemotongan] smalldatetime NULL,
    [Nama_Obyek_Pajak] nvarchar(200) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL,
    [Kd_Rincian] nvarchar(20) COLLATE [SQL_Latin1_General_CP1_CI_AS] NULL
);

-- 99 key constraints and 40 additional indexes; clustered structures first per table.

ALTER TABLE [dbo].[dtproperties] ADD CONSTRAINT [pk_dtproperties] PRIMARY KEY CLUSTERED ([id] ASC, [property] ASC);
ALTER TABLE [dbo].[Ref_Bank_Desa] ADD CONSTRAINT [PK_Ref_Bank_Desa] PRIMARY KEY CLUSTERED ([Tahun] ASC, [Kd_Desa] ASC, [Kd_Rincian] ASC, [ID_Bank] ASC);
ALTER TABLE [dbo].[Ref_Bel_Operasional] ADD CONSTRAINT [PK_Ref_Bel_Operasional] PRIMARY KEY CLUSTERED ([ID_Keg] ASC);
ALTER TABLE [dbo].[Ref_Bidang] ADD CONSTRAINT [PK_Ref_Bidang] PRIMARY KEY CLUSTERED ([Kd_Bid] ASC);
ALTER TABLE [dbo].[Ref_Bunga] ADD CONSTRAINT [PK_Ref_Bunga] PRIMARY KEY CLUSTERED ([Kd_Bunga] ASC, [Kd_Admin] ASC);
ALTER TABLE [dbo].[Ref_Desa] ADD CONSTRAINT [PK_Ref_Desa] PRIMARY KEY CLUSTERED ([Kd_Desa] ASC);
CREATE NONCLUSTERED INDEX [idx_RefDesa_KdDesa] ON [dbo].[Ref_Desa] ([Kd_Desa] ASC) INCLUDE ([Nama_Desa]);
ALTER TABLE [dbo].[Ref_Evaluasi1] ADD CONSTRAINT [PK_Ref_Evaluasi1] PRIMARY KEY CLUSTERED ([Kd_Aspek] ASC);
ALTER TABLE [dbo].[Ref_Evaluasi2] ADD CONSTRAINT [PK_Ref_Evaluasi2] PRIMARY KEY CLUSTERED ([Kd_Komponen] ASC);
ALTER TABLE [dbo].[Ref_Kecamatan] ADD CONSTRAINT [PK_Ref_Kecamatan] PRIMARY KEY CLUSTERED ([Kd_Kec] ASC);
ALTER TABLE [dbo].[Ref_Kegiatan] ADD CONSTRAINT [PK_Ref_Kegiatan] PRIMARY KEY CLUSTERED ([ID_Keg] ASC);
CREATE UNIQUE NONCLUSTERED INDEX [ref_kegiatan_id_keg_uniq] ON [dbo].[Ref_Kegiatan] ([ID_Keg] ASC);
ALTER TABLE [dbo].[Ref_KegiatanDN] ADD CONSTRAINT [PK__Ref_Kegi__2DF99494190BB0C3] PRIMARY KEY CLUSTERED ([ID_Keg] ASC);
ALTER TABLE [dbo].[Ref_Korolari] ADD CONSTRAINT [PK_Ref_Korolari] PRIMARY KEY CLUSTERED ([Kd_Rincian] ASC);
ALTER TABLE [dbo].[Ref_NeracaClose] ADD CONSTRAINT [PK_Ref_NeracaClose] PRIMARY KEY CLUSTERED ([Kd_Rincian] ASC, [Kelompok] ASC);
ALTER TABLE [dbo].[Ref_Output] ADD CONSTRAINT [PK_Ref_Output] PRIMARY KEY CLUSTERED ([Kode] ASC);
ALTER TABLE [dbo].[Ref_Perangkat] ADD CONSTRAINT [PK_Ref_Perangkat] PRIMARY KEY CLUSTERED ([Kode] ASC);
ALTER TABLE [dbo].[Ref_PerangkatDesa] ADD CONSTRAINT [PK_Ref_PerangkatDesa] PRIMARY KEY CLUSTERED ([Tahun] ASC, [Kd_Desa] ASC, [NIK] ASC);
ALTER TABLE [dbo].[Ref_PerangkatDesa] ADD CONSTRAINT [UQ_Ref_PerangkatDesa] UNIQUE NONCLUSTERED ([Tahun] ASC, [Kd_Desa] ASC, [NIK] ASC);
ALTER TABLE [dbo].[Ref_Peraturan] ADD CONSTRAINT [PK_Ref_Peraturan] PRIMARY KEY CLUSTERED ([Kd_Jenis] ASC, [Klausul] ASC, [No_Urut] ASC);
ALTER TABLE [dbo].[Ref_Potongan] ADD CONSTRAINT [PK_Ref_Potongan] PRIMARY KEY CLUSTERED ([Kd_Rincian] ASC, [Kd_Potongan] ASC);
ALTER TABLE [dbo].[Ref_Rek1] ADD CONSTRAINT [PK_Ref_Rek1] PRIMARY KEY CLUSTERED ([Akun] ASC);
ALTER TABLE [dbo].[Ref_Rek2] ADD CONSTRAINT [PK_Ref_Rek2] PRIMARY KEY CLUSTERED ([Kelompok] ASC);
ALTER TABLE [dbo].[Ref_Rek3] ADD CONSTRAINT [PK_Ref_Rek3] PRIMARY KEY CLUSTERED ([Jenis] ASC);
ALTER TABLE [dbo].[Ref_Rek4] ADD CONSTRAINT [PK_Ref_Rek4] PRIMARY KEY CLUSTERED ([Obyek] ASC);
CREATE NONCLUSTERED INDEX [idx_Rek4_Obyek] ON [dbo].[Ref_Rek4] ([Obyek] ASC) INCLUDE ([Nama_Obyek]);
ALTER TABLE [dbo].[Ref_SBU] ADD CONSTRAINT [PK_Ref_SBU] PRIMARY KEY CLUSTERED ([Kd_Rincian] ASC, [Kode_SBU] ASC);
ALTER TABLE [dbo].[Ref_Setting] ADD CONSTRAINT [PK_Ref_Setting] PRIMARY KEY CLUSTERED ([ID] ASC);
ALTER TABLE [dbo].[Ref_StatusSPP] ADD CONSTRAINT [PK_Ref_StatusSPP] PRIMARY KEY CLUSTERED ([ID_Status] ASC);
ALTER TABLE [dbo].[Ref_SubBidang] ADD CONSTRAINT [PK_Ref_SubBidang] PRIMARY KEY CLUSTERED ([Kd_Sub] ASC);
ALTER TABLE [dbo].[Ref_Sumber] ADD CONSTRAINT [PK_Ref_Sumber] PRIMARY KEY CLUSTERED ([Kode] ASC);
ALTER TABLE [dbo].[Ref_Tagging] ADD CONSTRAINT [PK_Ref_Tagging] PRIMARY KEY CLUSTERED ([ID_Tagging] ASC);
ALTER TABLE [dbo].[Ref_TaggingKegiatan] ADD CONSTRAINT [PK__Ref_Tagg__5453F4FB07E124C1] PRIMARY KEY CLUSTERED ([Id_Keg] ASC, [Id_Tagging] ASC);
ALTER TABLE [dbo].[Ref_Version] ADD CONSTRAINT [PK_Ref_Version] PRIMARY KEY CLUSTERED ([Versi] ASC);
ALTER TABLE [dbo].[Rek_Asset1] ADD CONSTRAINT [PK_Rek_Asset1] PRIMARY KEY CLUSTERED ([KdRek1] ASC);
ALTER TABLE [dbo].[Rek_Asset2] ADD CONSTRAINT [PK_Rek_Asset2] PRIMARY KEY CLUSTERED ([KdRek2] ASC);
ALTER TABLE [dbo].[Rek_Asset3] ADD CONSTRAINT [PK_Rek_Asset3] PRIMARY KEY CLUSTERED ([KdRek3] ASC);
ALTER TABLE [dbo].[Rek_Asset4] ADD CONSTRAINT [PK_Rek_Asset4] PRIMARY KEY CLUSTERED ([KdRek4] ASC);
ALTER TABLE [dbo].[Rek_Asset5] ADD CONSTRAINT [PK_Rek_Asset5] PRIMARY KEY CLUSTERED ([KdRek5] ASC);
ALTER TABLE [dbo].[Ta_Anggaran] ADD CONSTRAINT [PK_Ta_Anggaran] PRIMARY KEY CLUSTERED ([KdPosting] ASC, [Tahun] ASC, [KURincianSD] ASC);
ALTER TABLE [dbo].[Ta_AnggaranLog] ADD CONSTRAINT [PK_Ta_AnggaranLog] PRIMARY KEY CLUSTERED ([KdPosting] ASC, [Tahun] ASC, [Kd_Desa] ASC);
ALTER TABLE [dbo].[Ta_AnggaranRinci] ADD CONSTRAINT [PK_Ta_AnggaranRinci] PRIMARY KEY CLUSTERED ([KdPosting] ASC, [Tahun] ASC, [Kd_Desa] ASC, [Kd_Keg] ASC, [Kd_Rincian] ASC, [Kd_SubRinci] ASC, [No_Urut] ASC);
ALTER TABLE [dbo].[Ta_Aset_Desa] ADD CONSTRAINT [PK_Ta_Aset_Desa] PRIMARY KEY CLUSTERED ([Tahun] ASC, [Kd_Desa] ASC, [Kd_Rincian] ASC, [Kd_Aset] ASC, [No_ID] ASC);
ALTER TABLE [dbo].[Ta_Bidang] ADD CONSTRAINT [PK_Ta_Bidang] PRIMARY KEY CLUSTERED ([Tahun] ASC, [Kd_Bid] ASC);
CREATE UNIQUE NONCLUSTERED INDEX [ta_bidang_kd_bid_uniq] ON [dbo].[Ta_Bidang] ([Kd_Bid] ASC);
CREATE NONCLUSTERED INDEX [idx_Bidang_Bid_Tahun] ON [dbo].[Ta_Bidang] ([Kd_Bid] ASC, [Tahun] ASC) INCLUDE ([Nama_Bidang]);
ALTER TABLE [dbo].[Ta_DaftarNominatif] ADD CONSTRAINT [PK_Ta_DaftarNominatif] PRIMARY KEY CLUSTERED ([Id] ASC);
ALTER TABLE [dbo].[Ta_DaftarNominatif] ADD CONSTRAINT [UQ_Ta_DaftarNominatif] UNIQUE NONCLUSTERED ([Tahun] ASC, [Kd_Pemda] ASC, [Kd_Desa] ASC, [Kd_Keg] ASC, [Kd_SubRinci] ASC, [Kd_Rincian] ASC, [No_DN] ASC);
ALTER TABLE [dbo].[Ta_DaftarNominatifRinci] ADD CONSTRAINT [PK_Ta_DaftarNominatifRinci] PRIMARY KEY CLUSTERED ([Id] ASC);
ALTER TABLE [dbo].[Ta_Desa] ADD CONSTRAINT [PK_Ta_Desa] PRIMARY KEY CLUSTERED ([Tahun] ASC, [Kd_Desa] ASC);
CREATE NONCLUSTERED INDEX [Ta_Desa_Kd_Desa_idx] ON [dbo].[Ta_Desa] ([Kd_Desa] ASC);
CREATE NONCLUSTERED INDEX [idx_TaDesa_Desa_Tahun] ON [dbo].[Ta_Desa] ([Kd_Desa] ASC, [Tahun] ASC) INCLUDE ([Nm_Bendahara], [Nm_Sekdes], [Nm_Kades], [Jbt_Bendahara], [Jbt_Sekdes], [Jbt_Kades], [Ibukota]);
CREATE UNIQUE NONCLUSTERED INDEX [ta_jurnalbukti_no_bukti_uniq] ON [dbo].[Ta_JurnalBukti] ([Tahun] ASC, [No_Bukti] ASC);
CREATE UNIQUE NONCLUSTERED INDEX [ta_jurnalumum_no_bukti_uniq] ON [dbo].[Ta_JurnalUmum] ([Tahun] ASC, [NoBukti] ASC);
ALTER TABLE [dbo].[Ta_Kegiatan] ADD CONSTRAINT [PK_Ta_Kegiatan] PRIMARY KEY CLUSTERED ([Tahun] ASC, [Kd_Keg] ASC);
CREATE NONCLUSTERED INDEX [ixtahuntakegiatan] ON [dbo].[Ta_Kegiatan] ([Tahun] ASC);
CREATE NONCLUSTERED INDEX [ixkddesatakegiatan] ON [dbo].[Ta_Kegiatan] ([Kd_Desa] ASC);
CREATE NONCLUSTERED INDEX [ixkdkegtakegiatan] ON [dbo].[Ta_Kegiatan] ([Kd_Keg] ASC);
CREATE UNIQUE NONCLUSTERED INDEX [ta_kegiatan_kd_keg_uniq] ON [dbo].[Ta_Kegiatan] ([Kd_Keg] ASC);
CREATE NONCLUSTERED INDEX [idx_Kegiatan_Final] ON [dbo].[Ta_Kegiatan] ([Kd_Keg] ASC, [Tahun] ASC) INCLUDE ([Kd_Sub], [Nama_Kegiatan], [Nm_PPTKD], [Jbt_PPTKD]);
ALTER TABLE [dbo].[Ta_KegiatanOutput] ADD CONSTRAINT [PK_Ta_KegiatanOutput] PRIMARY KEY CLUSTERED ([Tahun] ASC, [Kd_Desa] ASC, [Kd_Keg] ASC, [Kd_Sumber] ASC, [No_ID] ASC);
CREATE NONCLUSTERED INDEX [ixtahuntakegiatanoutput] ON [dbo].[Ta_KegiatanOutput] ([Tahun] ASC);
CREATE NONCLUSTERED INDEX [ixkddesatakegiatanoutput] ON [dbo].[Ta_KegiatanOutput] ([Kd_Desa] ASC);
CREATE NONCLUSTERED INDEX [ixkdkegkegiatanoutput] ON [dbo].[Ta_KegiatanOutput] ([Kd_Keg] ASC);
CREATE NONCLUSTERED INDEX [idx_KegiatanOutput_Join] ON [dbo].[Ta_KegiatanOutput] ([Kd_Keg] ASC, [Tahun] ASC, [Kd_Desa] ASC, [No_ID] ASC) INCLUDE ([Nama_Paket]);
ALTER TABLE [dbo].[Ta_KegiatanRealOutput] ADD CONSTRAINT [PK_Ta_KegiatanRealOutput] PRIMARY KEY CLUSTERED ([Tahun] ASC, [Kd_Desa] ASC, [Kd_Keg] ASC, [Kd_Sumber] ASC, [No_ID] ASC, [Kd_Tahap] ASC);
ALTER TABLE [dbo].[Ta_Lanj_Kegiatan] ADD CONSTRAINT [PK_Ta_Lanj_Kegiatan] PRIMARY KEY CLUSTERED ([Tahun] ASC, [Kd_Keg] ASC, [Kd_SubRinci] ASC);
ALTER TABLE [dbo].[Ta_Lanj_RAB] ADD CONSTRAINT [PK_Ta_Lanj_RAB] PRIMARY KEY CLUSTERED ([Tahun] ASC, [Kd_Desa] ASC, [Kd_Keg] ASC, [Kd_Rincian] ASC, [Kd_SubRinci] ASC);
ALTER TABLE [dbo].[Ta_Lanj_RABRinci] ADD CONSTRAINT [PK_Ta_Lanj_RABRinci] PRIMARY KEY CLUSTERED ([Tahun] ASC, [Kd_Desa] ASC, [Kd_Keg] ASC, [Kd_Rincian] ASC, [Kd_SubRinci] ASC, [No_Urut] ASC);
ALTER TABLE [dbo].[Ta_Mutasi] ADD CONSTRAINT [PK_Ta_Mutasi] PRIMARY KEY CLUSTERED ([No_Bukti] ASC);
ALTER TABLE [dbo].[Ta_Pajak] ADD CONSTRAINT [PK_Ta_Pajak] PRIMARY KEY CLUSTERED ([No_SSP] ASC);
ALTER TABLE [dbo].[Ta_PajakRinci] ADD CONSTRAINT [PK_Ta_PajakRinci] PRIMARY KEY CLUSTERED ([No_SSP] ASC, [No_Bukti] ASC, [Kd_Rincian] ASC);
ALTER TABLE [dbo].[Ta_Pelaksana] ADD CONSTRAINT [PK_Ta_Pelaksana] PRIMARY KEY CLUSTERED ([Tahun] ASC, [Kd_Desa] ASC, [NoID] ASC);
ALTER TABLE [dbo].[Ta_Pemda] ADD CONSTRAINT [PK_Ta_Pemda] PRIMARY KEY CLUSTERED ([Tahun] ASC);
CREATE NONCLUSTERED INDEX [ixtahuntapemda] ON [dbo].[Ta_Pemda] ([Tahun] ASC);
ALTER TABLE [dbo].[Ta_Pencairan] ADD CONSTRAINT [PK_Ta_Pencairan] PRIMARY KEY CLUSTERED ([No_Cek] ASC, [No_SPP] ASC);
CREATE NONCLUSTERED INDEX [ixnospptapencairan] ON [dbo].[Ta_Pencairan] ([No_SPP] ASC);
CREATE NONCLUSTERED INDEX [idx_Pencairan_Join] ON [dbo].[Ta_Pencairan] ([No_SPP] ASC, [Tgl_Cek] ASC);
ALTER TABLE [dbo].[Ta_PenutupanKas] ADD CONSTRAINT [PK__Ta_Penut__3214EC07125EB334] PRIMARY KEY CLUSTERED ([Id] ASC);
ALTER TABLE [dbo].[Ta_PenutupanKas] ADD CONSTRAINT [UQ_Ta_PenutupanKas] UNIQUE NONCLUSTERED ([Tahun] ASC, [Kd_Pemda] ASC, [Kd_Desa] ASC, [Bulan] ASC);
ALTER TABLE [dbo].[Ta_Pesan] ADD CONSTRAINT [PK_Ta_Pesan] PRIMARY KEY CLUSTERED ([Id] ASC);
ALTER TABLE [dbo].[Ta_Pesan_Desa] ADD CONSTRAINT [PK_Ta_Pesan_Desa] PRIMARY KEY CLUSTERED ([Id] ASC);
ALTER TABLE [dbo].[Ta_RAB] ADD CONSTRAINT [PK_Ta_RAB] PRIMARY KEY CLUSTERED ([Tahun] ASC, [Kd_Desa] ASC, [Kd_Keg] ASC, [Kd_Rincian] ASC, [Kd_SubRinci] ASC);
CREATE NONCLUSTERED INDEX [ixkddesatarab] ON [dbo].[Ta_RAB] ([Kd_Desa] ASC);
CREATE NONCLUSTERED INDEX [ixkdkegtarab] ON [dbo].[Ta_RAB] ([Kd_Keg] ASC);
ALTER TABLE [dbo].[Ta_RABRinci] ADD CONSTRAINT [PK_Ta_RABRinci] PRIMARY KEY CLUSTERED ([Tahun] ASC, [Kd_Desa] ASC, [Kd_Keg] ASC, [Kd_Rincian] ASC, [Kd_SubRinci] ASC, [No_Urut] ASC);
CREATE NONCLUSTERED INDEX [ixkddesatarabrinci] ON [dbo].[Ta_RABRinci] ([Kd_Desa] ASC);
CREATE NONCLUSTERED INDEX [ixkdkegtarabrinci] ON [dbo].[Ta_RABRinci] ([Kd_Keg] ASC);
ALTER TABLE [dbo].[Ta_RABSub] ADD CONSTRAINT [PK_Ta_RABSub] PRIMARY KEY CLUSTERED ([Tahun] ASC, [Kd_Desa] ASC, [Kd_Keg] ASC, [Kd_Rincian] ASC, [Kd_SubRinci] ASC);
ALTER TABLE [dbo].[Ta_RPJM_Bidang] ADD CONSTRAINT [PK_Ta_RPJM_Bidang] PRIMARY KEY CLUSTERED ([Kd_Bid] ASC);
ALTER TABLE [dbo].[Ta_RPJM_Kegiatan] ADD CONSTRAINT [PK_Ta_RPJM_Kegiatan] PRIMARY KEY CLUSTERED ([Kd_Keg] ASC);
ALTER TABLE [dbo].[Ta_RPJM_Misi] ADD CONSTRAINT [PK_Ta_RPJM_Misi] PRIMARY KEY CLUSTERED ([ID_Misi] ASC);
ALTER TABLE [dbo].[Ta_RPJM_Pagu_Tahunan] ADD CONSTRAINT [PK_Ta_RPJM_Pagu_Tahunan] PRIMARY KEY CLUSTERED ([Kd_Keg] ASC, [Kd_Tahun] ASC, [Kd_Sumber] ASC, [No_ID] ASC);
ALTER TABLE [dbo].[Ta_RPJM_Sasaran] ADD CONSTRAINT [PK_Ta_RPJM_Sasaran] PRIMARY KEY CLUSTERED ([ID_Sasaran] ASC);
ALTER TABLE [dbo].[Ta_RPJM_SubBidang] ADD CONSTRAINT [PK_Ta_RPJM_SubBidang] PRIMARY KEY CLUSTERED ([Kd_Sub] ASC);
ALTER TABLE [dbo].[Ta_RPJM_Tujuan] ADD CONSTRAINT [PK_Ta_RPJM_Tujuan] PRIMARY KEY CLUSTERED ([ID_Tujuan] ASC);
ALTER TABLE [dbo].[Ta_RPJM_Visi] ADD CONSTRAINT [PK_Ta_RPJM_Visi] PRIMARY KEY CLUSTERED ([ID_Visi] ASC);
ALTER TABLE [dbo].[Ta_SaldoAkhir] ADD CONSTRAINT [PK_Ta_SaldoAkhir] PRIMARY KEY CLUSTERED ([Tahun] ASC, [Kd_Desa] ASC, [Kd_Rincian] ASC);
ALTER TABLE [dbo].[Ta_SaldoAwal] ADD CONSTRAINT [PK_Ta_SaldoAwal] PRIMARY KEY CLUSTERED ([Tahun] ASC, [Kd_Desa] ASC, [Kd_Rincian] ASC);
ALTER TABLE [dbo].[Ta_SPB] ADD CONSTRAINT [PK_Ta_SPB] PRIMARY KEY CLUSTERED ([No_Bukti] ASC);
ALTER TABLE [dbo].[Ta_SPBRinci] ADD CONSTRAINT [PK_Ta_SPBRinci] PRIMARY KEY CLUSTERED ([No_Bukti] ASC, [Kd_Keg] ASC, [Kd_Rincian] ASC, [No_ID] ASC);
ALTER TABLE [dbo].[Ta_SPJ] ADD CONSTRAINT [PK_Ta_SPJ] PRIMARY KEY CLUSTERED ([No_SPJ] ASC);
CREATE NONCLUSTERED INDEX [ixnospjtaspj] ON [dbo].[Ta_SPJ] ([No_SPJ] ASC);
ALTER TABLE [dbo].[Ta_SPJBukti] ADD CONSTRAINT [PK_Ta_SPJBukti] PRIMARY KEY CLUSTERED ([No_Bukti] ASC);
CREATE NONCLUSTERED INDEX [ixnospjtaspjbukti] ON [dbo].[Ta_SPJBukti] ([No_SPJ] ASC);
CREATE NONCLUSTERED INDEX [ixkddesarefdesa] ON [dbo].[Ta_SPJBukti] ([Kd_Desa] ASC);
CREATE NONCLUSTERED INDEX [ixnospjtaspjpot] ON [dbo].[Ta_SPJPot] ([No_SPJ] ASC);
ALTER TABLE [dbo].[Ta_SPJRinci] ADD CONSTRAINT [PK_Ta_SPJRinci] PRIMARY KEY CLUSTERED ([No_SPJ] ASC, [Kd_Keg] ASC, [Kd_Rincian] ASC, [Kd_SubRinci] ASC, [Sumberdana] ASC);
CREATE NONCLUSTERED INDEX [ixnospjtaspjrinci] ON [dbo].[Ta_SPJRinci] ([No_SPJ] ASC);
ALTER TABLE [dbo].[Ta_SPJSisa] ADD CONSTRAINT [PK_Ta_SPJSisa] PRIMARY KEY CLUSTERED ([No_Bukti] ASC);
CREATE NONCLUSTERED INDEX [ixnospjtaspjsisa] ON [dbo].[Ta_SPJSisa] ([No_SPJ] ASC);
ALTER TABLE [dbo].[Ta_SPP] ADD CONSTRAINT [PK_Ta_Spp] PRIMARY KEY CLUSTERED ([No_SPP] ASC);
CREATE NONCLUSTERED INDEX [ixnospptaspp] ON [dbo].[Ta_SPP] ([No_SPP] ASC);
CREATE NONCLUSTERED INDEX [ixjenisspptaspp] ON [dbo].[Ta_SPP] ([Jn_SPP] ASC);
CREATE UNIQUE NONCLUSTERED INDEX [ta_spp_no_spp_uniq] ON [dbo].[Ta_SPP] ([No_SPP] ASC);
CREATE NONCLUSTERED INDEX [idx_SPP_Join] ON [dbo].[Ta_SPP] ([Tahun] ASC, [Kd_Desa] ASC, [No_SPP] ASC, [Jn_SPP] ASC) INCLUDE ([Tgl_SPP]);
ALTER TABLE [dbo].[Ta_SPPBukti] ADD CONSTRAINT [PK_Ta_SppBukti] PRIMARY KEY CLUSTERED ([No_Bukti] ASC);
CREATE NONCLUSTERED INDEX [ixnospptasppbukti] ON [dbo].[Ta_SPPBukti] ([No_SPP] ASC);
ALTER TABLE [dbo].[Ta_SPPPot] ADD CONSTRAINT [PK_Ta_SppPot] PRIMARY KEY CLUSTERED ([No_SPP] ASC, [Kd_Keg] ASC, [No_Bukti] ASC, [Kd_Rincian] ASC);
CREATE NONCLUSTERED INDEX [ixnospptaspppot] ON [dbo].[Ta_SPPPot] ([No_SPP] ASC);
ALTER TABLE [dbo].[Ta_SPPRinci] ADD CONSTRAINT [PK_Ta_SPPRinci] PRIMARY KEY CLUSTERED ([No_SPP] ASC, [Kd_Keg] ASC, [Kd_Rincian] ASC, [Kd_SubRinci] ASC, [Sumberdana] ASC);
CREATE NONCLUSTERED INDEX [ixnospptaspprinci] ON [dbo].[Ta_SPPRinci] ([No_SPP] ASC);
CREATE NONCLUSTERED INDEX [idx_SPPRinci_Join] ON [dbo].[Ta_SPPRinci] ([No_SPP] ASC, [Tahun] ASC, [Kd_Keg] ASC, [Kd_Desa] ASC) INCLUDE ([Nilai], [Sumberdana], [Kd_SubRinci]);
ALTER TABLE [dbo].[Ta_STS] ADD CONSTRAINT [PK_Ta_STS] PRIMARY KEY CLUSTERED ([No_Bukti] ASC);
ALTER TABLE [dbo].[Ta_STSRinci] ADD CONSTRAINT [PK_Ta_STSRinci] PRIMARY KEY CLUSTERED ([No_Bukti] ASC, [No_TBP] ASC);
ALTER TABLE [dbo].[Ta_SubBidang] ADD CONSTRAINT [PK_Ta_SubBidang] PRIMARY KEY CLUSTERED ([Tahun] ASC, [Kd_Sub] ASC);
CREATE NONCLUSTERED INDEX [idx_SubBidang_Sub_Tahun] ON [dbo].[Ta_SubBidang] ([Kd_Sub] ASC, [Tahun] ASC) INCLUDE ([Nama_SubBidang], [Kd_Bid]);
ALTER TABLE [dbo].[Ta_Swadaya] ADD CONSTRAINT [PK_Ta_Swadaya] PRIMARY KEY CLUSTERED ([No_Bukti] ASC);
ALTER TABLE [dbo].[Ta_SwadayaRinci] ADD CONSTRAINT [PK_Ta_SwadayaRinci] PRIMARY KEY CLUSTERED ([No_Bukti] ASC, [Kd_Rincian] ASC, [No_ID] ASC);
ALTER TABLE [dbo].[Ta_Tagging] ADD CONSTRAINT [PK_Ta_Tagging] PRIMARY KEY CLUSTERED ([Tahun] ASC, [Kd_Desa] ASC, [Kd_Keg] ASC, [No_ID] ASC, [ID_Tagging] ASC);
ALTER TABLE [dbo].[Ta_TBP] ADD CONSTRAINT [PK_Ta_TBP] PRIMARY KEY CLUSTERED ([No_Bukti] ASC);
ALTER TABLE [dbo].[Ta_TBPRinci] ADD CONSTRAINT [PK_Ta_TBPRinci] PRIMARY KEY CLUSTERED ([No_Bukti] ASC, [Kd_Desa] ASC, [Kd_Keg] ASC, [Kd_Rincian] ASC, [RincianSD] ASC, [Kd_SubRinci] ASC);
ALTER TABLE [dbo].[Ta_Triwulan] ADD CONSTRAINT [PK_Ta_Triwulan] PRIMARY KEY CLUSTERED ([KURincianSD] ASC, [Tahun] ASC);
ALTER TABLE [dbo].[Ta_TriwulanArsip] ADD CONSTRAINT [PK_Ta_TriwulanArsip] PRIMARY KEY CLUSTERED ([KdPosting] ASC, [KURincianSD] ASC, [Tahun] ASC);
ALTER TABLE [dbo].[Ta_UserDesa] ADD CONSTRAINT [PK_Ta_UserDesa] PRIMARY KEY CLUSTERED ([UserID] ASC, [Kd_Kec] ASC, [Kd_Desa] ASC);
ALTER TABLE [dbo].[Ta_UserGroup] ADD CONSTRAINT [PK_Ta_UserGroup] PRIMARY KEY CLUSTERED ([GroupUser] ASC);
ALTER TABLE [dbo].[Ta_UserID] ADD CONSTRAINT [PK_Ta_UserID] PRIMARY KEY CLUSTERED ([UserID] ASC);
ALTER TABLE [dbo].[Ta_UserMenu] ADD CONSTRAINT [PK_Ta_UserMenu] PRIMARY KEY CLUSTERED ([UserID] ASC, [IDMenu] ASC);
ALTER TABLE [dbo].[Ta_XML] ADD CONSTRAINT [PK_Ta_XML] PRIMARY KEY CLUSTERED ([Tahun] ASC, [Kd_Desa] ASC, [No_Dokumen] ASC);

-- 59 foreign keys, exact paired column order from sys.foreign_key_columns.
ALTER TABLE [dbo].[Ref_Bank_Desa] WITH CHECK ADD CONSTRAINT [FK_Ref_Bank_Desa_Ref_Desa] FOREIGN KEY ([Kd_Desa]) REFERENCES [dbo].[Ref_Desa] ([Kd_Desa]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ref_Bank_Desa] WITH CHECK ADD CONSTRAINT [FK_Ref_Bank_Desa_Ta_Pemda] FOREIGN KEY ([Tahun]) REFERENCES [dbo].[Ta_Pemda] ([Tahun]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ref_Desa] WITH CHECK ADD CONSTRAINT [FK_Ref_Desa_Ref_Kecamatan] FOREIGN KEY ([Kd_Kec]) REFERENCES [dbo].[Ref_Kecamatan] ([Kd_Kec]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ref_Kegiatan] WITH CHECK ADD CONSTRAINT [FK_Ref_Kegiatan_Ref_SubBidang] FOREIGN KEY ([Kd_Sub]) REFERENCES [dbo].[Ref_SubBidang] ([Kd_Sub]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ref_SubBidang] WITH CHECK ADD CONSTRAINT [FK_Ref_SubBidang_Ref_Bidang] FOREIGN KEY ([Kd_Bid]) REFERENCES [dbo].[Ref_Bidang] ([Kd_Bid]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_Anggaran] WITH CHECK ADD CONSTRAINT [FK_Ta_Anggaran_Ref_Rek4] FOREIGN KEY ([Kd_Rincian]) REFERENCES [dbo].[Ref_Rek4] ([Obyek]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_Anggaran] WITH CHECK ADD CONSTRAINT [FK_Ta_Anggaran_Ta_AnggaranLog] FOREIGN KEY ([KdPosting], [Tahun], [Kd_Desa]) REFERENCES [dbo].[Ta_AnggaranLog] ([KdPosting], [Tahun], [Kd_Desa]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_AnggaranRinci] WITH CHECK ADD CONSTRAINT [FK_Ta_AnggaranRinci_Ta_AnggaranLog] FOREIGN KEY ([KdPosting], [Tahun], [Kd_Desa]) REFERENCES [dbo].[Ta_AnggaranLog] ([KdPosting], [Tahun], [Kd_Desa]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_Bidang] WITH CHECK ADD CONSTRAINT [FK_Ta_Bidang_Ref_Desa] FOREIGN KEY ([Kd_Desa]) REFERENCES [dbo].[Ref_Desa] ([Kd_Desa]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_Desa] WITH CHECK ADD CONSTRAINT [FK_Ta_Desa_Ref_Desa] FOREIGN KEY ([Kd_Desa]) REFERENCES [dbo].[Ref_Desa] ([Kd_Desa]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_JurnalBukti] WITH CHECK ADD CONSTRAINT [FK_Ta_JurnalBukti_Ref_Desa] FOREIGN KEY ([Kd_Desa]) REFERENCES [dbo].[Ref_Desa] ([Kd_Desa]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_JurnalBuktiRinci] WITH CHECK ADD CONSTRAINT [FK_Ta_JurnalBuktiRinci_Ta_JurnalBukti] FOREIGN KEY ([Tahun], [No_Bukti]) REFERENCES [dbo].[Ta_JurnalBukti] ([Tahun], [No_Bukti]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_JurnalUmum] WITH CHECK ADD CONSTRAINT [FK_Ta_JurnalUmum_Ref_Desa] FOREIGN KEY ([Kd_Desa]) REFERENCES [dbo].[Ref_Desa] ([Kd_Desa]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_JurnalUmum] WITH CHECK ADD CONSTRAINT [FK_Ta_JurnalUmum_Ta_Pemda] FOREIGN KEY ([Tahun]) REFERENCES [dbo].[Ta_Pemda] ([Tahun]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_JurnalUmumRinci] WITH CHECK ADD CONSTRAINT [FK_Ta_JurnalUmumRinci_Ta_JurnalUmum] FOREIGN KEY ([Tahun], [NoBukti]) REFERENCES [dbo].[Ta_JurnalUmum] ([Tahun], [NoBukti]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_Kegiatan] WITH CHECK ADD CONSTRAINT [FK_Ta_Kegiatan_Ref_Desa] FOREIGN KEY ([Kd_Desa]) REFERENCES [dbo].[Ref_Desa] ([Kd_Desa]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_Kegiatan] WITH CHECK ADD CONSTRAINT [FK_Ta_Kegiatan_Ref_Kegiatan] FOREIGN KEY ([ID_Keg]) REFERENCES [dbo].[Ref_Kegiatan] ([ID_Keg]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_Kegiatan] WITH CHECK ADD CONSTRAINT [FK_Ta_Kegiatan_Ta_RPJM_Kegiatan] FOREIGN KEY ([Kd_Keg]) REFERENCES [dbo].[Ta_RPJM_Kegiatan] ([Kd_Keg]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_KegiatanOutput] WITH CHECK ADD CONSTRAINT [FK_Ta_KegiatanOutput_Ref_Desa] FOREIGN KEY ([Kd_Desa]) REFERENCES [dbo].[Ref_Desa] ([Kd_Desa]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_KegiatanOutput] WITH CHECK ADD CONSTRAINT [FK_Ta_KegiatanOutput_Ta_Pemda] FOREIGN KEY ([Tahun]) REFERENCES [dbo].[Ta_Pemda] ([Tahun]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_Mutasi] WITH CHECK ADD CONSTRAINT [FK_Ta_Mutasi_Ta_Pemda] FOREIGN KEY ([Tahun]) REFERENCES [dbo].[Ta_Pemda] ([Tahun]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_PajakRinci] WITH CHECK ADD CONSTRAINT [FK_Ta_PajakRinci_Ref_Desa] FOREIGN KEY ([Kd_Desa]) REFERENCES [dbo].[Ref_Desa] ([Kd_Desa]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_PajakRinci] WITH CHECK ADD CONSTRAINT [FK_Ta_PajakRinci_Ta_Pajak] FOREIGN KEY ([No_SSP]) REFERENCES [dbo].[Ta_Pajak] ([No_SSP]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_Pelaksana] WITH CHECK ADD CONSTRAINT [FK_Ta_Pelaksana_Ref_Desa] FOREIGN KEY ([Kd_Desa]) REFERENCES [dbo].[Ref_Desa] ([Kd_Desa]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_Pencairan] WITH CHECK ADD CONSTRAINT [FK_Ta_Pencairan_Ta_SPP] FOREIGN KEY ([No_SPP]) REFERENCES [dbo].[Ta_SPP] ([No_SPP]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_RAB] WITH CHECK ADD CONSTRAINT [FK_Ta_Rab_Ref_Desa] FOREIGN KEY ([Kd_Desa]) REFERENCES [dbo].[Ref_Desa] ([Kd_Desa]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_RAB] WITH CHECK ADD CONSTRAINT [FK_Ta_Rab_Ref_Rek4] FOREIGN KEY ([Kd_Rincian]) REFERENCES [dbo].[Ref_Rek4] ([Obyek]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_RABRinci] WITH CHECK ADD CONSTRAINT [FK_Ta_RABRinci_Ta_RAB] FOREIGN KEY ([Tahun], [Kd_Desa], [Kd_Keg], [Kd_Rincian], [Kd_SubRinci]) REFERENCES [dbo].[Ta_RAB] ([Tahun], [Kd_Desa], [Kd_Keg], [Kd_Rincian], [Kd_SubRinci]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SaldoAwal] WITH CHECK ADD CONSTRAINT [FK_Ta_SaldoAwal_Ref_Desa] FOREIGN KEY ([Kd_Desa]) REFERENCES [dbo].[Ref_Desa] ([Kd_Desa]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SPJ] WITH CHECK ADD CONSTRAINT [FK_Ta_Spj_Ref_Desa] FOREIGN KEY ([Kd_Desa]) REFERENCES [dbo].[Ref_Desa] ([Kd_Desa]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SPJ] WITH CHECK ADD CONSTRAINT [FK_Ta_SpJ_Ta_Pemda] FOREIGN KEY ([Tahun]) REFERENCES [dbo].[Ta_Pemda] ([Tahun]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SPJBukti] WITH CHECK ADD CONSTRAINT [FK_Ta_SpJBukti_Ta_Pemda] FOREIGN KEY ([Tahun]) REFERENCES [dbo].[Ta_Pemda] ([Tahun]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SPJBukti] WITH CHECK ADD CONSTRAINT [FK_Ta_SPJBukti_Ta_SPJRinci] FOREIGN KEY ([No_SPJ], [Kd_Keg], [Kd_Rincian], [Kd_SubRinci], [Sumberdana]) REFERENCES [dbo].[Ta_SPJRinci] ([No_SPJ], [Kd_Keg], [Kd_Rincian], [Kd_SubRinci], [Sumberdana]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SPJPot] WITH CHECK ADD CONSTRAINT [FK_Ta_SPJPot_Ref_Desa] FOREIGN KEY ([Kd_Desa]) REFERENCES [dbo].[Ref_Desa] ([Kd_Desa]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SPJPot] WITH CHECK ADD CONSTRAINT [FK_Ta_SpJPot_Ta_Pemda] FOREIGN KEY ([Tahun]) REFERENCES [dbo].[Ta_Pemda] ([Tahun]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SPJPot] WITH CHECK ADD CONSTRAINT [FK_Ta_SPJPot_Ta_SPJBukti] FOREIGN KEY ([No_Bukti]) REFERENCES [dbo].[Ta_SPJBukti] ([No_Bukti]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SPJRinci] WITH CHECK ADD CONSTRAINT [FK_Ta_SpJRinci_Ta_Pemda] FOREIGN KEY ([Tahun]) REFERENCES [dbo].[Ta_Pemda] ([Tahun]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SPJRinci] WITH CHECK ADD CONSTRAINT [FK_Ta_SPJRinci_Ta_SPJ] FOREIGN KEY ([No_SPJ]) REFERENCES [dbo].[Ta_SPJ] ([No_SPJ]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SPJSisa] WITH CHECK ADD CONSTRAINT [FK_Ta_SpJSisa_Ta_Pemda] FOREIGN KEY ([Tahun]) REFERENCES [dbo].[Ta_Pemda] ([Tahun]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SPJSisa] WITH CHECK ADD CONSTRAINT [FK_Ta_SPJSisa_Ta_SPJ] FOREIGN KEY ([No_SPJ]) REFERENCES [dbo].[Ta_SPJ] ([No_SPJ]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SPP] WITH CHECK ADD CONSTRAINT [FK_Ta_SPP_Ref_Desa] FOREIGN KEY ([Kd_Desa]) REFERENCES [dbo].[Ref_Desa] ([Kd_Desa]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SPP] WITH CHECK ADD CONSTRAINT [FK_Ta_Spp_Ta_Pemda] FOREIGN KEY ([Tahun]) REFERENCES [dbo].[Ta_Pemda] ([Tahun]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SPPBukti] WITH CHECK ADD CONSTRAINT [FK_Ta_Sppbukti_Ref_Desa] FOREIGN KEY ([Kd_Desa]) REFERENCES [dbo].[Ref_Desa] ([Kd_Desa]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SPPBukti] WITH CHECK ADD CONSTRAINT [FK_Ta_SppBukti_Ta_Pemda] FOREIGN KEY ([Tahun]) REFERENCES [dbo].[Ta_Pemda] ([Tahun]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SPPBukti] WITH CHECK ADD CONSTRAINT [FK_Ta_SPPBukti_Ta_SPPRinci] FOREIGN KEY ([No_SPP], [Kd_Keg], [Kd_Rincian], [Kd_SubRinci], [Sumberdana]) REFERENCES [dbo].[Ta_SPPRinci] ([No_SPP], [Kd_Keg], [Kd_Rincian], [Kd_SubRinci], [Sumberdana]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SPPPot] WITH CHECK ADD CONSTRAINT [FK_Ta_SppPot_Ref_Desa] FOREIGN KEY ([Kd_Desa]) REFERENCES [dbo].[Ref_Desa] ([Kd_Desa]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SPPPot] WITH CHECK ADD CONSTRAINT [FK_Ta_SppPot_Ta_Pemda] FOREIGN KEY ([Tahun]) REFERENCES [dbo].[Ta_Pemda] ([Tahun]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SPPPot] WITH CHECK ADD CONSTRAINT [FK_Ta_SPPPot_Ta_SPPBukti] FOREIGN KEY ([No_Bukti]) REFERENCES [dbo].[Ta_SPPBukti] ([No_Bukti]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SPPRinci] WITH CHECK ADD CONSTRAINT [FK_Ta_Spprinci_Ref_Desa] FOREIGN KEY ([Kd_Desa]) REFERENCES [dbo].[Ref_Desa] ([Kd_Desa]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SPPRinci] WITH CHECK ADD CONSTRAINT [FK_Ta_Spprinci_Ref_Rek4] FOREIGN KEY ([Kd_Rincian]) REFERENCES [dbo].[Ref_Rek4] ([Obyek]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SPPRinci] WITH CHECK ADD CONSTRAINT [FK_Ta_Spprinci_Ref_Sumber] FOREIGN KEY ([Sumberdana]) REFERENCES [dbo].[Ref_Sumber] ([Kode]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SPPRinci] WITH CHECK ADD CONSTRAINT [FK_Ta_Spprinci_Ta_Pemda] FOREIGN KEY ([Tahun]) REFERENCES [dbo].[Ta_Pemda] ([Tahun]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SPPRinci] WITH CHECK ADD CONSTRAINT [FK_Ta_SPPRinci_Ta_SPP] FOREIGN KEY ([No_SPP]) REFERENCES [dbo].[Ta_SPP] ([No_SPP]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_STSRinci] WITH CHECK ADD CONSTRAINT [FK_Ta_STSRinci_Ta_STS] FOREIGN KEY ([No_Bukti]) REFERENCES [dbo].[Ta_STS] ([No_Bukti]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SubBidang] WITH CHECK ADD CONSTRAINT [FK_Ta_SubBidang_Ref_Desa] FOREIGN KEY ([Kd_Desa]) REFERENCES [dbo].[Ref_Desa] ([Kd_Desa]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_SubBidang] WITH CHECK ADD CONSTRAINT [FK_Ta_SubBidang_Ta_Bidang] FOREIGN KEY ([Kd_Bid]) REFERENCES [dbo].[Ta_Bidang] ([Kd_Bid]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_TBPRinci] WITH CHECK ADD CONSTRAINT [FK_Ta_TBPRinci_Ref_Desa] FOREIGN KEY ([Kd_Desa]) REFERENCES [dbo].[Ref_Desa] ([Kd_Desa]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_TBPRinci] WITH CHECK ADD CONSTRAINT [FK_Ta_TBPRinci_Ref_Rek4] FOREIGN KEY ([Kd_Rincian]) REFERENCES [dbo].[Ref_Rek4] ([Obyek]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[Ta_TBPRinci] WITH CHECK ADD CONSTRAINT [FK_Ta_TBPRinci_Ta_TBP] FOREIGN KEY ([No_Bukti]) REFERENCES [dbo].[Ta_TBP] ([No_Bukti]) ON DELETE NO ACTION ON UPDATE NO ACTION;

COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    DECLARE @ErrorMessage nvarchar(2048);
    SET @ErrorMessage = ERROR_MESSAGE();
    RAISERROR(N'%s',16,1,@ErrorMessage);
END CATCH;
