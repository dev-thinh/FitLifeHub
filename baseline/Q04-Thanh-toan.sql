-- === Q04 | T11–T21 • Thanh toán, trừ kho, cấp gói và xét hạng ===
-- Bản A, SQL Server 2022. SSMS cửa sổ mới, tắt Include Actual Execution Plan, F5 toàn tệp.
-- Mỗi ca có 2 lượt làm nóng, 20 lượt đo và 1 lượt đối chiếu kèm XML. Bảng tổng hợp ở cuối.
-- Mỗi lần ghi đều hoàn tác. Nếu hủy giữa chừng, kiểm tra @@TRANCOUNT trước khi dùng lại phiên.
USE [FitLifeHub];
IF DB_NAME() <> N'FitLifeHub' OR DB_ID() <= 4 OR @@TRANCOUNT <> 0 OR (@@OPTIONS & 2) <> 0
    THROW 51400, N'Cần FitLifeHub và cửa sổ mới ở chế độ giao dịch tự động.', 1;
SET NOCOUNT ON;
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
SET XACT_ABORT ON;

DECLARE @N int = 20, @LamNong int = 2, @Ca int = 1, @Lan int, @Ten nvarchar(100), @DoiChieu int;
DECLARE @Bo TABLE (Ca int PRIMARY KEY, Ten nvarchar(100), SoDong int);
INSERT @Bo VALUES
    (1, N'Hỗn hợp • lên Platinum', 1),
    (2, N'Bán lẻ • giữ Gold', 1);
DECLARE @HD varchar(20) = 'TEST-A-20251231', @MaHV varchar(20) = 'N034180',
        @MaNV varchar(20) = 'N000016', @MaCN varchar(20) = 'CN01', @Ngay date = '20251231';

-- Nội dung duy nhất dùng cho cả lúc đo và khi lấy kế hoạch.
DECLARE @NoiDung nvarchar(max) = N'
DECLARE @HD varchar(20) = ''TEST-A-20251231'', @MaHV varchar(20) = ''N034180'',
        @MaNV varchar(20) = ''N000016'', @MaCN varchar(20) = ''CN01'', @Ngay date = ''20251231'';
DECLARE @LucThu datetime2(3) = ''2025-12-31T21:00:00'', @TyLe decimal(5,2),
        @Tong decimal(28,2), @Giam decimal(18,2), @SoSP int, @SoGoi int;
DECLARE @Den datetime2(3) = ''2026-01-01T00:00:00'', @ChiTieu decimal(28,2),
        @HangCu varchar(20), @HangMoi varchar(20);

SELECT @TyLe = r.TyLeGiam
FROM dbo.HoaDon AS h
JOIN dbo.HoiVien AS hv ON hv.MaNguoi = h.MaHV
JOIN dbo.HangHoiVien AS r ON r.MaHang = hv.MaHangHoiVien
JOIN dbo.NoiLapTheoNgay AS n ON n.MaNV = h.MaNV AND n.NgayLap = h.NgayLap
WHERE h.MaHoaDon = @HD AND h.MaHV = @MaHV AND n.MaCN = @MaCN
  AND h.TrangThai = N''Chưa thanh toán'';
IF @TyLe IS NULL THROW 51404, N''Không thể thu đơn này.'', 1;

SELECT @Tong = SUM(d.SoLuong * d.DonGiaBan - d.TienKhuyenMai),
       @SoSP = COUNT(DISTINCT sp.MaHang), @SoGoi = SUM(CASE WHEN g.MaHang IS NOT NULL THEN d.SoLuong ELSE 0 END)
FROM dbo.ChiTietHoaDon AS d
LEFT JOIN dbo.SanPhamBanLe AS sp ON sp.MaHang = d.MaHang
LEFT JOIN dbo.GoiDichVu AS g ON g.MaHang = d.MaHang
WHERE d.MaHoaDon = @HD;
IF @Tong IS NULL THROW 51404, N''Đơn rỗng.'', 1;
SET @Giam = FLOOR(@Tong * @TyLe / 100);

UPDATE dbo.HoaDon
SET HinhThuc = N''Thẻ'', ThoiDiemThanhToan = @LucThu, TrangThai = N''Đã thanh toán'',
    GiamGiaTheoHang = @Giam
WHERE MaHoaDon = @HD AND TrangThai = N''Chưa thanh toán'' AND ThoiDiemThanhToan IS NULL;
IF @@ROWCOUNT <> 1 THROW 51404, N''Đơn đã xử lý.'', 1;

