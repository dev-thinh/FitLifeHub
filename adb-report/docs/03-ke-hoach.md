# 03 · Kế hoạch thực hiện và nghiệm thu

[Hồ sơ](README.md) · [Phân tích](01-phan-tich.md) · [Thiết kế](02-thiet-ke.md) · [Phân công và số đo](FitLifeHub.xlsx)

[Đề bài](2627-CSDLNC-DA.CLC.pdf) dành 20% cho quan niệm, 10% cho logic, 50% cho vật lý và 20% cho ứng dụng. Lịch dưới đây là phương án tổ chức trong 10 tuần. Các mã công việc tương ứng với trang CongViec của sổ chung. Trạng thái thực tế, người làm, người duyệt và minh chứng chỉ cập nhật tại đó.

<a id="tuan"></a>

## 1. Kế hoạch 10 tuần

| Tuần | Nhóm việc | Công việc và mã theo dõi |
| --- | --- | --- |
| 1 | Khảo sát và phân tích | **A01** Đối chiếu nguồn yêu cầu, khung nhìn và thông tin còn thiếu.<br>**A02** Duyệt mười kịch bản K01–K10 và 11 báo cáo với nhóm.<br>**A03** Thu thập số lượt, ngày quan sát và hệ số thao tác cho từng kịch bản. |
| 2 | Quan niệm | **B01** Đối chiếu 15 thực thể, 16 liên kết và hai phân cấp với ảnh.<br>**B02** Kiểm tra bốn định danh theo quan hệ và đầu nối Tiếp nhận.<br>**B03** Chạy thử đường nối người mua, nơi vào, nơi dạy và nơi bán. |
| 3 | Logic | **C01** Ánh xạ EERD thành 16 quan hệ ban đầu.<br>**C02** Tính bao đóng, khóa, phủ tối thiểu và kiểm tra dạng chuẩn. Phân rã thành 18 quan hệ, đối chiếu 18 PK và 23 FK.<br>**C03** Duyệt điều kiện cấp gói, tiền, điểm, lịch và mốc thời gian.<br>**C04** Thử dữ liệu hợp lệ và vi phạm khóa, kiểu con, công tác. |
| 4 | Phân tích vật lý | **D01** Chọn hệ quản trị, kiểu dữ liệu và quy ước giá trị trống.<br>**D02** Đối chiếu ma trận thao tác theo kịch bản với lược đồ logic.<br>**D03** Đối chiếu TV01–TV04 và 14 phép đo Q01–Q14 với tần suất từng nhánh.<br>**D04** Thiết kế chỉ mục ứng viên và cách phân vùng theo tháng.<br>**D05** Chọn bộ thử V1–V5 và thống nhất cách đo trước và sau. |
| 5 | Cài đặt dữ liệu | **E01** Tạo lược đồ, khóa, kiểm tra kiểu con và dữ liệu tối thiểu.<br>**E02** Sinh dữ liệu lớn theo thứ tự phụ thuộc, đối chiếu số dòng và khóa.<br>**E03** Lưu truy vấn gốc, kết quả chuẩn và kế hoạch thực thi ban đầu. |
| 6 | Hội viên, bán hàng và lượt tập | **F01** Làm hồ sơ, danh mục, tồn kho và các thao tác trên dòng hóa đơn.<br>**F02** Làm thanh toán, cấp gói và đối soát hạng, điểm cho V4.<br>**F03** Làm luồng vào, ra và đo riêng thời gian tra quyền cho V1. |
| 7 | Lịch, nhân sự và báo cáo | **G01** Làm đặt, đổi, hủy và thử xung đột lịch cùng PT cho V2.<br>**G02** Đối chiếu buổi dạy, công tác và tiền hoa hồng cho V5.<br>**G03** Thử báo cáo doanh thu và lượt theo khung giờ cho V3. |
| 8 | Tối ưu và thực nghiệm | **H01** So sánh từng chỉ mục, chi phí ghi, dung lượng và kế hoạch.<br>**H02** Thử phân vùng, dữ liệu tại biên tháng và tổng hợp theo kỳ.<br>**H03** Thử tải đồng thời, hoàn tác và đối chiếu kết quả sau lỗi. |
| 9 | Tích hợp | **I01** Tích hợp ứng dụng, kiểm thử xuyên suốt K01–K10.<br>**I02** Chạy lại V1–V5, lưu log, ảnh kế hoạch và giải thích chênh lệch.<br>**I03** Đối chiếu báo cáo với truy vấn gốc và ghi giới hạn dữ liệu. |
| 10 | Bàn giao | **J01** Chạy lại từ CSDL trống, kiểm tra hướng dẫn và dữ liệu mẫu.<br>**J02** Hoàn thành báo cáo, thông tin nhóm và đánh giá từng thành viên.<br>**J03** Diễn tập demo và kiểm tra gói nộp Moodle. |

### Mốc duyệt giai đoạn 1

