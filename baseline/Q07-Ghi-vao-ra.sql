-- === Q07 | T24 thêm, T27 sửa • Ghi lượt vào và giờ ra ===
-- Bản A, SQL Server 2022. SSMS cửa sổ mới, tắt Include Actual Execution Plan, F5 toàn tệp.
-- Mỗi ca có 3 lượt làm nóng, 40 lượt đo và 1 lượt đối chiếu kèm XML. Bảng tổng hợp ở cuối.
-- Mỗi lần ghi đều hoàn tác. Nếu hủy giữa chừng, kiểm tra @@TRANCOUNT trước khi dùng lại phiên.
USE [FitLifeHub];
IF DB_NAME() <> N'FitLifeHub' OR DB_ID() <= 4 OR @@TRANCOUNT <> 0 OR (@@OPTIONS & 2) <> 0
    THROW 51400, N'Cần FitLifeHub và cửa sổ mới ở chế độ giao dịch tự động.', 1;
SET NOCOUNT ON;
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
SET XACT_ABORT ON;

DECLARE @N int = 40, @LamNong int = 3, @Ca int = 1, @Lan int, @Ten nvarchar(100), @DoiChieu int;
DECLARE @Bo TABLE (Ca int PRIMARY KEY, Ten nvarchar(100), SoDong int);
INSERT @Bo VALUES
    (1, N'Ghi giờ vào', 1),
    (2, N'Ghi giờ ra', 1);
DECLARE @MaHV varchar(20) = 'N000001', @MaCN varchar(20) = 'CN01',
        @MaCheckIn int = 900000001, @Vao datetime2(3) = '2025-12-31T20:30:00';
DECLARE @Ra datetime2(3) = '2025-12-31T21:30:00';
IF EXISTS (SELECT 1 FROM dbo.CheckIn WHERE MaHV=@MaHV
           AND (ThoiGianRa IS NULL OR (ThoiGianVao < @Ra AND ThoiGianRa > @Vao)))
    THROW 51506, N'Lượt thử không còn trống.', 1;
-- Nội dung duy nhất dùng cho cả lúc đo và khi lấy kế hoạch.
DECLARE @NoiDung nvarchar(max) = N'
DECLARE @MaHV varchar(20) = ''N000001'', @MaCN varchar(20) = ''CN01'',
        @MaCheckIn int = 900000001, @Vao datetime2(3) = ''2025-12-31T20:30:00'';
DECLARE @Ra datetime2(3) = ''2025-12-31T21:30:00'';

IF @Ca = 1
BEGIN
    INSERT dbo.CheckIn (MaCheckIn, ThoiGianVao, ThoiGianRa, MaHV, MaCN)
    VALUES (@MaCheckIn, @Vao, NULL, @MaHV, @MaCN);
END
ELSE
BEGIN
    UPDATE dbo.CheckIn SET ThoiGianRa = @Ra
    WHERE MaCheckIn = @MaCheckIn AND MaHV = @MaHV AND MaCN = @MaCN
      AND ThoiGianRa IS NULL AND ThoiGianVao < @Ra;
    IF @@ROWCOUNT <> 1 THROW 51507, N''Không đóng được lượt thử.'', 1;
END;';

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
        PRINT CONCAT(N'Q07 A • ', @Ten);
        -- Dấu riêng cho lần chạy và bộ tham số. Dùng lại cùng văn bản trong cả ca.
        SET @Dau = N'/*Q07-' + CONVERT(nvarchar(36), NEWID()) + N'*/';
        SET @Sql = @Dau + @NoiDung;
        SET @Lan = 1 - @LamNong;
        WHILE @Lan <= @N + 1
        BEGIN
            BEGIN TRANSACTION;
            IF @Ca = 2
            BEGIN
                INSERT dbo.CheckIn (MaCheckIn, ThoiGianVao, ThoiGianRa, MaHV, MaCN)
                VALUES (@MaCheckIn, @Vao, NULL, @MaHV, @MaCN);
            END;
            IF @Lan <= @N
            BEGIN
                -- Giữ kết quả nhỏ trong phiên để tránh gửi từng lượt về SSMS.
                SET @BatDau = SYSDATETIME();
                EXEC sys.sp_executesql @Sql, N'@Ca int', @Ca = @Ca;
                SET @Us = DATEDIFF_BIG(microsecond, @BatDau, SYSDATETIME());
                IF NOT EXISTS (SELECT 1 FROM dbo.CheckIn WHERE MaCheckIn=@MaCheckIn AND ((@Ca=1 AND ThoiGianRa IS NULL) OR (@Ca=2 AND ThoiGianRa=@Ra))) THROW 51507, N'Sai lượt tập.', 1;
            END
            ELSE
            BEGIN
                -- Tách phần thu kế hoạch khỏi mọi số đo. Một giao dịch có thể trả nhiều XML.
                SELECT N'Q07' AS MaQ, @Ca AS Ca, @Ten AS DoiChieu;
                SET STATISTICS IO ON;
                SET STATISTICS TIME ON;
                IF @XML = 1 SET STATISTICS XML ON;
                EXEC sys.sp_executesql @Sql, N'@Ca int', @Ca = @Ca;
                IF @XML = 1 SET STATISTICS XML OFF;
                SET STATISTICS TIME OFF;
                SET STATISTICS IO OFF;
                SELECT * FROM dbo.CheckIn WHERE MaCheckIn = @MaCheckIn;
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
SELECT N'Q07' AS MaQ, b.Ca, b.Ten, g.N AS SoLanDo,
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

SELECT N'Q07' AS MaQ, Ca, Lan, CONVERT(decimal(18,3), Us / 1000.0) AS Elapsed_ms
FROM @Mau ORDER BY Ca, Lan;
GO