;WITH CanBan AS (
    SELECT d.MaHang, SUM(d.SoLuong) AS SL
    FROM dbo.ChiTietHoaDon AS d
    JOIN dbo.SanPhamBanLe AS sp ON sp.MaHang = d.MaHang
    WHERE d.MaHoaDon = @HD GROUP BY d.MaHang
)
UPDATE k SET SoLuongTon = k.SoLuongTon - b.SL
FROM dbo.TonKho AS k JOIN CanBan AS b ON b.MaHang = k.MaHang
WHERE k.MaCN = @MaCN AND k.SoLuongTon >= b.SL;
IF @@ROWCOUNT <> @SoSP THROW 51404, N''Thiếu hàng tại nơi bán.'', 1;

;WITH DonVi AS (
    SELECT d.STT, d.SoLuong, g.ThoiHan, 1 AS ThuTuGoi
    FROM dbo.ChiTietHoaDon AS d JOIN dbo.GoiDichVu AS g ON g.MaHang = d.MaHang
    WHERE d.MaHoaDon = @HD AND d.SoLuong > 0
    UNION ALL
    SELECT STT, SoLuong, ThoiHan, ThuTuGoi + 1 FROM DonVi WHERE ThuTuGoi < SoLuong
)
INSERT dbo.ChiTietGoi (MaHoaDon, STT, ThuTuGoi, NgayBatDau, NgayKetThuc)
SELECT @HD, STT, ThuTuGoi, @Ngay, DATEADD(month, ThoiHan, @Ngay) FROM DonVi;
IF @@ROWCOUNT <> @SoGoi THROW 51404, N''Số gói cấp không khớp.'', 1;

-- T20–T21. Cộng từng đơn đã thu, mỗi đơn trừ giảm hạng đúng một lần.
SELECT @HangCu = MaHangHoiVien FROM dbo.HoiVien WHERE MaNguoi = @MaHV;
;WITH Don AS (
    SELECT h.MaHoaDon,
           CONVERT(decimal(28,2), SUM(d.SoLuong * d.DonGiaBan - d.TienKhuyenMai))
               - h.GiamGiaTheoHang AS ThucThu
    FROM dbo.HoaDon AS h
    JOIN dbo.ChiTietHoaDon AS d ON d.MaHoaDon = h.MaHoaDon
    WHERE h.MaHV = @MaHV AND h.TrangThai = N''Đã thanh toán''
      AND h.ThoiDiemThanhToan >= DATEADD(month, -12, @Den) AND h.ThoiDiemThanhToan < @Den
    GROUP BY h.MaHoaDon, h.GiamGiaTheoHang
)
SELECT @ChiTieu = COALESCE(SUM(ThucThu), 0) FROM Don;

SELECT TOP (1) @HangMoi = MaHang FROM dbo.HangHoiVien
WHERE HanMuc <= @ChiTieu ORDER BY HanMuc DESC, MaHang;
IF @HangMoi IS NULL OR @HangCu IS NULL THROW 51414, N''Không xác định được hạng.'', 1;
IF @HangMoi <> @HangCu
    UPDATE dbo.HoiVien SET MaHangHoiVien = @HangMoi WHERE MaNguoi = @MaHV;

SELECT @MaHV AS MaHV, @ChiTieu AS ChiTieu12Thang,
       CONVERT(bigint, FLOOR(@ChiTieu / 100000)) AS DiemTrongKy,
       @HangCu AS HangCu, @HangMoi AS HangMoi, @Tong AS TongTien, @Giam AS GiamGiaTheoHang, @Tong - @Giam AS ThanhTien;';
DECLARE @KQ TABLE (MaHV varchar(20), ChiTieu decimal(28,2), Diem bigint, HangCu varchar(20), HangMoi varchar(20), Tong decimal(28,2), Giam decimal(18,2), Thu decimal(30,2));
DECLARE @Sql nvarchar(max), @Dau nvarchar(60), @BatDau datetime2(7), @Us bigint;
DECLARE @Mau TABLE (Ca int, Lan int, Us bigint, PRIMARY KEY(Ca, Lan));
DECLARE @DMV bit = ISNULL(HAS_PERMS_BY_NAME(NULL, NULL, 'VIEW SERVER PERFORMANCE STATE'), 0),
        @XML bit = ISNULL(HAS_PERMS_BY_NAME(DB_NAME(), 'DATABASE', 'SHOWPLAN'), 0);
