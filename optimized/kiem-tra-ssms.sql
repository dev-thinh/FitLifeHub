-- Chỉ đọc thông tin môi trường, không tạo hay gỡ chỉ mục.
-- Chạy trong cửa sổ SSMS dùng để đo. Lưu riêng từng lần kiểm tra.
USE [FitLifeHub];
IF DB_NAME() <> N'FitLifeHub' OR @@TRANCOUNT <> 0 OR (@@OPTIONS & 2) <> 0
    THROW 51710, N'Cần phiên FitLifeHub mới, không có giao dịch đang mở.', 1;

SELECT SYSDATETIMEOFFSET() AS ThoiDiem, @@SPID AS Phien, DB_NAME() AS CSDL,
       SERVERPROPERTY('Edition') AS PhienBan, SERVERPROPERTY('ProductVersion') AS BanDung,
       compatibility_level, is_read_committed_snapshot_on,
       HAS_PERMS_BY_NAME(DB_NAME(), 'DATABASE', 'SHOWPLAN') AS CoShowplan,
       HAS_PERMS_BY_NAME(NULL, NULL, 'VIEW SERVER PERFORMANCE STATE') AS CoBoDem,
       HAS_PERMS_BY_NAME(DB_NAME(), 'DATABASE', 'VIEW DEFINITION') AS XemDinhNghia
FROM sys.databases WHERE database_id = DB_ID();

SELECT name, value_in_use FROM sys.configurations
WHERE name IN ('max degree of parallelism', 'cost threshold for parallelism', 'max server memory (MB)');
SELECT name, value FROM sys.database_scoped_configurations WHERE name = 'MAXDOP';

SELECT SESSIONPROPERTY('ANSI_NULLS') AS ANSI_NULLS_ON,
       SESSIONPROPERTY('ANSI_PADDING') AS ANSI_PADDING_ON,
       SESSIONPROPERTY('ANSI_WARNINGS') AS ANSI_WARNINGS_ON,
       SESSIONPROPERTY('ARITHABORT') AS ARITHABORT_ON,
       SESSIONPROPERTY('CONCAT_NULL_YIELDS_NULL') AS CONCAT_NULL_YIELDS_NULL_ON,
       SESSIONPROPERTY('QUOTED_IDENTIFIER') AS QUOTED_IDENTIFIER_ON,
       SESSIONPROPERTY('NUMERIC_ROUNDABORT') AS NUMERIC_ROUNDABORT_ON;

-- Gộp các phân vùng trước khi ghép cột để tránh nhân đôi dung lượng.
;WITH DungLuong AS (
    SELECT object_id, index_id, SUM(row_count) AS SoDong,
           SUM(used_page_count) * 8 AS DaDung_KiB,
           SUM(reserved_page_count) * 8 AS DaCap_KiB
    FROM sys.dm_db_partition_stats
    GROUP BY object_id, index_id
)
SELECT t.name AS Bang, i.name AS ChiMuc, i.type_desc AS Loai,
       i.is_primary_key, i.is_unique, i.is_disabled, i.filter_definition,
       c.Khoa, c.CotKem, d.SoDong, d.DaDung_KiB, d.DaCap_KiB
FROM sys.tables AS t
JOIN sys.indexes AS i ON i.object_id = t.object_id
JOIN DungLuong AS d ON d.object_id = i.object_id AND d.index_id = i.index_id
OUTER APPLY (
    SELECT STRING_AGG(CASE WHEN ic.key_ordinal > 0 THEN
               CONVERT(nvarchar(max), QUOTENAME(col.name)) +
               CASE WHEN ic.is_descending_key = 1 THEN N' DESC' ELSE N'' END END, N', ')
               WITHIN GROUP (ORDER BY ic.key_ordinal, ic.index_column_id) AS Khoa,
           STRING_AGG(CASE WHEN ic.is_included_column = 1 THEN
               CONVERT(nvarchar(max), QUOTENAME(col.name)) END, N', ')
               WITHIN GROUP (ORDER BY ic.key_ordinal, ic.index_column_id) AS CotKem
    FROM sys.index_columns AS ic
    JOIN sys.columns AS col ON col.object_id = ic.object_id AND col.column_id = ic.column_id
    WHERE ic.object_id = i.object_id AND ic.index_id = i.index_id
) AS c
WHERE t.schema_id = SCHEMA_ID(N'dbo') AND i.is_hypothetical = 0
ORDER BY t.name, i.index_id;
