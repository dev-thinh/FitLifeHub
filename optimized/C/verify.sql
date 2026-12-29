-- C / SSMS. Kiểm tra đối tượng và tổng PA09, không chạy Q01–Q14.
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

-- Cùng phạm vi với điều kiện chặn cài C (51801), kể cả biến thể B.
SELECT N'INDEX' AS Loai, OBJECT_SCHEMA_NAME(i.object_id) AS LuocDo,
       OBJECT_NAME(i.object_id) AS Bang, i.name AS DoiTuongConLai
FROM sys.indexes i WHERE i.name LIKE '[IU]X[_]PA[0-9][0-9][_]%'
UNION ALL
SELECT o.type_desc, SCHEMA_NAME(o.schema_id), NULL, o.name
FROM sys.objects o WHERE o.object_id=OBJECT_ID(N'dbo.PA09_ChiTieu')
UNION ALL
SELECT ds.type_desc, NULL, NULL, ds.name
FROM sys.data_spaces ds WHERE ds.name LIKE 'PS[_]PA10[_]%'
UNION ALL
SELECT N'PARTITION_FUNCTION', NULL, NULL, pf.name
FROM sys.partition_functions pf WHERE pf.name LIKE 'PF[_]PA10[_]%'
ORDER BY DoiTuongConLai;

IF (SELECT compatibility_level FROM sys.databases WHERE database_id=DB_ID()) < 160
    THROW 51800, N'PA07 cần compatibility level từ 160.', 1;
IF NOT EXISTS (
    SELECT 1 FROM sys.extended_properties
    WHERE class=1 AND major_id=OBJECT_ID(N'dbo.PA09_ChiTieu',N'U') AND minor_id=0
      AND name=N'FitLifeHub_C' AND CONVERT(nvarchar(50),value)=N'PA01-PA10-v1'
)
    THROW 51802, N'Chưa nhận diện được bản C. Xem lại install.sql.', 1;

DECLARE @Can TABLE (Bang sysname, ChiMuc sysname PRIMARY KEY, Khoa nvarchar(200),
                    DuyNhat bit, Loc bit, SoVung int);
INSERT @Can VALUES
('Nguoi','IX_PA01_SDT','SDT',0,1,1),
('Nguoi','IX_PA01_CCCD','CCCD',0,1,1),
('HoaDon','IX_PA02_B3','MaHV,TrangThai,ThoiDiemThanhToan',0,0,1),
('CheckIn','UX_PA03_CheckIn_OpenMember','MaHV',1,1,1),
('LichHen','IX_PA04_PT','MaNV,Ngay,GioBatDau',0,0,1),
('LichHen','IX_PA04_Ngay','Ngay,GioBatDau',0,0,1),
('LichHen','IX_PA05_Goi','MaHoaDon,STT,ThuTuGoi',0,1,1),
('HoaDon','IX_PA06_KyThu','TrangThai,ThoiDiemThanhToan',0,0,1),
('ChiTietHoaDon','IX_PA06_Goi','MaHang',0,0,1),
('LichHen','IX_PA08_HoaHong','TrangThai,Ngay',0,0,1),
('CheckIn','IX_PA10_CheckIn','ThoiGianVao',0,0,14),
('HoaDon','IX_PA10_HoaDon','ThoiDiemThanhToan',0,0,14);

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
    SELECT Bang,ChiMuc,Khoa,DuyNhat,Loc,SoVung FROM @Can
    EXCEPT
    SELECT Bang,ChiMuc,Khoa,DuyNhat,Loc,SoVung FROM @Co WHERE HopLe=1
)
    THROW 51804, N'Thiếu, thừa hoặc sai cấu hình chỉ mục C.', 1;

SELECT i.name AS ChiMuc,p.partition_number AS PhanVung,p.row_count AS SoDong,
       p.used_page_count*8 AS DaDung_KiB
FROM sys.dm_db_partition_stats p
JOIN sys.indexes i ON i.object_id=p.object_id AND i.index_id=p.index_id
WHERE i.name IN ('IX_PA10_CheckIn','IX_PA10_HoaDon')
ORDER BY i.name,p.partition_number;

-- Kiểm tra cả hội viên chưa có hóa đơn. Không đưa chi phí đối soát vào Q04/Q14.
DECLARE @Den datetime2(3)='20260101', @Lech bigint;
;WITH Don AS (
    SELECT h.MaHV,h.MaHoaDon,
        CONVERT(decimal(28,2),SUM(d.SoLuong*d.DonGiaBan-d.TienKhuyenMai))-h.GiamGiaTheoHang AS ThucThu
    FROM dbo.HoaDon h JOIN dbo.ChiTietHoaDon d ON d.MaHoaDon=h.MaHoaDon
    WHERE h.TrangThai=N'Đã thanh toán'
      AND h.ThoiDiemThanhToan>=DATEADD(month,-12,@Den) AND h.ThoiDiemThanhToan<@Den
    GROUP BY h.MaHV,h.MaHoaDon,h.GiamGiaTheoHang
), Goc AS (
    SELECT hv.MaNguoi,COALESCE(SUM(d.ThucThu),0) AS Tong
    FROM dbo.HoiVien hv LEFT JOIN Don d ON d.MaHV=hv.MaNguoi GROUP BY hv.MaNguoi
)
SELECT @Lech=COUNT_BIG(*) FROM Goc g FULL JOIN dbo.PA09_ChiTieu a ON g.MaNguoi=a.MaHV
WHERE g.MaNguoi IS NULL OR a.MaHV IS NULL OR a.TinhDen<>@Den OR a.TongChiTieu<>g.Tong;
IF @Lech<>0 OR NOT EXISTS (SELECT 1 FROM dbo.HoiVien)
    THROW 51805, N'Kiểm tra lại dữ liệu nguồn, mốc thời gian và tổng PA09.', 1;
SELECT N'C_OK' AS KetQua, @Lech AS SaiLechPA09, SUM(row_count) AS SoTongPA09,
       SUM(used_page_count)*8 AS PA09_KiB, (SELECT SUM(DaDung_KiB) FROM @Co) AS ChiMuc_KiB
FROM sys.dm_db_partition_stats WHERE object_id=OBJECT_ID(N'dbo.PA09_ChiTieu') AND index_id=1;