Đã duyệt [DX01–DX07](02-thiet-ke.md#quy-tac-da-duyet) và [kiểm chứng đường liên kết trên dữ liệu mẫu](02-thiet-ke.md#kiem-chung-quan-niem). Đã duyệt [ánh xạ ban đầu](02-thiet-ke.md#phu-thuoc-ham) ở C01. C02 đã có [18 quan hệ sau chuẩn hóa](02-thiet-ke.md#luoc-do-co-so) và [đánh giá hai phương án](02-thiet-ke.md#danh-gia-chuan-hoa). Bản tạo bảng đã được đối chiếu với [lược đồ sau chuẩn hóa](02-thiet-ke.md#schema). Kiểm tra riêng các ràng buộc ngoài PK/FK khi triển khai C03–C04.

- Kiểm tra [từ điển và bản số](02-thiet-ke.md#eerd) với ảnh. Đặc biệt chú ý Nguoi.Email, GoiDichVu.Loai, MaCheckIn, SucChua, liên kết N:N Cung cấp, bản số của Tiếp nhận, hai phân cấp đầy đủ và bốn định danh theo quan hệ.
- Duyệt các [giới hạn dữ liệu](01-phan-tich.md#gioi-han) trước khi xây dựng chức năng phụ thuộc. Ghi rõ phần hiện chỉ mô phỏng. Nếu cần thay đổi EERD, lập nội dung đề nghị để nhóm duyệt.
- Đối chiếu 18 quan hệ ở [B1–B2](02-thiet-ke.md#logic), phụ thuộc hàm, khóa ghép, sáu thuộc tính dẫn xuất và các trường hợp kiểm chứng. Dùng kết quả này làm đầu vào cho ma trận đọc ghi.

### Mốc duyệt giai đoạn 2

Mỗi thành viên cần minh chứng tham gia cả bốn phần. Nộp báo cáo nhóm và cá nhân, script tạo dữ liệu, truy vấn, thủ tục và các cấu trúc tối ưu đã dùng, mã nguồn ứng dụng, hướng dẫn chạy, kết quả đo có ảnh và giải thích. Kiểm tra bản cài từ môi trường trống. Không đưa thông tin liên hệ thật của hội viên vào dữ liệu minh họa.

<a id="do-kiem"></a>

## 2. Kế hoạch thực nghiệm

<a id="abc"></a>

### Thực nghiệm A → B → C

[Xem kết quả 30 ca tích hợp và các phép đối chứng tiếp theo](04-ket-qua-ABC.md).

[Bảng phân công và tệp chạy trong SSMS](../../optimized/README.md) liệt kê cấu hình B chính. [Mục C8](02-thiet-ke.md#quyet-dinh-vat-ly) ghi kết quả từng PA, các cặp khác phiên bản và cấu hình đề xuất cho lần đo C.

| Giai đoạn | Phạm vi | Minh chứng |
|---|---|---|
| A · Đối chứng | Dữ liệu 2025 và truy vấn gốc. Kiểm tra môi trường và đo lại phần cần thiết nếu khác máy hoặc cấu hình | Kết quả và kế hoạch trước tối ưu |
| B · Từng PA | Mỗi lần chỉ áp dụng cấu hình của một PA. Sau khi đo, gỡ về A. Chỉ thử thêm biến thể khi cần giải thích vấn đề | Một index.rpt cho mỗi cấu hình thay đổi cấu trúc, báo cáo và ảnh theo từng Q |
| C · Tổng thể | [Thử chung PA01–PA10](../../optimized/C/README.md), đo Q01–Q14 và so với A trên cùng máy | Báo cáo kiểm tra C, 14 tệp .rpt và ảnh plan khi cần giải thích khác biệt |

Đã [đánh giá mô hình sau C](02-thiet-ke.md#quyet-dinh-sau-c). Khi thay cấu hình, lưu riêng kết quả và đo lại các ca chịu tác động.

**Chuẩn bị C trên một máy khi tái lập phép đo.** Kiểm tra A bằng [kiem-tra-ssms.sql](../../optimized/kiem-tra-ssms.sql). Chỉ dùng lại A khi xác nhận được cùng máy, dữ liệu và cấu hình. Đo lại phần thiếu trước khi cài C. Lưu riêng để giữ bộ A gốc. Sau khi cài, dùng [verify.sql](../../optimized/C/verify.sql).

**Kiểm tra tác động chéo.** Đối chiếu PA02 và PA09 ở Q04, Q14, PA06 và PA10 ở Q10, Q12, PA03 và PA10 với Q11 của PA07. Kiểm tra Q03, Q04, Q07 và đo riêng thao tác sửa hồ sơ, lịch. Khi có suy giảm, lặp lại ca đó với và không có thành phần nghi ngờ. So cùng bộ tham số và đối chiếu dữ liệu trước khi so thời gian.

#### C · Đánh giá theo tần suất

- Đã đo 30 ca gốc của Q01–Q14 trên A và C. [Đối chứng bổ sung](04-ket-qua-ABC.md#doi-chung-pa09) chỉ đo Q04 và Q14 tính từ hóa đơn trên C. Chưa có bộ đo riêng 30 ca trên FitLifeHub_Final. Giữ riêng các ca bổ sung và kiểm thử đồng thời. Kiểm tra kết quả, trạng thái sau ghi, lỗi, tranh chấp và yêu cầu bắt buộc trước khi xét tốc độ.
- Tính riêng CPU (ms/ngày) và đọc logic (lượt/ngày) theo công thức `Σ tần suất thao tác/ngày × Σ (tỷ trọng ca × chi phí trung bình mỗi ca)`. Dùng cùng tần suất và tỷ trọng cho A và C. Tỷ trọng trong một thao tác phải cộng thành 1. Khi thiếu tỷ trọng, báo theo ca hoặc theo các giả định ghi rõ, không dùng số mẫu benchmark làm tỷ trọng thực tế.
- Dùng [tần suất truy vấn](02-thiet-ke.md#q14) theo từng thao tác. Nếu Q05 đã bao gồm tra gói thì chỉ cộng Q02 cho lượt liệt kê độc lập. Nếu Q04 đã xét hạng thì chỉ cộng Q14 cho lần xét độc lập. Tách Q07 thành ghi vào và ghi ra. Không cộng chi phí của các phương án riêng để dự đoán chi phí tổ hợp.
- Báo riêng độ trễ từng ca quan trọng, P95 khi đủ mẫu, số lượt vượt ngưỡng, lỗi, dung lượng và chi phí bảo trì. Tổng CPU giảm vẫn có thể đi kèm thời gian chờ tại cổng tăng. Đánh giá V1 trên toàn bộ bước tra quyền dưới tải, không suy ra từ Q06 đơn lẻ.
- Ghi kết luận giữ, loại hoặc cần đo thêm cho từng thành phần, kèm truy vấn được lợi, truy vấn chậm đi, mức chênh lệch và đường dẫn bằng chứng. Nếu chỉ đo được một phần, ghi phạm vi ước tính thay vì kết luận cho toàn hệ thống.

### Chọn truy vấn để đo

[Phân tích tải](02-thiet-ke.md#workload) đối chiếu 55 thao tác trong 10 kịch bản với 18 quan hệ sau chuẩn hóa. Số liệu tại HoSoTV, TruyXuat và TaiGio là **ước tính để chọn ca thử**. Mỗi lần đo ghi mã Q, các thao tác T liên quan và bản A/B vào DoKiem. [Danh sách đầy đủ Q01–Q14](02-thiet-ke.md#q14) bao gồm cả các phép đo thành phần.

| Vấn đề | Thao tác đại diện | Lần gọi/ngày dự kiến | Câu hỏi cần trả lời khi chạy bản cơ sở |
|---|---|---:|---|
| V1 · Vào và ra | K05 · T23 (TV02 trong phiếu check-in) | 15.000 | Khi tra gói của một hội viên, bao nhiêu trang hóa đơn và chi tiết được đọc? Chi phí thay đổi thế nào khi hội viên có nhiều hóa đơn? |
| V2 · Đặt buổi | K07 · T32 | 1.200 | Hai phiên có cùng thấy lịch trống và ghi được hai buổi giao nhau không? Mỗi phiên phải đọc bao nhiêu lịch? |
| V3 · Báo cáo | K09 · T40 và T41 | 18 mỗi thao tác | Khi thu hẹp chi nhánh và khoảng thời gian, số trang đọc có giảm tương ứng không? |
| V3 · Lần đến gần nhất | K09 · T46 | 12 | Lịch sử 6 và 12 tháng tại một chi nhánh ảnh hưởng thế nào đến số trang đọc và nhóm hội viên chưa thấy lần đến nào? |
| V3 · Doanh thu gói | K09 · T48 | 6 | Bao nhiêu dòng còn lại sau khi lọc hóa đơn đã thu và loại gói trước khi tổng hợp 6 tháng? |
| V4 · Xét hạng | K04 · T20 | 2.000 | Tính chi tiêu 12 tháng tốn bao nhiêu lượt đọc mỗi lần thu tiền? |
| V5 · Hoa hồng | K10 · T55 | 0,4 | Mỗi buổi có được tính đúng một lần tại nơi dạy khi PT quay về chi nhánh cũ không? |

Đo Q02 (T23), sau đó Q05, Q06 và Q07 để tách chi phí tra gói, xác thực, dò lượt mở và ghi vào/ra. So sánh Q14 bên trong Q04 với thời gian trọn lần thanh toán. Với K09, T40 và T41 là hai ca đầu trong [11 báo cáo](01-phan-tich.md#bao-cao).

<a id="du-lieu"></a>

### Chuẩn bị dữ liệu

#### Bộ dữ liệu mô phỏng năm 2025

[Chương trình Python](../../data/sinh_du_lieu.py) dùng seed 2025, thư viện chuẩn và dữ liệu định danh giả lập. [Bảng đếm chi tiết](../../data/du-lieu-2025/thong-ke.json) phân biệt số dòng có trước năm 2025, số phát sinh trong năm và tổng số dòng trong tệp. Kết quả nạp vào FitLifeHub trong SSMS khớp cả 18 bảng với tổng cộng **8.883.493 dòng**. Bảy bảng dưới đây có thống kê riêng theo kỳ. Các bảng còn lại được tính theo quy mô cuối kỳ.

| Quan hệ giao dịch | Trước kỳ | Phát sinh năm 2025 | Tổng trong tệp |
|---|---:|---:|---:|
| HoaDon | 79.400 | 876.000 | 955.400 |
| ChiTietHoaDon | 79.400 | 1.533.000 | 1.612.400 |
| ChiTietGoi | 79.400 | 182.500 | 261.900 |
| NoiLapTheoNgay | 17.472 | 17.520 | 34.992 |
| CheckIn | 0 | 5.420.250 | 5.420.250 |
| LichHen | 0 | 328.500 | 328.500 |
| KyDayTheoNgay | 0 | 65.700 | 65.700 |

Trong 78.100 hồ sơ cũ, 76.900 có gói Gym đầu kỳ và 1.200 hồ sơ dùng để thử từ chối. Có thêm 2.500 đơn gói PT trước kỳ để đặt lịch từ ngày đầu. Ngày kết thúc gói và kỳ công tác là cận trên loại trừ. Thời hạn danh mục tính theo tháng. Hạng chốt tại cuối ngày 31/12/2025 theo chi tiêu đã thu trong năm. Ngưỡng thử của Silver, Gold và Platinum lần lượt là 0, 6 và 12 triệu đồng, tương ứng giảm 2%, 5% và 10%. Đây là tham số sinh mẫu.

Mỗi ngày 7.425 trong 14.850 lượt được phép vào bắt đầu trong khung 17–20h. Các chi nhánh có lượng khách khác nhau. Các lượt bị từ chối, lần đổi lịch và yêu cầu đặt thất bại chỉ được tính vào tải giao dịch vì mô hình không lưu lịch sử yêu cầu. Lượt tập trong bộ lịch sử đều đã đóng. Số tồn là ảnh chụp tại cuối kỳ, gồm cả sản phẩm hết hàng và sản phẩm còn một đơn vị.

**Bộ dữ liệu đã nạp.** Chuyển các tệp vào `data/` chỉ thay đổi đường dẫn trên đĩa. Với CSDL đã có đủ dữ liệu, chuyển thẳng sang [đo bản A](#ssms).

**Kiểm tra hoặc sinh lại.** Chạy từ thư mục `FitLifeHub/`. Chương trình đọc [schema.sql](../../../schema.sql) tại thư mục cha của dự án. Khi dùng vị trí khác, thêm `--schema "đường-dẫn-đến-schema.sql"`. Cả hai lệnh chỉ xử lý tệp cục bộ.

| Mục đích | Lệnh |
|---|---|
| Kiểm tra 18 TSV hiện có, cập nhật `thong-ke.json` và đường dẫn tuyệt đối trong `nap-du-lieu.sql` sau khi di chuyển | `python data/sinh_du_lieu.py --verify-only` |
| Sinh một bộ đối chứng cùng seed tại thư mục mới chưa tồn tại | `python data/sinh_du_lieu.py --output data/du-lieu-moi --seed 2025` |

**Nạp lần đầu trên CSDL trống.** Trong SSMS, tạo hoặc chọn CSDL `FitLifeHub`. Kiểm tra `SELECT DB_NAME();` ngay trong cửa sổ chứa [schema.sql](../../../schema.sql) trước khi tạo bảng. Khi 18 bảng đã có sẵn thì bỏ qua bước tạo. Chỉ chạy [nap-du-lieu.sql](../../data/du-lieu-2025/nap-du-lieu.sql) khi các bảng đều trống. Tài khoản dịch vụ SQL Server cần đọc được TSV và người chạy cần có quyền nạp hàng loạt. Tập lệnh kiểm tra 23 khóa ngoại, nạp theo thứ tự phụ thuộc, đối chiếu số dòng và hoàn tác khi gặp lỗi.

#### Điều kiện đối chứng

Bản A sử dụng [schema.sql](../../../schema.sql) theo [kết quả đối chiếu 18 quan hệ](02-thiet-ke.md#schema). Các thay đổi tối ưu của bản B được lưu riêng. Mẫu gồm 365 ngày phát sinh giao dịch và 12 kỳ lương. Đối chiếu [quy mô](02-thiet-ke.md#workload) trước và sau khi cộng dữ liệu đầu kỳ cho hội viên cũ. Cặp nhân viên và ngày ở hai quan hệ theo ngày được tính một lần dù có nhiều lịch hoặc hóa đơn.

1. Tạo ChiNhanh, HangHoiVien, Nguoi và MatHang. Khi nạp, bảo đảm mỗi kiểu cha có đủ kiểu con. Nạp nhân viên và kỳ công tác đầu trong cùng đơn vị công việc.
2. Tạo CungCap và TonKho. Tạo NoiLapTheoNgay trước HoaDon, sau đó nạp ChiTietHoaDon và ChiTietGoi. Tạo KyDayTheoNgay theo kỳ công tác trước khi nạp LichHen. Tạo CheckIn trực tiếp từ hội viên và chi nhánh.
3. Mỗi bảng **được chọn minh họa chỉ mục** cần ít nhất 70.000 dòng theo đề tr. 4. Ưu tiên CheckIn, HoaDon, ChiTietHoaDon, ChiTietGoi và LichHen. Nếu chọn CongTac để minh họa chỉ mục, quy mô của nó cũng phải đạt yêu cầu. Giữ 12 chi nhánh theo bối cảnh đề. Mẫu năm có 65.700 dòng KyDayTheoNgay và 17.520 dòng NoiLapTheoNgay trước dữ liệu đầu kỳ. Nếu chọn một trong hai để minh họa chỉ mục, cần kiểm tra số lượng và mở rộng kỳ khi thiếu.
4. Dùng mẫu phân bố có cơ sở đông và ít khách, người không có gói, nhiều gói cùng dòng, hóa đơn nhiều sản phẩm, ngày sát biên tháng và PT trở về cơ sở cũ. Kiểm tra số dòng, bản ghi mồ côi, cặp trùng, kiểu con và dữ liệu dẫn xuất bằng truy vấn độc lập.

<a id="ssms"></a>

### Thực thi và thu minh chứng trên SSMS

Bản A dùng lược đồ chuẩn hóa và các chỉ mục do khóa tạo ra. Giữ nguyên tham số và trạng thái đầu mỗi lượt. Khi đo C, dùng Q04 và Q14 của PA09, Q11 của PA07 và 11 tệp gốc.

**Chạy một lần cho mỗi tệp.** Mở [Q01](../../baseline/Q01-Tra-hoi-vien.sql) hoặc một tệp khác trong [Q01–Q14](02-thiet-ke.md#q14) ở cửa sổ SSMS mới. Kiểm tra **Include Actual Execution Plan** đang tắt. Chỉ nhấn `Ctrl+M` nếu cần tắt tùy chọn này. Nhấn `F5` để chạy toàn bộ tệp. Mỗi tệp chọn `FitLifeHub`, chạy lần lượt từng ca rồi trả hai bảng cuối gồm tổng hợp và mẫu thời gian từng lượt.

#### Số lần chạy trên mỗi bộ tham số

Mỗi tệp tự chạy các lượt làm nóng, đo và đối chiếu. Chạy một lần cho mỗi cấu hình.

| Mã | Ca thử | Làm nóng/ca | Đo/ca | Tổng mẫu đo |
|---|---|---:|---:|---:|
| Q01 | SĐT, CCCD, không tìm thấy | 3 | 40 | 120 |
| Q02 | Hai gói, còn một gói đúng biên hết hạn, không có gói | 2 | 20 | 60 |
| Q03 | Lập hai dòng, lập kèm điều chỉnh | 2 | 20 | 40 |
| Q04 | Đơn hỗn hợp lên hạng, đơn bán lẻ giữ hạng | 2 | 20 | 40 |
| Q05 | Được vào, bị từ chối | 3 | 40 | 80 |
| Q06 | Không có lượt mở, có một lượt mở | 2 | 20 | 40 |
| Q07 | Thêm giờ vào, cập nhật giờ ra | 3 | 40 | 80 |
| Q08 | Giao nhau, tiếp giáp | 2 | 20 | 40 |
| Q09 | Gói còn 6 buổi, gói còn 8 buổi | 2 | 20 | 40 |
| Q10 | Doanh thu CN01 và CN12 tháng 6 | 2 | 10 | 20 |
| Q11 | Lấp đầy theo giờ CN01 và CN12 tháng 6 | 2 | 10 | 20 |
| Q12 | Doanh thu gói toàn chuỗi trong 6 tháng cuối năm | 2 | 10 | 10 |
| Q13 | Hoa hồng tại CN01 và CN02 trong tháng điều chuyển | 2 | 10 | 20 |
| Q14 | Hội viên có 12, 1 và 25 hóa đơn đã thu | 2 | 20 | 60 |

Tổng cộng **30 ca, 670 lượt đo, 67 lượt làm nóng và 30 lượt đối chiếu** cho một phiên bản. Đây là ngân sách thử ban đầu của nhóm. Q01 và Q07 là thao tác ngắn dễ bị nhiễu thời gian. Q05 có mục tiêu độ trễ tại cổng. Nhóm này lấy 40 mẫu mỗi ca. Các ca nghiệp vụ khác lấy 20 mẫu. Báo cáo theo kỳ lấy 10 mẫu ban đầu để giới hạn thời gian đọc và tổng hợp lịch sử. Khi chênh lệch A/B nhỏ so với dao động giữa các lần chạy, lặp thêm cả cặp A/B ở cùng điều kiện trước khi kết luận. Giữ nguyên bộ tham số và số lượt trên hai bản. So sánh từng ca, tránh gộp các nhánh nghiệp vụ khác tần suất vào một trung bình chung.

#### Cách đọc kết quả

- `AvgElapsed_ms`, `Median_ms`, `Min_ms`, `Max_ms` dùng đồng hồ tại phiên SQL Server quanh lần gọi truy vấn, gồm chi phí nhận kết quả vào biến bảng khi có. Thời gian chuẩn bị dữ liệu, kiểm tra kết quả, hoàn tác và hiển thị trong SSMS nằm ngoài khoảng đo. Với thao tác quá ngắn, độ phân giải đồng hồ có thể cho giá trị 0. Xem thêm số trang đọc và lặp lại trước khi đánh giá.
- `P95_ms` chỉ hiện khi ca có ít nhất 40 mẫu. Đây là chỉ số tham khảo trong một phiên. Để kết luận về mục tiêu 50 ms tại cổng cần đo trọn luồng khi có tải đồng thời.
- `AvgCPU_ms`, `AvgLogicalReads`, `AvgSql_ms` lấy từ chênh lệch bộ đếm [sys.dm_exec_query_stats](https://learn.microsoft.com/en-us/sql/relational-databases/system-dynamic-management-objects/sys-dm-exec-query-stats-transact-sql?view=sql-server-ver16) sau làm nóng và sau lượt đo cuối. Cộng CPU, lượt đọc logic và thời gian SQL của các câu trong lô được đánh dấu riêng cho từng ca rồi chia số lần đo. `AvgSql_ms` và thời gian đo quanh lần gọi có phạm vi khác nhau. Mỗi ca tái sử dụng văn bản riêng, do đó phép thử chưa đánh giá ảnh hưởng của việc dùng chung kế hoạch giữa các ca.
- Trên SQL Server 2022, khi thiếu `VIEW SERVER PERFORMANCE STATE` hoặc bộ đếm không khớp, ba cột trên để `NULL`. Kiểm tra cột `BoDem` trước khi ghi nhận. Kế hoạch XML cần quyền `SHOWPLAN`. Messages của lượt đối chiếu chỉ mô tả lần chạy đó.
- Q03, Q04, Q06, Q07 và Q14 chạy từng lượt trong giao dịch có `ROLLBACK`. Q06 và Q07 dựng lượt mở tạm khi cần vì dữ liệu gốc đều đã đóng. Thời gian ghi chưa bao gồm chi phí xác nhận giao dịch thực. Nếu hủy giữa chừng, kiểm tra `SELECT @@TRANCOUNT;` trong cửa sổ thử và hoàn tác giao dịch thử còn mở.

**Kết quả dự kiến để đối chiếu** dùng tham số mặc định của bản A. Đây là các giá trị kiểm tra tính đúng trước khi so sánh hiệu năng.

| Phép đo | Kết quả cần đối chiếu |
|---|---|
| Q01, Q02, Q05 | SĐT `0900000001` trả về `N000001`. Ngày 15/01/2025 tại CN01 có hai đơn vị gói Gym còn hạn, quyền tập bằng 1. |
| Q03, Q04, Q14 | Q03 sau điều chỉnh có hai đơn vị G01 và một SP002. Q04 thu 8.189.000 đồng, cấp hai gói và chuyển Gold sang Platinum ở ca hỗn hợp. Ca bán lẻ thu 209.000 đồng và giữ Gold. Q14 chạy độc lập cho N034180 có tổng 11.335.010 đồng, 113 điểm và hạng Gold. |
| Q06, Q07 | Q06 trả 0 dòng rồi 1 dòng với mã 900000001. Q07 đo riêng thêm lượt và đóng lượt mẫu sau 60 phút. |
| Q08, Q09 | L0000001 trùng PT và L0000004 trùng hội viên. Gói thứ nhất trên dòng 1 của H0072305 còn 6 trong 12 buổi. |
| Q10, Q11 | CN01 tháng 6/2025 có 8.053 hóa đơn đã thu với 8.981.998.900 đồng. Khung 17–18 giờ có 19.037 lượt đến, tỷ lệ lấp đầy 27,65%. |
| Q12 | Trong sáu tháng cuối năm 2025, G04 đứng đầu với 41.692.500.000 đồng trước phân bổ giảm giá chung. |
| Q13 | Tháng 1/2025, N000001 có 64 buổi ở CN01. Ca CN02 trả 77 buổi sau điều chuyển. |

Các tệp đo từng phiên. Q08 chỉ phát hiện khoảng giao nhau. Cần thực nghiệm nhiều phiên riêng để đánh giá tranh chấp đặt lịch, bán hàng và tải đồng thời tại cổng.

Lưu Results, Messages và kế hoạch thực thi của từng bản. Có thể dùng tệp xuất cho các bảng dài và ảnh SSMS cho kế hoạch. [Q01 bản A](02-thiet-ke.md#q01-a) có đủ 120 mẫu trong `Q01.rpt`. Ba đoạn XML trong tệp chỉ dài 256 ký tự mỗi đoạn nên dùng ảnh gốc của lượt thu kế hoạch riêng. Khi cần xem thuộc tính toán tử, lưu thêm tệp `.sqlplan` từ lưới kết quả.

| Ảnh | Nội dung cần đọc được | Căn cứ phân tích |
|---|---|---|
| Results | Câu SQL và kết quả, hoặc trạng thái dữ liệu sau khi ghi | Đối chiếu tập khóa, số dòng và giá trị giữa hai bản trên toàn bộ kết quả. Ảnh chỉ minh họa phần đang hiển thị. |
| Messages | [Logical reads](https://learn.microsoft.com/en-us/sql/t-sql/statements/set-statistics-io-transact-sql?view=sql-server-ver16) theo bảng, [CPU time và elapsed time](https://learn.microsoft.com/en-us/sql/t-sql/statements/set-statistics-time-transact-sql?view=sql-server-ver16) trong mục SQL Server Execution Times | Tách thời gian biên dịch khỏi thực thi. Xác định bảng đóng góp nhiều lượt đọc nhất. |
| Execution Plan | Kế hoạch thực tế và thuộc tính toán tử cần giải thích, gồm số dòng ước lượng và thực tế | Đối chiếu số dòng đọc và trả về, số lần thực hiện, cách truy cập, nối bảng và cảnh báo. Kiểm tra nhận định bằng số đo IO và thời gian. |

<a id="luu-minh-chung"></a>

#### Thư mục kết quả SSMS

Giữ nguyên [SQL gốc](../../baseline/) và [minh chứng A hiện có](../../results/baseline/). Mỗi cấu hình giữ một bộ minh chứng chính thức. Lưu riêng kết quả đo lại trên máy khác nếu cần đối chứng. Ví dụ dưới đây dùng đường dẫn tương đối từ gốc repo.

| Cấu hình | Thư mục ví dụ |
|---|---|
| A đo lại | `results/baseline/Q06/TV1/` |
| B độc lập | `results/optimized/PA03/B2/Q06/` |
| C toàn hệ thống | `results/optimized/C/Q01/` |

| Minh chứng | Ví dụ cho [Q02 bản A](../../results/baseline/Q02/) |
|---|---|
| Tập kết quả, Messages và số đo | `Q02.rpt` nếu dùng Results to File. Khi dùng Results to Grid, có thể lưu hai bảng cuối thành `summary.csv`, `detail.csv` và lưu Messages vào `messages.txt`. |
| Ảnh kế hoạch theo thứ tự ca | `plan-01.png`, `plan-02.png`, `plan-03.png`. Ở C chỉ chụp thêm khi cần giải thích kết quả. |
| Kế hoạch gốc nếu lưu từ lưới kết quả | `plan-01.sqlplan`. Nếu một ca có nhiều kế hoạch, thêm số thứ tự câu lệnh như `plan-01-02.sqlplan`. |

Ở B, lưu `index.rpt` tại thư mục biến thể khi có thay đổi cấu trúc. PA10 lưu thêm `partition.rpt`. Ở C, [hướng dẫn SSMS](../../optimized/C/README.md) quy định tệp kiểm tra chung và thư mục từng Q.

Trang DoKiem ghi mã thao tác và tham số ở cột D, số đọc logic và CPU ở L–M, kết quả đối chiếu ở O, đường dẫn ảnh và log ở P. Chỉ điền sau khi chạy.

**Lưu minh chứng.** Lưu cả bảng tổng hợp và bảng thời gian từng lượt, ghi mã ca cùng mã Q. Với V1, lấy độ trễ đầu cuối, phân vị và số yêu cầu đồng thời từ nhật ký chạy tải. Với V2 và V4, chụp thêm hai cửa sổ SSMS có mã phiên khác nhau (`SELECT @@SPID`) và kết quả kiểm tra sau khi cả hai giao dịch kết thúc.

### Đối chứng

Ghi phiên bản hệ quản trị, cấu hình, bộ dữ liệu, tham số, mức đồng thời, cách làm nóng bộ nhớ, số lần chạy và số lỗi. So khớp kết quả trước khi diễn giải tốc độ. Ô trống trong DoKiem nghĩa là chưa đo.

| Mã | Dữ liệu và thao tác | Minh chứng cần có |
|---|---|---|
| V1 | Tăng dần tải K05–K06, gồm thử vượt 10.000 lượt đồng thời nếu thiết bị đáp ứng. Đo riêng Q02, Q05, Q06 và toàn lượt vào | Số yêu cầu thật sự chồng thời gian, chờ kết nối, p50/p95/p99, cực đại, số lượt từ 50 ms và lỗi. Nêu tải cao nhất đạt được nếu chưa đủ quy mô |
| V2 | Thử cùng PT khác hội viên, cùng hội viên khác PT, khoảng giao một phần, nối đuôi và đổi lịch vào giờ bận | Lịch đã ghi sau mỗi lần chạy. Không có hai lịch chiếm chỗ giao nhau của cùng PT hoặc cùng hội viên. Kiểm tra cả thao tác đổi lịch |
| V3 | Hơn 300.000 lượt mỗi tháng qua nhiều tháng. Chạy K09 trên một cơ sở và toàn chuỗi | Số phân vùng đọc, số trang đọc, CPU, độ trễ cập nhật và kết quả đối chứng. So khớp [tỷ lệ lấp đầy](02-thiet-ke.md#lap-day) với dữ liệu tính tay. Thử lượt qua biên giờ và sức chứa bằng 0 |
| V4 | Cùng một hội viên thanh toán đồng thời ở hai quầy. Thử khoản thu đến biên 12 tháng khi không có giao dịch mới | Thời gian đến lúc có thể in, kết quả tính lại trên cùng dữ liệu và thời điểm, sai lệch nếu có |
| V5 | PT có các kỳ A → B → A, các buổi trước và sau chuyển, buổi chưa có tiền | Nối LichHen → KyDayTheoNgay → CongTac. Bảng chi tiết theo MaLichHen, MaNV, NgayBatDauCongTac và MaCN. Tổng từng nơi khớp tổng các buổi đủ điều kiện |

<a id="demo"></a>

## 3. Kịch bản demo

Đối chứng trên [hai database A và Final](../../optimized/demo/README.md) khôi phục từ cùng bản sao lưu. Dùng SSMS thu SQL và kế hoạch thực thi của từng kết nối. Kiểm tra dữ liệu đầu kỳ trước khi so sánh. Hai phiên tranh chấp trong cùng kịch bản phải kết nối cùng một database.

### Kiểm thử hai phiên trước khi chạy xuyên suốt

Áp dụng [ma trận giao dịch KB01–KB08](02-thiet-ke.md#giao-dich-demo) trên FitLifeHub_Final sau khi [verify-pair.sql](../../optimized/demo/verify-pair.sql) báo `PAIR_OK`. Nếu đối chứng trên A, mở cả hai phiên mới trên FitLifeHub_A. Ưu tiên KB04 và KB05 vì cần chứng minh hai yêu cầu cùng tranh một tài nguyên.

1. Mở hai cửa sổ SSMS, kiểm tra cùng database và khác `@@SPID`. Lưu mã dữ liệu thử và trạng thái ban đầu. Dùng dữ liệu mới hoặc khôi phục cùng điểm xuất phát cho từng nhánh.
2. A dừng sau khi giữ khóa hoặc ghi thay đổi, trước COMMIT. B gửi yêu cầu cạnh tranh. Ghi thời điểm B bắt đầu, kết quả hoặc trạng thái chờ. Chỉ tạm dừng trong bản thử.
3. Cho A COMMIT, chờ B kết thúc. Dùng cửa sổ thứ ba đọc lại dữ liệu đã xác nhận. Thử lại với A ROLLBACK và đổi vai khi cần. Với báo cáo, mở giao dịch đọc mới sau khi A kết thúc.
4. Lưu kết quả A, B, thời gian chờ và dữ liệu đối chiếu cuối theo từng KB. Kiểm tra cả hai phiên có `@@TRANCOUNT = 0`. Timeout hoặc deadlock chưa chứng minh quy tắc nghiệp vụ được thực thi. Ghi riêng ca chưa đạt và lỗi cần xử lý.

### Diễn tập xuyên suốt

Xem [bảng K → Q → PA → KB và đặc tả tám kịch bản](02-thiet-ke.md#ung-dung). Dùng bộ dữ liệu thử riêng, lưu trạng thái trước khi bắt đầu và chọn cùng tháng cho ngày mua, lượt tập, ngày dạy và điều chuyển. Ghi nhận số liệu báo cáo trước và sau để kiểm tra phần thay đổi trên nền dữ liệu lớn. Các lượt đo có ROLLBACK không tạo dữ liệu chuyển tiếp. Trong diễn tập, xác nhận các giao dịch thành công và chỉ hoàn tác giao dịch lỗi.

| Luồng | Thứ tự và dữ liệu dùng lại | Minh chứng cần lưu |
|---|---|---|
| Hội viên Gym | KB01 → KB02 → KB03 → KB07 và KB08. Dùng lại mã người, đơn đã thu và gói còn hạn. KB08 lấy dòng gói của KB02 | Hồ sơ, dòng nháp đã sửa và xóa, hạng trước và sau, mã lượt vào ra, giờ có mặt, chênh lệch doanh thu |
| Dịch vụ PT | KB01 → KB02 → KB04 → KB06. Dùng hai hội viên khác nhau. Hoàn thành buổi trước và sau ngày chuyển | Mã hai phiên, lịch thành công và bị từ chối, số buổi còn lại, kỳ công tác và tiền theo từng nơi |
| Bán lẻ | KB01 → KB05 → KB07. Đối chiếu thêm KB08 để loại dòng bán lẻ | Tồn hai chi nhánh, hai đơn, trạng thái sau khi cả hai phiên kết thúc và số tiền thực thu |

Khi trình diễn chung, dùng lại dữ liệu KB01 và KB02, hoàn thành KB03–KB06 rồi mới chạy KB07 và KB08. Nếu chạy riêng từng luồng, dựng lại tiền điều kiện trên cùng bản dữ liệu đầu kỳ. Chọn khoảng sáu tháng của KB08 bao gồm tháng đang thử.

**Kiểm chứng kỹ thuật.** Lưu kết quả hai phiên theo [C6](02-thiet-ke.md#kiem-soat-dong-thoi) và thời điểm làm mới theo [C7](02-thiet-ke.md#tong-hop-v3). Đối chiếu kết quả với Q10–Q12 tại cùng mốc. Kèm số đo A/B theo từng phương án, ghi rõ kết quả nào lấy từ benchmark và kết quả nào quan sát khi thao tác. Dùng phép thử V1 riêng để đánh giá tải tại cổng.

## 4. Truy vết bàn giao

| Đầu ra | Căn cứ | Bằng chứng |
|---|---|---|
| Quan niệm | A01–B03 | [EERD](FitLifeHub-EERD.drawio), từ điển, 16 mối kết hợp, điều kiện ngoài ký hiệu |
| Logic | C01–C04 | Lược đồ, khóa, chuẩn hóa, dữ liệu hợp lệ và dữ liệu phải từ chối |
| Vật lý | D01–I03 | TanSuat, TruyVan, MaTran, BonTruyVan, HoSoTV, TruyXuat, TaiGio, DoKiem, mã SQL và kết quả trước–sau |
| Ứng dụng | F01–J03 | Tìm kiếm, thêm, xóa, sửa, thống kê ở các nghiệp vụ tần suất khác nhau, hướng dẫn và demo |
