# Bản C · Kết quả tích hợp PA01–PA10

Đã đo **14 truy vấn, 30 ca và 670 mẫu** trên FitLifeHub, SQL Server Express 16.0.1000.6, mức tương thích 160. [Kiểm tra trước cài](../../results/optimized/C/before.rpt) và [kiểm tra sau cài lúc 21:32](../../results/optimized/C/verify-before-Q12.rpt) ghi nhận 12 chỉ mục bổ sung dùng 593.160 KiB, hai chỉ mục PA10 có 14 phân vùng mỗi chỉ mục. Bảng PA09 dùng 4.000 KiB, khớp tổng nguồn của 100.000 hội viên. Tệp install.rpt ghi lỗi 51801 khi đối tượng đã tồn tại, không dùng để tính thời gian cài.

Dùng [cấu hình C](../../optimized/C/README.md) với Q04 và Q14 của PA09, Q11 của PA07. Đã kiểm tra đúng nhãn ba tệp này, số mẫu từng ca và bộ đếm OK. Các dòng kết quả nghiệp vụ hiển thị trong báo cáo khớp A và B theo từng ca, kể cả số lần xuất hiện, sau khi chuẩn hóa khoảng trắng và bỏ qua thứ tự dòng. Q11 khớp 18 khung giờ ở mỗi chi nhánh. Đây là phép đo một phiên, chưa kiểm chứng tranh chấp đồng thời hay tổng chi tiêu khi trượt kỳ.

## Phạm vi kết quả

Bản C trong báo cáo sử dụng 10 PA và có bảng tổng PA09. [Hai database demo](../../optimized/demo/README.md) đều có 18 bảng. FitLifeHub_Final giữ 9 PA và tính chi tiêu từ hóa đơn. Bộ 670 mẫu của C không đại diện cho một lượt đo riêng trên FitLifeHub_Final.

## Đọc kết quả trước khi ra quyết định

