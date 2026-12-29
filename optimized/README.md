# Thực nghiệm A → B → C trên SSMS

**TV1 tiếp tục PA03/B2. TV2 bắt đầu PA02/B3.** Mỗi người chạy trên bản sao FitLifeHub 2025 riêng. Nếu chung máy chủ, chia giờ đo để tránh tranh CPU và I/O. Không cài hai PA cùng lúc ở B. Hai người có thể làm việc độc lập theo thứ tự trong bảng.

## Phân công và tệp cần chạy

**⭐ là cấu hình ưu tiên chạy trước của mỗi PA.** Chưa có kết luận bản nào tốt nhất khi chưa đối chiếu số đo SSMS của nhóm. Mỗi hàng là một cấu hình B. Tệp Q lấy trong [baseline](../baseline/) trừ các liên kết **Q riêng**. Khi xong một hàng, gỡ đúng PA đó. B2 và B3 trong tên tệp chỉ là mã biến thể đã chọn.

| Người | PA | Cài trước | Đo trên SSMS | Sau khi lưu |
|---|---|---|---|---|
| TV1 | PA03 · Chỉ một lượt mở mỗi hội viên | ⭐ [B2.sql](PA03/B2.sql) | Q06, Q07 | [Gỡ](PA03/rollback.sql) |
| TV1 | PA07 · Tính lấp đầy theo giờ | Không tạo đối tượng | ⭐ **[Q11 riêng](PA07/Q11.sql)** | Không cần gỡ |
| TV1 | PA04 · Dò lịch PT và hội viên | ⭐ [B.sql](PA04/B.sql) | Q08 | [Gỡ](PA04/rollback.sql) |
| TV1 | PA05 · Đếm buổi đã hoàn thành | ⭐ [B.sql](PA05/B.sql) | Q09 | [Gỡ](PA05/rollback.sql) |
| TV1 | PA10 · Chỉ mục phân vùng tháng | ⭐ [B.sql](PA10/B.sql) | Q10, Q11 gốc, Q12 | [Gỡ](PA10/rollback.sql) |
| TV2 | PA02 · Hóa đơn theo hội viên | ⭐ [B3.sql](PA02/B3.sql) | Q02, Q03, Q04, Q05, Q14 | [Gỡ](PA02/rollback.sql) |
| TV2 | PA06 · Doanh thu | ⭐ [B.sql](PA06/B.sql) | Q10, Q12 | [Gỡ](PA06/rollback.sql) |
| TV2 | PA01 · Hồ sơ hội viên | ⭐ [B.sql](PA01/B.sql) | Q01 | [Gỡ](PA01/rollback.sql) |
| TV2 | PA08 · Hoa hồng | ⭐ [B.sql](PA08/B.sql) | Q13 | [Gỡ](PA08/rollback.sql) |
| TV2 | PA09 · Tổng chi tiêu lưu sẵn | ⭐ [B.sql](PA09/B.sql) | **[Q04 riêng](PA09/Q04.sql)**, **[Q14 riêng](PA09/Q14.sql)** | [Gỡ](PA09/rollback.sql) |

## Biến thể giữ lại để đối chứng

- **PA02** · [B1](PA02/B1.sql) đặt MaHV trước, [B2](PA02/B2.sql) đặt TrangThai trước. B3 và [B4](PA02/B4.sql) lần lượt thêm GiamGiaTheoHang vào hai cấu trúc này. Ưu tiên B3 để tra theo hội viên và tính thực thu. So với B1 nếu cần đo lợi ích của cột kèm, với B4 nếu cần kiểm tra thứ tự khóa.
- **PA03** · [B1](PA03/B1.sql) lập chỉ mục toàn bộ lịch sử. B2 chỉ giữ lượt mở và bảo đảm duy nhất theo hội viên. Giữ minh chứng B1 đã thu.
- Chỉ cài một biến thể mỗi lần. Nếu cần đối chứng, gỡ biến thể đang dùng rồi mới chuyển sang biến thể tiếp theo.

## Quy trình cho mỗi hàng

