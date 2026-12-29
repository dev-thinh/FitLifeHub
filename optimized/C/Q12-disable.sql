USE [FitLifeHub];
IF DB_NAME() <> N'FitLifeHub' OR DB_ID() <= 4 OR @@TRANCOUNT <> 0 OR (@@OPTIONS & 2) <> 0
    THROW 51700, N'Mở phiên FitLifeHub mới ở chế độ tự động xác nhận.', 1;
SET ANSI_NULLS, ANSI_PADDING, ANSI_WARNINGS, ARITHABORT, CONCAT_NULL_YIELDS_NULL, QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;
SET LOCK_TIMEOUT 10000;

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE object_id=OBJECT_ID(N'dbo.ChiTietHoaDon',N'U') AND name=N'IX_PA06_Goi'
      AND type=2 AND is_unique=0 AND is_primary_key=0 AND is_unique_constraint=0
)
    THROW 51811, N'Kiểm tra lại IX_PA06_Goi trên dbo.ChiTietHoaDon.', 1;
IF NOT EXISTS (
    SELECT 1 FROM sys.extended_properties
    WHERE class=1 AND major_id=OBJECT_ID(N'dbo.PA09_ChiTieu',N'U') AND minor_id=0
      AND name=N'FitLifeHub_C' AND CONVERT(nvarchar(50),value)=N'PA01-PA10-v1'
)
    THROW 51812, N'Chỉ thử nghiệm trên bản C.', 1;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.HoaDon') AND name=N'IX_PA10_HoaDon' AND is_disabled=0)
   OR NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.HoaDon') AND name=N'IX_PA06_KyThu' AND is_disabled=0)
    THROW 51813, N'Cần giữ IX_PA10_HoaDon và IX_PA06_KyThu khi thử.', 1;
IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.ChiTietHoaDon')
           AND name=N'IX_PA06_Goi' AND is_disabled=0)
    ALTER INDEX IX_PA06_Goi ON dbo.ChiTietHoaDon DISABLE;

SELECT @@SERVERNAME AS MayChu, DB_NAME() AS CSDL, name, is_disabled
FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.ChiTietHoaDon') AND name=N'IX_PA06_Goi';
