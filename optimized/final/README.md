# Cài final độc lập trên FitLifeHub · 18 bảng, 9 PA

Các script trong thư mục này dùng `USE [FitLifeHub]` kể cả khi chọn database khác trên thanh công cụ SSMS. Để trình diễn với hai database, dùng [hướng dẫn A và Final](../demo/README.md). Nếu đã có hai bản, dùng [verify-pair.sql](../demo/verify-pair.sql). Giữ nguyên nguồn C trong quy trình hai database.

Giữ 12 chỉ mục của C, gồm PA02/B3 và PA03/B2. PA10 phân vùng hai chỉ mục theo tháng năm 2025. PA07 dùng SQL viết lại. [Đối chứng PA09](../../adb-report/docs/04-ket-qua-ABC.md#doi-chung-pa09) là căn cứ chọn tính chi tiêu từ hóa đơn.

## Chạy trong SSMS

Mỗi bước chạy toàn tệp bằng F5 trong cửa sổ mới trên bản sao FitLifeHub dành cho demo. Dừng khi có lỗi. Dùng SQL Server 2022 trở lên, mức tương thích từ 160.

1. **Nếu đang ở C**, kiểm tra [C/verify.sql](../C/verify.sql) báo `C_OK`, rồi chạy [C/rollback.sql](../C/rollback.sql). Bước này xóa bảng tổng thử PA09 và gỡ các chỉ mục cùng phân vùng C. Giữ nguyên 18 bảng nghiệp vụ. Không xóa riêng bảng PA09 vì dấu cài C nằm trên đó. Nếu đã có 18 bảng sạch, bỏ qua bước này.
2. Chạy [check-space.sql](../C/check-space.sql). Kiểm tra không còn đối tượng PA, không có giao dịch mở và còn dung lượng cho chỉ mục, sắp xếp và log. Nếu có bản B, dùng đúng script gỡ trong [danh sách PA](../README.md).
3. Chạy [install.sql](install.sql) một lần. Chờ `FINAL_INSTALLED`. Script từ chối cài chồng. Nếu gặp lỗi 1105, kiểm tra dung lượng trước khi thử lại.
4. Chạy [verify.sql](verify.sql). Cần `FINAL_OK`, 12 chỉ mục và 14 phân vùng cho mỗi chỉ mục PA10. Script kiểm tra tên 18 bảng dbo, dấu cài trên IX_PA02_B3, khóa chỉ mục, cột kèm, điều kiện lọc và biên tháng. Nếu định dạng điều kiện lọc khác bản đo, so cột DieuKien với DDL trước khi kết luận.

## Dùng trong ứng dụng

Tham chiếu [Q04](../../baseline/Q04-Thanh-toan.sql), [Q14](../../baseline/Q14-Xet-hang.sql) và 11 Q khác trong [baseline](../../baseline/). Riêng Q11 lấy [bản PA07](../PA07/Q11.sql). Chỉ dùng phần SQL nghiệp vụ với tham số thực. Các tệp đo có dữ liệu thử, vòng lặp và hoàn tác, không dùng nguyên tệp làm giao dịch ứng dụng.

Không cần đo lại Q01–Q14 để xác nhận cài đặt. Bước tiếp theo là kiểm thử giao dịch đồng thời theo [kịch bản demo](../../adb-report/docs/02-thiet-ke.md#ung-dung).

## Khi cần gỡ

Chạy [rollback.sql](rollback.sql) của thư mục này để gỡ cấu hình final. Script kiểm tra dấu cài, gỡ 12 chỉ mục và hai cặp scheme/function PA10 trong một giao dịch. Không dùng để gỡ B hoặc C.
