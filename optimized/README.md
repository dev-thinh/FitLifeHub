# Thực nghiệm A → B → C trên SSMS

**[Dựng hai database demo A và Final](demo/README.md)** từ một bản sao lưu của nguồn C hoặc final. Nếu đã có cả hai đích, chỉ chạy [verify-pair.sql](demo/verify-pair.sql) trước khi diễn tập trên dữ liệu đầu kỳ.

**[Cài final độc lập](final/README.md)** trên FitLifeHub khi cần thử riêng cấu hình 18 bảng và 9 PA. Có thể dựng cặp demo trực tiếp từ C mà không cần gỡ C. Bản C bên dưới giữ PA09 để tái lập benchmark.

**[Chạy bản C trong SSMS](C/README.md)** để thử chung cả 10 PA. Xem [kết quả A/B](../adb-report/docs/02-thiet-ke.md#quyet-dinh-vat-ly). Bảng bên dưới dành cho thử nghiệm riêng từng PA trên bản sao FitLifeHub 2025.

## Phân công và tệp cần chạy

Dấu ⭐ chỉ cấu hình B chính của từng PA. Dùng SQL trong [baseline](../baseline/) trừ các liên kết **Q riêng**. Gỡ cấu hình đang thử trước khi chuyển sang hàng khác.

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
2. **Đối chứng cùng máy.** Khi A có sẵn khác máy, dữ liệu hoặc cấu hình, đo lại Q liên quan bằng tệp gốc trước khi cài B. Lưu tại `results/baseline/<Q>/TV2/` hoặc `TV1/`. Dùng lại kết quả A của cùng máy khi đủ điều kiện.
3. **Cài B.** Chạy tệp cài trong bảng và dừng nếu có lỗi. Chạy lại [kiem-tra-ssms.sql](kiem-tra-ssms.sql) trên cùng máy, lưu `index.rpt` tại thư mục biến thể. PA07 chỉ cần kết quả Q11 và kế hoạch. Với PA10, lưu bảng phân vùng thành `partition.rpt`. Nếu đã cài, chọn riêng câu `SELECT i.name AS ChiMuc` đến cuối [B.sql](PA10/B.sql#L40) trong CSDL FitLifeHub rồi nhấn Ctrl+Shift+F và F5. Không chạy lại phần tạo đối tượng.
4. **Thu minh chứng.** Mở riêng từng tệp Q. Tắt Include Actual Execution Plan vì tệp đã bật STATISTICS XML trong lượt đối chiếu. Dùng Ctrl+Shift+F rồi F5 để xuất `Qxx.rpt`. Chụp kế hoạch thực tế từng ca theo thứ tự, ví dụ `plan-01.png`, hoặc `plan-01-02.png` nếu một ca có nhiều câu. Nếu không mở được XML từ kết quả tệp, chạy lại ở Results to Grid để lấy ảnh, giữ số đo từ lần xuất tệp. Kiểm tra BoDem và đối chiếu kết quả với A. Nhãn A trong tệp SQL gốc vẫn giữ nguyên.
5. **Gỡ B.** Chạy rollback.sql của PA vừa cài thành công, kiểm tra đã về A. Không cần ảnh tạo/gỡ hay báo cáo trước và sau mỗi PA. Với PA09, lệnh gỡ xóa bảng tổng thử của PA09. Chỉ gỡ đối tượng đã tạo cho đợt thử.

**Tên ảnh trong `results/`** dùng hai chữ số theo thứ tự ca và câu lệnh trong báo cáo SSMS.

- Mỗi ca có một câu lệnh dùng `plan-01.png`. Với Q03, Q04 và Q14, dùng `plan-01-02.png` cho câu thứ hai của ca đầu.
- Ảnh phóng to của Q11 dùng `plan-01-detail-01.png` theo ảnh gốc `plan-01.png`. Ảnh toàn cảnh chưa xác định ca dùng `plan-overview.png`. Ảnh bổ sung dùng `plan-extra-01.png` và không tính là ca mới.
- Ảnh chụp báo cáo dùng `report.png` trong thư mục Q và `index.png` cho báo cáo chỉ mục.

Đường dẫn B là `results/optimized/<PA>/<biến-thể>/`. Ví dụ TV2 lưu `PA02/B3/index.rpt` và `PA02/B3/Q02/Q02.rpt`. Dùng B2 cho PA03, B3 cho PA02, B cho các PA còn lại. Chỉ thay bộ kết quả cũ sau khi đã kiểm tra bộ mới. Gửi thư mục kết quả kèm cấu hình máy và các lỗi nếu có. Không chạy công cụ tự động lấy số liệu.

## Giới hạn và đối chiếu

- **PA01, PA04, PA06** mỗi cấu hình có hai chỉ mục. Kết quả thể hiện tác động chung của cặp. PA04 không tự ngăn đặt trùng khi hai phiên cùng ghi. PA05 chỉ đếm lịch đã hoàn thành. PA08 giữ đường nối lịch sử công tác.
- **PA07** dùng `GENERATE_SERIES`, cần SQL Server 2022 trở lên và mức tương thích từ 160. Đối chiếu đủ 18 khung giờ mỗi chi nhánh với Q11 gốc, kể cả giờ trống, lượt mở và lượt qua tháng.
- **PA09** là thử nghiệm tổng chi tiêu tại mốc cố định 01/01/2026. B.sql dựng bảng từ năm 2025. Đo riêng thời gian dựng. Q04 riêng cộng đơn mới vào tổng trong cùng giao dịch thử và hoàn tác. Q14 riêng đọc tổng. Giữ dữ liệu nguồn bất biến trong khi đo. Nếu thay đổi nguồn, gỡ và dựng lại bảng. Chưa có cập nhật tự động cho ngày trôi, sửa hóa đơn cũ hay điểm suốt đời. Không dùng trong vận hành thực tế.
- **PA10** tạo hai chỉ mục không phân cụm phân vùng tháng theo ThoiGianVao và ThoiDiemThanhToan trên PRIMARY. Giữ khóa và bảng gốc. Cần quyền tạo phân vùng và dung lượng trống cho chỉ mục và log. Xem tên chỉ mục thực dùng và Actual Partition Count trong SSMS. Nếu kế hoạch không dùng chỉ mục này, ghi nhận đúng kết quả. A so với B đo cả tác động thêm chỉ mục lẫn phân vùng. Muốn quy lợi ích riêng cho phân vùng phải đo thêm chỉ mục cùng cấu trúc không phân vùng.
