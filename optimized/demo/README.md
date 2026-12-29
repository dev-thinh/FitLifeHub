# Demo đối chứng trên hai database

Ứng dụng chỉ kết nối hai đích trên cùng SQL Server. Giữ riêng `FitLifeHub` đã cài C hoặc final làm nguồn phục hồi. Nguồn và hai bản demo cùng tồn tại trên đĩa.

| Database | Thiết kế | SQL nghiệp vụ |
|---|---|---|
| FitLifeHub_A | 18 bảng, chỉ mục khóa chính | [Q01–Q14 gốc](../../baseline/) |
| FitLifeHub_Final | Cùng dữ liệu, 9 PA, thêm 12 chỉ mục | Giữ 13 Q gốc gồm Q04, Q14. Thay Q11 bằng [PA07](../PA07/Q11.sql) |

## Khi đã có cả hai database

Trước khi ghi dữ liệu demo, chạy [verify-pair.sql](verify-pair.sql) để kiểm tra hai đích. Không chạy lại create-pair.sql. Nếu đã diễn tập các thao tác ghi khác nhau, dữ liệu có thể lệch dù chỉ mục vẫn đúng.

## Dựng lần đầu trong SSMS

1. Dừng ghi trên nguồn. Với bản C có bảng PA09, dùng [C/verify.sql](../C/verify.sql). Với bản final, dùng [final/verify.sql](../final/verify.sql). Giữ nguyên cấu hình nguồn và ngắt kết nối ứng dụng đến khi có `PAIR_OK`.
   Nếu nguồn là C, script kiểm tra dấu cài trên từng bản sao rồi xóa bảng tổng PA09 ở cả hai bản sao và đánh dấu Final trên IX_PA02_B3. Nguồn C vẫn giữ PA09 để tái lập benchmark.
2. Chạy [create-pair.sql](create-pair.sql) toàn tệp trong cửa sổ mới trên đúng instance. Cần quyền đọc metadata, sao lưu, tạo và khôi phục database. Script dùng đường dẫn mặc định của SQL Server trên Windows, một tệp dữ liệu và một log. Nó tạo một backup COPY_ONLY, kiểm tra backup, khôi phục hai lần, loại PA09 khỏi cả hai bản sao nếu nguồn là C và chỉ gỡ 12 chỉ mục bổ sung cùng phân vùng PA10 trên bản A. Lưu đường dẫn backup và chờ `PAIR_CREATED`.
3. Chạy [verify-pair.sql](verify-pair.sql) trước khi diễn tập. Lưu kết quả `PAIR_OK` kèm danh sách chỉ mục và số dòng. Script đọc đủ 18 bảng theo hai chiều, có thể mất thời gian. Không cần chạy lại 670 mẫu.

Khi dữ liệu, log và backup cùng ổ, script dự trù ba lần kích thước tệp nguồn cộng 512 MiB. Đây là ước lượng. Nếu các thư mục khác ổ, kiểm tra từng ổ trước khi chạy. Xem [quyền kiểm tra ổ đĩa trên SQL Server](https://learn.microsoft.com/en-us/sql/relational-databases/system-dynamic-management-views/sys-dm-os-enumerate-fixed-drives?view=sql-server-ver17).

Nếu đích đã tồn tại, script dừng và không ghi đè. Nếu lỗi giữa chừng, giữ thông báo, đường dẫn backup và kiểm tra các database đã tạo. Không trỏ ứng dụng vào bản tạo dở. Chỉ dùng script gỡ trong thư mục final trên nguồn khi thật sự cần gỡ nguồn.

## Chứng minh từ SQL Server

- Dùng hai cấu hình kết nối cố định với `Initial Catalog=FitLifeHub_A;Application Name=FitLifeHub.Demo.A` và `Initial Catalog=FitLifeHub_Final;Application Name=FitLifeHub.Demo.Final`. Chọn trước khi bắt đầu kịch bản và giữ suốt giao dịch. Tách phần SQL nghiệp vụ khỏi các tệp benchmark vì `USE [FitLifeHub]` trong tệp sẽ chuyển về nguồn.
- Trong SSMS, mở một phiên Extended Events ngắn với `query_post_execution_showplan` và `sql_statement_completed`, lọc theo tên ứng dụng, thu database_name, session_id và sql_text. Nếu dùng thủ tục, thêm `sp_statement_completed`. Mở Watch Live Data, thực hiện cùng thao tác với cùng tham số ở mỗi bản, dừng thu ngay sau đó. Ghép sự kiện theo database, phiên, thời gian và câu lệnh. Lưu plan và lượt đọc thực tế. Việc thu plan có chi phí, dùng số liệu benchmark riêng để so thời gian.
- Bắt đầu bằng Q06 với cùng MaHV, so đường truy cập CheckIn và kiểm tra Final có dùng UX_PA03_CheckIn_OpenMember hay không. Với Q12, kiểm tra tên chỉ mục và số phân vùng thực truy cập. Với Q11, ghi rõ đã thay cả câu SQL. Không ép index.
- So truy vấn đọc trước các ca ghi. Với thao tác ghi, dùng cùng dữ liệu đầu vào và quy tắc giao dịch trên cả hai bản. Không gửi một giao dịch sang cả hai database. Khi dữ liệu đã lệch, dừng đối chứng tốc độ và phục hồi trạng thái đầu trước vòng mới. Kiểm thử tranh chấp cần hai phiên trên **cùng một database**, theo [C10](../../adb-report/docs/02-thiet-ke.md#giao-dich-demo).
