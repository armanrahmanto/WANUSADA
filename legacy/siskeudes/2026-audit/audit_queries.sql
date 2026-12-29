-- SQL Server 2008 R2: read-only metadata research. Select the authorized database externally.
-- No production transaction reads or EXEC of stored procedures. No DDL or writes.
-- 1. Object inventory
SELECT SCHEMA_NAME(schema_id) AS SchemaName, name AS ObjectName,
       type_desc AS ObjectType, OBJECTPROPERTY(object_id,'IsEncrypted') AS IsEncrypted,
       create_date, modify_date
FROM sys.objects
WHERE type IN ('P','V','FN','IF','TF','TR') AND is_ms_shipped=0
ORDER BY type_desc,name;

-- 2. Trigger events / timing / status
SELECT OBJECT_NAME(t.parent_id) AS NamaTabel,t.name AS NamaTrigger,
       e.type_desc AS TriggerEvent,
       CASE WHEN t.is_instead_of_trigger=1 THEN 'INSTEAD OF' ELSE 'AFTER' END AS TriggerTiming,
       t.is_disabled AS IsDisabled,t.modify_date
FROM sys.triggers t
LEFT JOIN sys.trigger_events e ON t.object_id=e.object_id
WHERE t.is_ms_shipped=0
ORDER BY NamaTabel,NamaTrigger,TriggerEvent;

-- 3. Public metadata of relevant object parameters
SELECT o.name AS ObjectName,p.parameter_id,p.name AS ParameterName,
       TYPE_NAME(p.user_type_id) AS DataType,p.max_length,p.precision,p.scale,p.is_output
FROM sys.objects o JOIN sys.parameters p ON o.object_id=p.object_id
WHERE SCHEMA_NAME(o.schema_id)='dbo' AND o.name IN ('RptNeraca','RptRekapDesa','SP_Situwassa','Fn_SPJurnal')
ORDER BY o.name,p.parameter_id;

SELECT o.name AS ObjectName,COUNT(p.parameter_id) AS JumlahParameter
FROM sys.objects o LEFT JOIN sys.parameters p ON o.object_id=p.object_id
WHERE SCHEMA_NAME(o.schema_id)='dbo' AND o.name='Fn_SPJurnal'
GROUP BY o.name;

-- 4. Output contract
SELECT o.name AS ObjectName,c.column_id,c.name AS ColumnName,
       TYPE_NAME(c.user_type_id) AS DataType,c.max_length,c.precision,c.scale,c.is_nullable
FROM sys.objects o JOIN sys.columns c ON o.object_id=c.object_id
WHERE SCHEMA_NAME(o.schema_id)='dbo' AND o.name IN ('Fn_SPJurnal','QrSP_Jurnal')
ORDER BY o.name,c.column_id;

-- 5. Recorded dependencies; NULL schema preserved.
SELECT OBJECT_NAME(d.referencing_id) AS ObjekPemanggil,
       d.referenced_schema_name AS SchemaTujuan,d.referenced_entity_name AS ObjekTujuan
FROM sys.sql_expression_dependencies d
JOIN sys.objects o ON o.object_id=d.referencing_id
WHERE SCHEMA_NAME(o.schema_id)='dbo'
  AND o.name IN ('Fn_SPJurnal','QrSP_Jurnal','RptNeraca','RptRekapDesa','SP_Situwassa')
ORDER BY ObjekPemanggil,ObjekTujuan;

-- 6. Query catalogue labels/lengths only; do not execute stored query text.
SELECT Jenis,Nama_Query,LEN([Query]) AS Panjang_Query FROM dbo.Ref_Query_CekDB;
SELECT Jenis,Nama_Query,namadata,kodedata,LEN([Query]) AS Panjang_Query FROM dbo.Ref_Query_SIKD;

/*
LOCAL TEST ONLY, isolated synthetic fixture: exact multiset comparison of outputs.
No unbounded scan on production. This may materialize the full function even
with a filter, so only run on a small authorized local test database.
Replace synthetic placeholders, then remove this comment to run.
DECLARE @Tahun varchar(4) = '2026';
DECLARE @Desa varchar(8) = 'TEST0001';
;WITH F AS (
  SELECT Kd_Source,Tahun,Kd_Desa,Tgl_Bukti,No_Bukti,Kd_Rincian,D_K,Debet,Kredit,COUNT_BIG(*) AS Multiplicity
  FROM dbo.Fn_SPJurnal() WHERE Tahun=@Tahun AND Kd_Desa=@Desa
  GROUP BY Kd_Source,Tahun,Kd_Desa,Tgl_Bukti,No_Bukti,Kd_Rincian,D_K,Debet,Kredit
), V AS (
  SELECT Kd_Source,Tahun,Kd_Desa,Tgl_Bukti,No_Bukti,Kd_Rincian,D_K,Debet,Kredit,COUNT_BIG(*) AS Multiplicity
  FROM dbo.QrSP_Jurnal WHERE Tahun=@Tahun AND Kd_Desa=@Desa
  GROUP BY Kd_Source,Tahun,Kd_Desa,Tgl_Bukti,No_Bukti,Kd_Rincian,D_K,Debet,Kredit
), FV AS (SELECT * FROM F EXCEPT SELECT * FROM V),
   VF AS (SELECT * FROM V EXCEPT SELECT * FROM F)
SELECT 'function_only' AS Difference,COUNT_BIG(*) AS GroupCount FROM FV
UNION ALL
SELECT 'view_only',COUNT_BIG(*) FROM VF;
Zero difference on an empty fixture is not meaningful; require nonempty cases.
Compare in a stable snapshot without concurrent changes.
*/
