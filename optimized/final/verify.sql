-- Kiểm tra cấu hình demo, không chạy benchmark.
USE [FitLifeHub];
IF DB_NAME() <> N'FitLifeHub' OR DB_ID() <= 4 OR @@TRANCOUNT <> 0 OR (@@OPTIONS & 2) <> 0
    THROW 51803, N'Mở cửa sổ mới ở chế độ tự động xác nhận.', 1;
SET NOCOUNT ON;
SELECT SYSDATETIMEOFFSET() AS ThoiDiem, @@SERVERNAME AS MayChu, DB_NAME() AS CSDL,
       SERVERPROPERTY('Edition') AS PhienBan, SERVERPROPERTY('ProductVersion') AS BanDung,
       compatibility_level, is_read_committed_snapshot_on,
       HAS_PERMS_BY_NAME(DB_NAME(),'DATABASE','SHOWPLAN') AS CoShowplan,
       HAS_PERMS_BY_NAME(NULL,NULL,'VIEW SERVER PERFORMANCE STATE') AS CoBoDem
FROM sys.databases WHERE database_id=DB_ID();
SELECT name,value_in_use FROM sys.configurations
WHERE name IN ('max degree of parallelism','cost threshold for parallelism','max server memory (MB)');
SELECT name,value FROM sys.database_scoped_configurations WHERE name='MAXDOP';

IF (SELECT COUNT(*) FROM sys.tables WHERE schema_id=SCHEMA_ID(N'dbo') AND is_ms_shipped=0) <> 18
   OR EXISTS (
       SELECT 1 FROM (VALUES
         (N'Nguoi'),(N'HangHoiVien'),(N'HoiVien'),(N'NhanVien'),(N'ChiNhanh'),(N'CongTac'),
         (N'MatHang'),(N'GoiDichVu'),(N'SanPhamBanLe'),(N'TonKho'),(N'CungCap'),(N'NoiLapTheoNgay'),
         (N'HoaDon'),(N'ChiTietHoaDon'),(N'ChiTietGoi'),(N'CheckIn'),(N'KyDayTheoNgay'),(N'LichHen')
       ) AS b(Ten) WHERE OBJECT_ID(N'dbo.'+b.Ten,N'U') IS NULL
   )
    THROW 51900, N'Cần đúng 18 bảng nghiệp vụ dbo trên bản sao FitLifeHub dành cho demo.', 1;

IF OBJECT_ID(N'dbo.PA09_ChiTieu') IS NOT NULL OR NOT EXISTS (
    SELECT 1 FROM sys.extended_properties e
    JOIN sys.indexes i ON i.object_id=e.major_id AND i.index_id=e.minor_id
    WHERE e.class=7 AND i.object_id=OBJECT_ID(N'dbo.HoaDon') AND i.name=N'IX_PA02_B3'
      AND e.name=N'FitLifeHub_Final' AND CONVERT(nvarchar(50),e.value)=N'PA01-08-10-v1'
)
    THROW 51901, N'Sai cấu hình hoặc thiếu dấu cài final trên IX_PA02_B3. Kiểm tra trước khi tiếp tục.', 1;

IF (SELECT compatibility_level FROM sys.databases WHERE database_id=DB_ID()) < 160
    THROW 51800, N'PA07 cần compatibility level từ 160.', 1;
DECLARE @Can TABLE (Bang sysname, ChiMuc sysname PRIMARY KEY, Khoa nvarchar(200),
                    DuyNhat bit, Loc bit, SoVung int, CotKem nvarchar(500), DieuKien nvarchar(500));
INSERT @Can VALUES
('Nguoi','IX_PA01_SDT','SDT',0,1,1,NULL,N'([SDT] IS NOT NULL)'),
('Nguoi','IX_PA01_CCCD','CCCD',0,1,1,NULL,N'([CCCD] IS NOT NULL)'),
('HoaDon','IX_PA02_B3','MaHV,TrangThai,ThoiDiemThanhToan',0,0,1,N'GiamGiaTheoHang',NULL),
('CheckIn','UX_PA03_CheckIn_OpenMember','MaHV',1,1,1,N'ThoiGianRa,ThoiGianVao,MaCN',N'([ThoiGianRa] IS NULL)'),
('LichHen','IX_PA04_PT','MaNV,Ngay,GioBatDau',0,0,1,N'GioKetThuc,TrangThai',NULL),
('LichHen','IX_PA04_Ngay','Ngay,GioBatDau',0,0,1,N'GioKetThuc,TrangThai,MaNV,MaHoaDon,STT,ThuTuGoi',NULL),
('LichHen','IX_PA05_Goi','MaHoaDon,STT,ThuTuGoi',0,1,1,NULL,N'([TrangThai]=N''Đã hoàn thành'')'),
('HoaDon','IX_PA06_KyThu','TrangThai,ThoiDiemThanhToan',0,0,1,N'MaNV,NgayLap,GiamGiaTheoHang',NULL),
('ChiTietHoaDon','IX_PA06_Goi','MaHang',0,0,1,N'SoLuong,DonGiaBan,TienKhuyenMai',NULL),
('LichHen','IX_PA08_HoaHong','TrangThai,Ngay',0,0,1,N'MaNV,TienHoaHong',NULL),
('CheckIn','IX_PA10_CheckIn','ThoiGianVao',0,0,14,N'MaCN,ThoiGianRa,MaHV',NULL),
('HoaDon','IX_PA10_HoaDon','ThoiDiemThanhToan',0,0,14,N'TrangThai,MaNV,NgayLap,GiamGiaTheoHang',NULL);

