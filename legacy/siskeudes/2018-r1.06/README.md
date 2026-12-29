# SISKEUDES 2018 R1.06 — historical Access reference

**Status:** offline interoperability research for WANUSADA, not an operational adapter or migration. Source: user-supplied 2018 R1.06 Access MDE (Purworejo), Jet 4.0; inspected 29 December 2026 without launching Access or the application. This folder is version-specific; do not assume 2026 compatibility.

## Files

| File | Content |
|---|---|
| `tables.csv` | 70 application tables: 20 Ref_ and 50 Ta_ |
| `columns.csv` | 577 column definitions, Jet type, declared byte length, text maximum and raw column flag |
| `relationships.csv` | 33 named relationships, 46 column mappings, raw Jet relationship flags |
| `query_definitions.json` | 21 named queries, 880 catalog records, 707 decoded expressions; raw attribute, flags, aliases and sort order |
| `queries.reference.sql` | SQL reference for all 21 queries: extracted SQL fragments where available; reconstructed SELECT/JOIN/GROUP BY/HAVING/ORDER BY from catalog otherwise |

The original MDE, executable, HTML, record data, activation tokens, passwords, connection configuration, and compiled modules are not included. Eleven occurrences of embedded sample document number, village code, place/date and amount text have been replaced with placeholders. This material documents schema and financial logic only; no authorization or licensing grant for the original application is implied.

## Verified findings

- 149 catalog objects matched the MSysObjects table record count; 80 tables include 10 system tables, omitted here.
- MSysQueries yielded 880 records and 707 decodable expression values; MSysRelationships yielded 46 records. Relationship flags are retained without assuming they all enforce foreign keys.
- `QrSP_Jurnal`: stored derived SELECT of 11,542 characters, 37 SELECT branches joined by 36 UNION ALL, 14 source categories and 19 referenced tables. Output: Kd_Source, Tahun, Kd_Desa, Tgl_Bukti, No_Bukti, Kd_Rincian, D_K, Debet, Kredit. The outer projection/order in the reference is reconstructed from metadata.
- `QrBKU_Tunai`, `QrBKUBank`, `QrPilihRekeningSPP`, and `QrRptLRAPeriode` each contain two stored SQL fragments. Their original outer union boundary is not inferred; fragments are intentionally separate in the SQL reference.
- The remaining 16 query definitions were reconstructed from catalog records. Join flags/ordering and grouping are provided as reference, not a verified Access SQL export. The JSON is the more faithful catalog representation. SQL was not executed; no claim of equivalent results.
- The original catalog contains references to `Ta_RAB_Rinci`, while the table catalog contains `Ta_RABRinci`. Preserve this discrepancy until verified; do not silently rename.
- Column flags are raw metadata, not a complete constraints contract. Primary keys, indexes, defaults, required/validation properties, VBA, and trigger equivalents were not verified.

## Relation to SQL Server 2026

The same query name `QrSP_Jurnal` is present in the 2026 encrypted-object inventory supplied by the project owner. Its 2018 definition is historical evidence, not the decrypted 2026 implementation. The 2018 reference can inform independent implementations of accounting journal, `Fn_SPJurnal`, `RptNeraca`, `RptRekapDesa` and cash/realization reports. No definition of `SP_Situwassa` was found in the 2018 saved queries. Neither encrypted 2026 SQL nor controls were bypassed.

Before using any rule, verify the current schema and account codes; reconcile against synthetic or authorized local test fixtures and expected totals. Keep production read-only, adapter mappings versioned, and never treat the reference SQL as deployable or automatically translate it to PostgreSQL. No changes to WANUSADA runtime or operational database.
