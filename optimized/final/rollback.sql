USE [FitLifeHub];
IF DB_NAME() <> N'FitLifeHub' OR DB_ID() <= 4 OR @@TRANCOUNT <> 0 OR (@@OPTIONS & 2) <> 0
    THROW 51700, N'Mở phiên FitLifeHub mới ở chế độ tự động xác nhận.', 1;
SET ANSI_NULLS, ANSI_PADDING, ANSI_WARNINGS, ARITHABORT, CONCAT_NULL_YIELDS_NULL, QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;
SET LOCK_TIMEOUT 10000;

-- Chỉ gỡ cấu hình do final/install.sql tạo, giữ nguyên các bảng nghiệp vụ.
BEGIN TRY
    BEGIN TRANSACTION;
    IF OBJECT_ID(N'dbo.PA09_ChiTieu') IS NOT NULL OR NOT EXISTS (
        SELECT 1 FROM sys.extended_properties e
        JOIN sys.indexes i ON i.object_id=e.major_id AND i.index_id=e.minor_id
        WHERE e.class=7 AND i.object_id=OBJECT_ID(N'dbo.HoaDon') AND i.name=N'IX_PA02_B3'
          AND e.name=N'FitLifeHub_Final' AND CONVERT(nvarchar(50),e.value)=N'PA01-08-10-v1'
    )
        THROW 51901, N'Sai cấu hình hoặc thiếu dấu cài final trên IX_PA02_B3. Kiểm tra trước khi tiếp tục.', 1;

    DROP INDEX IF EXISTS IX_PA10_CheckIn ON dbo.CheckIn;
    IF EXISTS (SELECT 1 FROM sys.partition_schemes WHERE name='PS_PA10_CheckIn')
        DROP PARTITION SCHEME PS_PA10_CheckIn;
    IF EXISTS (SELECT 1 FROM sys.partition_functions WHERE name='PF_PA10_CheckIn')
        DROP PARTITION FUNCTION PF_PA10_CheckIn;
    DROP INDEX IF EXISTS IX_PA10_HoaDon ON dbo.HoaDon;
    IF EXISTS (SELECT 1 FROM sys.partition_schemes WHERE name='PS_PA10_HoaDon')
        DROP PARTITION SCHEME PS_PA10_HoaDon;
    IF EXISTS (SELECT 1 FROM sys.partition_functions WHERE name='PF_PA10_HoaDon')
        DROP PARTITION FUNCTION PF_PA10_HoaDon;
    DROP INDEX IF EXISTS IX_PA08_HoaHong ON dbo.LichHen;
    DROP INDEX IF EXISTS IX_PA06_Goi ON dbo.ChiTietHoaDon;
    DROP INDEX IF EXISTS IX_PA06_KyThu ON dbo.HoaDon;
    DROP INDEX IF EXISTS IX_PA05_Goi ON dbo.LichHen;
    DROP INDEX IF EXISTS IX_PA04_Ngay ON dbo.LichHen;
    DROP INDEX IF EXISTS IX_PA04_PT ON dbo.LichHen;
    DROP INDEX IF EXISTS UX_PA03_CheckIn_OpenMember ON dbo.CheckIn;
    DROP INDEX IF EXISTS IX_PA02_B3 ON dbo.HoaDon;
    DROP INDEX IF EXISTS IX_PA01_CCCD ON dbo.Nguoi;
    DROP INDEX IF EXISTS IX_PA01_SDT ON dbo.Nguoi;
    COMMIT TRANSACTION;
    SELECT N'Đã gỡ final. Kiểm tra lại bằng kiem-tra-ssms.sql.' AS KetQua;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
