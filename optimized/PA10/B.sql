-- ⭐ PA10 · Ưu tiên chạy trước trong giai đoạn B.
USE [FitLifeHub];
IF DB_NAME() <> N'FitLifeHub' OR DB_ID() <= 4 OR @@TRANCOUNT <> 0 OR (@@OPTIONS & 2) <> 0
    THROW 51700, N'Mở phiên FitLifeHub mới ở chế độ tự động xác nhận.', 1;
SET ANSI_NULLS, ANSI_PADDING, ANSI_WARNINGS, ARITHABORT, CONCAT_NULL_YIELDS_NULL, QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;
SET LOCK_TIMEOUT 10000;
BEGIN TRY
    BEGIN TRANSACTION;
    DECLARE @typeCheckIn nvarchar(30);
    SELECT @typeCheckIn = CASE TYPE_NAME(user_type_id)
        WHEN 'datetime2' THEN CONCAT('datetime2(',scale,')')
        WHEN 'datetime' THEN 'datetime' WHEN 'smalldatetime' THEN 'smalldatetime' END
    FROM sys.columns WHERE object_id=OBJECT_ID('dbo.CheckIn') AND name='ThoiGianVao';
    IF @typeCheckIn IS NULL THROW 51710, N'Kiểm tra kiểu dữ liệu ThoiGianVao.', 1;
    EXEC(N'CREATE PARTITION FUNCTION PF_PA10_CheckIn (' + @typeCheckIn +
        N') AS RANGE RIGHT FOR VALUES (''20250101'', ''20250201'', ''20250301'', ''20250401'', ''20250501'', ''20250601'', ''20250701'', ''20250801'', ''20250901'', ''20251001'', ''20251101'', ''20251201'', ''20260101'');');
    EXEC(N'CREATE PARTITION SCHEME PS_PA10_CheckIn AS PARTITION PF_PA10_CheckIn ALL TO ([PRIMARY]);');
    EXEC(N'CREATE NONCLUSTERED INDEX IX_PA10_CheckIn ON dbo.CheckIn (ThoiGianVao)
        INCLUDE (MaCN, ThoiGianRa, MaHV) ON PS_PA10_CheckIn(ThoiGianVao);');
    DECLARE @typeHoaDon nvarchar(30);
    SELECT @typeHoaDon = CASE TYPE_NAME(user_type_id)
        WHEN 'datetime2' THEN CONCAT('datetime2(',scale,')')
        WHEN 'datetime' THEN 'datetime' WHEN 'smalldatetime' THEN 'smalldatetime' END
    FROM sys.columns WHERE object_id=OBJECT_ID('dbo.HoaDon') AND name='ThoiDiemThanhToan';
    IF @typeHoaDon IS NULL THROW 51710, N'Kiểm tra kiểu dữ liệu ThoiDiemThanhToan.', 1;
    EXEC(N'CREATE PARTITION FUNCTION PF_PA10_HoaDon (' + @typeHoaDon +
        N') AS RANGE RIGHT FOR VALUES (''20250101'', ''20250201'', ''20250301'', ''20250401'', ''20250501'', ''20250601'', ''20250701'', ''20250801'', ''20250901'', ''20251001'', ''20251101'', ''20251201'', ''20260101'');');
    EXEC(N'CREATE PARTITION SCHEME PS_PA10_HoaDon AS PARTITION PF_PA10_HoaDon ALL TO ([PRIMARY]);');
    EXEC(N'CREATE NONCLUSTERED INDEX IX_PA10_HoaDon ON dbo.HoaDon (ThoiDiemThanhToan)
        INCLUDE (TrangThai, MaNV, NgayLap, GiamGiaTheoHang) ON PS_PA10_HoaDon(ThoiDiemThanhToan);');
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

SELECT i.name AS ChiMuc, p.partition_number AS PhanVung,
       p.row_count AS SoDong, p.used_page_count*8 AS DaDung_KiB
FROM sys.dm_db_partition_stats p
JOIN sys.indexes i ON i.object_id=p.object_id AND i.index_id=p.index_id
WHERE i.name IN ('IX_PA10_CheckIn','IX_PA10_HoaDon')
ORDER BY i.name,p.partition_number;
