-- Chỉ đọc. Chạy trong phiên cài đặt vừa gặp lỗi 1105.
SELECT @@SPID AS Phien, @@TRANCOUNT AS GiaoDichMo, XACT_STATE() AS TrangThai;
IF @@TRANCOUNT <> 0 OR (@@OPTIONS & 2) <> 0
BEGIN
    PRINT N'Kiểm tra giao dịch trong phiên này trước khi tiếp tục.';
    RETURN;
END;
USE [FitLifeHub];
IF DB_NAME() <> N'FitLifeHub' THROW 51806, N'Sai CSDL.', 1;
SELECT DB_NAME() AS CSDL, @@SERVERNAME AS MayChu, SERVERPROPERTY('Edition') AS PhienBan;
SELECT N'FitLifeHub' AS CSDL, fg.name AS Nhom, f.name AS Ten, f.physical_name AS DuongDan,
       f.size/128.0 AS MB, (f.size-FILEPROPERTY(f.name,'SpaceUsed'))/128.0 AS TrongTep_MB,
       f.max_size AS GioiHanTrang8KB, f.growth AS TangTrangHoacPhanTram, f.is_percent_growth
FROM sys.database_files f LEFT JOIN sys.filegroups fg ON f.data_space_id=fg.data_space_id;
-- Cùng phạm vi với điều kiện chặn cài C (51801), kể cả biến thể B.
SELECT N'INDEX' AS Loai, OBJECT_SCHEMA_NAME(i.object_id) AS LuocDo,
       OBJECT_NAME(i.object_id) AS Bang, i.name AS DoiTuongConLai
FROM sys.indexes i WHERE i.name LIKE '[IU]X[_]PA[0-9][0-9][_]%'
UNION ALL
SELECT o.type_desc, SCHEMA_NAME(o.schema_id), NULL, o.name
FROM sys.objects o WHERE o.object_id=OBJECT_ID(N'dbo.PA09_ChiTieu')
UNION ALL
SELECT ds.type_desc, NULL, NULL, ds.name
FROM sys.data_spaces ds WHERE ds.name LIKE 'PS[_]PA10[_]%'
UNION ALL
SELECT N'PARTITION_FUNCTION', NULL, NULL, pf.name
FROM sys.partition_functions pf WHERE pf.name LIKE 'PF[_]PA10[_]%'
ORDER BY DoiTuongConLai;
SELECT name, physical_name, size/128.0 AS MB FROM tempdb.sys.database_files;
IF HAS_PERMS_BY_NAME(NULL,NULL,'VIEW SERVER PERFORMANCE STATE')=1
    SELECT DB_NAME(f.database_id) AS CSDL, f.name, v.volume_mount_point AS ODia,
           v.available_bytes/1048576.0 AS TrongDia_MB
    FROM sys.master_files f CROSS APPLY sys.dm_os_volume_stats(f.database_id,f.file_id) v
    WHERE f.database_id IN (DB_ID(),2);