1. **Kiểm tra A.** Mở SSMS trên CSDL thử FitLifeHub. Chạy [kiem-tra-ssms.sql](kiem-tra-ssms.sql) để kiểm tra môi trường và danh sách chỉ mục. Nếu còn PA cũ do nhóm cài, gỡ đúng PA trước. Đặc biệt, gỡ PA03/B1 trước B2 nếu chưa gỡ. Giữ lại các ảnh và báo cáo B1 đã có.
2. **Đối chứng cùng máy.** Khi A có sẵn khác máy, dữ liệu hoặc cấu hình, đo lại Q liên quan bằng tệp gốc trước khi cài B. Lưu tại `results/baseline/<Q>/TV2-lan-01/` hoặc `TV1-lan-01/`. Dùng lại kết quả A của cùng máy khi đủ điều kiện.
3. **Cài B.** Chạy F5 cho đúng tệp cài trong bảng. Nếu có lỗi thì dừng và kiểm tra trước khi đo. Chạy lại tệp kiểm tra và lưu `index.rpt` một lần tại thư mục lần đo. Với PA07 chỉ lưu kết quả Q11 và kế hoạch. Với PA10 lưu thêm bảng phân vùng do B.sql trả về vào `partition.rpt`.
4. **Thu minh chứng.** Mở riêng từng tệp Q. Tắt Include Actual Execution Plan vì tệp đã bật STATISTICS XML trong lượt đối chiếu. Dùng Ctrl+Shift+F rồi F5 để xuất `Qxx.rpt`. Chụp kế hoạch thực tế từng ca theo thứ tự, ví dụ `plan-01.png`, hoặc `plan-01-02.png` nếu một ca có nhiều câu. Nếu không mở được XML từ kết quả tệp, chạy lại ở Results to Grid để lấy ảnh, giữ số đo từ lần xuất tệp. Kiểm tra BoDem và đối chiếu kết quả với A. Nhãn A trong tệp SQL gốc vẫn giữ nguyên.
5. **Gỡ B.** Chạy rollback.sql của PA vừa cài thành công, kiểm tra đã về A. Không cần ảnh tạo/gỡ hay báo cáo trước và sau mỗi PA. Với PA09, lệnh gỡ xóa bảng tổng thử của PA09. Chỉ gỡ đối tượng đã tạo cho đợt thử.

Đường dẫn B là `results/optimized/vong-1/<PA>/<biến-thể>/lan-01/`. Ví dụ TV2 lưu `PA02/B3/lan-01/index.rpt` và `PA02/B3/lan-01/Q02/Q02.rpt`. Dùng B2 cho PA03, B3 cho PA02, B cho các PA còn lại. Tăng số lần khi chạy lại. Gửi thư mục kết quả kèm cấu hình máy và các lỗi nếu có. Không chạy công cụ tự động lấy số liệu.

## Giới hạn và đối chiếu

- **PA01, PA04, PA06** mỗi cấu hình có hai chỉ mục. Kết quả thể hiện tác động chung của cặp. PA04 không tự ngăn đặt trùng khi hai phiên cùng ghi. PA05 chỉ đếm lịch đã hoàn thành. PA08 giữ đường nối lịch sử công tác.
- **PA07** cần SQL Server 2022, compatibility level 160. So từng giá trị của cả 18 khung tại mỗi chi nhánh. Kiểm tra lượt mở, lượt qua tháng và giờ trống. Q11 gốc vẫn là đối chứng.
- **PA09** là thử nghiệm tổng chi tiêu tại mốc cố định 01/01/2026. B.sql dựng bảng từ năm 2025. Đo riêng thời gian dựng. Q04 riêng cộng đơn mới vào tổng trong cùng giao dịch thử và hoàn tác. Q14 riêng đọc tổng. Giữ dữ liệu nguồn bất biến trong khi đo. Nếu thay đổi nguồn, gỡ và dựng lại bảng. Chưa có cập nhật tự động cho ngày trôi, sửa hóa đơn cũ hay điểm suốt đời. Không dùng trong vận hành thực tế.
- **PA10** tạo hai chỉ mục không phân cụm phân vùng tháng theo ThoiGianVao và ThoiDiemThanhToan trên PRIMARY. Giữ khóa và bảng gốc. Cần quyền tạo phân vùng và dung lượng trống cho chỉ mục và log. Xem tên chỉ mục thực dùng và Actual Partition Count trong SSMS. Nếu kế hoạch không dùng chỉ mục này, ghi nhận đúng kết quả. A so với B đo cả tác động thêm chỉ mục lẫn phân vùng. Muốn quy lợi ích riêng cho phân vùng phải đo thêm chỉ mục cùng cấu trúc không phân vùng.
- **C** dùng một máy có A đối ứng. Cài chung các PA được giữ, chạy đủ Q01–Q14 một lượt theo bộ tham số gốc. Thay Q11 bằng bản PA07 nếu giữ PA07, thay Q04 và Q14 bằng bản PA09 nếu giữ PA09. Lưu ở `results/optimized/C/cau-hinh-01/lan-01/<Q>/`. Ghi danh sách PA đã cài. So cả kết quả, CPU, đọc logic, độ trễ, chi phí ghi và dung lượng. Nếu phát hiện chậm đi, chỉ thử tháo riêng thành phần nghi ngờ rồi đo lại ca đó. Kiểm thử đồng thời và làm mới bảng tổng hợp là các bài riêng.
