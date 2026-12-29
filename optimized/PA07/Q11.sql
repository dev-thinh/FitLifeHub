-- ⭐ PA07 · Ưu tiên chạy trước trong giai đoạn B.
-- === Q11 | T41 • Lượt đến và tỷ lệ lấp đầy từng khung giờ trong tháng ===
-- PA07, SQL Server 2022. SSMS cửa sổ mới, tắt Include Actual Execution Plan, F5 toàn tệp.
-- Mỗi ca có 2 lượt làm nóng, 10 lượt đo và 1 lượt đối chiếu kèm XML. Bảng tổng hợp ở cuối.
USE [FitLifeHub];
IF DB_NAME() <> N'FitLifeHub' OR DB_ID() <= 4 OR @@TRANCOUNT <> 0 OR (@@OPTIONS & 2) <> 0
    THROW 51400, N'Cần FitLifeHub và cửa sổ mới ở chế độ giao dịch tự động.', 1;
IF (SELECT compatibility_level FROM sys.databases WHERE database_id=DB_ID()) < 160
    THROW 51707, N'PA07 dùng GENERATE_SERIES, cần SQL Server 2022 với compatibility level 160.', 1;
SET NOCOUNT ON;
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

DECLARE @N int = 10, @LamNong int = 2, @Ca int = 1, @Lan int, @Ten nvarchar(100), @DoiChieu int;
DECLARE @Bo TABLE (Ca int PRIMARY KEY, Ten nvarchar(100), SoDong int);
INSERT @Bo VALUES
    (1, N'CN01 • tháng 06', 18),
    (2, N'CN12 • tháng 06', 18);

