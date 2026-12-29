USE [FitLifeHub];
IF DB_NAME() <> N'FitLifeHub' OR DB_ID() <= 4 OR @@TRANCOUNT <> 0 OR (@@OPTIONS & 2) <> 0
    THROW 51700, N'Mở phiên FitLifeHub mới ở chế độ tự động xác nhận.', 1;
SET ANSI_NULLS, ANSI_PADDING, ANSI_WARNINGS, ARITHABORT, CONCAT_NULL_YIELDS_NULL, QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;
SET LOCK_TIMEOUT 10000;
IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.CheckIn') AND name LIKE '%PA03%')
    THROW 51601, 'Remove the previous PA03 variant before testing.', 1;
CREATE NONCLUSTERED INDEX IX_PA03_CheckIn_ExitMember
ON dbo.CheckIn (ThoiGianRa, MaHV) INCLUDE (ThoiGianVao, MaCN);
