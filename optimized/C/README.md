# Bản C · Thử chung 10 phương án trong SSMS

Mục tiêu là so sánh A và C trên cùng máy, cùng dữ liệu 2025 và cùng tham số. Lần đầu giữ cả PA06 lẫn PA09. [Kết quả B](../../adb-report/docs/02-thiet-ke.md#quyet-dinh-vat-ly) giúp chọn điểm cần kiểm tra khi có chênh lệch.

## 1. Đo phần A còn thiếu trước khi cài

1. Mở cửa sổ SSMS mới trên bản sao thử nghiệm `FitLifeHub`. Dùng SQL Server 2022 trở lên, compatibility level từ 160. Giữ dữ liệu nguồn cố định và tránh chạy tải khác. Kiểm tra dung lượng dữ liệu và log trước khi tạo chỉ mục.
2. Chạy [kiem-tra-ssms.sql](../kiem-tra-ssms.sql). Lưu `results/optimized/C/before.rpt`. Kiểm tra đúng máy, phiên bản, MAXDOP, quyền xem plan và bộ đếm. Nếu còn cấu hình cũ, dùng tệp gỡ tương ứng trong [bảng B](../README.md) hoặc [rollback C](rollback.sql) nếu đã cài C. Kiểm tra lại trước khi đo A.
3. Dùng SQL trong [baseline](../../baseline/) cho **mọi Q của A**. Chỉ dùng lại kết quả cùng máy, dữ liệu và cấu hình. Bộ A hiện có ghi 16.0 cho Q01–Q05 và 17.0 cho Q06–Q14. Trên máy đã đo Q01–Q05 với 16.0, nếu điều kiện vẫn khớp, chỉ cần đo lại Q06–Q14. Nếu không xác định được máy gốc, đo lại cả 14 Q. Lưu riêng từng tệp dạng `results/baseline/Q06/TV1/Q06.rpt` theo người đo.

**Cách xuất tệp** · Mở từng tệp trong cửa sổ mới, tắt Include Actual Execution Plan, nhấn `Ctrl+Shift+F` rồi `F5`. Chọn đường dẫn lưu. Mỗi script Q tự làm nóng, đo và lấy kế hoạch đối chiếu. Không nhấn F5 cho từng ca.

## 2. Cài và kiểm tra một lần

1. Chạy [install.sql](install.sql) toàn tệp, lưu [install.rpt](../../results/optimized/C/) ở thư mục C. Tệp chạy trong một giao dịch, dừng nếu còn đối tượng PA cũ. Kết quả cuối cho biết số hội viên và thời gian dựng bảng PA09 tính bằng ms. Không chạy các tệp cài B cùng lúc.
2. Chạy [verify.sql](verify.sql), lưu `results/optimized/C/verify.rpt`. Chỉ chuyển bước khi dòng cuối có `C_OK` và `SaiLechPA09 = 0`. Đối chiếu cột kèm và điều kiện lọc trong báo cáo với [install.sql](install.sql). Nếu có lỗi, giữ thông báo và kiểm tra trạng thái trước khi chạy lại. Nếu hủy giữa chừng, kiểm tra `@@TRANCOUNT` trong chính phiên đó và hoàn tác giao dịch thử còn mở.
3. Kiểm tra `CoShowplan` và `CoBoDem` đều bằng 1 để thu đủ kế hoạch và số đo. Báo cáo đã có thông tin dung lượng và 28 dòng phân vùng, không cần xuất riêng `index.rpt` hay `partition.rpt` cho C.

Cấu hình dùng PA01/B, PA02/B3, PA03/B2, PA04/B, PA05/B, PA06/B, PA08/B và PA10/B với tổng cộng 12 chỉ mục không phân cụm. PA09/B tạo bảng tổng cho kỳ từ 01/01/2025 đến trước 01/01/2026. PA07 chỉ thay cách viết Q11. `C_OK` kiểm tra cấu trúc chính và đối chiếu tổng PA09 với hóa đơn nguồn. Việc dùng đúng Q11 phải kiểm tra qua nhãn `Q11 PA07` trong báo cáo.

**Nếu gặp lỗi 51801**, giữ nguyên CSDL và chạy [verify.sql](verify.sql) trên đúng máy vừa cài. Xem bảng `DoiTuongConLai` và kết quả cuối. Nếu có `C_OK`, dùng cấu hình hiện có sau khi xác nhận đúng bộ dữ liệu. Nếu gặp 51802, chưa xác nhận được dấu cài C. Kiểm tra tên từng đối tượng để phân biệt cấu hình B với cài đặt chưa đầy đủ trước khi quyết định gỡ. Giữ báo cáo lỗi riêng, không dùng làm minh chứng cài đặt thành công.

## 3. Đo C theo thứ tự Q01–Q14

Giữ nguyên cấu hình suốt lượt đo. Lưu từng báo cáo trong [results/optimized/C](../../results/optimized/C/) theo bảng. Chỉ **Q04, Q11 và Q14** dùng tệp riêng.

| Q | Tệp chạy cho C | Đường dẫn trong C |
|---|---|---|
| Q01 | [Gốc · Q01-Tra-hoi-vien.sql](../../baseline/Q01-Tra-hoi-vien.sql) | `Q01/Q01.rpt` |
| Q02 | [Gốc · Q02-Goi-hop-le.sql](../../baseline/Q02-Goi-hop-le.sql) | `Q02/Q02.rpt` |
| Q03 | [Gốc · Q03-Lap-hoa-don.sql](../../baseline/Q03-Lap-hoa-don.sql) | `Q03/Q03.rpt` |
| Q04 | [**PA09** · Q04.sql](../PA09/Q04.sql) | `Q04/Q04.rpt` |
| Q05 | [Gốc · Q05-Xac-thuc-vao-tap.sql](../../baseline/Q05-Xac-thuc-vao-tap.sql) | `Q05/Q05.rpt` |
| Q06 | [Gốc · Q06-Do-luot-mo.sql](../../baseline/Q06-Do-luot-mo.sql) | `Q06/Q06.rpt` |
| Q07 | [Gốc · Q07-Ghi-vao-ra.sql](../../baseline/Q07-Ghi-vao-ra.sql) | `Q07/Q07.rpt` |
| Q08 | [Gốc · Q08-Trung-lich-PT.sql](../../baseline/Q08-Trung-lich-PT.sql) | `Q08/Q08.rpt` |
| Q09 | [Gốc · Q09-So-buoi-con-lai.sql](../../baseline/Q09-So-buoi-con-lai.sql) | `Q09/Q09.rpt` |
| Q10 | [Gốc · Q10-Doanh-thu-chi-nhanh.sql](../../baseline/Q10-Doanh-thu-chi-nhanh.sql) | `Q10/Q10.rpt` |
| Q11 | [**PA07** · Q11.sql](../PA07/Q11.sql) | `Q11/Q11.rpt` |
| Q12 | [Gốc · Q12-Doanh-thu-goi.sql](../../baseline/Q12-Doanh-thu-goi.sql) | `Q12/Q12.rpt` |
| Q13 | [Gốc · Q13-Hoa-hong-PT.sql](../../baseline/Q13-Hoa-hong-PT.sql) | `Q13/Q13.rpt` |
| Q14 | [**PA09** · Q14.sql](../PA09/Q14.sql) | `Q14/Q14.rpt` |

Kiểm tra đủ 30 ca và 670 mẫu đo theo [kế hoạch](../../adb-report/docs/03-ke-hoach.md#ssms). Đối chiếu kết quả và trạng thái ghi với A trước khi phân tích thời gian, CPU, lượt đọc và dung lượng. Nhãn A trong 11 tệp gốc vẫn giữ nguyên. Kiểm tra `BoDem` và lỗi trong Messages. Chỉ chụp thêm plan khi cần giải thích thay đổi đáng kể hoặc truy vấn chậm đi.

<a id="doi-chung-pa09"></a>

## 4. Đối chứng Q04 và Q14 không dùng PA09

[Kết quả đối chứng](../../adb-report/docs/04-ket-qua-ABC.md#doi-chung-pa09) đã được lưu. Demo chọn tính từ hóa đơn. Khi tái lập phép thử, lưu kết quả mới ở thư mục riêng để giữ minh chứng cũ.

Giữ nguyên C đã cài và các chỉ mục, kể cả PA02/B3. Hai tệp gốc tính lại tổng từ hóa đơn và tự hoàn tác giao dịch. Bảng PA09 vẫn tồn tại để verify và rollback nhận diện C. Phép thử này so hai cách tính, chưa đo cấu hình đã gỡ bảng.

1. Nếu đã thay đổi C sau lần kiểm tra gần nhất, chạy [verify.sql](verify.sql) và kiểm tra `C_OK`, `SaiLechPA09 = 0`. Giữ nguyên dữ liệu và máy đo C.
2. Mở từng tệp dưới đây trong cửa sổ SSMS mới, tắt Include Actual Execution Plan, nhấn `Ctrl+Shift+F` rồi `F5` một lần cho cả tệp. Lưu vào [thư mục đối chứng](../../results/optimized/C/without-PA09/). Tệp có nhãn A vì dùng SQL gốc trên C.

| Tệp chạy | Lưu dưới results/optimized/C/ | So với C dùng PA09 |
|---|---|---|
| [Q04-Thanh-toan.sql](../../baseline/Q04-Thanh-toan.sql) | `without-PA09/Q04.rpt` | [Q04 gốc của C](../../results/optimized/C/Q04/Q04.rpt) |
| [Q14-Xet-hang.sql](../../baseline/Q14-Xet-hang.sql) | `without-PA09/Q14.rpt` | [Q14 gốc của C](../../results/optimized/C/Q14/Q14.rpt) |

3. Kiểm tra 2 ca Q04 và 3 ca Q14, mỗi ca 20 mẫu và bộ đếm OK. Đối chiếu kết quả thanh toán, tồn kho, cấp gói, chi tiêu, điểm và hạng theo từng ca trước khi so thời gian, CPU và lượt đọc. Nếu kết quả lệch, tìm nguyên nhân trước khi chọn cấu hình. Chỉ chụp thêm plan khi cần giải thích chênh lệch.

## 5. Đánh giá và gỡ C khi cần

Nếu dùng C làm nguồn [dựng hai database demo](../demo/README.md), giữ nguyên C và bỏ qua bước gỡ.

- So Q03, Q04, Q07 để phát hiện chi phí ghi. Xem Q10 và Q12 khi PA06 cùng tồn tại với PA10. Đối chiếu Q11 cho cả hai chi nhánh. Chỉ thử tháo riêng thành phần nghi ngờ nếu có dấu hiệu bất lợi.
- Đối chứng PA09 tại mốc cố định chưa đánh giá được chi phí duy trì khi trượt kỳ. Các phép thử đồng thời cần đo riêng.
- Chỉ khi cần trả nguồn về lược đồ cơ sở, chạy [rollback.sql](rollback.sql) trong cửa sổ mới. Script kiểm tra dấu cài trên bảng PA09 rồi gỡ các chỉ mục C, cấu trúc phân vùng PA10 và **xóa bảng tổng thử PA09**. Giữ bảng PA09 đến khi gỡ C để còn dấu nhận diện. Chạy lại [kiem-tra-ssms.sql](../kiem-tra-ssms.sql) để đối chiếu với trạng thái trước cài.
