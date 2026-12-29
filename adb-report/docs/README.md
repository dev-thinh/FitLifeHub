# FitLife Hub · Hồ sơ thiết kế cơ sở dữ liệu

CSC12002 · 2627.ADB.01 · Đồ án nhóm trong 10 tuần

**Mô hình đã chốt** gồm 15 thực thể, 60 thuộc tính, 16 mối kết hợp và hai phân cấp. [Xem EERD](FitLifeHub-EERD.svg) hoặc [mở bản draw.io](FitLifeHub-EERD.drawio). Khi chuyển sang mức logic, mối kết hợp N:N giữa ChiNhanh và GoiDichVu tạo quan hệ thứ 16 là CungCap.

**[Lược đồ logic sau chuẩn hóa gồm 18 quan hệ](02-thiet-ke.md#luoc-do-co-so)**, với [18 khóa chính](02-thiet-ke.md#khoa-chinh) và [23 khóa ngoại](02-thiet-ke.md#khoa-ngoai). Từ ánh xạ ban đầu, việc tách HoaDon và LichHen tạo thêm NoiLapTheoNgay và KyDayTheoNgay. [Kết quả kiểm chứng](02-thiet-ke.md#danh-gia-chuan-hoa), thiết kế vật lý và ma trận truy xuất cùng dùng lược đồ 18 quan hệ.

[Đề gốc](2627-CSDLNC-DA.CLC.pdf) là căn cứ đối chiếu yêu cầu và thang điểm. Đã phân tích [14 truy vấn bản A](02-thiet-ke.md#q14) và lập [bảng ánh xạ tám kịch bản demo](02-thiet-ke.md#ung-dung). Chưa có mã ứng dụng hay kết quả khảo sát.

| Tài liệu | Nội dung cần xem |
|---|---|
| [01 · Phân tích](01-phan-tich.md) | [10 kịch bản](01-phan-tich.md#kich-ban), [5 vấn đề](01-phan-tich.md#van-de), [thông tin còn thiếu](01-phan-tich.md#gioi-han), [11 báo cáo](01-phan-tich.md#bao-cao) |
| [02 · Thiết kế](02-thiet-ke.md) | [Quan niệm](02-thiet-ke.md#eerd), [18 quan hệ](02-thiet-ke.md#luoc-do-co-so), [kiểm tra chuẩn hóa](02-thiet-ke.md#chuan-hoa), [vật lý](02-thiet-ke.md#vat-ly), [ứng dụng](02-thiet-ke.md#ung-dung) |
| [03 · Kế hoạch](03-ke-hoach.md) | [Đầu việc từng tuần](03-ke-hoach.md#tuan), [đối chứng và nghiệm thu](03-ke-hoach.md#do-kiem) |
| [Sổ Excel](FitLifeHub.xlsx) | Phân công, ước lượng tần suất, ma trận truy xuất và nhật ký thực nghiệm |

[Đối chiếu schema.sql](02-thiet-ke.md#schema) xác nhận 18 bảng, 83 cột, 18 PK và 23 FK. [Tải trọng và 14 phép đo](02-thiet-ke.md#workload) dùng giả định 365 ngày cho 12 chi nhánh.

## Trình diễn A và Final

[Dựng và kiểm tra hai database](../../optimized/demo/README.md) trên cùng SQL Server. Dùng [verify-pair.sql](../../optimized/demo/verify-pair.sql) trước khi ghi dữ liệu demo. Cả hai bản đã được kiểm tra metadata, mỗi bản có 18 bảng, 18 khóa chính và không có bảng tổng PA09. Việc đối chiếu nội dung từng bảng cần kết quả `PAIR_OK` tại thời điểm bắt đầu diễn tập.

| Database | Chỉ mục ngoài khóa chính | SQL nghiệp vụ |
|---|---:|---|
| FitLifeHub_A | 0 | Q01–Q14 gốc |
| FitLifeHub_Final | 12 | PA01–PA08 và PA10. Dùng [Q11 viết lại](../../optimized/PA07/Q11.sql) và 13 Q gốc, gồm Q04 và Q14 |

Giữ `FitLifeHub` làm nguồn. Các tệp benchmark có lệnh chuyển về nguồn, dữ liệu thử và vòng lặp đo. Khi tích hợp ứng dụng, chỉ lấy SQL nghiệp vụ và chọn kết nối trước khi mở giao dịch. Thu kế hoạch thực thi qua SSMS để kiểm tra chỉ mục thực dùng. Khi thử tranh chấp, hai phiên phải cùng dùng một database.

## Dữ liệu và thực nghiệm hiện tại

Kết quả nạp trong SSMS khớp [thống kê của bộ dữ liệu 2025](../../data/du-lieu-2025/thong-ke.json) ở cả 18 bảng, tổng cộng **8.883.493 dòng**. Thư mục `data/` được bỏ qua trong Git. Các đường dẫn dữ liệu bên dưới dành cho máy đã có bộ dữ liệu cục bộ.

| Thư mục từ gốc FitLifeHub | Nội dung |
|---|---|
| [data/](../../data/) | [Chương trình sinh và kiểm tra dữ liệu](../../data/sinh_du_lieu.py), dùng seed 2025 |
| [data/du-lieu-2025/](../../data/du-lieu-2025/) | 18 tệp TSV, số dòng từng bảng và [tập lệnh nạp](../../data/du-lieu-2025/nap-du-lieu.sql) dành cho CSDL trống |
| [baseline/](../../baseline/) | [14 tệp SQL độc lập](02-thiet-ke.md#q14) cho bản A trên lược đồ đã chuẩn hóa |
| [results/baseline/](../../results/baseline/) | Kết quả trước tối ưu (A), chia theo Q01–Q14. Đã lưu tệp đo và ảnh SSMS cho cả 14 truy vấn. |
| [results/optimized/](../../results/optimized/) | Minh chứng B theo PA và [kết quả tích hợp C](../../results/optimized/C/). Xem [cách lưu kết quả](03-ke-hoach.md#luu-minh-chung). |
| [adb-report/](../) | [Báo cáo chính](../main.pdf), nguồn LaTeX, hình và tài liệu thiết kế |

Bản A có 30 ca, 670 lượt đo. Bản B có 19 báo cáo truy vấn cho 10 cấu hình chính. Xem [kết quả và giới hạn đối chứng](02-thiet-ke.md#quyet-dinh-vat-ly). [Bản C đã chạy đủ 30 ca, 670 mẫu](04-ket-qua-ABC.md). Sau [đối chứng Q04 và Q14](04-ket-qua-ABC.md#doi-chung-pa09), [cấu hình demo](../../optimized/demo/README.md) giữ 18 bảng và 9 PA, loại PA09. Xem [đánh giá tác động lên mô hình](02-thiet-ke.md#quyet-dinh-sau-c), [thiết kế giao dịch](02-thiet-ke.md#giao-dich-demo) và [kế hoạch kiểm thử hai phiên](03-ke-hoach.md#demo).

## Cách đọc sổ chung

- **TanSuat** ghi K01–K10. **TruyVan** phân tích T01–T55, lấy số lượt theo mã K. Các hệ số và khối lượng khởi tạo là dữ liệu thử. Ghi nguồn khi thay bằng số quan sát.
- **MaTran** đánh dấu thêm, đọc, sửa, xóa trên 18 quan hệ ở mức logic. **BonTruyVan** tách TV01–TV04 của luồng vào và ra. Đây là góc nhìn chi tiết của K05–K06, tránh cộng lần nữa vào tải ngày.
- **HoSoTV** tổng hợp 55 thao tác theo ngày, giờ bình quân, giờ bận, số dòng đọc và ghi mỗi lần, thuộc tính truy xuất và mức ưu tiên. **TruyXuat** tách 166 dòng theo mã T, quan hệ và loại I/R/U/D.
- **TaiGio** giữ hai phiếu chi tiết TV02 và TV04. Xem tải theo kịch bản ở hàng 26–36, tải theo quan hệ ở hàng 41–59, thông số ở hàng 62–96 và 103–128, quy mô năm ở hàng 130–149, Q01–Q14 ở hàng 152–167, kiểm tra ở hàng 99–100 và 172–177. [Phân tích tải](02-thiet-ke.md#workload) giải thích cách tính và giới hạn số liệu.
- **CongViec** theo dõi mã A01–J03. **DoKiem** ghi các lần đo V1–V5, cấu hình, lỗi, kết quả so khớp và [ảnh thực thi trước và sau tối ưu trong SSMS](03-ke-hoach.md#ssms).

## Kết quả duyệt mức quan niệm

[DX01–DX07](02-thiet-ke.md#quy-tac-da-duyet) đã được duyệt. [Kiểm chứng theo giao dịch](02-thiet-ke.md#kiem-chung-quan-niem) ghi kết quả trên dữ liệu mẫu cho 10 kịch bản, đối chiếu 11 báo cáo và tách phần cần đo của 5 vấn đề bắt buộc.

ChiNhanh.SucChua cho phép [ước tính tỷ lệ lấp đầy](02-thiet-ke.md#lap-day). CungCap cho biết gói đang có tại mỗi chi nhánh. CheckIn ghi người và nơi vào nhưng chưa ghi thiết bị hoặc đơn vị gói đã dùng. Xem [những điều kiện cần xác nhận](01-phan-tich.md#gioi-han).

<a id="slides"></a>

## Slide và đầu việc liên quan

Số trang dưới đây tính từ trang PDF đầu tiên là 1. Một vài số in trên slide khác số trang PDF, đặc biệt ở chương 4.

| Tài liệu giảng viên | Nội dung áp dụng | Đầu việc |
|---|---|---|
| [Chương 3 · Enhanced ERD](slides/Chap03%20-%20Enhanced%20ERD.pdf) tr. 4–9, 17–25, 27–28 | Kế thừa, tính đầy đủ và loại trừ, thuộc tính phân loại, gom cụm thực thể | B01, B02 |
| [Chương 4 · Conceptual Design](slides/Chap04%20-%20Conceptual%20Design.pdf) tr. 12–26, 34–41, 51–63 | Khung nhìn người dùng, quy tắc nghiệp vụ, từ điển, duyệt mô hình theo giao dịch, lịch sử và đường nối mơ hồ | A01–B03 |
| [Chương 5 · Logical Design](slides/Chap05%20-%20Logical%20Design.pdf) tr. 8–26, 35–49 | Ánh xạ R1–R9, chuẩn hóa, kiểm tra toàn vẹn và kiểm tra lại yêu cầu | C01–C04 |
| [Chương 6 · Normalization](slides/Chap06%20-%20Normalization.pdf) tr. 16–28, 34–59, 67–75, 92–107, 110–119 | Bất thường, PTH, bao đóng, khóa, phủ tối thiểu, 1NF–BCNF, phân rã | C02, C03 |
| [Chương 7 · Physical Design](slides/Chap07%20-%20Physical%20Design.pdf) tr. 6–22, 23–32, 34–48 | Bảng, dữ liệu dẫn xuất, ràng buộc, phân tích giao dịch, chỉ mục, view, file, quyền, phân vùng và đo hiệu năng | D01–I03 |

Bài tập chương 7 tr. 48 dùng bốn yêu cầu truy xuất và phân tích chi tiết hai yêu cầu. Đó là mẫu luyện tập. Đề đồ án tr. 4 quy định 8–10 kịch bản liên quan, dữ liệu ít nhất 70.000 dòng **trên mỗi bảng chọn để minh họa chỉ mục**, cần chụp và giải thích kết quả trước–sau.
