-- === Q03 | T07–T10 • Lập và sửa hóa đơn hỗn hợp ===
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
    (1, N'Lập đơn hai dòng', 3),
    (2, N'Lập và điều chỉnh dòng', 3);
DECLARE @HD varchar(20) = 'TEST-A-20251231', @MaHV varchar(20) = 'N034180',
        @MaNV varchar(20) = 'N000016', @MaCN varchar(20) = 'CN01', @Ngay date = '20251231';

-- Nội dung duy nhất dùng cho cả lúc đo và khi lấy kế hoạch.
DECLARE @NoiDung nvarchar(max) = N'
DECLARE @HD varchar(20) = ''TEST-A-20251231'', @MaHV varchar(20) = ''N034180'',
        @MaNV varchar(20) = ''N000016'', @MaCN varchar(20) = ''CN01'', @Ngay date = ''20251231'';

IF NOT EXISTS (
    SELECT 1 FROM dbo.CongTac
    WHERE MaNV = @MaNV AND MaCN = @MaCN AND NgayBatDau <= @Ngay
      AND (NgayKetThuc IS NULL OR @Ngay < NgayKetThuc)
) THROW 51403, N''Không có kỳ công tác phù hợp.'', 1;

IF NOT EXISTS (SELECT 1 FROM dbo.NoiLapTheoNgay WHERE MaNV = @MaNV AND NgayLap = @Ngay)
    INSERT dbo.NoiLapTheoNgay (MaNV, NgayLap, MaCN) VALUES (@MaNV, @Ngay, @MaCN);
IF NOT EXISTS (SELECT 1 FROM dbo.NoiLapTheoNgay
               WHERE MaNV = @MaNV AND NgayLap = @Ngay AND MaCN = @MaCN)
    THROW 51403, N''Nhân viên đã lập đơn tại nơi khác trong ngày.'', 1;

SELECT m.MaHang, m.TenHang, m.GiaTien, k.SoLuongTon
FROM dbo.MatHang AS m
LEFT JOIN dbo.TonKho AS k ON k.MaHang = m.MaHang AND k.MaCN = @MaCN
LEFT JOIN dbo.CungCap AS c ON c.MaHang = m.MaHang AND c.MaCN = @MaCN
WHERE m.MaHang IN (''G01'', ''SP002'', ''SP003'') AND (k.MaCN IS NOT NULL OR c.MaCN IS NOT NULL);

INSERT dbo.HoaDon (MaHoaDon, NgayLap, GiamGiaTheoHang, HinhThuc, TrangThai,
                   ThoiDiemThanhToan, MaHV, MaNV)
VALUES (@HD, @Ngay, 0, NULL, N''Chưa thanh toán'', NULL, @MaHV, @MaNV);
INSERT dbo.ChiTietHoaDon (MaHoaDon, STT, SoLuong, DonGiaBan, TienKhuyenMai, MaHang)
SELECT @HD, CASE WHEN MaHang = ''G01'' THEN 1 ELSE 2 END, 1, GiaTien, 0, MaHang
FROM dbo.MatHang WHERE MaHang IN (''G01'', ''SP002'');
IF @@ROWCOUNT <> 2 THROW 51403, N''Thiếu mặt hàng mẫu.'', 1;

IF @Ca = 2
BEGIN
UPDATE dbo.ChiTietHoaDon SET SoLuong = 2 WHERE MaHoaDon = @HD AND STT = 1;
DELETE FROM dbo.ChiTietHoaDon WHERE MaHoaDon = @HD AND STT = 2;
INSERT dbo.ChiTietHoaDon (MaHoaDon, STT, SoLuong, DonGiaBan, TienKhuyenMai, MaHang)
SELECT @HD, 2, 1, GiaTien, 0, MaHang FROM dbo.MatHang WHERE MaHang = ''SP002'';
END;';
DECLARE @KQ TABLE (MaHang varchar(20), TenHang nvarchar(100), GiaTien decimal(18,2), Ton int);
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
        PRINT CONCAT(N'Q03 A • ', @Ten);
        -- Dấu riêng cho lần chạy và bộ tham số. Dùng lại cùng văn bản trong cả ca.
        SET @Dau = N'/*Q03-' + CONVERT(nvarchar(36), NEWID()) + N'*/';
        SET @Sql = @Dau + @NoiDung;
        SET @Lan = 1 - @LamNong;
        WHILE @Lan <= @N + 1
        BEGIN
            DELETE FROM @KQ;
            BEGIN TRANSACTION;
            IF @Lan <= @N
            BEGIN
                -- Giữ kết quả nhỏ trong phiên để tránh gửi từng lượt về SSMS.
                SET @BatDau = SYSDATETIME();
                INSERT INTO @KQ EXEC sys.sp_executesql @Sql, N'@Ca int', @Ca = @Ca;
                SET @Us = DATEDIFF_BIG(microsecond, @BatDau, SYSDATETIME());
                IF (SELECT COUNT(*) FROM @KQ) <> @DoiChieu THROW 51500, N'Số dòng khác mẫu 2025.', 1;
                IF (SELECT COUNT(*) FROM dbo.ChiTietHoaDon WHERE MaHoaDon=@HD) <> 2 THROW 51503, N'Sai số dòng bán.', 1;
            END
            ELSE
            BEGIN
                -- Tách phần thu kế hoạch khỏi mọi số đo. Một giao dịch có thể trả nhiều XML.
                SELECT N'Q03' AS MaQ, @Ca AS Ca, @Ten AS DoiChieu;
                SET STATISTICS IO ON;
                SET STATISTICS TIME ON;
                IF @XML = 1 SET STATISTICS XML ON;
                EXEC sys.sp_executesql @Sql, N'@Ca int', @Ca = @Ca;
                IF @XML = 1 SET STATISTICS XML OFF;
                SET STATISTICS TIME OFF;
                SET STATISTICS IO OFF;
                SELECT * FROM dbo.ChiTietHoaDon WHERE MaHoaDon = @HD ORDER BY STT;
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
SELECT N'Q03' AS MaQ, b.Ca, b.Ten, g.N AS SoLanDo,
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

SELECT N'Q03' AS MaQ, Ca, Lan, CONVERT(decimal(18,3), Us / 1000.0) AS Elapsed_ms
FROM @Mau ORDER BY Ca, Lan;
GO
