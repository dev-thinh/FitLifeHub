-- Phương án dự phòng. Chỉ chạy riêng khi cần đối chứng.
USE [FitLifeHub];
IF DB_NAME() <> N'FitLifeHub' OR DB_ID() <= 4 OR @@TRANCOUNT <> 0 OR (@@OPTIONS & 2) <> 0
    THROW 51700, N'Mở phiên FitLifeHub mới ở chế độ tự động xác nhận.', 1;
SET ANSI_NULLS, ANSI_PADDING, ANSI_WARNINGS, ARITHABORT, CONCAT_NULL_YIELDS_NULL, QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;
SET LOCK_TIMEOUT 10000;
IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.HoaDon') AND name LIKE 'IX[_]PA02[_]%')
    THROW 51701, 'Another PA02 variant exists.', 1;
CREATE NONCLUSTERED INDEX IX_PA02_B4 ON dbo.HoaDon (TrangThai, MaHV, ThoiDiemThanhToan) INCLUDE (GiamGiaTheoHang);
