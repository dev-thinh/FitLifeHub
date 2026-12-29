USE [FitLifeHub];
IF DB_NAME() <> N'FitLifeHub' OR DB_ID() <= 4 OR @@TRANCOUNT <> 0 OR (@@OPTIONS & 2) <> 0
    THROW 51700, N'Mở phiên FitLifeHub mới ở chế độ tự động xác nhận.', 1;
SET ANSI_NULLS, ANSI_PADDING, ANSI_WARNINGS, ARITHABORT, CONCAT_NULL_YIELDS_NULL, QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;
SET LOCK_TIMEOUT 10000;

IF (SELECT compatibility_level FROM sys.databases WHERE database_id=DB_ID()) < 160
    THROW 51800, N'PA07 cần compatibility level từ 160.', 1;

-- Không tự gỡ một cấu hình B đang thử. Cài cả bộ hoặc hoàn tác toàn bộ.
BEGIN TRY
    BEGIN TRANSACTION;
    IF EXISTS (SELECT 1 FROM sys.indexes WHERE name LIKE '[IU]X[_]PA[0-9][0-9][_]%')
       OR OBJECT_ID(N'dbo.PA09_ChiTieu') IS NOT NULL
       OR EXISTS (SELECT 1 FROM sys.partition_functions WHERE name LIKE 'PF[_]PA10[_]%')
       OR EXISTS (SELECT 1 FROM sys.data_spaces WHERE name LIKE 'PS[_]PA10[_]%')
        THROW 51801, N'Đã có đối tượng PA. Chạy C/verify.sql để xem danh sách và kiểm tra bản C trước khi gỡ.', 1;

    -- PA01/B.sql
    CREATE NONCLUSTERED INDEX IX_PA01_SDT ON dbo.Nguoi
        (SDT) WHERE SDT IS NOT NULL;
    CREATE NONCLUSTERED INDEX IX_PA01_CCCD ON dbo.Nguoi
        (CCCD) WHERE CCCD IS NOT NULL;

    -- PA02/B3.sql
    CREATE NONCLUSTERED INDEX IX_PA02_B3 ON dbo.HoaDon (MaHV, TrangThai, ThoiDiemThanhToan) INCLUDE (GiamGiaTheoHang);

    -- PA03/B2.sql
    IF EXISTS (SELECT MaHV FROM dbo.CheckIn WHERE ThoiGianRa IS NULL GROUP BY MaHV HAVING COUNT_BIG(*) > 1)
        THROW 51602, 'Duplicate open visits. No data changed.', 1;
    CREATE UNIQUE NONCLUSTERED INDEX UX_PA03_CheckIn_OpenMember
    ON dbo.CheckIn (MaHV) INCLUDE (ThoiGianRa, ThoiGianVao, MaCN)
    WHERE ThoiGianRa IS NULL;

    -- PA04/B.sql
    CREATE NONCLUSTERED INDEX IX_PA04_PT ON dbo.LichHen
        (MaNV, Ngay, GioBatDau) INCLUDE (GioKetThuc, TrangThai);
    CREATE NONCLUSTERED INDEX IX_PA04_Ngay ON dbo.LichHen
        (Ngay, GioBatDau) INCLUDE (GioKetThuc, TrangThai, MaNV, MaHoaDon, STT, ThuTuGoi);

    -- PA05/B.sql
    CREATE NONCLUSTERED INDEX IX_PA05_Goi ON dbo.LichHen
        (MaHoaDon, STT, ThuTuGoi) WHERE TrangThai = N'Đã hoàn thành';

    -- PA06/B.sql
    CREATE NONCLUSTERED INDEX IX_PA06_KyThu ON dbo.HoaDon
        (TrangThai, ThoiDiemThanhToan) INCLUDE (MaNV, NgayLap, GiamGiaTheoHang);
    CREATE NONCLUSTERED INDEX IX_PA06_Goi ON dbo.ChiTietHoaDon
        (MaHang) INCLUDE (SoLuong, DonGiaBan, TienKhuyenMai);

    -- PA08/B.sql
    CREATE NONCLUSTERED INDEX IX_PA08_HoaHong ON dbo.LichHen
        (TrangThai, Ngay) INCLUDE (MaNV, TienHoaHong);

    -- PA09/B.sql
    DECLARE @BatDau datetime2(7) = SYSDATETIME();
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
    DECLARE @SoTong bigint = @@ROWCOUNT;
    DECLARE @DungPA09_ms bigint = DATEDIFF_BIG(millisecond, @BatDau, SYSDATETIME());

    -- PA10/B.sql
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

    -- PA07 dùng PA07/Q11.sql khi đo, không tạo đối tượng.
    EXEC sys.sp_addextendedproperty @name=N'FitLifeHub_C', @value=N'PA01-PA10-v1',
        @level0type=N'SCHEMA', @level0name=N'dbo',
        @level1type=N'TABLE', @level1name=N'PA09_ChiTieu';
    COMMIT TRANSACTION;
    SELECT N'C' AS CauHinh, @SoTong AS SoHoiVienPA09, @DungPA09_ms AS DungPA09_ms;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
