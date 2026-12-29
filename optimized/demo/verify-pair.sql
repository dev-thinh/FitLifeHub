-- Chạy khi đã có đủ hai bản, trước khi ứng dụng ghi dữ liệu.
USE [FitLifeHub_Final];
SET NOCOUNT ON;
IF DB_NAME()<>N'FitLifeHub_Final' OR DB_ID(N'FitLifeHub_A') IS NULL
   OR @@TRANCOUNT<>0 OR (@@OPTIONS & 2)<>0
    THROW 52010, N'Cần hai database demo và cửa sổ SSMS mới.', 1;

SELECT name,compatibility_level,collation_name,is_read_committed_snapshot_on,snapshot_isolation_state_desc
FROM sys.databases WHERE name IN (N'FitLifeHub_A',N'FitLifeHub_Final');
IF EXISTS (
    SELECT compatibility_level,collation_name,is_read_committed_snapshot_on,snapshot_isolation_state
    FROM sys.databases WHERE name=N'FitLifeHub_A'
    EXCEPT
    SELECT compatibility_level,collation_name,is_read_committed_snapshot_on,snapshot_isolation_state
    FROM sys.databases WHERE name=DB_NAME() AND compatibility_level>=160
) THROW 52011, N'Khác cấu hình database hoặc mức tương thích dưới 160.', 1;

IF EXISTS (SELECT 1 FROM FitLifeHub_A.sys.indexes i JOIN FitLifeHub_A.sys.tables t ON t.object_id=i.object_id
           WHERE t.is_ms_shipped=0 AND i.type>0 AND i.is_primary_key=0)
   OR EXISTS (SELECT 1 FROM FitLifeHub_A.sys.partition_functions WHERE name LIKE 'PF[_]PA10[_]%')
   OR EXISTS (SELECT 1 FROM FitLifeHub_A.sys.partition_schemes WHERE name LIKE 'PS[_]PA10[_]%')
    THROW 52012, N'Bản A còn chỉ mục ngoài khóa chính hoặc phân vùng PA10.', 1;

DECLARE @Index TABLE (Bang sysname, Ten sysname PRIMARY KEY, SoVung int);
INSERT @Index VALUES
('Nguoi','IX_PA01_SDT',1),('Nguoi','IX_PA01_CCCD',1),('HoaDon','IX_PA02_B3',1),
('CheckIn','UX_PA03_CheckIn_OpenMember',1),('LichHen','IX_PA04_PT',1),
('LichHen','IX_PA04_Ngay',1),('LichHen','IX_PA05_Goi',1),('HoaDon','IX_PA06_KyThu',1),
('ChiTietHoaDon','IX_PA06_Goi',1),('LichHen','IX_PA08_HoaHong',1),
('CheckIn','IX_PA10_CheckIn',14),('HoaDon','IX_PA10_HoaDon',14);
DECLARE @Thuc TABLE (Bang sysname, Ten sysname, SoVung int);
INSERT @Thuc
SELECT t.name,i.name,COUNT(*)
FROM sys.tables t JOIN sys.indexes i ON i.object_id=t.object_id
JOIN sys.partitions p ON p.object_id=i.object_id AND p.index_id=i.index_id
WHERE t.schema_id=SCHEMA_ID(N'dbo') AND i.type=2 AND i.is_disabled=0 AND i.is_hypothetical=0
  AND (i.name<>'UX_PA03_CheckIn_OpenMember' OR (i.is_unique=1 AND i.has_filter=1))
GROUP BY t.name,i.name;
SELECT * FROM @Thuc ORDER BY Ten;
IF (SELECT COUNT(*) FROM @Thuc)<>12 OR EXISTS (SELECT * FROM @Index EXCEPT SELECT * FROM @Thuc)
    THROW 52013, N'Kiểm tra lại 12 chỉ mục và số phân vùng của Final.', 1;

DECLARE @Bang TABLE (Ten sysname PRIMARY KEY, DaKiem bit DEFAULT 0, SoDong bigint);
INSERT @Bang(Ten) VALUES
('Nguoi'),('HangHoiVien'),('HoiVien'),('NhanVien'),('ChiNhanh'),('CongTac'),
('MatHang'),('GoiDichVu'),('SanPhamBanLe'),('TonKho'),('CungCap'),('NoiLapTheoNgay'),
('HoaDon'),('ChiTietHoaDon'),('ChiTietGoi'),('CheckIn'),('KyDayTheoNgay'),('LichHen');
IF (SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped=0 AND schema_id=SCHEMA_ID('dbo'))<>18
   OR (SELECT COUNT(*) FROM FitLifeHub_A.sys.tables WHERE is_ms_shipped=0 AND schema_id=SCHEMA_ID('dbo'))<>18
   OR EXISTS (SELECT 1 FROM @Bang WHERE OBJECT_ID(N'FitLifeHub_A.dbo.'+Ten,N'U') IS NULL
                                    OR OBJECT_ID(N'dbo.'+Ten,N'U') IS NULL)
    THROW 52014, N'Cần đủ 18 bảng nghiệp vụ ở mỗi bản.', 1;

-- Hai bản từ cùng backup có cùng thứ tự cột và khóa chính.
-- Đối chiếu hai chiều theo quy tắc so sánh của SQL Server, chỉ đọc dữ liệu.
DECLARE @ten sysname, @a nvarchar(256), @f nvarchar(256), @sql nvarchar(max), @n bigint;
WHILE EXISTS (SELECT 1 FROM @Bang WHERE DaKiem=0)
BEGIN
    SELECT TOP (1) @ten=Ten FROM @Bang WHERE DaKiem=0 ORDER BY Ten;
    SET @a=N'FitLifeHub_A.dbo.'+QUOTENAME(@ten);
    SET @f=N'FitLifeHub_Final.dbo.'+QUOTENAME(@ten);
    SET @sql=N'SELECT @n=COUNT_BIG(*) FROM '+@f+N';
      IF @n<>(SELECT COUNT_BIG(*) FROM '+@a+N')
        OR EXISTS (SELECT * FROM '+@a+N' EXCEPT SELECT * FROM '+@f+N')
        OR EXISTS (SELECT * FROM '+@f+N' EXCEPT SELECT * FROM '+@a+N')
        SET @n=-1;';
    EXEC sys.sp_executesql @sql,N'@n bigint OUTPUT',@n=@n OUTPUT;
    IF @n=-1
    BEGIN
        SELECT @ten AS BangLech;
        THROW 52015, N'Dữ liệu đã lệch. Không so sánh hiệu năng trên hai trạng thái này.', 1;
    END;
    UPDATE @Bang SET DaKiem=1,SoDong=@n WHERE Ten=@ten;
END;
SELECT Ten,SoDong FROM @Bang ORDER BY Ten;
SELECT N'PAIR_OK' AS KetQua, 18 AS SoBangMoiBan, 0 AS ChiMucBoSung_A, 12 AS ChiMucBoSung_Final;