DECLARE @Co TABLE (Bang sysname, ChiMuc sysname, Khoa nvarchar(500), CotKem nvarchar(500) NULL,
    DuyNhat bit, Loc bit, DieuKien nvarchar(max) NULL, SoVung int, SoDong bigint, DaDung_KiB bigint,
    SoDo sysname NULL, Ham sysname NULL, HopLe bit);
INSERT @Co
SELECT t.name,i.name,k.Khoa,k.CotKem,i.is_unique,i.has_filter,i.filter_definition,
       d.SoVung,d.SoDong,d.KiB,ps.name,pf.name,
       CASE WHEN i.type=2 AND i.is_disabled=0 AND i.is_hypothetical=0
              AND (d.SoVung=1 OR (ps.name='PS_PA10_'+t.name AND pf.name='PF_PA10_'+t.name
                   AND pf.boundary_value_on_right=1 AND pf.fanout=14))
            THEN 1 ELSE 0 END
FROM sys.indexes i JOIN sys.tables t ON t.object_id=i.object_id
LEFT JOIN sys.partition_schemes ps ON ps.data_space_id=i.data_space_id
LEFT JOIN sys.partition_functions pf ON pf.function_id=ps.function_id
CROSS APPLY (
    SELECT STRING_AGG(CASE WHEN ic.key_ordinal>0 THEN c.name END,',')
               WITHIN GROUP (ORDER BY ic.key_ordinal,ic.index_column_id) AS Khoa,
           STRING_AGG(CASE WHEN ic.is_included_column=1 THEN c.name END,',')
               WITHIN GROUP (ORDER BY ic.key_ordinal,ic.index_column_id) AS CotKem
    FROM sys.index_columns ic JOIN sys.columns c
      ON c.object_id=ic.object_id AND c.column_id=ic.column_id
    WHERE ic.object_id=i.object_id AND ic.index_id=i.index_id
) k
CROSS APPLY (
    SELECT COUNT(*) AS SoVung,SUM(row_count) AS SoDong,SUM(used_page_count)*8 AS KiB
    FROM sys.dm_db_partition_stats
    WHERE object_id=i.object_id AND index_id=i.index_id
) d
WHERE t.schema_id=SCHEMA_ID('dbo') AND i.name LIKE '[IU]X[_]PA[0-9][0-9][_]%';

SELECT * FROM @Co ORDER BY ChiMuc;
IF (SELECT COUNT(*) FROM @Co)<>12 OR EXISTS (
    SELECT Bang,ChiMuc,Khoa,DuyNhat,Loc,SoVung,CotKem,DieuKien FROM @Can
    EXCEPT
    SELECT Bang,ChiMuc,Khoa,DuyNhat,Loc,SoVung,CotKem,DieuKien FROM @Co WHERE HopLe=1
)
    THROW 51804, N'Thiếu, thừa hoặc sai cấu hình chỉ mục final.', 1;

SELECT i.name AS ChiMuc,p.partition_number AS PhanVung,p.row_count AS SoDong,
       p.used_page_count*8 AS DaDung_KiB
FROM sys.dm_db_partition_stats p
JOIN sys.indexes i ON i.object_id=p.object_id AND i.index_id=p.index_id
WHERE i.name IN ('IX_PA10_CheckIn','IX_PA10_HoaDon')
ORDER BY i.name,p.partition_number;

IF EXISTS (
    SELECT 1 FROM sys.partition_functions pf
    JOIN sys.partition_range_values rv ON rv.function_id=pf.function_id
    WHERE pf.name IN ('PF_PA10_CheckIn','PF_PA10_HoaDon')
      AND (rv.value IS NULL OR CONVERT(datetime2(7),rv.value)
           <> DATEADD(month,rv.boundary_id-1,CONVERT(datetime2(7),'20250101')))
)
    THROW 51902, N'Sai biên phân vùng tháng PA10.', 1;
SELECT N'FINAL_OK' AS KetQua, COUNT(*) AS SoChiMuc, SUM(DaDung_KiB) AS DaDung_KiB
FROM @Co;
