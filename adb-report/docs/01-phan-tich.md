# 01 · Phân tích dữ liệu FitLife Hub

[Hồ sơ](README.md) · [EERD và thiết kế](02-thiet-ke.md#eerd) · [Kế hoạch](03-ke-hoach.md) · [Sổ theo dõi](FitLifeHub.xlsx)

## 1. Nguồn yêu cầu

[EERD đã chốt](FitLifeHub-EERD.svg) xác định thực thể, thuộc tính và mối kết hợp. [Đề CSC12002](2627-CSDLNC-DA.CLC.pdf) trang 2–4 cung cấp bối cảnh 12 chi nhánh, các vấn đề phải giải quyết, truy vấn gợi ý và yêu cầu nghiệm thu. Các kịch bản dưới đây áp dụng [bảy quy tắc đã duyệt](02-thiet-ke.md#quy-tac-da-duyet). Xem [kết quả kiểm chứng](02-thiet-ke.md#kiem-chung-quan-niem). Những điều kiện hình chưa quy định được tách riêng ở mục 4.

### Khung nhìn nghiệp vụ

| Người sử dụng | Câu hỏi cần trả lời | Nguồn dữ liệu |
|---|---|---|
| Hội viên | Tôi đã mua từng gói nào, còn hạn đến ngày nào, đã đặt lịch với ai? | HoaDon → ChiTietHoaDon → ChiTietGoi → LichHen → KyDayTheoNgay → CongTac |
| Lễ tân | Ai đã vào chi nhánh này, vào lúc nào và ra lúc nào? | CheckIn → HoiVien → Nguoi và CheckIn → ChiNhanh |
| Nhân viên bán hàng | Chi nhánh cung cấp những gói nào, số tồn của từng sản phẩm tại đây và giá đã bán là bao nhiêu? | CungCap, MatHang, GoiDichVu, SanPhamBanLe, TonKho, ChiTietHoaDon |
| PT | Tôi phụ trách những buổi nào tại từng nơi công tác? | NhanVien → CongTac → KyDayTheoNgay → LichHen |
| Quản lý | Chi nhánh nào phát hành hóa đơn, nơi nào ghi nhận lượt tập, nơi nào chi trả hoa hồng theo buổi? | Nơi bán qua HoaDon → NoiLapTheoNgay. Nơi vào qua CheckIn. Nơi dạy qua LichHen → KyDayTheoNgay → CongTac |

Các đường truy xuất dùng [18 quan hệ sau chuẩn hóa](02-thiet-ke.md#luoc-do-co-so). Các khung nhìn phục vụ phân tích nhu cầu dữ liệu. Sơ đồ chưa xác định tài khoản đăng nhập hay quyền truy cập.

<a id="kich-ban"></a>

## 2. Mười kịch bản liên kết

K01–K10 dùng để ước lượng tần suất và số lượt truy xuất. [Tám kịch bản demo KB01–KB08](02-thiet-ke.md#ung-dung) sử dụng lại các thao tác này theo [ba luồng diễn tập](03-ke-hoach.md#demo). Mỗi thao tác được tính theo mã K gốc để tránh tính hai lần khi nhiều luồng cùng lập đơn và thanh toán.

| Mã | Nghiệp vụ | Dữ liệu và thao tác dự kiến | Tình huống kiểm chứng |
| --- | --- | --- | --- |
| K01 | Hồ sơ hội viên | Tra người theo mã, đối chiếu họ tên, số điện thoại, Email và CCCD. Ghi ngày đăng ký và hạng của hội viên. Khi người đó cũng là nhân viên, dùng chung định danh người. | Một người có hai vai trò vẫn chỉ có một hồ sơ liên hệ. Hai kết quả trùng tên không được tự gộp. |
| K02 | Danh mục và tồn kho | Chọn chi nhánh để tra, thêm hoặc gỡ gói trong CungCap. Với sản phẩm, xem và điều chỉnh số lượng tồn riêng của từng cặp chi nhánh và sản phẩm. | Cùng một sản phẩm ở hai nơi có thể có hai số tồn khác nhau. Không gán tồn kho cho gói dịch vụ. |
| K03 | Lập hóa đơn | Chọn người mua và nơi bán. Kiểm tra kỳ công tác của người lập tại nơi phát hành vào ngày lập. Tìm mặt hàng, nhập STT, số lượng, đơn giá bán và tiền khuyến mãi của từng dòng. Cho phép thử thêm, sửa, xóa dòng khi lập. | Một hóa đơn có thể có cả gói và sản phẩm. Đổi giá danh mục không làm đổi đơn giá đã ghi trên dòng. |
| K04 | Thanh toán và cấp gói | Đọc lại hóa đơn và hạng, ghi tình trạng, thời điểm, hình thức thanh toán và giảm giá theo hạng. Đối chiếu tồn bán lẻ. Với dòng gói, phân biệt các đơn vị bằng ThuTuGoi và ghi thời hạn thực tế. | Dòng bán hai gói có thể xác định riêng gói thứ nhất và thứ hai. Từ chối thu hóa đơn rỗng. Khi thu thành công, cấp đủ số đơn vị của từng dòng gói. |
| K05 | Check-in | Nhận mã hội viên và chi nhánh. Tra gói qua hóa đơn, đối chiếu thời gian hiệu lực, loại gói và CungCap tại nơi vào theo điều kiện được duyệt. Chỉ ghi lượt mới khi hội viên không còn lượt mở ở bất cứ chi nhánh nào. | Nơi vào lấy từ CheckIn. Khi có nhiều gói phù hợp, không thể chứng minh đã dùng gói nào chỉ bằng bản ghi lượt vào. |
| K06 | Ghi giờ ra | Tìm lượt mở toàn chuỗi theo MaHV, lấy MaCheckIn và đối chiếu hội viên với nơi tập. Cập nhật ThoiGianRa của chính lượt đó. | Phân biệt hai lần đến cùng ngày. Thử trường hợp không có mã hoặc lượt đã được ghi giờ ra. |
| K07 | Đặt và đổi lịch PT | Chọn một đơn vị gói của người mua. Đối chiếu GoiDichVu.Loai với yêu cầu PT và tra CungCap tại nơi dạy. Chọn kỳ công tác của PT tại nơi dạy. Kiểm tra người đặt là người mua. Xét giờ mở cửa, hạn gói, kỳ công tác và lịch trùng của cả PT lẫn người học. | Hai hội viên cùng yêu cầu một PT trong hai khoảng giao nhau. Chỉ một lịch được chấp nhận theo yêu cầu chống trùng của đề. |
| K08 | Theo dõi buổi PT | Tìm buổi theo MaLichHen. Khi hoàn thành, ghi hoa hồng theo đơn giá của kỳ phụ trách. Với PT hữu hạn, buổi hoàn thành tiêu một lượt, buổi hủy không tiêu lượt. Tra lại những buổi cùng đơn vị gói để đối chiếu số lượt. | Phân biệt chưa chốt tiền với số tiền bằng 0. Không thể hiện điểm đánh giá của người học. |
| K09 | Thống kê | Lọc theo kỳ và chi nhánh. Tách các truy vấn hóa đơn, dòng bán, lượt vào và buổi PT theo đúng đối tượng cần đếm rồi tổng hợp. | Một hóa đơn có nhiều dòng vẫn chỉ đóng góp một lần vào tổng doanh thu hóa đơn. |
| K10 | Công tác và lương | Tra nhân viên, chức vụ và lương cơ bản. Khi điều chuyển, xác định ngày kết thúc kỳ trước và ngày bắt đầu kỳ sau. Đối chiếu từng lịch với kỳ mà lịch tham chiếu. | Một PT quay lại nơi cũ có thể có một kỳ mới. Khoản hoa hồng của buổi trước vẫn gắn với nơi dạy trước. |

**Ví dụ xuyên suốt.** Một hội viên mua hai đơn vị cùng gói tại A và một bình nước trên cùng hóa đơn. B cũng cung cấp gói này. Khi hội viên vào tập hợp lệ ở B, lượt vào ghi B. Khi đặt buổi với PT thuộc kỳ công tác tại B bằng đơn vị gói thứ hai, người học được xác định qua hóa đơn, nơi dạy qua kỳ công tác. Sau khi PT chuyển sang C, lịch cũ vẫn trỏ tới kỳ ở B. Doanh thu hóa đơn thuộc A. Ví dụ này dùng để kiểm tra đường liên kết, chưa quyết định quyền tập khác nơi mua.

### Tần suất và cách thu thập

Kịch bản vận hành giả định của 12 chi nhánh có 37.130,8 lượt nghiệp vụ và 153.622 lần gọi thao tác bình quân ngày. [Phân tích khối lượng truy vấn](02-thiet-ke.md#workload) phân biệt lượt nghiệp vụ, lần gọi thao tác, số dòng xét và số yêu cầu đồng thời.

K01 gồm 480 lượt tra, 60 lượt tạo mới và 60 lượt sửa. K05 có 15.000 yêu cầu, trong đó 150 lượt bị từ chối trước khi ghi. K06 đóng 14.850 lượt. K07 có 900 lịch mới, 200 thay đổi và 100 yêu cầu bị từ chối. K08 gồm 810 buổi hoàn thành và 90 buổi hủy. Đây là luồng bình quân khi hoạt động ổn định, lịch đặt hôm nay có thể được thực hiện vào ngày khác. K10 có 12 lần điều chuyển và 12 lần tính lương theo chi nhánh mỗi tháng.

Mỗi K tương ứng một dòng trong **TanSuat** của [sổ Excel](FitLifeHub.xlsx). Các giá trị khởi tạo dùng để ước tính khối lượng công việc. Chưa có số liệu khảo sát thực tế. Với mỗi kỳ quan sát, ghi nguồn, ngày, số cơ sở, số ngày và số lần phát sinh. Tách yêu cầu gửi tới khỏi giao dịch thành công. Lấy số lượt chia số ngày quan sát để tính bình quân ngày. Nhân với số lần gọi trung bình của từng thao tác trong **TruyVan** để ước lượng truy vấn mỗi ngày. Cần đo riêng số yêu cầu đang xử lý đồng thời.

<a id="van-de"></a>

## 3. Năm vấn đề bắt buộc

| Mã | Yêu cầu từ đề | Đối tượng cần đo |
|---|---|---|
| V1 | Hơn 10.000 lượt quét đồng thời toàn hệ thống lúc 17–20 giờ. Tra quyền dưới 50 ms | K05–K06. Tách tra quyền theo gói khỏi thời gian ghi và đóng CheckIn |
| V2 | Hai người cùng đặt một PT, phải ngăn trùng lịch | K07–K08. Đối chiếu khoảng giờ của cùng nhân viên qua tất cả kỳ công tác |
| V3 | Dữ liệu lượt tập tăng hơn 300.000 dòng/tháng. Báo cáo hiện mất hơn một phút | K09. So sánh đọc CheckIn theo thời gian và tổng hợp HoaDon theo kỳ |
| V4 | Tính lại chi tiêu 12 tháng, điểm và hạng làm chậm thanh toán | K04. Đo thời gian thanh toán và độ khớp của giá trị dẫn xuất khi khoản thu ra khỏi kỳ |
| V5 | PT chuyển nơi làm giữa tháng gây sai hoa hồng | K08, K10. Truy ngược từng buổi qua KyDayTheoNgay về đúng CongTac. Đối chiếu tổng theo chi nhánh trước và sau khi chuyển |

<a id="gioi-han"></a>

## 4. Điều hình chưa quy định

| Chủ đề | Căn cứ hiện có | Giới hạn khi triển khai |
|---|---|---|
| Danh mục | GoiDichVu.Loai phân loại gói, SanPhamBanLe.Loai phân loại sản phẩm. CungCap ghi các cặp chi nhánh và gói hiện hành | Chưa có lịch sử thay đổi danh mục hay danh sách tiện ích độc lập. Cần thống nhất quyền sử dụng của từng loại gói và quy tắc khi chi nhánh ngừng cung cấp gói đã bán |
| Lượt vào | DX05 giới hạn một lượt mở mỗi hội viên trên toàn chuỗi | Đề tr. 2 còn yêu cầu cửa hoặc thiết bị. Chưa xác định được thiết bị hay đơn vị gói đã dùng chỉ từ CheckIn. Cần quy ước xử lý lượt quên ghi giờ ra |
| Gói và lịch | DX02–DX07 quy định việc cấp, người đặt, nơi sử dụng, khoảng thời gian và lượt PT | Cần xác định đơn vị thời hạn, ngày cuối, gói vô hạn, giữ lượt khi đặt, vắng mặt và cách ghi nhận lượt ngoài PT |
| Tiền và hạng | Đề nêu Silver, Gold, Platinum và 1 điểm cho 100.000 đồng. Hình ghi TongChiTieu12Thang, HanMuc và TyLeGiam | Cần xác định ngưỡng, tỷ lệ, khoản tiền tính điểm, cách làm tròn, mốc 12 tháng, quy tắc thanh toán và cách phân bổ giảm giá. Chưa có lịch sử chính sách |
| Nhân sự | DX06 cấm các kỳ cùng nhân viên giao nhau. DX07 chốt hoa hồng khi hoàn thành buổi | Cần quy ước biên ngày điều chuyển và cách xử lý khi đổi đơn giá giữa kỳ. ChucVu và LuongCoBan chỉ mô tả hiện tại |
| Báo cáo | ChiNhanh có SucChua. CheckIn có thời gian vào và ra | Tính được tỷ lệ lấp đầy khi xác định thời lượng hiện diện và sức chứa áp dụng. Chưa có lịch sử thay đổi sức chứa hoặc đánh giá của hội viên về PT |

Các khoảng trống trên là kết quả đối chiếu. Việc mở rộng mô hình cần được duyệt riêng.

<a id="bao-cao"></a>

## 5. Đối chiếu 11 báo cáo gợi ý

| Mã | Báo cáo | Dữ liệu và cách kiểm tra |
| --- | --- | --- |
| CN1 | Doanh thu theo ngày, tháng, quý, năm | Cộng ThanhTien một lần trên mỗi hóa đơn đủ điều kiện của chi nhánh phát hành. Cần thống nhất thời điểm ghi nhận. |
| CN2 | Hội viên đến theo giờ và tỷ lệ lấp đầy | Nhóm theo nơi vào và khung giờ. Đếm lượt đến riêng với số người hiện diện. Dùng thời gian hiện diện và SucChua để [ước tính tỷ lệ lấp đầy bình quân](02-thiet-ke.md#lap-day) |
| CN3 | Mặt hàng bán chạy | Cộng SoLuong theo mặt hàng trên các dòng bán hợp lệ. Tách gói và sản phẩm theo hai kiểu con. |
| CN4 | Tồn kho | Đọc TonKho theo chi nhánh và sản phẩm. Phân biệt cặp chưa ghi nhận với tồn bằng 0. |
| CN5 | Lịch sử của hội viên | Tra các lượt qua CheckIn và các buổi qua những đơn vị gói đã mua. Không ghép giả định một lượt với một lịch. |
| CN6 | Hiệu suất PT | Đếm lịch hoàn thành theo nhân viên của kỳ công tác. Thiếu dữ liệu đánh giá. |
| CN7 | Sắp hết hạn hoặc lâu không đến | Lọc NgayKetThuc của từng gói và lần vào gần nhất của hội viên. Nhận ngưỡng ngày từ người xem, tách người chưa từng đến. |
| CT1 | Doanh thu toàn hệ thống | Tổng hợp CN1 theo chi nhánh rồi đối soát tổng toàn chuỗi cùng kỳ. |
| CT2 | Gói doanh thu cao nhất trong 6 tháng | Nhóm ThanhTienDong của các dòng gói theo mã hàng. Muốn báo số thực thu theo gói cần cách phân bổ giảm giá chung. |
| CT3 | Tỷ lệ từng hạng | Đếm hội viên theo hạng đang xếp, chia cho tổng số hội viên. Trả về chưa xác định khi tổng bằng 0. |
| CT4 | Nhân sự và hoa hồng | Liệt kê các kỳ công tác, lương hiện tại và tổng TienHoaHong theo nhân viên, nơi dạy, kỳ báo cáo. Không có lịch sử lương. |

Xem [đường truy xuất và phương án vật lý](02-thiet-ke.md#vat-ly) cùng [tiêu chí kiểm thử](03-ke-hoach.md#do-kiem).