DECLARE @Dem TABLE (Ca int, Moc int, KeHoach varbinary(64), ViTri int, PhienBan bigint,
                    TaoLuc datetime, SoLan bigint, CpuUs bigint, Doc bigint, SqlUs bigint);
IF @DMV = 0 PRINT N'Thiếu VIEW SERVER PERFORMANCE STATE. Chỉ đo thời gian tại phiên.';
IF @XML = 0 PRINT N'Thiếu SHOWPLAN. Vẫn trả kết quả và Messages.';

BEGIN TRY
    WHILE @Ca <= (SELECT COUNT(*) FROM @Bo)
    BEGIN
        SELECT @Ten = Ten, @DoiChieu = SoDong FROM @Bo WHERE Ca = @Ca;
        PRINT CONCAT(N'Q04 A • ', @Ten);
        -- Dấu riêng cho lần chạy và bộ tham số. Dùng lại cùng văn bản trong cả ca.
        SET @Dau = N'/*Q04-' + CONVERT(nvarchar(36), NEWID()) + N'*/';
        SET @Sql = @Dau + @NoiDung;
        SET @Lan = 1 - @LamNong;
        WHILE @Lan <= @N + 1
        BEGIN
            DELETE FROM @KQ;
            BEGIN TRANSACTION;
            INSERT dbo.HoaDon (MaHoaDon, NgayLap, GiamGiaTheoHang, HinhThuc, TrangThai,
                               ThoiDiemThanhToan, MaHV, MaNV)
            VALUES (@HD, @Ngay, 0, NULL, N'Chưa thanh toán', NULL, @MaHV, @MaNV);
            INSERT dbo.ChiTietHoaDon (MaHoaDon, STT, SoLuong, DonGiaBan, TienKhuyenMai, MaHang)
            SELECT @HD, v.STT, v.SL, m.GiaTien, 0, m.MaHang
            FROM (VALUES (1, 'G01', 2), (2, 'SP002', 1)) AS v(STT, MaHang, SL)
            JOIN dbo.MatHang AS m ON m.MaHang = v.MaHang
            WHERE @Ca = 1 OR v.MaHang = 'SP002';
            IF @@ROWCOUNT <> (3 - @Ca) THROW 51404, N'Thiếu mặt hàng mẫu.', 1;
            IF @Lan <= @N
            BEGIN
                -- Giữ kết quả nhỏ trong phiên để tránh gửi từng lượt về SSMS.
                SET @BatDau = SYSDATETIME();
                INSERT INTO @KQ EXEC sys.sp_executesql @Sql, N'@Ca int', @Ca = @Ca;
                SET @Us = DATEDIFF_BIG(microsecond, @BatDau, SYSDATETIME());
                IF (SELECT COUNT(*) FROM @KQ) <> @DoiChieu THROW 51500, N'Số dòng khác mẫu 2025.', 1;
                IF EXISTS (SELECT 1 FROM @KQ WHERE Thu <> CASE @Ca WHEN 1 THEN 8189000 ELSE 209000 END OR HangMoi <> CASE @Ca WHEN 1 THEN 'P' ELSE 'G' END) THROW 51504, N'Sai tiền thu hoặc hạng.', 1;
                IF (SELECT COUNT(*) FROM dbo.ChiTietGoi WHERE MaHoaDon=@HD) <> CASE @Ca WHEN 1 THEN 2 ELSE 0 END THROW 51504, N'Sai số gói.', 1;
            END
            ELSE
            BEGIN
                -- Tách phần thu kế hoạch khỏi mọi số đo. Một giao dịch có thể trả nhiều XML.
                SELECT N'Q04' AS MaQ, @Ca AS Ca, @Ten AS DoiChieu;
                SET STATISTICS IO ON;
                SET STATISTICS TIME ON;
                IF @XML = 1 SET STATISTICS XML ON;
                EXEC sys.sp_executesql @Sql, N'@Ca int', @Ca = @Ca;
                IF @XML = 1 SET STATISTICS XML OFF;
                SET STATISTICS TIME OFF;
                SET STATISTICS IO OFF;
                SELECT SoLuongTon FROM dbo.TonKho WHERE MaCN = @MaCN AND MaHang = 'SP002';
                SELECT * FROM dbo.ChiTietGoi WHERE MaHoaDon = @HD ORDER BY STT, ThuTuGoi;
            END;
            ROLLBACK TRANSACTION;
            IF @Lan BETWEEN 1 AND @N INSERT @Mau VALUES (@Ca, @Lan, @Us);

            -- Hai mốc ngoài vùng bấm giờ. Chỉ lấy các câu trong đúng lô đã đánh dấu.
            IF @DMV = 1 AND @Lan IN (0, @N)
                INSERT @Dem
                SELECT @Ca, @Lan, q.plan_handle, q.statement_start_offset, q.plan_generation_num,
                       q.creation_time, q.execution_count, q.total_worker_time,
                       q.total_logical_reads, q.total_elapsed_time
                FROM sys.dm_exec_query_stats AS q
                CROSS APPLY sys.dm_exec_sql_text(q.sql_handle) AS t
                WHERE CHARINDEX(@Dau, t.text) > 0;
            SET @Lan += 1;
        END;
        SET @Ca += 1;
    END;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF @XML = 1 SET STATISTICS XML OFF;
    SET STATISTICS TIME OFF;
    SET STATISTICS IO OFF;
    THROW;
