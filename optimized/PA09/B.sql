-- ⭐ PA09 · Ưu tiên chạy trước trong giai đoạn B.
USE [FitLifeHub];
IF DB_NAME() <> N'FitLifeHub' OR DB_ID() <= 4 OR @@TRANCOUNT <> 0 OR (@@OPTIONS & 2) <> 0
    THROW 51700, N'Mở phiên FitLifeHub mới ở chế độ tự động xác nhận.', 1;
SET ANSI_NULLS, ANSI_PADDING, ANSI_WARNINGS, ARITHABORT, CONCAT_NULL_YIELDS_NULL, QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;
SET LOCK_TIMEOUT 10000;
BEGIN TRY
    BEGIN TRANSACTION;
    IF OBJECT_ID(N'dbo.PA09_ChiTieu') IS NOT NULL
        THROW 51709, N'Đã có bảng PA09. Kiểm tra cấu hình trước khi dựng lại.', 1;
    CREATE TABLE dbo.PA09_ChiTieu (
        MaHV varchar(20) NOT NULL PRIMARY KEY,
        TinhDen datetime2(3) NOT NULL,
        TongChiTieu decimal(28,2) NOT NULL
    );
    DECLARE @Den datetime2(3) = '2026-01-01T00:00:00';
    ;WITH Don AS (
        SELECT h.MaHV, h.MaHoaDon,
            CONVERT(decimal(28,2), SUM(d.SoLuong*d.DonGiaBan-d.TienKhuyenMai))
                - h.GiamGiaTheoHang AS ThucThu
        FROM dbo.HoaDon h JOIN dbo.ChiTietHoaDon d ON h.MaHoaDon=d.MaHoaDon
        WHERE h.TrangThai=N'Đã thanh toán'
          AND h.ThoiDiemThanhToan >= DATEADD(month,-12,@Den) AND h.ThoiDiemThanhToan < @Den
        GROUP BY h.MaHV,h.MaHoaDon,h.GiamGiaTheoHang
    )
    INSERT dbo.PA09_ChiTieu(MaHV,TinhDen,TongChiTieu)
    SELECT hv.MaNguoi,@Den,COALESCE(SUM(d.ThucThu),0)
    FROM dbo.HoiVien hv LEFT JOIN Don d ON hv.MaNguoi=d.MaHV
    GROUP BY hv.MaNguoi;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