- **Q01–Q05** có cùng bản dựng SQL Server ở A và C. C giảm mạnh thời gian Q02, Q04 và ca Q05 bị từ chối. Q03 tăng 30 và 46 lượt đọc so với A, trong khi thời gian trung bình vẫn dưới 0,5 ms. Các mẫu rất ngắn có nhiều giá trị 0 ms, nên ưu tiên xem cả CPU và số đọc.
- **Q06–Q14** dùng A trên 17.0.1000.7 và C trên 16.0.1000.6. Chênh lệch chỉ mang tính mô tả. Cùng số phiên bản cũng chưa xác nhận cùng máy, tải và dữ liệu. Không dùng tổng thời gian của 670 mẫu để ước lượng tốc độ toàn hệ thống.
- **Q07** tăng từ 15 và 9 lượt đọc ở B2 của PA03 lên 21 ở cả hai ca C. PA10 thêm chỉ mục trên CheckIn. Cần đối chứng riêng nếu muốn quy phần tăng cho PA10. Q13 ở C có số đọc bằng PA08/B nhưng cao hơn A.
- **Q10 và Q12** có thời gian tăng dù CPU và số đọc giảm so với A. Q12 ở C có trung vị 470,409 ms, mẫu nhanh nhất mất 400,110 ms. Q12 trả đúng G04 với 9.265 gói và 41.692.500.000 đồng. Phép thử riêng dưới đây ủng hộ giữ IX_PA06_Goi cho Q12. Chưa tách được tác động của IX_PA06_KyThu.
- **Q11** tại CN01 giảm từ 4.331,460 xuống 1.036,363 ms so với A, nhưng PA07/B riêng ghi 397,993 ms trên 17.0. Chưa thể kết luận PA10 làm chậm cách viết mới.
- **PA09** giảm CPU và lượt đọc trong cả 5 ca. [Đối chứng Q04 và Q14](#doi-chung-pa09) cho thấy lợi ích về độ trễ chưa nhất quán. Demo dùng truy vấn gốc và giữ 18 bảng.

<a id="doi-chung-pa09"></a>

## Q04 và Q14 trên C khi bỏ qua bảng tổng PA09

Hai đường tính chạy trên SQL Server 16.0.1000.6, mỗi bên 5 ca × 20 mẫu, tất cả bộ đếm OK. Cột số liệu theo thứ tự **dùng PA09 → tính từ hóa đơn**. Báo cáo lúc 22:18 mang nhãn A vì dùng SQL gốc trên C. Bảng PA09 vẫn tồn tại khi đo. 100 mẫu đối chứng được lưu riêng ngoài 670 mẫu của C.

| Ca | Trung bình (ms) | CPU (ms) | Lượt đọc logic |
|---|---:|---:|---:|
| Q04 · Hỗn hợp | 0,752 → 0,702 | 0,324 → 0,373 | 132 → 167 |
| Q04 · Bán lẻ | 0,626 → 0,553 | 0,258 → 0,328 | 83 → 118 |
| Q14 · 12 hóa đơn | 0,255 → 0,250 | 0,054 → 0,116 | 7 → 43 |
| Q14 · 1 hóa đơn | 0,201 → 0,300 | 0,045 → 0,054 | 7 → 10 |
| Q14 · 25 hóa đơn | 0,175 → 0,350 | 0,057 → 0,242 | 7 → 82 |

- [Q04 dùng PA09](../../results/optimized/C/Q04/Q04.rpt) và [Q04 tính từ hóa đơn](../../results/optimized/C/without-PA09/Q04.rpt) khớp tiền, chi tiêu, điểm, hạng, tồn và gói cấp. Đơn hỗn hợp thu 8.189.000 đồng, cấp hai gói và lên Platinum. Đơn bán lẻ thu 209.000 đồng và giữ Gold.
- [Q14 dùng PA09](../../results/optimized/C/Q14/Q14.rpt) và [Q14 tính từ hóa đơn](../../results/optimized/C/without-PA09/Q14.rpt) khớp chi tiêu, điểm và hạng ở cả ba hội viên.

**Chọn tính từ hóa đơn cho demo.** Chấp nhận chi phí CPU và lượt đọc cao hơn để tránh duy trì tổng khi thanh toán và trượt kỳ. Chênh lệch thời gian trung bình lớn nhất là 0,175 ms. Hai cách có cùng trung vị từng ca, 1 ms ở Q04 và 0 ms ở Q14. Chưa đo tải đồng thời hoặc chi phí chuyển kỳ. Nếu xét hạng thường xuyên cho hội viên có nhiều hóa đơn, cần đo lại theo tải đó trước khi áp dụng quyết định này.

## Kế hoạch thực thi Q10 và Q12

**Q10.** [CN01](../../results/optimized/C/Q10/plan-01.png) có 8.053 hóa đơn và [CN12](../../results/optimized/C/Q10/plan-02.png) có 2.509, đúng với kết quả từng ca. Cả hai kế hoạch dùng Index Seek trên `IX_PA10_HoaDon` trả 60.000 dòng rồi kết hợp với nơi lập. Merge Join nhận dữ liệu từ Clustered Index Scan trên ChiTietHoaDon. Lượt đối chiếu ghi 5.602 lượt đọc trên bảng này ở mỗi ca. Hai chỉ mục PA06 đều vắng mặt trong hai ảnh. Gợi ý Missing Index trên HoaDon chỉ là ước tính của bộ tối ưu.

**Q12.** Các ảnh được chụp riêng. Thời gian trung bình trong bảng lấy từ tệp đo của từng cấu hình.

| Kế hoạch | HoaDon | ChiTietHoaDon | Có toán tử Parallelism | Trung bình (ms) | CPU (ms) | Lượt đọc |
|---|---|---|---|---:|---:|---:|
| [A](../../results/baseline/Q12/plan-01.png) | Scan khóa chính | Scan khóa chính | Có | 181,616 | 1.662,901 | 22.927 |
| [PA06/B](../../results/optimized/PA06/B/Q12/plan-01.png) | Seek IX_PA06_KyThu | Seek IX_PA06_Goi | Không | 392,234 | 391,678 | 4.928 |
| [PA10/B](../../results/optimized/PA10/B/Q12/plan-01.png) | Seek IX_PA10_HoaDon | Scan khóa chính | Có | 143,893 | 1.373,442 | 14.511 |
| [C trước khi tắt](../../results/optimized/C/Q12/plan-extra-01.png) | Seek IX_PA10_HoaDon | Seek IX_PA06_Goi | Không | 464,733 | 464,432 | 4.933 |

Ở C, hai nhánh trả 368.000 dòng hóa đơn và 225.400 dòng chi tiết. Hash Match trả 73.600 dòng so với 27.234 ước lượng. Chênh lệch về cách nối và mức song song giúp giải thích vì sao giảm CPU, lượt đọc chưa chắc giảm thời gian phản hồi. A và hai bản B trong bảng dùng 17.0, C dùng 16.0. Chưa thể quy mức tăng thời gian cho một chỉ mục hoặc kết luận PA06 dư thừa.

## Q12 trước và sau khi tắt IX_PA06_Goi

Ba lượt đều trả về G04 với 9.265 gói và 41.692.500.000 đồng. Mỗi lượt gồm 10 mẫu trên SQL Server 16.0.1000.6. Tệp lúc 21:54 đã bị ghi đè nên dòng đầu dùng số tổng hợp đã ghi lại. Bảng A/C bên dưới dùng báo cáo còn lưu lúc 22:02.

| Lượt đo | Trung bình (ms) | Trung vị (ms) | CPU (ms) | Lượt đọc |
|---|---:|---:|---:|---:|
| [C trước khi tắt · 21:54](../../results/optimized/C/Q12/plan-extra-01.png) | 464,733 | 449,689 | 464,432 | 4.933 |
| [Tắt chỉ mục · 21:58](../../results/optimized/C/Q12/without-IX_PA06_Goi/Q12.rpt) | 754,733 | 715,616 | 754,573 | 22.187 |
| [C sau khi dựng lại · 22:02](../../results/optimized/C/Q12/Q12.rpt) | 464,350 | 470,409 | 463,930 | 4.931 |

[Ảnh khi tắt](../../results/optimized/C/Q12/without-IX_PA06_Goi/plan-01.png) cho thấy Merge Join nhận dữ liệu từ hai Clustered Index Scan trên HoaDon và ChiTietHoaDon. Cả ảnh trước khi tắt và ảnh khi tắt đều không có toán tử Parallelism. Việc IX_PA10_HoaDon không xuất hiện trong ảnh đối chứng chỉ cho biết kế hoạch này không chọn nó.

**Đề xuất giữ IX_PA06_Goi cho Q12.** So với lúc tắt, sau khi dựng lại, thời gian trung bình giảm 290,383 ms (38,5%) và lượt đọc giảm 77,8%. Mẫu chậm nhất lúc 22:02 (528,648 ms) vẫn nhanh hơn mẫu nhanh nhất lúc tắt (667,385 ms). Thời gian trung bình sau khi dựng lại chỉ lệch 0,383 ms so với lần đầu. Phép thử này chưa tách lợi ích của IX_PA06_KyThu hay chi phí ghi của từng chỉ mục ở Q03 và Q04.

**Xác nhận sau khi dựng lại.** [Báo cáo lúc 22:03](../../results/optimized/C/verify.rpt) trên cùng máy ghi nhận `C_OK`. Cả 12 chỉ mục đều hợp lệ, gồm `IX_PA06_Goi` với 1.612.400 dòng. Tổng dung lượng chỉ mục là 593.248 KiB. Hai chỉ mục PA10 có đủ 28 phân vùng và PA09 khớp dữ liệu nguồn của 100.000 hội viên. Kết thúc phép thử Q12 với cấu hình C đã khôi phục.

## Bảng A và C theo ca

Đơn vị thời gian và CPU là ms trung bình. Số đọc là AvgLogicalReads. Mỗi cột hiển thị A → C. Bấm mã Q để xem minh chứng C hoặc mở [bộ A](../../results/baseline/).

| Q | Ca | Mẫu C | Thời gian | CPU | Lượt đọc |
|---|---|---:|---:|---:|---:|
| [Q01](../../results/optimized/C/Q01/Q01.rpt) | SĐT khớp N000001 | 40 | 17,188 → 0,176 | 16,894 → 0,047 | 1.385 → 17 |
| [Q01](../../results/optimized/C/Q01/Q01.rpt) | CCCD khớp N100000 | 40 | 17,773 → 0,314 | 17,367 → 0,061 | 1.385 → 17 |
| [Q01](../../results/optimized/C/Q01/Q01.rpt) | Không có hồ sơ | 40 | 15,91 → 0,109 | 15,453 → 0,021 | 1.377 → 6 |
| [Q02](../../results/optimized/C/Q02/Q02.rpt) | N000001 • hai gói | 20 | 71,24 → 0,2 | 70,748 → 0,074 | 11.430 → 31 |
| [Q02](../../results/optimized/C/Q02/Q02.rpt) | N000001 • còn một gói ngày 31/01 | 20 | 71,803 → 0,201 | 71,464 → 0,066 | 11.421 → 22 |
| [Q02](../../results/optimized/C/Q02/Q02.rpt) | N077000 • không có gói | 20 | 67,164 → 0,15 | 66,777 → 0,02 | 11.402 → 3 |
| [Q03](../../results/optimized/C/Q03/Q03.rpt) | Lập đơn hai dòng | 20 | 0,727 → 0,2 | 0,286 → 0,176 | 68 → 98 |
| [Q03](../../results/optimized/C/Q03/Q03.rpt) | Lập và điều chỉnh dòng | 20 | 0,765 → 0,402 | 0,322 → 0,258 | 94 → 140 |
| [Q04](../../results/optimized/C/Q04/Q04.rpt) | Hỗn hợp • lên Platinum | 20 | 141,942 → 0,752 | 141,264 → 0,324 | 11.534 → 132 |
| [Q04](../../results/optimized/C/Q04/Q04.rpt) | Bán lẻ • giữ Gold | 20 | 111,044 → 0,626 | 110,249 → 0,258 | 11.485 → 83 |
| [Q05](../../results/optimized/C/Q05/Q05.rpt) | N000001 • được vào | 40 | 0,431 → 0,296 | 0,303 → 0,075 | 53 → 26 |
| [Q05](../../results/optimized/C/Q05/Q05.rpt) | N077000 • từ chối | 40 | 66,659 → 0,188 | 66,241 → 0,046 | 11.415 → 16 |
| [Q06](../../results/optimized/C/Q06/Q06.rpt) | Không có lượt mở | 20 | 58,295 → 0,15 | 636,87 → 0,009 | 29.698 → 0 |
| [Q06](../../results/optimized/C/Q06/Q06.rpt) | Có lượt mở | 20 | 57,548 → 0,2 | 631,293 → 0,025 | 29.704 → 8 |
| [Q07](../../results/optimized/C/Q07/Q07.rpt) | Ghi giờ vào | 40 | 0,05 → 0,075 | 0,038 → 0,043 | 10 → 21 |
| [Q07](../../results/optimized/C/Q07/Q07.rpt) | Ghi giờ ra | 40 | 0,1 → 0,075 | 0,032 → 0,03 | 4 → 21 |
| [Q08](../../results/optimized/C/Q08/Q08.rpt) | 17:30–18:00 • giao nhau | 20 | 31,895 → 0,733 | 112,779 → 0,564 | 8.867,55 → 30 |
| [Q08](../../results/optimized/C/Q08/Q08.rpt) | 17:55–18:05 • tiếp giáp | 20 | 11,899 → 0,676 | 91,968 → 0,52 | 7.992 → 16 |
| [Q09](../../results/optimized/C/Q09/Q09.rpt) | H0072305 • còn 6 | 20 | 33,831 → 0,15 | 33,339 → 0,074 | 3.822 → 17 |
| [Q09](../../results/optimized/C/Q09/Q09.rpt) | H0070485 • còn 8 | 20 | 29,093 → 0,287 | 28,634 → 0,063 | 3.822 → 17 |
| [Q10](../../results/optimized/C/Q10/Q10.rpt) | CN01 • tháng 06 | 10 | 87,942 → 125,583 | 828,272 → 125,169 | 23.256 → 6.296 |
| [Q10](../../results/optimized/C/Q10/Q10.rpt) | CN12 • tháng 06 | 10 | 87,357 → 129,696 | 829,174 → 129,374 | 23.256 → 6.296 |
| [Q11](../../results/optimized/C/Q11/Q11.rpt) | CN01 • tháng 06 | 10 | 4.331,46 → 1.036,363 | 46.470,613 → 1.035,513 | 3.327.390,5 → 13.816 |
| [Q11](../../results/optimized/C/Q11/Q11.rpt) | CN12 • tháng 06 | 10 | 2.190,834 → 452,201 | 24.077,623 → 451,835 | 1.357.787,9 → 13.816 |
| [Q12](../../results/optimized/C/Q12/Q12.rpt) | Toàn chuỗi • tháng 07–12/2025 | 10 | 181,616 → 464,350 | 1.662,901 → 463,930 | 22.927 → 4.931 |
| [Q13](../../results/optimized/C/Q13/Q13.rpt) | CN01 • tháng 01 | 10 | 33,123 → 14,575 | 32,467 → 13,976 | 4.137 → 7.152 |
| [Q13](../../results/optimized/C/Q13/Q13.rpt) | CN02 • tháng 01 | 10 | 35,87 → 13,039 | 35,477 → 12,495 | 4.138 → 7.147 |
| [Q14](../../results/optimized/C/Q14/Q14.rpt) | N034180 • 12 hóa đơn | 20 | 21,549 → 0,255 | 190,949 → 0,054 | 12.004 → 7 |
| [Q14](../../results/optimized/C/Q14/Q14.rpt) | N100000 • 1 hóa đơn | 20 | 24,611 → 0,201 | 191,511 → 0,045 | 11.971 → 7 |
| [Q14](../../results/optimized/C/Q14/Q14.rpt) | N021868 • 25 hóa đơn | 20 | 21,779 → 0,175 | 199,734 → 0,057 | 12.043 → 7 |

## Bản B theo từng PA

Mỗi ô liệt kê các ca theo đúng thứ tự ở bảng trên, phân cách bằng dấu gạch chéo. Bảng chỉ gồm cấu hình B chính. Từng dòng dẫn đến báo cáo nguồn.

| PA | Q | SQL Server | Thời gian (ms) | CPU (ms) | Lượt đọc |
|---|---|---|---:|---:|---:|
| [PA01/B](../../results/optimized/PA01/B/Q01/Q01.rpt) | Q01 | 16.0 | 0,267 / 0,296 / 0,122 | 0,056 / 0,066 / 0,034 | 17 / 17 / 6 |
| [PA02/B3](../../results/optimized/PA02/B3/Q02/Q02.rpt) | Q02 | 16.0 | 0,407 / 0,435 / 0,159 | 0,142 / 0,089 / 0,023 | 31 / 22 / 3 |
| [PA02/B3](../../results/optimized/PA02/B3/Q03/Q03.rpt) | Q03 | 16.0 | 0,562 / 0,569 | 0,212 / 0,278 | 74 / 100 |
| [PA02/B3](../../results/optimized/PA02/B3/Q04/Q04.rpt) | Q04 | 16.0 | 1,033 / 1,016 | 0,595 / 0,573 | 143 / 94 |
| [PA09/B](../../results/optimized/PA09/B/Q04/Q04.rpt) | Q04 | 17.0 | 0,827 / 0,752 | 0,403 / 0,299 | 100 / 51 |
| [PA02/B3](../../results/optimized/PA02/B3/Q05/Q05.rpt) | Q05 | 16.0 | 0,354 / 0,192 | 0,077 / 0,056 | 26 / 16 |
| [PA03/B2](../../results/optimized/PA03/B2/Q06/Q06.rpt) | Q06 | 16.0 | 0,112 / 0,15 | 0,019 / 0,033 | 2 / 8 |
| [PA03/B2](../../results/optimized/PA03/B2/Q07/Q07.rpt) | Q07 | 16.0 | 0,051 / 0,055 | 0,037 / 0,018 | 15 / 9 |
| [PA04/B](../../results/optimized/PA04/B/Q08/Q08.rpt) | Q08 | 17.0 | 1,402 / 0,476 | 0,899 / 0,232 | 565,65 / 13 |
| [PA05/B](../../results/optimized/PA05/B/Q09/Q09.rpt) | Q09 | 17.0 | 0,301 / 0,125 | 0,08 / 0,066 | 17 / 17 |
| [PA06/B](../../results/optimized/PA06/B/Q10/Q10.rpt) | Q10 | 17.0 | 69,92 / 65,058 | 694,977 / 651,417 | 11.319 / 11.319 |
| [PA10/B](../../results/optimized/PA10/B/Q10/Q10.rpt) | Q10 | 17.0 | 84,242 / 69,154 | 700,319 / 622,526 | 11.882 / 11.882 |
| [PA07/B](../../results/optimized/PA07/B/Q11/Q11.rpt) | Q11 | 17.0 | 397,993 / 1.140,458 | 3.263,766 / 2.013,011 | 31.798,1 / 29.742 |
| [PA10/B](../../results/optimized/PA10/B/Q11/Q11.rpt) | Q11 | 17.0 | 1.903,739 / 837,311 | 15.865,284 / 4.793,641 | 1.627.096,5 / 558.289,9 |
| [PA06/B](../../results/optimized/PA06/B/Q12/Q12.rpt) | Q12 | 17.0 | 392,234 | 391,678 | 4.928 |
| [PA10/B](../../results/optimized/PA10/B/Q12/Q12.rpt) | Q12 | 17.0 | 143,893 | 1.373,442 | 14.511 |
| [PA08/B](../../results/optimized/PA08/B/Q13/Q13.rpt) | Q13 | 17.0 | 12,773 / 12,975 | 12,416 / 12,67 | 7.152 / 7.147 |
| [PA02/B3](../../results/optimized/PA02/B3/Q14/Q14.rpt) | Q14 | 16.0 | 0,339 / 0,348 / 0,422 | 0,168 / 0,079 / 0,241 | 43 / 10 / 82 |
| [PA09/B](../../results/optimized/PA09/B/Q14/Q14.rpt) | Q14 | 17.0 | 0,427 / 0,276 / 0,201 | 0,069 / 0,055 / 0,07 | 7 / 7 / 7 |