END CATCH;

-- Nếu kế hoạch bị thay thế hoặc số lượt lệch, không công bố số liệu bộ đếm cho ca đó.
;WITH Chenh AS (
    SELECT Ca, KeHoach, ViTri, PhienBan, TaoLuc, COUNT(*) AS SoMoc,
           SUM(CASE WHEN Moc = @N THEN SoLan ELSE -SoLan END) AS Luot,
           SUM(CASE WHEN Moc = @N THEN CpuUs ELSE -CpuUs END) AS Cpu,
           SUM(CASE WHEN Moc = @N THEN Doc ELSE -Doc END) AS Trang,
           SUM(CASE WHEN Moc = @N THEN SqlUs ELSE -SqlUs END) AS ThoiGian
    FROM @Dem GROUP BY Ca, KeHoach, ViTri, PhienBan, TaoLuc
), Tai AS (
    SELECT Ca, SUM(Cpu) AS Cpu, SUM(Trang) AS Trang, SUM(ThoiGian) AS ThoiGian
    FROM Chenh GROUP BY Ca
    HAVING MIN(SoMoc) = 2 AND MAX(SoMoc) = 2 AND MAX(Luot) = @N
       AND SUM(CASE WHEN Luot IN (0, @N) THEN 0 ELSE 1 END) = 0
       AND MIN(Cpu) >= 0 AND MIN(Trang) >= 0 AND MIN(ThoiGian) >= 0
), Mau AS (
    SELECT Ca, Us,
           PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Us) OVER (PARTITION BY Ca) AS P50,
           PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY Us) OVER (PARTITION BY Ca) AS P95
    FROM @Mau
), TG AS (
    SELECT Ca, COUNT(*) AS N, AVG(CONVERT(decimal(19,3), Us)) AS TB,
           MIN(Us) AS Nho, MAX(Us) AS Lon, MAX(P50) AS P50, MAX(P95) AS P95
    FROM Mau GROUP BY Ca
)
SELECT N'Q04' AS MaQ, b.Ca, b.Ten, g.N AS SoLanDo,
       CONVERT(decimal(18,3), g.TB / 1000.0) AS AvgElapsed_ms,
       CONVERT(decimal(18,3), g.P50 / 1000.0) AS Median_ms,
       CONVERT(decimal(18,3), g.Nho / 1000.0) AS Min_ms,
       CONVERT(decimal(18,3), g.Lon / 1000.0) AS Max_ms,
       CASE WHEN g.N >= 40 THEN CONVERT(decimal(18,3), g.P95 / 1000.0) END AS P95_ms,
       CONVERT(decimal(18,3), t.Cpu / (1000.0 * g.N)) AS AvgCPU_ms,
       CONVERT(decimal(18,2), t.Trang * 1.0 / g.N) AS AvgLogicalReads,
       CONVERT(decimal(18,3), t.ThoiGian / (1000.0 * g.N)) AS AvgSql_ms,
       CASE WHEN @DMV = 0 THEN N'Thiếu quyền DMV' WHEN t.Ca IS NULL THEN N'Kiểm tra lại bộ đếm' ELSE N'OK' END AS BoDem
FROM TG AS g JOIN @Bo AS b ON b.Ca = g.Ca LEFT JOIN Tai AS t ON t.Ca = g.Ca
ORDER BY b.Ca;

SELECT N'Q04' AS MaQ, Ca, Lan, CONVERT(decimal(18,3), Us / 1000.0) AS Elapsed_ms
FROM @Mau ORDER BY Ca, Lan;
GO
