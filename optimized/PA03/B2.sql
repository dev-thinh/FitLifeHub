-- ⭐ PA03 · Ưu tiên chạy trước trong giai đoạn B.
USE [FitLifeHub];
IF DB_NAME() <> N'FitLifeHub' OR DB_ID() <= 4 OR @@TRANCOUNT <> 0 OR (@@OPTIONS & 2) <> 0
    THROW 51700, N'Mở phiên FitLifeHub mới ở chế độ tự động xác nhận.', 1;
SET ANSI_NULLS, ANSI_PADDING, ANSI_WARNINGS, ARITHABORT, CONCAT_NULL_YIELDS_NULL, QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;
SET LOCK_TIMEOUT 10000;
IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.CheckIn') AND name LIKE '%PA03%')
    THROW 51601, 'Remove the previous PA03 variant before testing.', 1;
IF EXISTS (SELECT MaHV FROM dbo.CheckIn WHERE ThoiGianRa IS NULL GROUP BY MaHV HAVING COUNT_BIG(*) > 1)
    THROW 51602, 'Duplicate open visits. No data changed.', 1;
CREATE UNIQUE NONCLUSTERED INDEX UX_PA03_CheckIn_OpenMember
ON dbo.CheckIn (MaHV) INCLUDE (ThoiGianRa, ThoiGianVao, MaCN)
WHERE ThoiGianRa IS NULL;