-- Nội dung duy nhất dùng cho cả lúc đo và khi lấy kế hoạch.
DECLARE @NoiDung nvarchar(max) = N'
DECLARE @MaCN varchar(20) = CASE @Ca WHEN 1 THEN ''CN01'' ELSE ''CN12'' END, @Tu date = ''20250601'';
DECLARE @Den date = DATEADD(month, 1, @Tu);

 ;WITH Khung AS (
    -- Cắt từng khung giờ theo giờ hoạt động, giữ cả khung không có lượt đến.
    SELECT v.Gio, cn.SucChua,
           CASE WHEN v.Gio * 3600 > t.Mo THEN v.Gio * 3600 ELSE t.Mo END AS Dau,
           CASE WHEN (v.Gio + 1) * 3600 < t.Dong THEN (v.Gio + 1) * 3600 ELSE t.Dong END AS Cuoi
    FROM dbo.ChiNhanh AS cn
    CROSS JOIN (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),
                       (12),(13),(14),(15),(16),(17),(18),(19),(20),(21),(22),(23)) AS v(Gio)
    CROSS APPLY (VALUES (DATEDIFF(second, CAST(''00:00'' AS time), cn.GioMo),
                         DATEDIFF(second, CAST(''00:00'' AS time), cn.GioDong))) AS t(Mo, Dong)
    WHERE cn.MaCN = @MaCN AND v.Gio * 3600 < t.Dong AND (v.Gio + 1) * 3600 > t.Mo
), Luot AS (
    SELECT MaCheckIn, MaHV, ThoiGianVao, ThoiGianRa
    FROM dbo.CheckIn
    WHERE MaCN = @MaCN AND ThoiGianVao < @Den
      AND (ThoiGianRa > @Tu OR (ThoiGianRa IS NULL AND ThoiGianVao >= @Tu))
), Giao AS (
    SELECT a.D, k.Gio, l.MaHV, l.MaCheckIn,
           CASE WHEN l.ThoiGianVao >= t.TuGio THEN 1 ELSE 0 END AS LuotDen,
           CASE WHEN l.ThoiGianRa IS NULL THEN 1 ELSE 0 END AS ThieuGioRa,
           CASE WHEN l.ThoiGianVao > t.TuGio THEN l.ThoiGianVao ELSE t.TuGio END AS Vao,
           CASE WHEN l.ThoiGianRa IS NULL THEN NULL
                WHEN l.ThoiGianRa < t.DenGio THEN l.ThoiGianRa ELSE t.DenGio END AS Ra
    FROM Luot AS l
    CROSS APPLY (VALUES (
        CASE WHEN l.ThoiGianVao < @Tu THEN 0 ELSE DATEDIFF(hour,@Tu,l.ThoiGianVao) END,
        DATEDIFF(hour,@Tu,COALESCE(l.ThoiGianRa,l.ThoiGianVao))
    )) AS h(Dau,Cuoi)
    -- Sinh đúng các giờ có thể giao lượt, giới hạn trong tháng đang xét.
    CROSS APPLY GENERATE_SERIES(h.Dau,
        CASE WHEN h.Cuoi >= DATEDIFF(hour,@Tu,@Den) THEN DATEDIFF(hour,@Tu,@Den)-1 ELSE h.Cuoi END, 1) AS so
    JOIN Khung AS k ON k.Gio = so.value % 24
    CROSS APPLY (VALUES (DATEADD(day,so.value / 24,@Tu))) AS a(D)
    CROSS APPLY (VALUES (DATEADD(second, k.Dau, CONVERT(datetime2(3), a.D)),
                         DATEADD(second, k.Cuoi, CONVERT(datetime2(3), a.D)))) AS t(TuGio, DenGio)
    WHERE l.ThoiGianVao < t.DenGio
      AND (l.ThoiGianRa > t.TuGio OR (l.ThoiGianRa IS NULL AND l.ThoiGianVao >= t.TuGio))
), Moc AS (
    -- Với cùng hội viên và khung, chỉ cộng phần vượt quá giờ ra lớn nhất trước đó.
    SELECT *, MAX(Ra) OVER (PARTITION BY D, Gio, MaHV ORDER BY Vao, MaCheckIn
                            ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS DaTinhDen
    FROM Giao
), Tong AS (
    SELECT Gio, SUM(LuotDen) AS SoLuot, SUM(ThieuGioRa) AS SoLuotMo,
           SUM(CASE WHEN Ra IS NULL OR Ra <= DaTinhDen THEN CONVERT(bigint, 0)
                    ELSE DATEDIFF_BIG(millisecond, CASE WHEN DaTinhDen > Vao THEN DaTinhDen ELSE Vao END, Ra)
               END) AS TongMs
    FROM Moc GROUP BY Gio
)
SELECT @MaCN AS MaCN, k.Gio AS GioBatDau, COALESCE(t.SoLuot, 0) AS SoLuotDen,
       COALESCE(t.SoLuotMo, 0) AS LuotThieuGioRa,
       CONVERT(decimal(18,2), COALESCE(t.TongMs, 0) / 60000.0) AS PhutHienDien,
       CONVERT(decimal(12,2), 100.0 * COALESCE(t.TongMs, 0) /
           NULLIF(1000.0 * k.SucChua * (k.Cuoi - k.Dau) * DATEDIFF(day, @Tu, @Den), 0)) AS TyLeLapDayPct
FROM Khung AS k LEFT JOIN Tong AS t ON t.Gio = k.Gio
ORDER BY k.Gio;';
DECLARE @KQ TABLE (MaCN varchar(20), Gio int, Den int, Mo int, Phut decimal(18,2), TyLe decimal(12,2));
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
        PRINT CONCAT(N'Q11 PA07 • ', @Ten);
        -- Dấu riêng cho lần chạy và bộ tham số. Dùng lại cùng văn bản trong cả ca.
        SET @Dau = N'/*Q11-' + CONVERT(nvarchar(36), NEWID()) + N'*/';
        SET @Sql = @Dau + @NoiDung;
        SET @Lan = 1 - @LamNong;
        WHILE @Lan <= @N + 1
        BEGIN
            DELETE FROM @KQ;
            IF @Lan <= @N
            BEGIN
                -- Giữ kết quả nhỏ trong phiên để tránh gửi từng lượt về SSMS.
                SET @BatDau = SYSDATETIME();
                INSERT INTO @KQ EXEC sys.sp_executesql @Sql, N'@Ca int', @Ca = @Ca;
                SET @Us = DATEDIFF_BIG(microsecond, @BatDau, SYSDATETIME());
                IF (SELECT COUNT(*) FROM @KQ) <> @DoiChieu THROW 51500, N'Số dòng khác mẫu 2025.', 1;
            END
            ELSE
            BEGIN
                -- Tách phần thu kế hoạch khỏi mọi số đo. Một giao dịch có thể trả nhiều XML.
                SELECT N'Q11' AS MaQ, @Ca AS Ca, @Ten AS DoiChieu;
                SET STATISTICS IO ON;
                SET STATISTICS TIME ON;
                IF @XML = 1 SET STATISTICS XML ON;
                EXEC sys.sp_executesql @Sql, N'@Ca int', @Ca = @Ca;
                IF @XML = 1 SET STATISTICS XML OFF;
                SET STATISTICS TIME OFF;
                SET STATISTICS IO OFF;
            END;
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
SELECT N'Q11' AS MaQ, b.Ca, b.Ten, g.N AS SoLanDo,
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

SELECT N'Q11' AS MaQ, Ca, Lan, CONVERT(decimal(18,3), Us / 1000.0) AS Elapsed_ms
FROM @Mau ORDER BY Ca, Lan;
GO
