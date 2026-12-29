-- Chạy toàn tệp trong SSMS với nguồn C hoặc final. Không thay đổi cấu hình nguồn.
USE [master];
SET NOCOUNT ON;
IF @@TRANCOUNT <> 0 OR (@@OPTIONS & 2) <> 0
    THROW 52000, N'Mở cửa sổ mới ở chế độ tự động xác nhận.', 1;
IF DB_ID(N'FitLifeHub_A') IS NOT NULL OR DB_ID(N'FitLifeHub_Final') IS NOT NULL
    THROW 52001, N'Đã có đích demo. Không ghi đè. Kiểm tra bằng verify-pair.sql.', 1;
IF DB_ID(N'FitLifeHub') IS NULL
    THROW 52002, N'Không tìm thấy FitLifeHub nguồn.', 1;

DECLARE @fromC bit=0;
IF EXISTS (
    SELECT 1 FROM FitLifeHub.sys.extended_properties
    WHERE class=1 AND major_id=OBJECT_ID(N'FitLifeHub.dbo.PA09_ChiTieu',N'U') AND minor_id=0
      AND name=N'FitLifeHub_C' AND CONVERT(nvarchar(50),value)=N'PA01-PA10-v1'
) SET @fromC=1;
IF @fromC=0 AND (OBJECT_ID(N'FitLifeHub.dbo.PA09_ChiTieu') IS NOT NULL OR NOT EXISTS (
    SELECT 1 FROM FitLifeHub.sys.extended_properties e
    JOIN FitLifeHub.sys.indexes i ON i.object_id=e.major_id AND i.index_id=e.minor_id
    WHERE e.class=7 AND i.object_id=OBJECT_ID(N'FitLifeHub.dbo.HoaDon')
      AND i.name=N'IX_PA02_B3' AND e.name=N'FitLifeHub_Final'
      AND CONVERT(nvarchar(50),e.value)=N'PA01-08-10-v1'
))
    THROW 52003, N'Không nhận diện được dấu cài C hoặc final trên FitLifeHub.', 1;
IF (SELECT COUNT(*) FROM FitLifeHub.sys.indexes i JOIN FitLifeHub.sys.tables t ON i.object_id=t.object_id
      WHERE t.is_ms_shipped=0 AND i.type>0 AND i.is_primary_key=0 AND i.is_disabled=0)<>12
    THROW 52009, N'Nguồn cần đủ 12 chỉ mục đang bật ngoài khóa chính. Kiểm tra lại PA06 sau đối chứng.', 1;
SELECT CASE WHEN @fromC=1 THEN N'C' ELSE N'Final' END AS CauHinhNguon;

-- Dùng thư mục mặc định của SQL Server trên Windows. Tên tệp riêng cho mỗi lần tạo.
DECLARE @data nvarchar(4000)=CONVERT(nvarchar(4000),SERVERPROPERTY('InstanceDefaultDataPath')),
        @log nvarchar(4000)=CONVERT(nvarchar(4000),SERVERPROPERTY('InstanceDefaultLogPath')),
        @backup nvarchar(4000)=CONVERT(nvarchar(4000),SERVERPROPERTY('InstanceDefaultBackupPath')),
        @id nvarchar(36)=CONVERT(nvarchar(36),NEWID()),
        @mdf sysname, @ldf sysname, @sizeMB bigint;
IF NULLIF(@data,N'') IS NULL OR NULLIF(@log,N'') IS NULL OR NULLIF(@backup,N'') IS NULL
    THROW 52004, N'Không xác định được thư mục dữ liệu, log hoặc backup.', 1;
IF RIGHT(@data,1)<>N'\' SET @data+=N'\';
IF RIGHT(@log,1)<>N'\' SET @log+=N'\';
IF RIGHT(@backup,1)<>N'\' SET @backup+=N'\';
SET @backup+=N'FitLifeHub_demo_'+@id+N'.bak';
SELECT @mdf=MAX(CASE WHEN type=0 THEN name END),
       @ldf=MAX(CASE WHEN type=1 THEN name END),
       @sizeMB=SUM(CONVERT(bigint,size))/128+1
FROM FitLifeHub.sys.database_files;
IF @mdf IS NULL OR @ldf IS NULL OR (SELECT COUNT(*) FROM FitLifeHub.sys.database_files)<>2
    THROW 52005, N'Script chỉ hỗ trợ nguồn có một tệp dữ liệu và một tệp log.', 1;
SELECT @backup AS TepSaoLuu, @data AS ThuMucDuLieu, @log AS ThuMucLog, 2*@sizeMB AS HaiBan_MB;

-- Kiểm tra dung lượng khi ba thư mục cùng ổ đĩa có ký tự ổ trên Windows.
IF LEFT(@data,2)=LEFT(@log,2) AND LEFT(@data,2)=LEFT(@backup,2)
   AND EXISTS (SELECT 1 FROM sys.dm_os_enumerate_fixed_drives
               WHERE LEFT(fixed_drive_path,2)=LEFT(@data,2)
               AND free_space_in_bytes/1048576 < 3*@sizeMB+512)
    THROW 52006, N'Ổ đĩa thiếu chỗ dự phòng cho hai bản, backup và 512 MiB trống.', 1;

