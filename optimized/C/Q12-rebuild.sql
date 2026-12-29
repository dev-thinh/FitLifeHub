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
IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.ChiTietHoaDon')
           AND name=N'IX_PA06_Goi' AND is_disabled=1)
    ALTER INDEX IX_PA06_Goi ON dbo.ChiTietHoaDon REBUILD;

SELECT @@SERVERNAME AS MayChu, DB_NAME() AS CSDL, name, is_disabled
FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.ChiTietHoaDon') AND name=N'IX_PA06_Goi';