BEGIN TRY
BACKUP DATABASE [FitLifeHub] TO DISK=@backup WITH COPY_ONLY, CHECKSUM, STATS=10;
RESTORE VERIFYONLY FROM DISK=@backup WITH CHECKSUM;

DECLARE @db sysname=N'FitLifeHub_Final', @sql nvarchar(max), @run nvarchar(256);
WHILE @db IS NOT NULL
BEGIN
    IF DB_ID(@db) IS NOT NULL THROW 52007, N'Đích vừa được tạo bởi phiên khác.', 1;
    SET @sql=N'RESTORE DATABASE '+QUOTENAME(@db)+N' FROM DISK=@file WITH CHECKSUM, RECOVERY,
        MOVE '+QUOTENAME(@mdf,'''')+N' TO N'''+REPLACE(@data+@db+N'_'+@id+N'.mdf','''','''''')+N''',
        MOVE '+QUOTENAME(@ldf,'''')+N' TO N'''+REPLACE(@log+@db+N'_'+@id+N'.ldf','''','''''')+N''';';
    EXEC sys.sp_executesql @sql,N'@file nvarchar(4000)',@file=@backup;
    -- Chuẩn hóa bản sao C thành final trước khi tách riêng cấu hình A.
    IF @fromC=1
    BEGIN
        SET @run=QUOTENAME(@db)+N'.sys.sp_executesql';
        EXEC @run N'
IF DB_NAME() NOT IN (N''FitLifeHub_A'',N''FitLifeHub_Final'') OR DB_NAME()<>@target
    THROW 52016, N''Sai database khi chuyển bản sao C.'', 1;
IF NOT EXISTS (
    SELECT 1 FROM sys.extended_properties
    WHERE class=1 AND major_id=OBJECT_ID(N''dbo.PA09_ChiTieu'',N''U'') AND minor_id=0
      AND name=N''FitLifeHub_C'' AND CONVERT(nvarchar(50),value)=N''PA01-PA10-v1''
) THROW 52017, N''Thiếu dấu C trên bản sao. Không gỡ PA09.'', 1;
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;
    DROP TABLE dbo.PA09_ChiTieu;
    IF DB_NAME()=N''FitLifeHub_Final''
        EXEC sys.sp_addextendedproperty @name=N''FitLifeHub_Final'', @value=N''PA01-08-10-v1'',
            @level0type=N''SCHEMA'', @level0name=N''dbo'',
            @level1type=N''TABLE'', @level1name=N''HoaDon'',
            @level2type=N''INDEX'', @level2name=N''IX_PA02_B3'';
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;', N'@target sysname', @target=@db;
    END;
    SET @db=CASE WHEN @db=N'FitLifeHub_Final' THEN N'FitLifeHub_A' END;
END;

-- Chỉ gỡ chỉ mục PA trên bản A. Nếu có dấu final, nó được gỡ cùng IX_PA02_B3.
EXEC FitLifeHub_A.sys.sp_executesql N'
IF DB_NAME()<>N''FitLifeHub_A'' THROW 52008, N''Sai database đích.'', 1;
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;
    DROP INDEX IX_PA10_CheckIn ON dbo.CheckIn;
    DROP INDEX IX_PA10_HoaDon ON dbo.HoaDon;
    DROP PARTITION SCHEME PS_PA10_CheckIn;
    DROP PARTITION SCHEME PS_PA10_HoaDon;
    DROP PARTITION FUNCTION PF_PA10_CheckIn;
    DROP PARTITION FUNCTION PF_PA10_HoaDon;
    DROP INDEX IX_PA08_HoaHong ON dbo.LichHen;
    DROP INDEX IX_PA06_Goi ON dbo.ChiTietHoaDon;
    DROP INDEX IX_PA06_KyThu ON dbo.HoaDon;
    DROP INDEX IX_PA05_Goi ON dbo.LichHen;
    DROP INDEX IX_PA04_Ngay ON dbo.LichHen;
    DROP INDEX IX_PA04_PT ON dbo.LichHen;
    DROP INDEX UX_PA03_CheckIn_OpenMember ON dbo.CheckIn;
    DROP INDEX IX_PA02_B3 ON dbo.HoaDon;
    DROP INDEX IX_PA01_CCCD ON dbo.Nguoi;
    DROP INDEX IX_PA01_SDT ON dbo.Nguoi;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;';
SELECT N'PAIR_CREATED' AS KetQua, @backup AS TepSaoLuu;
END TRY
BEGIN CATCH
    SELECT @backup AS TepSaoLuu, DB_ID(N'FitLifeHub_A') AS IdA, DB_ID(N'FitLifeHub_Final') AS IdFinal;
    THROW;
END CATCH;
