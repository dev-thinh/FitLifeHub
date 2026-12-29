# 02 · Thiết kế dữ liệu FitLife Hub

[Phân tích](01-phan-tich.md) · [Kế hoạch](03-ke-hoach.md) · [Slide](README.md#slides)

[Quan niệm](#eerd) · [18 quan hệ sau chuẩn hóa](#luoc-do-co-so) · [Khóa chính](#khoa-chinh) · [Khóa ngoại](#khoa-ngoai) · [Vật lý](#vat-ly) · [Phiếu truy xuất](#truy-xuat) · [Ứng dụng](#ung-dung)

[Quyết định thiết kế vật lý](#quyet-dinh-vat-ly) · [Chi tiết PA01–PA10](#phuong-an-b) · [Kiểm soát giao dịch](#kiem-soat-dong-thoi) · [Bảng tổng hợp](#tong-hop-v3)

<a id="quan-niem"></a>
<a id="eerd"></a>

## A. Mức quan niệm

[Chỉnh sửa bằng draw.io](FitLifeHub-EERD.drawio) · [Xem SVG](FitLifeHub-EERD.svg) · [Từ điển dữ liệu](#tu-dien) · [Mối kết hợp](#moi-ket-hop) · [Định danh](#rang-buoc-eerd) · [Ràng buộc](#quy-tac-quan-niem) · [DX01–DX07 đã duyệt](#quy-tac-da-duyet) · [Kiểm chứng mô hình](#kiem-chung-quan-niem)

![EERD FitLife Hub gồm 15 thực thể và hai phân cấp](FitLifeHub-EERD.svg)

<a id="tu-dien"></a>

### A1. Từ điển dữ liệu

#### A1.1. Danh sách 15 thực thể

Dấu ngoặc vuông đánh dấu sáu thuộc tính dẫn xuất. Kiểu con thừa hưởng định danh và thuộc tính của kiểu cha. Bảng chỉ liệt kê các thuộc tính khai báo tại từng thực thể.

| Thực thể | Thuộc tính trên hình | Định danh | Ý nghĩa của một đối tượng |
| --- | --- | --- | --- |
| Nguoi | MaNguoi, HoTen, SDT, Email, CCCD, GioiTinh, NgaySinh | MaNguoi | Một cá nhân có hồ sơ trong hệ thống, kể cả khi cùng lúc là hội viên và nhân viên. |
| HangHoiVien | MaHang, TenHang, HanMuc, TyLeGiam | MaHang của hạng | Một mức xếp hạng áp dụng cho hội viên theo chính sách của hệ thống. |
| HoiVien | NgayDangKy, [Diem], [TongChiTieu12Thang] | Kế thừa Nguoi | Một người đã đăng ký sử dụng dịch vụ của FitLife Hub. |
| NhanVien | ChucVu, LuongCoBan | Kế thừa Nguoi | Một người làm việc cho hệ thống và có ít nhất một kỳ công tác. |
| HoaDon | MaHoaDon, NgayLap, [TongTien], GiamGiaTheoHang, [ThanhTien], HinhThuc, TrangThai, ThoiDiemThanhToan | MaHoaDon | Một chứng từ bán hàng do nhân viên lập cho một hội viên tại một chi nhánh. |
| CheckIn | MaCheckIn, ThoiGianVao, ThoiGianRa | MaCheckIn | Một lượt đến chi nhánh của hội viên, có thời điểm vào và thời điểm ra khi đã biết. |
| ChiNhanh | MaCN, TenCN, DiaChi, SDT, GioMo, GioDong, SucChua | MaCN | Một cơ sở hoạt động của FitLife Hub, có địa điểm, giờ hoạt động và sức chứa riêng. |
| CongTac | NgayBatDau, NgayKetThuc, DonGiaHoaHong | NhanVien + NgayBatDau | Một giai đoạn làm việc của một nhân viên tại một chi nhánh. |
| TonKho | SoLuongTon | ChiNhanh + SanPhamBanLe | Số dư hiện tại của một sản phẩm bán lẻ tại một chi nhánh xác định. |
| MatHang | MaHang, TenHang, GiaTien | MaHang của mặt hàng | Một đối tượng trong danh mục bán hàng, thuộc nhóm gói dịch vụ hoặc sản phẩm bán lẻ. |
| ChiTietHoaDon | STT, SoLuong, DonGiaBan, TienKhuyenMai, [ThanhTienDong] | HoaDon + STT | Một dòng bán đúng một mặt hàng trên một hóa đơn. Dòng có thể ghi nhiều đơn vị. |
| ChiTietGoi | ThuTuGoi, NgayBatDau, NgayKetThuc, [SoLuotConLai] | ChiTietHoaDon + ThuTuGoi | Một đơn vị gói cụ thể được cấp từ một dòng bán gói, có thời gian sử dụng riêng. |
| LichHen | MaLichHen, Ngay, GioBatDau, GioKetThuc, TrangThai, TienHoaHong | MaLichHen | Một buổi tập PT được đặt theo một đơn vị gói và giao cho một kỳ công tác phụ trách. |
| SanPhamBanLe | Loai | Kế thừa MatHang | Một sản phẩm vật chất bán theo đơn vị và có thể theo dõi tồn tại từng chi nhánh. |
| GoiDichVu | Loai, ThoiHan, SoLuot | Kế thừa MatHang | Một loại gói được chào bán trong danh mục. Nhiều đơn vị gói đã mua có thể cùng thuộc loại gói này. |

**Hai phân cấp.** Nét đôi từ kiểu cha biểu thị phân cấp đầy đủ. Vòng tròn **o** của Nguoi cho phép một người vừa là hội viên vừa là nhân viên. Mỗi người thuộc ít nhất một trong hai nhóm. Vòng tròn **d** của MatHang yêu cầu mỗi mặt hàng thuộc đúng một trong hai nhóm sản phẩm bán lẻ và gói dịch vụ.

**Hai cặp tên trùng.** MaHang và TenHang trong HangHoiVien chỉ hạng thành viên. MaHang và TenHang trong MatHang chỉ mặt hàng. Hạng và mặt hàng có miền định danh độc lập.

#### A1.2. Ý nghĩa 60 thuộc tính

Cột **Miền giá trị hoặc đơn vị** mô tả dữ liệu theo cách sử dụng trong nghiệp vụ. Các khoản tiền được diễn giải theo đồng Việt Nam. Ví dụ về nhóm sản phẩm và loại dịch vụ chỉ có tính minh họa. Ngoài các định danh và yêu cầu đã nêu, hình chưa quy định đầy đủ thuộc tính nào được phép bỏ trống.

##### Con người và hạng hội viên

| Thực thể | Thuộc tính | Miền giá trị hoặc đơn vị | Ý nghĩa |
| --- | --- | --- | --- |
| Nguoi | MaNguoi | Mã định danh | Phân biệt cá nhân trên toàn hệ thống. Hai vai trò của cùng một người dùng chung mã này. |
| Nguoi | HoTen | Họ và tên | Tên đầy đủ của cá nhân. Hai người có thể trùng họ tên. |
| Nguoi | SDT | Số điện thoại | Số liên lạc cá nhân, phân biệt với số liên hệ của chi nhánh. |
| Nguoi | Email | Địa chỉ thư điện tử | Địa chỉ liên lạc của người có hồ sơ. Đề yêu cầu thông tin này đối với hội viên. |
| Nguoi | CCCD | Số giấy tờ | Số căn cước công dân dùng để đối chiếu nhân thân. |
| Nguoi | GioiTinh | Thông tin cá nhân | Giới tính ghi trên hồ sơ của cá nhân. |
| Nguoi | NgaySinh | Ngày | Ngày sinh của cá nhân, dùng khi cần xác định tuổi tại một thời điểm. |
| HoiVien | NgayDangKy | Ngày | Ngày người này trở thành hội viên, có thể khác ngày mua gói đầu tiên. |
| HoiVien | [Diem] | Điểm | Số điểm khách hàng thân thiết tại thời điểm xét, tính từ các khoản chi đủ điều kiện theo chính sách điểm. |
| HoiVien | [TongChiTieu12Thang] | Đồng | Tổng số tiền được tính cho hội viên trong kỳ 12 tháng đang xét, lấy từ các hóa đơn đủ điều kiện. |
| HangHoiVien | MaHang | Mã định danh | Phân biệt các hạng hội viên. Mã này độc lập với mã hàng hóa trong MatHang. |
| HangHoiVien | TenHang | Tên hạng | Tên gọi của hạng. Ba hạng trong đề là Silver, Gold và Platinum. |
| HangHoiVien | HanMuc | Đồng | Mốc chi tiêu dùng khi xét hạng. Cần thống nhất cách xử lý tại đúng giá trị ngưỡng. |
| HangHoiVien | TyLeGiam | Tỷ lệ | Mức ưu đãi theo hạng, khác với số tiền giảm thực tế ghi trên từng hóa đơn. |
| NhanVien | ChucVu | Vai trò công việc | Chức vụ hiện tại, ví dụ PT, lễ tân, nhân viên bán hàng hoặc quản lý chi nhánh. |
| NhanVien | LuongCoBan | Đồng theo kỳ lương | Mức lương cơ bản hiện tại của nhân viên, tách riêng với khoản hoa hồng theo buổi. |

##### Chi nhánh và công tác

| Thực thể | Thuộc tính | Miền giá trị hoặc đơn vị | Ý nghĩa |
| --- | --- | --- | --- |
| ChiNhanh | MaCN | Mã định danh | Phân biệt cơ sở khi ghi nhận lượt vào, bán hàng, quản lý kho và xác định nơi công tác. |
| ChiNhanh | TenCN | Tên cơ sở | Tên dùng để nhận biết chi nhánh trong giao dịch và báo cáo. |
| ChiNhanh | DiaChi | Địa chỉ | Địa điểm hoạt động của chi nhánh. |
| ChiNhanh | SDT | Số điện thoại | Số liên hệ của cơ sở, độc lập với số của từng nhân viên. |
| ChiNhanh | GioMo | Giờ trong ngày | Giờ chi nhánh bắt đầu tiếp nhận khách theo lịch hoạt động thông thường. |
| ChiNhanh | GioDong | Giờ trong ngày | Giờ kết thúc hoạt động thông thường. Hình chỉ lưu một cặp giờ cho mỗi cơ sở. |
| ChiNhanh | SucChua | Người | Số người tối đa cơ sở có thể phục vụ đồng thời, làm căn cứ tính tỷ lệ lấp đầy. |
| CongTac | NgayBatDau | Ngày, định danh bộ phận | Ngày bắt đầu kỳ công tác. Dùng cùng nhân viên để phân biệt các kỳ. |
| CongTac | NgayKetThuc | Ngày | Mốc kết thúc kỳ làm việc tại cơ sở. Cần quy ước cách ghi kỳ đang mở và cách xét ngày chuyển. |
| CongTac | DonGiaHoaHong | Đồng mỗi buổi | Mức hoa hồng cho một buổi dạy thuộc kỳ công tác này. Hình cho phép các kỳ khác nhau có mức khác nhau. |

##### Mặt hàng và tồn kho

| Thực thể | Thuộc tính | Miền giá trị hoặc đơn vị | Ý nghĩa |
| --- | --- | --- | --- |
| MatHang | MaHang | Mã định danh | Mã chung cho cả hai nhóm mặt hàng. Kiểu con kế thừa mã này. |
| MatHang | TenHang | Tên mặt hàng | Tên thương mại hiển thị khi tra cứu hoặc lập hóa đơn. |
| MatHang | GiaTien | Đồng mỗi đơn vị | Giá niêm yết hiện tại của một gói hoặc một đơn vị sản phẩm. |
| GoiDichVu | Loai | Nhóm dịch vụ | Phân loại theo dịch vụ như Gym, Yoga, PT 1-1 hoặc Spa. Quyền sử dụng cụ thể phụ thuộc chính sách. |
| GoiDichVu | ThoiHan | Khoảng thời gian | Thời lượng danh nghĩa của gói. Đề nêu ví dụ 3, 6 và 12 tháng. Hai mốc hiệu lực của từng đơn vị mua nằm ở ChiTietGoi. |
| GoiDichVu | SoLuot | Lượt hoặc buổi | Hạn mức sử dụng ban đầu nếu gói giới hạn lượt. Cần phân biệt gói vô hạn với gói đã hết lượt. |
| SanPhamBanLe | Loai | Nhóm sản phẩm | Nhóm hàng bán lẻ như thực phẩm bổ sung hoặc phụ kiện tập luyện. |
| TonKho | SoLuongTon | Đơn vị sản phẩm | Số đơn vị sản phẩm còn tại cơ sở. Một cặp có số tồn bằng 0 khác với một cặp chưa ghi nhận tồn kho. |

##### Hóa đơn và gói đã cấp

| Thực thể | Thuộc tính | Miền giá trị hoặc đơn vị | Ý nghĩa |
| --- | --- | --- | --- |
| HoaDon | MaHoaDon | Mã định danh | Phân biệt chứng từ, kể cả các lần mua của cùng một người trong cùng ngày. |
| HoaDon | NgayLap | Ngày | Ngày lập chứng từ, có thể khác ngày thanh toán. |
| HoaDon | [TongTien] | Đồng | Tổng giá trị hàng và gói từ các dòng của hóa đơn. Cần xác định tổng này đã trừ khuyến mãi dòng hay chưa. |
| HoaDon | GiamGiaTheoHang | Đồng | Số tiền ưu đãi theo hạng áp dụng cho riêng hóa đơn tại thời điểm bán. |
| HoaDon | [ThanhTien] | Đồng | Giá trị sau các khoản giảm của hóa đơn. Trạng thái thanh toán cho biết đã thu tiền hay chưa. |
| HoaDon | HinhThuc | Phương thức thanh toán | Cách thanh toán của hóa đơn, ví dụ tiền mặt, VNPay hoặc thẻ. |
| HoaDon | TrangThai | Tình trạng hóa đơn | Tình trạng xử lý chứng từ dùng để xét khả năng ghi nhận doanh thu, chi tiêu và cấp gói. |
| HoaDon | ThoiDiemThanhToan | Ngày và giờ | Thời điểm thanh toán thành công, dùng để xác định kỳ ghi nhận khoản thu. |
| ChiTietHoaDon | STT | Số thứ tự, định danh bộ phận | Phân biệt các dòng trong phạm vi một hóa đơn. |
| ChiTietHoaDon | SoLuong | Đơn vị mặt hàng | Số gói hoặc số đơn vị sản phẩm được bán trên dòng. |
| ChiTietHoaDon | DonGiaBan | Đồng mỗi đơn vị | Giá bán một đơn vị ghi nhận trên dòng tại thời điểm bán, có thể khác giá niêm yết hiện tại. |
| ChiTietHoaDon | TienKhuyenMai | Đồng | Khoản khuyến mãi gắn với dòng. Cần thống nhất số tiền này áp dụng cho từng đơn vị hay toàn dòng. |
| ChiTietHoaDon | [ThanhTienDong] | Đồng | Giá trị dòng tính từ số lượng, đơn giá bán và khoản khuyến mãi của dòng. |
| ChiTietGoi | ThuTuGoi | Số thứ tự, định danh bộ phận | Phân biệt các đơn vị gói phát sinh từ cùng một dòng hóa đơn. |
| ChiTietGoi | NgayBatDau | Ngày | Mốc bắt đầu hiệu lực của đơn vị gói, có thể khác ngày lập hóa đơn. |
| ChiTietGoi | NgayKetThuc | Ngày | Mốc hết hiệu lực của đơn vị gói. Cần thống nhất có được sử dụng trong ngày này hay không. |
| ChiTietGoi | [SoLuotConLai] | Lượt hoặc buổi | Phần hạn mức chưa sử dụng của chính đơn vị gói. Với PT hữu hạn, mỗi buổi hoàn thành tiêu một lượt (DX07). |

##### Lượt vào và lịch PT

| Thực thể | Thuộc tính | Miền giá trị hoặc đơn vị | Ý nghĩa |
| --- | --- | --- | --- |
| CheckIn | MaCheckIn | Mã định danh | Phân biệt từng lượt đến, kể cả khi hội viên vào cùng cơ sở nhiều lần trong ngày. |
| CheckIn | ThoiGianVao | Ngày và giờ | Thời điểm hội viên vào cơ sở, dùng để đếm lượt đến theo khung giờ. |
| CheckIn | ThoiGianRa | Ngày và giờ | Thời điểm kết thúc lượt hiện diện. Khi chưa có mốc ra, thời lượng thực tế chưa xác định. |
| LichHen | MaLichHen | Mã định danh | Phân biệt từng buổi hẹn, kể cả các buổi của cùng hội viên với cùng PT. |
| LichHen | Ngay | Ngày | Ngày dự kiến diễn ra buổi tập, khác với ngày thực hiện thao tác đặt. |
| LichHen | GioBatDau | Giờ trong ngày | Giờ bắt đầu buổi tập vào ngày hẹn. |
| LichHen | GioKetThuc | Giờ trong ngày | Giờ kết thúc buổi tập vào ngày hẹn. |
| LichHen | TrangThai | Tình trạng lịch | Trạng thái buổi theo đề gồm đã đặt, đã hoàn thành hoặc hủy. |
| LichHen | TienHoaHong | Đồng | Khoản hoa hồng ghi khi buổi hoàn thành theo đơn giá kỳ phụ trách. Giá trị 0 biểu thị không hưởng hoa hồng. Cách ghi khoản chưa xác định cần được duyệt. |

<a id="moi-ket-hop"></a>

### A2. Từ điển 16 mối kết hợp

Mỗi hàng được đọc theo cả hai chiều. Ví dụ một nhân viên đảm nhiệm ít nhất một kỳ công tác, mỗi kỳ thuộc đúng một nhân viên. Bảng không đếm các đường phân cấp như mối kết hợp thông thường.

| A | Mối kết hợp | B | Số B ứng với một A | Số A ứng với một B | Ý nghĩa nghiệp vụ |
| --- | --- | --- | --- | --- | --- |
| HangHoiVien | Xếp hạng | HoiVien | 0..N | 1..1 | Ghi hạng hiện tại của hội viên. Một hạng có thể chưa có hội viên. |
| HoiVien | Quét thẻ | CheckIn | 0..N | 1..1 | Xác định hội viên thực hiện từng lượt vào. Tên liên kết chưa cho biết thẻ hoặc thiết bị nào được dùng. |
| HoiVien | Mua | HoaDon | 0..N | 1..1 | Xác định người mua trên chứng từ, qua đó truy ra người mua từng đơn vị gói. |
| NhanVien | Lập | HoaDon | 0..N | 1..1 | Xác định nhân viên chịu trách nhiệm lập hóa đơn, độc lập với vai trò người mua. |
| NhanVien | Đảm nhiệm | CongTac | 1..N | 1..1 | Gắn mỗi kỳ công tác với một nhân viên. Nhân viên phải có ít nhất một kỳ, kể cả khi tất cả các kỳ đã kết thúc. |
| ChiNhanh | Ghi nhận | CheckIn | 0..N | 1..1 | Xác định cơ sở mà hội viên thực sự đến trong một lượt. |
| ChiNhanh | Phát hành | HoaDon | 0..N | 1..1 | Xác định cơ sở bán hàng của hóa đơn, dùng để tổng hợp doanh thu theo nơi bán. |
| ChiNhanh | Tiếp nhận | CongTac | 0..N | 1..1 | Xác định nơi nhân viên làm việc trong từng kỳ. Một cơ sở có thể chưa có kỳ công tác nào. |
| ChiNhanh | Quản lý kho | TonKho | 0..N | 1..1 | Xác định chi nhánh chịu trách nhiệm về số dư của từng sản phẩm. |
| HoaDon | Gồm | ChiTietHoaDon | 0..N | 1..1 | Xác định chứng từ chứa từng dòng bán. Bản số cho phép hóa đơn chưa có dòng. |
| MatHang | Được bán | ChiTietHoaDon | 0..N | 1..1 | Xác định mặt hàng của từng dòng, bao gồm cả gói và sản phẩm bán lẻ. |
| ChiTietHoaDon | Cấp gói | ChiTietGoi | 0..N | 1..1 | Truy ngược từng đơn vị gói đến dòng bán đã tạo ra nó. Một dòng có thể tạo nhiều đơn vị riêng biệt. |
| ChiTietGoi | Đặt buổi | LichHen | 0..N | 1..1 | Xác định đơn vị gói được dùng cho mỗi cuộc hẹn. Một đơn vị có thể gắn với nhiều buổi khác nhau. |
| CongTac | Phụ trách | LichHen | 0..N | 1..1 | Gắn buổi với kỳ công tác cụ thể để xác định đồng thời người dạy và nơi dạy. |
| SanPhamBanLe | Có tồn | TonKho | 0..N | 1..1 | Xác định sản phẩm bán lẻ mà số dư kho đang mô tả. Không áp dụng cho gói dịch vụ. |
| ChiNhanh | Cung cấp | GoiDichVu | 0..N | 0..N | Ghi danh mục gói hiện có ở từng chi nhánh. Cả gói và chi nhánh đều có thể chưa tham gia liên kết. |

<a id="rang-buoc-eerd"></a>

### A3. Định danh và ý nghĩa đường liên kết

- **TonKho** phân biệt theo cặp chi nhánh và sản phẩm bán lẻ. Một cặp chỉ có một số lượng tồn.
- **CongTac** phân biệt theo nhân viên và ngày bắt đầu. Một nhân viên không thể có hai kỳ bắt đầu cùng ngày, kể cả ở hai chi nhánh. Định danh này chưa loại trừ hai khoảng giao nhau.
- **ChiTietHoaDon** dùng STT trong từng hóa đơn. Hai hóa đơn khác nhau có thể cùng có dòng số 1.
- **ChiTietGoi** dùng ThuTuGoi trong từng dòng. Chỉ số ¹ trên hình là chú thích. Hai đơn vị cùng dòng có thể có ngày hiệu lực khác nhau.

| Câu hỏi | Đường đọc |
|---|---|
| Ai mua gói dùng để đặt lịch? | LichHen → ChiTietGoi → ChiTietHoaDon → HoaDon → HoiVien → Nguoi |
| Lịch dùng loại mặt hàng nào? | ChiTietGoi → ChiTietHoaDon → MatHang, đối chiếu kiểu con GoiDichVu |
| Ai dạy, dạy tại đâu? | LichHen → CongTac → NhanVien → Nguoi và LichHen → CongTac → ChiNhanh |
| Hội viên vào đâu, ai phát hành hóa đơn? | CheckIn → ChiNhanh và HoaDon → ChiNhanh là hai đường độc lập |
| Gói nào đang có ở từng nơi? | ChiNhanh → CungCap → GoiDichVu → MatHang. Xem gói từng bán qua HoaDon → ChiTietHoaDon. Chi nhánh có thể cung cấp gói ngay cả khi chưa bán lần nào |

<a id="quy-tac-quan-niem"></a>

### A4. Ràng buộc nghiệp vụ ngoài ký hiệu EERD

Bản số ở A2 và định danh ở A3 đã quy định số đối tượng tham gia và cách phân biệt chúng. Các điều kiện dưới đây bổ sung ý nghĩa về thời gian, trạng thái, giá trị và sự nhất quán giữa nhiều liên kết.

#### A4.1. Yêu cầu có căn cứ trong đề

Nguồn đối chiếu là [đề CSC12002, trang 2–3](2627-CSDLNC-DA.CLC.pdf). Mã K dẫn đến [các kịch bản nghiệp vụ](01-phan-tich.md#kich-ban). Cột cuối nêu cách nhận biết dữ liệu sai hoặc giới hạn kiểm chứng của hình hiện tại.

| Mã | Phát biểu | Kịch bản | Ví dụ hoặc giới hạn |
|---|---|---|---|
| RB01 | Khi tiếp nhận hội viên vào tập, phải kiểm tra hạn gói của chính hội viên đó. | K05 | Nếu tất cả gói của người mua đã hết hạn thì không có gói nào đủ điều kiện về thời gian. CheckIn chưa ghi gói được chọn. |
| RB02 | Một buổi PT 1-1 phải được đặt trước bằng gói cho phép tập PT và do nhân viên đảm nhiệm vai trò PT phụ trách. | K07, K08 | Đơn vị gói chỉ dùng cho Spa không đáp ứng yêu cầu tập PT. ChucVu chỉ cho biết chức vụ hiện tại. |
| RB03 | Hai buổi còn chiếm lịch của cùng một PT không được giao nhau, kể cả khi gắn với hai kỳ công tác khác nhau. | K07, K08, K10 | Buổi 09:00–10:00 và 09:30–10:30 của cùng PT bị trùng. Hai giờ bắt đầu khác nhau vẫn có thể dẫn đến trùng lịch. |
| RB04 | Kỳ công tác phụ trách phải phản ánh đúng PT và nơi công tác khi buổi tập diễn ra. Hoa hồng của buổi được quy về chi nhánh đó. | K08, K10 | PT chuyển từ A sang B giữa tháng. Các buổi đã dạy tại A vẫn thuộc A khi tổng hợp vào cuối tháng. |
| RB05 | Xét hạng Silver, Gold hoặc Platinum theo chi tiêu của chính hội viên. Khi xét lại hạng trong vấn đề V4, dùng chi tiêu trong 12 tháng qua. | K04, K09 | Khoản thu ra khỏi kỳ xét không còn đóng góp vào tổng 12 tháng. Mốc biên, ngưỡng và quy tắc đổi hạng cần duyệt. |
| RB06 | Mỗi 100.000 đồng chi tiêu đủ điều kiện tương ứng một điểm. | K04 | Khoản chi đủ điều kiện 200.000 đồng tương ứng hai điểm. Đề chưa quy định cách xử lý phần lẻ giữa hai hóa đơn. |

#### A4.2. Điều kiện suy ra từ ý nghĩa dữ liệu

Đây là các kiểm tra nhất quán khi đọc mô hình. Chúng không quy định thời điểm thanh toán, chính sách khuyến mãi hoặc cách tiêu lượt.

| Mã | Phát biểu | Kịch bản | Ví dụ hoặc giới hạn |
|---|---|---|---|
| RB07 | Chỉ dòng bán mặt hàng thuộc GoiDichVu mới có thể phát sinh ChiTietGoi. | K03, K04 | Dòng bán bình nước không được cấp gói, dù bản số Cấp gói cho phép nhiều đơn vị từ một dòng. |
| RB08 | Số đơn vị gói phát sinh từ một dòng không vượt SoLuong của chính dòng đó. | K04 | Dòng bán hai gói không thể cấp đơn vị thứ ba. Thời điểm phải cấp đủ thuộc DX02. |
| RB09 | SoLuong của một dòng bán là số nguyên dương. Số lượng sản phẩm thực còn trong kho là số nguyên không âm. | K02–K04 | Hai chi nhánh cùng bán một sản phẩm phải đối chiếu riêng số tồn tại từng nơi. |
| RB10 | Khi đã ghi giờ ra, ThoiGianRa phải sau ThoiGianVao của cùng lượt. Với lịch diễn ra trong một ngày, GioKetThuc phải sau GioBatDau. | K05–K08 | Với lượt vào qua nửa đêm, so cả ngày và giờ. Lịch hẹn trên hình chỉ có một ngày. |
| RB11 | Kỳ công tác và đơn vị gói có đủ hai mốc ngày thì ngày kết thúc không được trước ngày bắt đầu. | K04, K07, K10 | Trường hợp cùng ngày phụ thuộc cách hiểu mốc kết thúc. |
| RB12 | Thời điểm thanh toán thành công không được thuộc ngày trước NgayLap. Khi tính tiền, mỗi khoản giảm chỉ được tính một lần. | K03, K04 | Nếu tổng đã cộng các dòng sau khuyến mãi, không được tiếp tục trừ tổng khuyến mãi dòng lần nữa. |
| RB13 | Với gói có hạn mức, số lượt còn lại phải nằm từ 0 đến hạn mức áp dụng cho đơn vị gói đó. | K05, K07, K08 | Hai đơn vị cùng dòng phải được xét riêng. Không dùng số buổi của đơn vị thứ nhất để giảm số lượt của đơn vị thứ hai. |
| RB14 | SucChua biểu diễn số người, là số nguyên không âm. Chỉ tính tỷ lệ lấp đầy khi sức chứa và thời lượng quan sát đều dương. | K09 | Cơ sở có sức chứa bằng 0 cho kết quả chưa xác định. Cơ sở có sức chứa dương, mở cửa và không có ai hiện diện có tỷ lệ 0%. |

<a id="quy-tac-da-duyet"></a>

#### A4.3. Bảy quy tắc nghiệp vụ đã duyệt

Giữ mã DX01–DX07 để truy vết các quy tắc đã duyệt. Các ví dụ ở A5 dùng những quy tắc này để phân biệt trường hợp hợp lệ và vi phạm.

| Mã | Quy tắc đã duyệt | Cách đối chiếu trên mô hình |
|---|---|---|
| DX01 | Nhân viên lập hóa đơn phải có kỳ công tác tại chi nhánh phát hành vào ngày lập. | Đối chiếu người lập, nơi phát hành và NgayLap với cùng một kỳ CongTac. |
| DX02 | Hóa đơn đã thanh toán phải có ít nhất một dòng. Khi thanh toán thành công, cấp đủ số đơn vị trên từng dòng gói. | Đối chiếu số ChiTietGoi riêng cho mỗi cặp hóa đơn và STT. Dòng sản phẩm không sinh gói. |
| DX03 | Chỉ người mua được sử dụng đơn vị gói của mình để đặt lịch. | Đối chiếu người đặt với HoiVien của HoaDon qua đúng ChiTietGoi và ChiTietHoaDon. |
| DX04 | Khi vào tập hoặc đặt PT, nơi sử dụng phải cung cấp gói tương ứng. | Tra CungCap theo gói trên dòng bán và chi nhánh của lượt vào hoặc kỳ công tác phụ trách. Nơi mua có thể khác nơi dùng. |
| DX05 | Tại một thời điểm, mỗi hội viên có tối đa một lượt vào chưa ghi giờ ra trên toàn chuỗi và không có hai lịch tập giao nhau. | Tìm lượt chưa đóng theo hội viên, không lọc chi nhánh. Xét lịch của người mua trên mọi hóa đơn, mọi đơn vị gói và mọi PT. |
| DX06 | Các kỳ công tác của cùng nhân viên không giao nhau. Lịch PT phải nằm trọn trong kỳ công tác, hiệu lực gói và giờ mở cửa nơi dạy. | Đối chiếu theo cùng nhân viên qua tất cả chi nhánh. So cả hai đầu buổi với ba khoảng thời gian liên quan. |
| DX07 | Với gói PT hữu hạn, mỗi buổi hoàn thành tiêu một lượt, buổi hủy không tiêu lượt. Khi hoàn thành, ghi tiền hoa hồng theo đơn giá của kỳ phụ trách. | Đếm buổi hoàn thành của đúng đơn vị gói. Dùng DonGiaHoaHong của kỳ phụ trách để ghi TienHoaHong khi hoàn thành. |

**Giới hạn của mô hình.** CheckIn cho biết hội viên và nơi vào. Khi người đó có nhiều gói cùng hiệu lực, bản ghi lượt vào chưa xác định được gói thực tế đã dùng hoặc thiết bị đã quét. Vì vậy không thể tính lại số lượt vé lẻ chỉ từ CheckIn. Với các giá trị dẫn xuất, xem [nguồn dữ liệu và quy ước còn thiếu ở B3](#thuoc-tinh-dan-xuat) và [đối chiếu đề ở tài liệu 01](01-phan-tich.md#gioi-han).

<a id="kiem-chung-quan-niem"></a>

### A5. Kiểm chứng mô hình quan niệm theo giao dịch

**Kết luận.** Có thể chuyển sang rà soát thiết kế logic cho các nghiệp vụ đã duyệt. Mô hình xác định được người mua, nơi phát hành, nơi vào và nơi dạy qua các đường riêng biệt. Ba câu hỏi còn thiếu dữ liệu là thiết bị nào đã quét, đơn vị gói nào thực sự được dùng ở cửa và hội viên đánh giá PT bao nhiêu điểm.

**Phương pháp.** Theo [chương 4, tr. 34–40](README.md#slides), lần theo nhu cầu của từng nhóm người dùng trong [10 kịch bản](01-phan-tich.md#kich-ban), xét thao tác đọc, thêm, sửa và xóa. Dùng dữ liệu mẫu với các cột ở B2 để thử đường nối, các phép tính, truy vấn TV02 và truy vấn hoa hồng V5. Các điều kiện từ chối bên dưới do phép kiểm tra của bộ thử thực hiện. Kết quả chưa chứng minh hệ quản trị tự bảo đảm ràng buộc, phân quyền, thời gian đáp ứng hay tính đúng khi nhiều phiên cùng ghi.

#### A5.1. Dữ liệu dùng chung

| Đối tượng | Dữ liệu giả lập trong tháng 06/2026 |
|---|---|
| Người và cơ sở | P là hội viên. Q vừa là hội viên vừa là nhân viên bán hàng tại A. PT T và U làm tại B. A, B, C mở 06:00–22:00 và cùng cung cấp gói G. B có sức chứa 20 người. |
| Chứng từ | Ngày 01/06, Q lập hóa đơn H cho P tại A. Dòng 1 bán hai gói PT G, mỗi gói 400.000 đồng và 3 buổi. Dòng 2 bán một bình W giá 100.000 đồng. Tồn ban đầu của W tại A và B lần lượt là 5 và 7. |
| Gói và lượt vào | Các đơn vị (H,1,1) và (H,1,2) có cùng hiệu lực từ 01/06 đến trước 01/09. P vào B lúc 09:00 ngày 10/06 và ra lúc 10:00. |
| Buổi dạy | Đơn vị thứ hai có ba lịch. T dạy tại B ngày 10/06, buổi với U ngày 11/06 bị hủy, T dạy tại C ngày 20/06. T chuyển từ B sang C ngày 16/06. Đơn giá tương ứng là 50.000 và 70.000 đồng mỗi buổi. |

Để cô lập các phép thử, mẫu không giảm giá, giả định toàn bộ khoản thu được tính điểm, cả hai hội viên mang hạng Silver và mốc kết thúc được loại trừ. Đây là dữ liệu minh họa. Mẫu không xác lập ngưỡng hạng, đơn vị thời hạn hoặc quy ước ngày cuối cho toàn hệ thống.

#### A5.2. Kết quả theo kịch bản

| Mã | Thao tác và đường kiểm tra | Kết quả trên mẫu |
|---|---|---|
| K01 | Tra Nguoi qua cả HoiVien và NhanVien | Q có hai vai trò cùng tham chiếu một người. |
| K02 | Tra TonKho theo nơi và sản phẩm. Gỡ rồi thêm lại CungCap(B,G) | Khi gỡ cặp, truy vấn tại B không trả gói nào dù P đã mua tại A. Thêm lại thì tìm được cả hai đơn vị (DX04). |
| K03 | Đối chiếu kỳ công tác của Q ngày lập. Thêm rồi xóa một dòng bán thử | Q hợp lệ tại A, không hợp lệ tại B. H còn hai dòng sau khi xóa dòng thử (DX01). |
| K04 | Thử thu hóa đơn rỗng, thu H và gửi lại yêu cầu thu H | Hóa đơn rỗng bị từ chối. H chỉ sinh hai đơn vị cho dòng 1. Dòng 2 không sinh gói. Tồn W tại A còn 4 và B vẫn là 7 (DX02). |
| K05 | Tra gói tại B theo P, loại PT và ngày 10/06. Thử vào A khi lượt tại B đang mở | Có hai ứng viên nhưng chỉ một lượt vào. Sai loại, sai người hoặc đến mốc kết thúc của mẫu đều không trả gói. Lượt vào A bị từ chối (DX04–DX05). |
| K06 | Đóng lượt theo MaCheckIn | Giờ ra 08:55 bị từ chối. Lần đóng lúc 10:00 cập nhật một lượt. Lần đóng tiếp theo không cập nhật thêm. |
| K07 | Đặt theo (H,1,2). Thử người Q, giờ 05:30 và khoảng 09:30–10:30 giao với lịch 09:00–10:00 | Q không phải người mua. Buổi 05:30 ngoài giờ mở cửa. Phép dò giao giờ phát hiện cả trường hợp trùng T với người khác và trùng P với PT U. Đổi cả hai người thì phép dò không báo trùng (RB03, DX03–DX06). |
| K08 | Hoàn thành buổi ngày 10/06, thử hoàn thành lại, hủy buổi ngày 11/06 và hoàn thành buổi ngày 20/06 | Sau buổi đầu, số lượt hai đơn vị là 3 và 2. Cuối kỳ còn 3 và 1. Buổi hủy và thao tác lặp không làm giảm thêm lượt (DX07). |
| K09 | Đối chiếu báo cáo theo đúng đối tượng cần đếm | H có hai dòng, hai đơn vị gói và ba lịch nhưng chỉ đóng góp 900.000 đồng cho A. Không cộng tiền hóa đơn theo số lịch. Xem A5.3. |
| K10 | Đóng kỳ B, mở kỳ C cho T rồi đối chiếu lịch ngày 20/06 | Không nhận lịch mới của T tại B vào ngày này. Hai buổi hoàn thành của T thuộc hai kỳ khác nhau. Buổi cũ vẫn thuộc B (DX06–DX07). |

#### A5.3. Đối soát báo cáo và năm vấn đề của đề

| Báo cáo | Giá trị đối chiếu hoặc giới hạn |
|---|---|
| CN1, CT1 | A ghi nhận 900.000 đồng. B và C không phát hành hóa đơn trong mẫu. Tổng toàn hệ thống là 900.000 đồng. Khi báo cáo cần hiện cả cơ sở không có doanh thu, bắt đầu từ danh sách chi nhánh. |
| CN2 | Tại B từ 09:00 đến 10:00 ngày 10/06 có một lượt, 60 người-phút trên 1.200 người-phút khả dụng. Tỷ lệ lấp đầy bình quân là 5%. |
| CN3, CN4 | G bán hai đơn vị, W bán một. Tồn W còn 4 ở A và 7 ở B. |
| CN5, CN6 | P có một lượt vào và ba lịch, trong đó có một lịch hủy. T hoàn thành hai buổi, U không hoàn thành buổi nào. Không có dữ liệu tính điểm đánh giá. |
| CN7 | Lọc ngày kết thúc từ 25/08 đến 02/09 cho hai đơn vị của P. Q chưa từng vào, cần tách khỏi nhóm đã từng đến nhưng lâu chưa quay lại. |
| CT2 | G mang lại 800.000 đồng theo dòng bán. Vì không có giảm giá chung trong mẫu, phép thử chưa giải quyết việc phân bổ giảm giá hóa đơn cho từng gói. |
| CT3 | Cả hai hội viên đều thuộc Silver, tỷ lệ là 100%. Kết quả chứng minh cách đếm hạng đã ghi, chưa kiểm chứng quy tắc tự động nâng hoặc hạ hạng. |
| CT4 | T có một buổi ở B và một buổi ở C. Tổng hoa hồng 120.000 đồng bằng 50.000 đồng tại B cộng 70.000 đồng tại C. Chỉ tra được mức lương hiện tại. |

| Vấn đề | Đã kiểm chứng ở mức quan niệm | Việc còn lại ở mức logic hoặc vật lý |
|---|---|---|
| V1 | Tìm gói theo chủ, nơi, loại và thời gian. Kiểm tra lượt chưa đóng trên toàn chuỗi. | Kiểm tra số lượt thực còn trước khi cho dùng gói hữu hạn. Thử hai cổng đồng thời và đo mục tiêu dưới 50 ms. |
| V2 | Tìm xung đột theo cả người dạy và người học, kể cả khi đổi PT. | Bảo đảm hai yêu cầu đồng thời không thể cùng vượt qua bước kiểm tra. |
| V3 | Phân biệt doanh thu, lượt đến và thời lượng hiện diện. | Đo tải dữ liệu nhiều tháng và chi phí tổng hợp, đối chiếu các lượt qua biên kỳ. |
| V4 | Với giả định của mẫu, 900.000 đồng tương ứng 9 điểm. Có thể đọc chi tiêu theo người mua và thời điểm thu. | Xác định khoản thu đủ điều kiện, mốc kỳ, phần lẻ và ngưỡng hạng trước khi thử giao dịch ra khỏi kỳ 12 tháng. |
| V5 | Nối lịch với cả nhân viên và ngày bắt đầu kỳ để quy buổi về đúng nơi. | Thử thay đơn giá, điều chuyển khi còn lịch tương lai và đối soát kết quả khi cập nhật đồng thời. |

**Điều kiện chuyển bước.** Giữ cấu trúc EERD hiện tại. Khi rà B1–B4, phân biệt ràng buộc kiểm tra được bằng định danh và liên kết với các điều kiện cần đối chiếu nhiều đối tượng hoặc nhiều thời điểm. Các giới hạn còn lại được theo dõi ở [01, mục 4](01-phan-tich.md#gioi-han). Xem [kế hoạch thực nghiệm](03-ke-hoach.md#do-kiem) để phân biệt kết quả mẫu với kết quả đo trên hệ thống.

<a id="logic"></a>

## B. Thiết kế logic sau chuẩn hóa · 18 quan hệ

**[Xem đầy đủ 18 quan hệ ở B2](#luoc-do-co-so)**, gồm [18 khóa chính](#khoa-chinh) và [23 khóa ngoại](#khoa-ngoai). Hai quan hệ phát sinh khi chuẩn hóa là `NoiLapTheoNgay` và `KyDayTheoNgay`. Bản này dùng cho việc rà soát thiết kế logic và các truy vấn ở phần C. [B4](#chuan-hoa) trình bày cách chuyển từ 16 quan hệ ban đầu sang 18 quan hệ.

### B1. Ánh xạ EERD và khóa sau chuẩn hóa

[Quy tắc R1–R9](#anh-xa) · [18 khóa chính](#khoa-chinh) · [23 khóa ngoại](#khoa-ngoai) · [18 quan hệ](#luoc-do-co-so) · [Kết quả thử khóa](#thu-khoa)

Ánh xạ trực tiếp 15 thực thể và mối kết hợp N:N *Cung cấp* cho 16 quan hệ. [Phân rã HoaDon và LichHen](#phan-ra) thay hai quan hệ này bằng bốn quan hệ. Kết quả có **18 quan hệ, 7 khóa chính ghép và 5 khóa ngoại ghép**. Xem [B3](#thuoc-tinh-dan-xuat) để xác định nguồn tính sáu thuộc tính dẫn xuất.

<a id="anh-xa"></a>

#### B1.1. Áp dụng chín quy tắc trong slide

Số trang bên dưới theo [Chương 5 – Logical Design](slides/Chap05%20-%20Logical%20Design.pdf#page=36). Một quan hệ có thể áp dụng nhiều quy tắc. Chẳng hạn, R4 xác định khóa của ChiTietGoi và R5 xác định cách tham chiếu dòng bán.

| Quy tắc | Áp dụng trên FitLife Hub | Kết quả |
|---|---|---|
| R1 · Thực thể mạnh, tr. 36 | Dùng định danh riêng làm khóa chính và đưa các thuộc tính đơn trị vào quan hệ tương ứng. | Có 7 quan hệ có định danh riêng trên hình gồm Nguoi, HangHoiVien, ChiNhanh, MatHang, HoaDon, CheckIn và LichHen. Hai kiểu cha còn tham gia R9. |
| R2 · Thuộc tính phức hợp, tr. 37 | EERD biểu diễn HoTen và DiaChi dưới dạng một giá trị. Các giao dịch hiện tại dùng nguyên giá trị. | Giữ HoTen trong Nguoi và DiaChi trong ChiNhanh. Không tách thêm họ, tên hay thành phần địa chỉ. |
| R3 · Thuộc tính đa trị, tr. 38 | Hình không có thuộc tính đa trị. SDT của cá nhân, SDT của chi nhánh và ChucVu của nhân viên đều đơn trị theo mô hình hiện tại. | Không sinh quan hệ theo R3. Danh mục gói của cơ sở là mối kết hợp giữa hai thực thể, xử lý theo R6. |
| R4 · Thực thể yếu, tr. 39 | Ghép định danh chủ với định danh bộ phận theo [A3](#rang-buoc-eerd). | CongTac dùng nhân viên và NgayBatDau. ChiTietHoaDon dùng hóa đơn và STT. ChiTietGoi dùng toàn bộ định danh dòng bán và ThuTuGoi. |
| R5 · Mối kết hợp 1:N, tr. 40–41 | Đặt đầy đủ khóa của bên một vào bên nhiều. Nếu cột đã có do R4 hoặc R8 thì dùng lại. | 15 liên kết đầu ở [A2](#moi-ket-hop) sinh FK01–FK15. Sau chuẩn hóa, FK04, FK07 và FK14 chuyển sang hai quan hệ theo ngày. FK22 và FK23 nối giao dịch với hai quan hệ này. |
| R6 · Mối kết hợp N:N, tr. 42–43 | Mỗi cặp chi nhánh và gói được cung cấp tạo một bộ trong CungCap. | Khóa chính (MaCN, MaHang). Mỗi thành phần cũng là một khóa ngoại, lần lượt đến ChiNhanh và GoiDichVu. |
| R7 · Mối kết hợp 1:1, tr. 44 | Không có mối kết hợp 1:1 độc lập trong A2. Liên kết kế thừa có quy tắc riêng. | Không sinh khóa theo R7. |
| R8 · Thực thể kết hợp, tr. 45–47 | TonKho được nhận diện bằng hai đối tượng tham gia. CongTac và ChiTietHoaDon còn có định danh bộ phận, nên giữ cách định danh ở R4. | TonKho dùng (MaCN, MaHang) và mang SoLuongTon. Ba thực thể này đã xuất hiện trong A1, mỗi thực thể chỉ ánh xạ một lần. Không có liên kết ba ngôi. |
| R9 · Phân cấp, tr. 48–49 | Chọn phương án A cho cả hai phân cấp. Giữ quan hệ cha và từng quan hệ con. Khóa chính của mỗi kiểu con đồng thời tham chiếu kiểu cha. | HoiVien và NhanVien cùng dùng MaNguoi. GoiDichVu và SanPhamBanLe cùng dùng MaHang. Phát sinh FK18–FK21. |

**Vì sao chọn phương án A ở R9?** Với Nguoi, cùng một người có thể vừa mua hàng vừa lập hóa đơn. Hai vai trò cùng dùng một hồ sơ liên lạc. Với MatHang, dòng bán cần tham chiếu được cả gói lẫn sản phẩm, trong khi TonKho chỉ nhận sản phẩm và CungCap chỉ nhận gói. Giữ ba quan hệ trong mỗi phân cấp cho phép chọn đúng đích của từng tham chiếu.

<a id="khoa-chinh"></a>

#### B1.2. Khóa chính của 18 quan hệ sau chuẩn hóa

Khóa chính (PK) xác định duy nhất một bộ trong quan hệ. Tất cả thành phần khóa phải có giá trị. Khi một khóa gồm nhiều cột, điều kiện duy nhất áp dụng cho **cả bộ**. Ví dụ, STT có thể lặp giữa hai hóa đơn.

| Quan hệ | Khóa chính | Căn cứ chọn khóa |
| --- | --- | --- |
| Nguoi | MaNguoi | Định danh cá nhân dùng chung cho hai vai trò. |
| HoiVien | MaNguoi | Kế thừa từ Nguoi, đồng thời là FK18. |
| NhanVien | MaNguoi | Kế thừa từ Nguoi, đồng thời là FK19. |
| HangHoiVien | MaHang | Phân biệt hạng thành viên, độc lập với mã mặt hàng. |
| CongTac | MaNV, NgayBatDau | Nhân viên và ngày bắt đầu kỳ. |
| ChiNhanh | MaCN | Định danh một cơ sở. |
| MatHang | MaHang | Định danh một mặt hàng thuộc một trong hai kiểu con. |
| GoiDichVu | MaHang | Kế thừa từ MatHang, đồng thời là FK21. |
| SanPhamBanLe | MaHang | Kế thừa từ MatHang, đồng thời là FK20. |
| TonKho | MaCN, MaHang | Một số dư cho mỗi cặp cơ sở và sản phẩm. |
| CungCap | MaCN, MaHang | Mỗi cặp chi nhánh và gói xuất hiện tối đa một lần. |
| HoaDon | MaHoaDon | Định danh một chứng từ. |
| ChiTietHoaDon | MaHoaDon, STT | STT phân biệt dòng trong một hóa đơn. |
| ChiTietGoi | MaHoaDon, STT, ThuTuGoi | ThuTuGoi phân biệt các đơn vị trong cùng một dòng bán. |
| NoiLapTheoNgay | MaNV, NgayLap | Mỗi người lập có một nơi phát hành trong ngày phát sinh hóa đơn theo DX01 và DX06. |
| CheckIn | MaCheckIn | Định danh một lượt vào, kể cả khi có nhiều lần đến trong ngày. |
| LichHen | MaLichHen | Định danh một buổi hẹn. |
| KyDayTheoNgay | MaNV, Ngay | Mỗi PT có một kỳ công tác cho ngày có lịch theo DX06. |

**Hai trường hợp dễ chọn nhầm khóa**

- Nếu dùng (MaNV, MaCN) cho CongTac, một nhân viên trở lại cơ sở cũ sẽ bị trùng khóa. Dùng (MaNV, NgayBatDau) cho phép nhiều kỳ tại cùng cơ sở, đồng thời giới hạn mỗi nhân viên bắt đầu tối đa một kỳ trong một ngày. DX06 còn yêu cầu kiểm tra toàn bộ khoảng thời gian.
- Nếu dùng (MaHoaDon, MaHang) cho ChiTietHoaDon, hai dòng cùng mặt hàng trên một hóa đơn sẽ bị gộp hoặc bị từ chối. Định danh đã chốt dùng STT. Hai dòng có thể có đơn giá hoặc khuyến mãi khác nhau.

<a id="khoa-ngoai"></a>

#### B1.3. Danh sách 23 khóa ngoại sau chuẩn hóa

Mỗi dòng là một khóa ngoại (FK). Các cột ở hai phía tương ứng theo thứ tự từ trái sang phải. MaHV và MaNV là tên theo vai trò của MaNguoi. MaHangHoiVien tham chiếu mã hạng. NgayBatDauCongTac trên KyDayTheoNgay là ngày bắt đầu kỳ công tác, khác ngày dạy và ngày bắt đầu gói.

| Mã | Nguồn | Quan hệ và cột tham chiếu | Quan hệ và khóa đích |
| --- | --- | --- | --- |
| FK01 | Xếp hạng | HoiVien(MaHangHoiVien) | HangHoiVien(MaHang) |
| FK02 | Quét thẻ | CheckIn(MaHV) | HoiVien(MaNguoi) |
| FK03 | Mua | HoaDon(MaHV) | HoiVien(MaNguoi) |
| FK04 | Lập | NoiLapTheoNgay(MaNV) | NhanVien(MaNguoi) |
| FK05 | Đảm nhiệm | CongTac(MaNV) | NhanVien(MaNguoi) |
| FK06 | Ghi nhận | CheckIn(MaCN) | ChiNhanh(MaCN) |
| FK07 | Phát hành | NoiLapTheoNgay(MaCN) | ChiNhanh(MaCN) |
| FK08 | Tiếp nhận | CongTac(MaCN) | ChiNhanh(MaCN) |
| FK09 | Quản lý kho | TonKho(MaCN) | ChiNhanh(MaCN) |
| FK10 | Gồm | ChiTietHoaDon(MaHoaDon) | HoaDon(MaHoaDon) |
| FK11 | Được bán | ChiTietHoaDon(MaHang) | MatHang(MaHang) |
| FK12 | Cấp gói | ChiTietGoi(MaHoaDon, STT) | ChiTietHoaDon(MaHoaDon, STT) |
| FK13 | Đặt buổi | LichHen(MaHoaDon, STT, ThuTuGoi) | ChiTietGoi(MaHoaDon, STT, ThuTuGoi) |
| FK14 | Phụ trách | KyDayTheoNgay(MaNV, NgayBatDauCongTac) | CongTac(MaNV, NgayBatDau) |
| FK15 | Có tồn | TonKho(MaHang) | SanPhamBanLe(MaHang) |
| FK16 | Cung cấp theo chi nhánh | CungCap(MaCN) | ChiNhanh(MaCN) |
| FK17 | Cung cấp theo gói | CungCap(MaHang) | GoiDichVu(MaHang) |
| FK18 | Kế thừa của hội viên | HoiVien(MaNguoi) | Nguoi(MaNguoi) |
| FK19 | Kế thừa của nhân viên | NhanVien(MaNguoi) | Nguoi(MaNguoi) |
| FK20 | Kế thừa của sản phẩm | SanPhamBanLe(MaHang) | MatHang(MaHang) |
| FK21 | Kế thừa của gói | GoiDichVu(MaHang) | MatHang(MaHang) |
| FK22 | Phân rã HoaDon | HoaDon(MaNV, NgayLap) | NoiLapTheoNgay(MaNV, NgayLap) |
| FK23 | Phân rã LichHen | LichHen(MaNV, Ngay) | KyDayTheoNgay(MaNV, Ngay) |

**Sự tham gia bắt buộc.** Tất cả 29 cột tham chiếu phải có giá trị, kể cả từng thành phần của năm khóa ghép FK12, FK13, FK14, FK22 và FK23. Các kiểu con tham chiếu kiểu cha. Mỗi cặp CungCap tham chiếu đủ hai bên. Quy tắc này chưa quyết định thuộc tính mô tả nào được phép để trống.

**Tra hóa đơn.** H do Q lập ngày 01/06/2026. FK22 dùng (Q, 01/06/2026) tìm NoiLapTheoNgay. FK04 dẫn đến nhân viên Q và FK07 dẫn đến cơ sở A. FK03 xác định hội viên mua hàng.

**Tra lịch hẹn.** FK13 chọn đơn vị gói (H, 1, 2). FK12, FK10 và FK03 dẫn về người mua. Với buổi của T ngày 10/06/2026, FK23 chọn KyDayTheoNgay theo (T, 10/06/2026). FK14 dùng (T, 01/01/2026) tìm kỳ công tác và FK08 dẫn đến nơi dạy B. Cần đối chiếu ngày dạy với khoảng công tác theo DX06.

<a id="luoc-do-co-so"></a>

### B2. Lược đồ quan hệ sau chuẩn hóa · 18 quan hệ

Danh sách dưới đây dùng thứ tự của [bảng khóa chính](#khoa-chinh). **NoiLapTheoNgay** giữ MaCN của nơi lập hóa đơn. **KyDayTheoNgay** giữ NgayBatDauCongTac của kỳ dạy. Sáu thuộc tính dẫn xuất được trình bày ở [B3](#thuoc-tinh-dan-xuat).

```text
Nguoi(MaNguoi, HoTen, SDT, Email, CCCD, GioiTinh, NgaySinh)
HoiVien(MaNguoi, NgayDangKy, MaHangHoiVien)
NhanVien(MaNguoi, ChucVu, LuongCoBan)
HangHoiVien(MaHang, TenHang, HanMuc, TyLeGiam)
CongTac(MaNV, NgayBatDau, NgayKetThuc, DonGiaHoaHong, MaCN)
ChiNhanh(MaCN, TenCN, DiaChi, SDT, GioMo, GioDong, SucChua)
MatHang(MaHang, TenHang, GiaTien)
GoiDichVu(MaHang, Loai, ThoiHan, SoLuot)
SanPhamBanLe(MaHang, Loai)
TonKho(MaCN, MaHang, SoLuongTon)
CungCap(MaCN, MaHang)
HoaDon(MaHoaDon, NgayLap, GiamGiaTheoHang, HinhThuc, TrangThai, ThoiDiemThanhToan, MaHV, MaNV)
ChiTietHoaDon(MaHoaDon, STT, SoLuong, DonGiaBan, TienKhuyenMai, MaHang)
ChiTietGoi(MaHoaDon, STT, ThuTuGoi, NgayBatDau, NgayKetThuc)
NoiLapTheoNgay(MaNV, NgayLap, MaCN)
CheckIn(MaCheckIn, ThoiGianVao, ThoiGianRa, MaHV, MaCN)
LichHen(MaLichHen, Ngay, GioBatDau, GioKetThuc, TrangThai, TienHoaHong, MaHoaDon, STT, ThuTuGoi, MaNV)
KyDayTheoNgay(MaNV, Ngay, NgayBatDauCongTac)
```

#### B2.1. Đối chiếu số lượng cột

Từ 60 thuộc tính ở A1, tách 6 thuộc tính dẫn xuất. Ánh xạ ban đầu bổ sung 25 cột tham chiếu vào 54 thuộc tính cơ sở. Sau phân rã, hai cặp (MaNV, NgayLap) và (MaNV, Ngay) cùng xuất hiện ở quan hệ giao dịch và quan hệ theo ngày. Tổng cộng có **83 vị trí cột trên 18 quan hệ** (79 + 4), trong đó 26 vị trí thuộc PK. Có 18 FK đơn, 4 FK hai cột và 1 FK ba cột, tương ứng 29 cột tham chiếu. Cột vừa thuộc PK vừa thuộc FK chỉ tính một lần trong quan hệ chứa nó.

<a id="schema"></a>

#### Đối chiếu với tập lệnh tạo bảng

[schema.sql](../../../schema.sql) là bản ánh xạ B2 sang T-SQL. Đối chiếu theo tên bảng, thứ tự cột trong bảng và thứ tự từng thành phần khóa cho kết quả sau.

| Nội dung | Kết quả |
|---|---|
| Quan hệ và thuộc tính cơ sở | Đủ 18 bảng và 83 vị trí cột. Không thêm cột thay thế khóa ghép. |
| Khóa chính | 18 khóa gồm 26 vị trí cột. Khóa của kiểu con đồng thời tham chiếu kiểu cha. |
| Khóa ngoại | Đúng FK01–FK23, đủ 29 vị trí tham chiếu bắt buộc. Kiểu và độ dài của từng cặp cột đều phù hợp. |
| Nơi lập hóa đơn | HoaDon tham chiếu NoiLapTheoNgay bằng (MaNV, NgayLap) qua FK22. MaCN của nơi lập nằm ở NoiLapTheoNgay. |
| Kỳ dạy | LichHen tham chiếu KyDayTheoNgay bằng (MaNV, Ngay) qua FK23. FK14 dẫn tới CongTac bằng (MaNV, NgayBatDauCongTac). |
| Dữ liệu dẫn xuất | Sáu giá trị ở B3 được tính khi cần. Lược đồ cơ sở không lưu lặp điểm, chi tiêu, tiền dòng, tổng tiền, thành tiền hay số lượt còn lại. |

Tập lệnh chỉ tạo bảng và khai báo cột, khóa. Các số lượng trên được đối chiếu từ DDL. CSDL FitLifeHub đã được tạo trên SQL Server và [kết quả nạp](03-ke-hoach.md#du-lieu) khớp số dòng dự kiến ở cả 18 bảng. Kiểu T-SQL, độ dài, độ chính xác và khả năng để trống của cột mô tả là quy ước triển khai. Bản A không khai báo chỉ mục tối ưu bổ sung, phân vùng, bảng tổng hợp, thủ tục hay trigger. [SQL Server tự tạo chỉ mục duy nhất để thực thi khóa chính](https://learn.microsoft.com/en-us/sql/relational-databases/tables/primary-and-foreign-key-constraints?view=sql-server-ver16). Các chỉ mục này được giữ ở cả hai bản đối chứng.

Kết quả đối chiếu xác nhận **cấu trúc B2**. Các quy tắc ngoài PK/FK ở B2.3, điều kiện DX01–DX07 và công thức B3 cần được kiểm tra riêng khi ghi hoặc truy vấn. Ví dụ, FK14 kiểm tra kỳ được tham chiếu có tồn tại, còn ngày hẹn thuộc khoảng hiệu lực của kỳ phải được kiểm tra thêm. Thiết bị quét, gói thực tế dùng cho một lượt CheckIn và điểm đánh giá PT nằm ngoài B2.

<a id="thu-khoa"></a>

#### B2.2. Kiểm chứng khóa bằng dữ liệu mẫu

Mẫu đối chiếu gồm 18 quan hệ, 18 PK và 23 FK, yêu cầu đủ giá trị cho các cột khóa và kiểm tra tham chiếu. Mẫu này kiểm tra cấu trúc khóa độc lập với kịch bản giao dịch ở A5. Mỗi phép thử vi phạm được hoàn tác trước khi chạy phép tiếp theo.

| Phép thử | Dữ liệu thử | Kết quả |
|---|---|---|
| Nạp dữ liệu có tham chiếu hợp lệ | 41 bộ trên đủ 18 quan hệ. Q vừa là nhân viên vừa là hội viên. H1 và H2 do Q lập cùng ngày tại A. Hai lịch của T thuộc hai ngày dạy khác nhau. | Nạp thành công. Kiểm tra tham chiếu không phát hiện bộ mồ côi. |
| Lặp khóa chính | Thêm lại một bộ trên mỗi quan hệ. | Từ chối cả 18 lần. |
| Sai hoặc thiếu tham chiếu | Lần lượt đổi từng cột tham chiếu sang giá trị không có ở đích, rồi thử để trống từng cột. | Từ chối 29 lần sai đích và 29 lần thiếu giá trị. |
| Ghép sai dòng bán, FK12 | Có dòng (H1,1) và (H2,2). Thử cấp đơn vị gói cho (H1,2). | Từ chối vì hóa đơn H1 không có dòng 2. |
| Ghép sai đơn vị gói, FK13 | Có (H1,1,2) và (H1,3,1). Thử đặt lịch bằng (H1,3,2). | Từ chối vì dòng 3 chưa có đơn vị thứ hai. |
| Ghép sai kỳ công tác, FK14 | T bắt đầu kỳ ngày 01/01, U bắt đầu kỳ ngày 01/04. Thử thêm KyDayTheoNgay của T với ngày bắt đầu kỳ 01/04 cùng năm. | Từ chối dù nhân viên T và ngày 01/04 đều xuất hiện trong CongTac. |
| Tham chiếu sai kiểu con, FK15 và FK17 | Thử ghi tồn cho gói G và thêm sản phẩm W vào CungCap. | Từ chối cả hai dù G và W đều có trong MatHang. |
| Thiếu nơi lập, FK22 | Chuyển H1 sang ngày Q chưa có bản ghi NoiLapTheoNgay. | Từ chối thay đổi. |
| Thiếu kỳ dạy, FK23 | Chuyển lịch sang ngày T chưa có bản ghi KyDayTheoNgay. | Từ chối thay đổi. |
| Điều chuyển PT | Hai lịch cùng đơn vị (H1,1,2) lần lượt gắn với kỳ của T tại B và C. | Cả hai cùng truy ra P mua tại A. Nơi dạy lần lượt là B và C. |

#### B2.3. Những ràng buộc cần kiểm tra ngoài PK và FK

Các điều kiện sau thuộc thiết kế logic. Bản tạo bảng hiện có chưa khai báo CHECK và chưa kiểm tra các điều kiện phụ thuộc nhiều dòng. Kiểu dữ liệu chỉ giới hạn dạng giá trị có thể lưu.

| Nhóm | Điều kiện cần kiểm tra | Phạm vi |
|---|---|---|
| Số lượng | STT, ThuTuGoi và SoLuong phải dương. SoLuongTon và SucChua không âm. | Từng dòng |
| Tỷ lệ và tiền | TyLeGiam từ 0 đến 100%. Giảm giá và khuyến mãi không làm số tiền phải thu âm. | Tỷ lệ và khuyến mãi theo dòng, giảm trên hóa đơn cần tổng các dòng |
| Khoảng thời gian | Thời điểm ra sau thời điểm vào khi đã ra. Giờ kết thúc lịch sau giờ bắt đầu. Ngày kết thúc kỳ phải phù hợp với quy ước biên kỳ. | Từng dòng |
| Trạng thái | Đơn đã thu phải có thời điểm thanh toán và hình thức thanh toán. Lịch có trạng thái đã đặt, đã hoàn thành hoặc hủy. | Từng dòng, đối chiếu thêm số dòng đơn và số gói được cấp |
| Tham gia và lịch sử | Phân cấp đầy đủ, hai loại mặt hàng loại trừ nhau, mỗi nhân viên có kỳ công tác. Kiểm tra đúng nơi lập, đúng kỳ dạy, không trùng lịch hoặc lượt mở. | Nhiều dòng, kể cả hai giao dịch đồng thời |

Bốn phép thử sau **đều qua kiểm tra khóa** nhưng vi phạm EERD hoặc quy tắc nghiệp vụ.

| Dữ liệu thử | Điều kiện cần bảo đảm | Thao tác có thể gây vi phạm |
|---|---|---|
| Thêm một Nguoi chưa thuộc kiểu con nào | Tập mã người bằng hợp tập mã hội viên và mã nhân viên. Hai tập con được phép giao nhau. | Tạo người hoặc xóa vai trò cuối cùng. |
| Đưa một mã gói đang tồn tại vào SanPhamBanLe | Mỗi MatHang thuộc đúng một kiểu con. Hai tập con phải rời nhau và phủ hết tập mã mặt hàng. | Tạo mặt hàng, đổi nhóm hoặc xóa kiểu con. |
| Xóa kỳ công tác cuối của nhân viên U chưa có lịch phụ trách | Mỗi NhanVien phải có ít nhất một CongTac theo bản số Đảm nhiệm. | Tuyển nhân viên, xóa kỳ hoặc chuyển kỳ sang người khác. |
| Cấp ChiTietGoi từ dòng bán sản phẩm W có thật | Theo RB07, MaHang của dòng được cấp gói phải xuất hiện trong GoiDichVu. | Cấp gói hoặc đổi mặt hàng trên dòng đã cấp. |

Các kiểm tra nhiều quan hệ phải xét trạng thái sau khi hoàn tất nghiệp vụ. Ví dụ, tạo Nguoi và vai trò đầu tiên là hai bước của cùng một lần ghi nhận hồ sơ. Các quy tắc [DX01–DX07](#quy-tac-da-duyet) còn đòi hỏi đối chiếu người thực hiện, số lượng, trạng thái và thời gian. [B4.7](#danh-gia-chuan-hoa) kiểm tra thêm các trường hợp sai nơi lập, sai kỳ dạy và sửa lịch sử. Đây là căn cứ lập bảng tầm ảnh hưởng trên 18 quan hệ.

<a id="thuoc-tinh-dan-xuat"></a>

### B3. Thuộc tính dẫn xuất

| Giá trị | Nguồn dữ liệu | Điều cần xác định trước khi tính |
|---|---|---|
| ChiTietHoaDon.ThanhTienDong | SoLuong, DonGiaBan, TienKhuyenMai | Khuyến mãi tính cho một đơn vị hay cả dòng, làm tròn ở đâu |
| HoaDon.TongTien | Các dòng thuộc cùng MaHoaDon | Tổng trước hay sau khuyến mãi dòng |
| HoaDon.ThanhTien | Tổng của hóa đơn, GiamGiaTheoHang và khuyến mãi | Cách áp dụng giảm giá để mỗi khoản chỉ được trừ một lần |
| HoiVien.TongChiTieu12Thang | Hóa đơn của MaHV, TrangThai, ThoiDiemThanhToan, ThanhTien | Khoản thu đủ điều kiện, biên thời gian và thời điểm tính |
| HoiVien.Diem | Các khoản thu đủ điều kiện của hội viên | Cách tính phần lẻ và kỳ tích điểm. Nếu có tiêu điểm thì thiếu dữ liệu về những lần tiêu |
| ChiTietGoi.SoLuotConLai | GoiDichVu.SoLuot và LichHen của đúng đơn vị gói | Với gói PT hữu hạn, lấy hạn mức trừ số buổi hoàn thành của đúng đơn vị. Cần xác định hạn mức áp dụng nếu danh mục thay đổi. CheckIn không chỉ ra gói nên không thể phân bổ lượt vào cho từng gói |

Giá niêm yết GiaTien và giá bán DonGiaBan mô tả hai sự kiện khác nhau. Tương tự, DonGiaHoaHong mô tả một kỳ công tác và TienHoaHong mô tả một buổi. Cả hai khoản hoa hồng đều là thuộc tính thường trên hình.

<a id="chuan-hoa"></a>

### B4. Phụ thuộc hàm, khóa ứng viên và chuẩn hóa

**Kết quả sau chuẩn hóa.** Cả [18 quan hệ ở B2](#luoc-do-co-so) đạt BCNF theo tập phụ thuộc hàm và giả định về kỳ công tác ở B4.1. B4.1–B4.4 phân tích **đầu vào trước chuẩn hóa**. B4.5–B4.7 trình bày phép phân rã, kiểm chứng và đánh giá kết quả.

[Phụ thuộc và bao đóng](#phu-thuoc-ham) · [Phủ tối thiểu](#phu-toi-thieu) · [Dạng chuẩn](#dang-chuan) · [Phân rã](#phan-ra) · [Đánh giá sau chuẩn hóa](#danh-gia-chuan-hoa)

<a id="phu-thuoc-ham"></a>

#### B4.1. Tập phụ thuộc hàm F của 16 quan hệ trước chuẩn hóa

Để khôi phục lược đồ đầu vào từ B2, giữ nguyên 14 quan hệ không tham gia phân rã. Thay bốn quan hệ HoaDon, NoiLapTheoNgay, LichHen và KyDayTheoNgay bằng hai quan hệ ban đầu dưới đây. Trong B4.1–B4.4, tên HoaDon và LichHen chỉ hai quan hệ ban đầu này.

```text
HoaDon(MaHoaDon, NgayLap, GiamGiaTheoHang, HinhThuc, TrangThai, ThoiDiemThanhToan, MaHV, MaNV, MaCN)
LichHen(MaLichHen, Ngay, GioBatDau, GioKetThuc, TrangThai, TienHoaHong, MaHoaDon, STT, ThuTuGoi, MaNV, NgayBatDauCongTac)
```

Xét **riêng từng quan hệ** trước phân rã, theo [chương 6, tr. 34–59](slides/Chap06%20-%20Normalization.pdf#page=34). Gọi U là tập thuộc tính của quan hệ và K là khóa chính đã chọn. Phụ thuộc hàm (PTH) X → Y có nghĩa là trong mọi trạng thái dữ liệu hợp lệ, các bộ trùng giá trị X phải trùng giá trị Y. Hai cột cùng tên ở hai quan hệ khác nhau không tự tạo ra PTH.

**Tập ban đầu.** Trong mỗi quan hệ, đưa vào F từng PTH K → A với A thuộc U ngoài K. Lược đồ đầu vào có 79 vị trí cột, trong đó 22 vị trí thuộc khóa chính. Có 57 PTH đơn từ khóa. Xét thêm hai PTH sau từ [DX01 và DX06](#quy-tac-da-duyet).

| Quan hệ | PTH bổ sung | Lập luận và ví dụ |
|---|---|---|
| HoaDon | (MaNV, NgayLap) → MaCN | Theo DX01, nhân viên phải làm tại nơi phát hành vào ngày lập. DX06 loại trừ các kỳ giao nhau. Q có thể lập H1 và H2 ngày 10/06, nhưng cả hai phải thuộc cùng chi nhánh. |
| LichHen | (MaNV, Ngay) → NgayBatDauCongTac | DX06 yêu cầu buổi tập nằm trọn trong kỳ của PT. T có thể dạy lúc 09:00 và 14:00 cùng ngày, nhưng hai buổi này phải thuộc cùng kỳ. |

**Điều kiện áp dụng.** CongTac dùng mốc ngày. Phân tích này hiểu DX06 là một nhân viên thuộc tối đa một kỳ tại mỗi ngày, các lịch lưu trong LichHen đều phải khớp kỳ tương ứng, kể cả khi giữ lại lịch hủy. Không cần chọn ngày cuối bao hàm hay loại trừ để suy ra tính duy nhất, miễn mỗi ngày chỉ thuộc tối đa một kỳ. Nếu cho phép chuyển cơ sở giữa ngày hoặc giữ lịch hủy trỏ tới kỳ đã bị sửa lệch ngày, phải xét lại PTH tương ứng. Không dùng PTH chỉ đúng trên một nhóm trạng thái để kết luận cho cả quan hệ.

**Các suy diễn đã loại trừ**

- **Nguoi và HangHoiVien.** Chưa có ràng buộc bắt buộc duy nhất, luôn có giá trị cho CCCD, SDT, Email, TenHang hay HanMuc. Chưa coi các thuộc tính này là khóa ứng viên.
- **CongTac.** Một nhân viên có thể quay lại chi nhánh cũ. Cặp (MaNV, MaCN) không xác định kỳ. MaCN cũng chưa quyết định đơn giá cho mọi nhân viên, mọi thời kỳ. NgayKetThuc có thể chưa biết nên chưa dùng để định danh kỳ.
- **CheckIn và LichHen.** DX05 giới hạn lượt đang mở. RB03 giới hạn lịch còn chiếm chỗ. Các điều kiện này chưa xác lập tính duy nhất trên toàn bộ lịch sử của cặp (MaHV, ThoiGianVao) hay bộ (MaNV, Ngay, GioBatDau).
- **ChiTietHoaDon và LichHen.** Cùng một mặt hàng có thể bán ở các đơn giá khác nhau. DX07 quy định tiền hoa hồng lúc hoàn thành, trong khi LichHen còn chứa buổi đã đặt và buổi hủy. Không suy ra rằng kỳ công tác xác định TienHoaHong của mọi lịch.
- **Bản chất liên quan hệ.** Khóa ngoại là ràng buộc tham chiếu. DX02 yêu cầu đếm số gói, DX04 kiểm tra sự tồn tại của cặp chi nhánh và gói. Không đưa phép đếm hoặc phép kiểm tra tồn tại vào F. Sáu thuộc tính dẫn xuất được xét riêng ở [B3](#thuoc-tinh-dan-xuat).

#### B4.2. Bao đóng và khóa ứng viên

Bắt đầu với X⁺ = X. Khi vế trái của một PTH đã nằm trong X⁺, thêm thuộc tính vế phải vào X⁺. Lặp cho đến khi không thêm được nữa. X là siêu khóa nếu X⁺ = U. X là khóa ứng viên nếu bỏ bất kỳ một thành phần nào cũng làm mất tính siêu khóa.

| Quan hệ | Tập X | Bao đóng X⁺ | Kết luận |
|---|---|---|---|
| HoaDon | MaNV, NgayLap | MaNV, NgayLap, MaCN | Thiếu MaHoaDon và các thuộc tính giao dịch. Có thể có nhiều hóa đơn cùng nhân viên, cùng ngày. |
| HoaDon | MaHoaDon | Toàn bộ 9 thuộc tính | Xác định MaNV và NgayLap, từ đó xác định MaCN. |
| LichHen | MaNV, Ngay | MaNV, Ngay, NgayBatDauCongTac | Thiếu MaLichHen, khung giờ, đơn vị gói và các thông tin buổi. |
| LichHen | MaLichHen | Toàn bộ 11 thuộc tính | Xác định MaNV và Ngay, từ đó xác định NgayBatDauCongTac. |
| ChiTietGoi | MaHoaDon, STT | MaHoaDon, STT | Dòng bán có thể cấp nhiều đơn vị. |
| ChiTietGoi | MaHoaDon, STT, ThuTuGoi | Toàn bộ 5 thuộc tính | Bỏ bất kỳ thành phần nào, hai cột còn lại chỉ suy ra chính chúng. |
| CungCap | MaCN hoặc MaHang riêng lẻ | Chỉ có thuộc tính ban đầu | Một gói có thể thuộc nhiều cơ sở và ngược lại. Cặp đầy đủ mới là khóa. |

**Chứng minh đủ cho 16 quan hệ.** Trong từng tập F đang xét, mọi thuộc tính của K đều vắng ở vế phải của các PTH không tầm thường đã liệt kê. Vì vậy mọi khóa phải chứa trọn K. Mặt khác, K⁺ = U theo cách lập F. Suy ra K là khóa ứng viên duy nhất cho từng quan hệ theo F này, kể cả CungCap với F rỗng. Bảng B4.3 ghi cụ thể từng K.

<a id="phu-toi-thieu"></a>

#### B4.3. Phủ tối thiểu Fc

Áp dụng [chương 6, tr. 67–75](slides/Chap06%20-%20Normalization.pdf#page=71). Số lượng bên dưới là tổng của các tập PTH riêng, không ghép 16 quan hệ thành một quan hệ phổ quát.

1. **Tách vế phải.** 57 PTH từ khóa cộng 2 PTH nghiệp vụ cho 59 PTH có vế phải đơn.
2. **Kiểm tra thuộc tính thừa.** Với mỗi X → A, lần lượt bỏ một thuộc tính khỏi X rồi tính bao đóng với F. Không có trường hợp nào còn suy ra A. Chẳng hạn, chỉ MaNV không xác định được cơ sở qua nhiều kỳ, chỉ NgayLap cũng không xác định được cơ sở trên toàn chuỗi.
3. **Loại PTH dư.** Bỏ MaHoaDon → MaCN vì MaHoaDon xác định (MaNV, NgayLap), cặp này xác định MaCN. Tương tự, bỏ MaLichHen → NgayBatDauCongTac vì MaLichHen xác định (MaNV, Ngay). Sau phân rã, hai thuộc tính này lần lượt nằm trong NoiLapTheoNgay và KyDayTheoNgay.
4. **Kiểm tra tương đương.** Sau khi bỏ hai PTH dư, Fc còn 57 PTH đơn. Không thể bỏ thêm một PTH nào mà vẫn giữ nguyên bao đóng. Với mỗi quan hệ, F và Fc cho cùng bao đóng trên mọi tập con của U.

Trong bảng sau, mỗi thuộc tính A ở cột thứ ba biểu diễn **một PTH riêng K → A**. Cột thứ tư ghi PTH còn lại có vế trái khác K. Cột thứ năm đếm tất cả các PTH đơn trong Fc của quan hệ. Cột cuối ghi dạng chuẩn cao nhất đã kiểm tra.

| Quan hệ | Khóa ứng viên K | Các vế phải A của K → A trong Fc | PTH bổ sung | Số PTH | Chuẩn cao nhất đã xét |
| --- | --- | --- | --- | --- | --- |
| Nguoi | MaNguoi | HoTen, SDT, Email, CCCD, GioiTinh, NgaySinh | — | 6 | BCNF |
| HangHoiVien | MaHang | TenHang, HanMuc, TyLeGiam | — | 3 | BCNF |
| HoiVien | MaNguoi | NgayDangKy, MaHangHoiVien | — | 2 | BCNF |
| NhanVien | MaNguoi | ChucVu, LuongCoBan | — | 2 | BCNF |
| HoaDon | MaHoaDon | NgayLap, GiamGiaTheoHang, HinhThuc, TrangThai, ThoiDiemThanhToan, MaHV, MaNV | (MaNV, NgayLap) → MaCN | 8 | 2NF |
| CheckIn | MaCheckIn | ThoiGianVao, ThoiGianRa, MaHV, MaCN | — | 4 | BCNF |
| ChiNhanh | MaCN | TenCN, DiaChi, SDT, GioMo, GioDong, SucChua | — | 6 | BCNF |
| CongTac | MaNV, NgayBatDau | NgayKetThuc, DonGiaHoaHong, MaCN | — | 3 | BCNF |
| TonKho | MaCN, MaHang | SoLuongTon | — | 1 | BCNF |
| MatHang | MaHang | TenHang, GiaTien | — | 2 | BCNF |
| ChiTietHoaDon | MaHoaDon, STT | SoLuong, DonGiaBan, TienKhuyenMai, MaHang | — | 4 | BCNF |
| ChiTietGoi | MaHoaDon, STT, ThuTuGoi | NgayBatDau, NgayKetThuc | — | 2 | BCNF |
| LichHen | MaLichHen | Ngay, GioBatDau, GioKetThuc, TrangThai, TienHoaHong, MaHoaDon, STT, ThuTuGoi, MaNV | (MaNV, Ngay) → NgayBatDauCongTac | 10 | 2NF |
| SanPhamBanLe | MaHang | Loai | — | 1 | BCNF |
| GoiDichVu | MaHang | Loai, ThoiHan, SoLuot | — | 3 | BCNF |
| CungCap | MaCN, MaHang | — | — | 0 | BCNF |

<a id="dang-chuan"></a>

#### B4.4. Kiểm tra 1NF đến BCNF

Theo [chương 6, tr. 92–107](slides/Chap06%20-%20Normalization.pdf#page=92), xét PTH không tầm thường X → A. Thuộc tính khóa là thuộc tính thuộc ít nhất một khóa ứng viên.

| Dạng chuẩn | Tiêu chí | Kết quả trước phân rã |
|---|---|---|
| 1NF | Mỗi vị trí có một giá trị nguyên tử theo miền đang xét. | 16/16. Địa chỉ và họ tên là giá trị đơn. Dòng bán và đơn vị gói nằm ở các quan hệ riêng. |
| 2NF | Đạt 1NF và không có thuộc tính ngoài khóa phụ thuộc vào một phần thực sự của khóa ứng viên. | 16/16. Trong 5 quan hệ có khóa ghép, không có tập con thực sự nào của khóa xác định một thuộc tính ngoài khóa. |
| 3NF | X là siêu khóa hoặc A là thuộc tính khóa. | 14/16. MaCN trong HoaDon và NgayBatDauCongTac trong LichHen đều là thuộc tính ngoài khóa. Hai định thức ở B4.1 không phải siêu khóa. |
| BCNF | X phải là siêu khóa. | 14/16. Trong 14 quan hệ đạt chuẩn, mỗi định thức của PTH không tầm thường đều chứa khóa ứng viên. |

**Bất thường cập nhật.** Nếu sửa kỳ công tác của T sau khi đã ghi hai buổi cùng ngày, có thể chỉ một buổi được cập nhật. Hai buổi khi ấy trỏ đến hai kỳ khác nhau mặc dù từng khóa ngoại đều tồn tại. HoaDon có rủi ro tương tự khi sửa cơ sở của một trong nhiều hóa đơn cùng nhân viên và ngày lập.

<a id="phan-ra"></a>

#### B4.5. Phương án phân rã bảo toàn phụ thuộc và nối không mất thông tin

Áp dụng [chương 6, tr. 110–119](slides/Chap06%20-%20Normalization.pdf#page=110). Với PTH vi phạm X → A, tách R thành hai phép chiếu trên X ∪ {A} và U ∖ {A}. Bốn quan hệ kết quả dưới đây đã được đưa vào [danh sách 18 quan hệ ở B2](#luoc-do-co-so).

```text
NoiLapTheoNgay(MaNV, NgayLap, MaCN)
HoaDon(MaHoaDon, NgayLap, GiamGiaTheoHang, HinhThuc, TrangThai, ThoiDiemThanhToan, MaHV, MaNV)
KyDayTheoNgay(MaNV, Ngay, NgayBatDauCongTac)
LichHen(MaLichHen, Ngay, GioBatDau, GioKetThuc, TrangThai, TienHoaHong, MaHoaDon, STT, ThuTuGoi, MaNV)
```

| Quan hệ | Khóa ứng viên sau phân rã | Tham chiếu trong B1.3 |
|---|---|---|
| NoiLapTheoNgay | MaNV, NgayLap | FK04 đến NhanVien và FK07 đến ChiNhanh. Đối chiếu với CongTac theo DX01. |
| HoaDon | MaHoaDon | FK03 đến HoiVien và FK22 đến NoiLapTheoNgay. |
| KyDayTheoNgay | MaNV, Ngay | FK14 đến CongTac. Kiểm tra ngày dạy thuộc kỳ theo DX06. |
| LichHen | MaLichHen | FK13 đến ChiTietGoi và FK23 đến KyDayTheoNgay. |

**Nối không mất thông tin.** Hai phần của HoaDon giao nhau tại (MaNV, NgayLap), chính là khóa của NoiLapTheoNgay. Hai phần của LichHen giao nhau tại (MaNV, Ngay), chính là khóa của KyDayTheoNgay. Ở cả hai phép tách, phần giao xác định toàn bộ một phía nên phép nối các hình chiếu trả lại đúng quan hệ ban đầu trên dữ liệu thỏa F.

**Bảo toàn phụ thuộc.** Mỗi PTH trong Fc của quan hệ gốc nằm trọn trong một quan hệ con. Hai PTH từ mã đến cột đã chuyển vẫn suy ra được bằng bắc cầu. Các PTH chiếu lên mỗi phần đều có định thức chứa khóa của phần đó nếu là PTH không tầm thường. Do đó cả bốn phần đạt BCNF theo F đang xét.

**Đối chiếu phủ tối thiểu sau phân rã.** Giữ 39 PTH của 14 quan hệ còn lại ở B4.3. Khóa của HoaDon xác định 7 thuộc tính ngoài khóa. Khóa của LichHen xác định 9 thuộc tính ngoài khóa. Mỗi quan hệ theo ngày có một PTH từ khóa ghép đến thuộc tính còn lại. Tổng số PTH đơn vẫn là 57. Mỗi quan hệ có đúng một khóa ứng viên theo tập PTH này.

**Phạm vi sử dụng.** B1.2–B2, phần C và trang MaTran của sổ Excel dùng 18 quan hệ. Chỉ ghi các cặp nhân viên và ngày có phát sinh nghiệp vụ. Việc đối chiếu ngày với kỳ công tác, chống trùng lịch và kiểm tra quyền dùng gói vẫn cần ràng buộc riêng.

#### B4.6. Đối chứng kết quả

- **Kiểm tra bao đóng.** Duyệt tất cả tập con của từng quan hệ trước phân rã, kể cả tập rỗng. Tổng số lượt là Σ 2<sup>|U|</sup> = 3.048. Đối chiếu bao đóng trước và sau rút gọn, tìm siêu khóa tối thiểu và kiểm tra từng dạng chuẩn. Với hai phép tách, đối chiếu thêm bao đóng của tập PTH chiếu và kiểm tra điều kiện nối không mất thông tin.
- **Đối chiếu phép nối không mất thông tin.** Mẫu riêng cho phần này có hai hóa đơn cùng người lập, ngày và cơ sở. Ba lịch của T gồm hai buổi ngày 10/06 thuộc kỳ đầu và một buổi ngày 20/06 thuộc kỳ sau. Chiếu rồi nối lại thu được đúng 2 hóa đơn và 3 lịch, khớp từng bộ.
- **Thử dữ liệu vi phạm.** Đổi một hóa đơn sang cơ sở khác trong cùng ngày, hoặc đổi một buổi ngày 10/06 sang kỳ chỉ bắt đầu ngày 16/06. Từng FK vẫn có đích nhưng PTH bị vi phạm. Nếu cố chiếu rồi nối trên mẫu sai, kết quả tăng từ 2 lên 4 hóa đơn hoặc từ 3 lên 5 lịch. Cần kiểm tra sai lệch trước khi chuyển dữ liệu.

<a id="danh-gia-chuan-hoa"></a>

#### B4.7. Đánh giá lược đồ sau chuẩn hóa

**Đề xuất dùng phương án B gồm 18 quan hệ ở mức logic** nếu mỗi nhân viên thuộc tối đa một kỳ công tác trong một ngày và mọi lịch được lưu đều phải khớp kỳ như [B4.1](#phu-thuoc-ham). B giữ được tham chiếu đến kỳ dạy và loại bỏ khả năng hai giao dịch cùng nhân viên, cùng ngày khai hai nơi lập hoặc hai kỳ dạy khác nhau. B vẫn cần kiểm tra thời gian và bảo vệ lịch sử. Bản ánh xạ trước phân rã ở B4.1 dùng để đối chiếu.

##### So sánh hai phương án

| Tiêu chí | A · 16 quan hệ trước chuẩn hóa (B4.1) | B · 18 quan hệ sau chuẩn hóa (B2) |
|---|---|---|
| Dạng chuẩn theo F | 14 BCNF. HoaDon và LichHen chỉ đạt 2NF | 14 quan hệ giữ nguyên và 4 quan hệ sau tách đều đạt BCNF |
| Khóa và dữ liệu | 16 PK, 21 FK. Lưu nơi lập trên từng hóa đơn và kỳ dạy trên từng lịch | 18 PK, 23 FK. Giữ đủ thuộc tính, bảo toàn PTH và nối không mất thông tin theo B4.5 |
| Dữ liệu lặp | Với n hóa đơn của một nhân viên trong ngày, MaCN lặp n lần. Tương tự với kỳ của m lịch cùng PT trong ngày | Mỗi nhóm có phát sinh chỉ lưu giá trị một lần. Hai bảng ngày vẫn lặp thông tin có thể suy ra từ CongTac. Nếu mỗi nhóm chỉ có một giao dịch thì không giảm số lần ghi giá trị đó |
| Đọc dữ liệu | Đọc nơi bán trực tiếp từ HoaDon. Nối LichHen với CongTac theo khóa kỳ ban đầu | Muốn biết nơi bán phải qua NoiLapTheoNgay. Muốn biết kỳ dạy phải qua KyDayTheoNgay. Tra trùng giờ PT vẫn dùng trực tiếp MaNV và Ngay trên LichHen |
| Kiểm soát ghi | Phải đối chiếu từng giao dịch với CongTac. Các FK riêng lẻ vẫn chấp nhận hai giá trị khác nhau trong cùng nhóm | PK ngăn hai giá trị trong cùng nhóm. Phải kiểm tra giá trị dùng chung trước khi ghi vì một lần sửa có thể ảnh hưởng cả ngày |

**Giới hạn của kết quả BCNF.** Phép tách giải quyết phụ thuộc trong từng quan hệ. Điều kiện một ngày thuộc một khoảng công tác là ràng buộc giữa các quan hệ. Không có FK nào trong hai phương án tự kiểm tra được điều kiện này. Việc thêm bảng ngày cũng làm tăng số cột khóa phải lưu. Chưa thể kết luận B tiết kiệm dung lượng hay A chạy nhanh hơn khi chưa đo.

##### Bất thường khi thêm, sửa, xóa

| Thao tác | Rủi ro quan sát được hoặc cần phòng ngừa | Cách xử lý đề xuất cho B |
|---|---|---|
| Thêm hóa đơn hoặc đặt lịch đầu tiên trong ngày | Thiếu bản ghi ngày thì FK từ giao dịch bị từ chối. Hai phiên cùng tạo có thể va chạm PK | Trong cùng giao dịch, kiểm tra kỳ, tạo bản ghi ngày nếu thiếu, đọc lại và so khớp nếu đã có. Chỉ ghi giao dịch khi đúng nơi hoặc đúng kỳ. Hoàn tác cả hai bước nếu lỗi |
| Đổi ngày, nhân viên hoặc PT của một giao dịch | Sửa bản ghi ngày dùng chung sẽ đổi cả những giao dịch khác | Xác định bản ghi ngày đích và chuyển riêng giao dịch được sửa sang đó. Với lịch, kiểm tra lại gói, nơi dạy, giờ và xung đột của cả PT lẫn hội viên |
| Sửa kỳ công tác hoặc điều chuyển PT | Thu ngắn kỳ có thể khiến lịch tương lai nằm ngoài kỳ. Sửa MaCN trên kỳ cũ có thể chuyển cả hoa hồng đã chốt sang cơ sở khác | Đóng kỳ cũ và mở kỳ mới. Kiểm tra lại các ngày bị ảnh hưởng của cả hai bảng. Chặn thay đổi làm sai nơi lập đã ghi nhận hoặc nơi dạy đã hoàn thành. Xử lý lịch tương lai trước khi chấp nhận điều chuyển |
| Xóa giao dịch cuối của ngày | FK ngăn xóa bản ghi ngày đang được tham chiếu nhưng không ngăn để lại bản ghi ngày trống | Nếu nghiệp vụ cho phép xóa, chỉ dọn bản ghi ngày khi hết tham chiếu, trong cùng giao dịch. Lịch hủy còn lưu vẫn là một tham chiếu. Không xóa dây chuyền chứng từ hoặc lịch sử |

**Điều kiện kiểm tra DX01 và DX06.** Với từng cặp nhân viên và ngày phát sinh, tìm tất cả kỳ của nhân viên chứa ngày đó trước khi lọc chi nhánh. Mẫu A5 dùng `NgayBatDau ≤ ngày xét` và `(NgayKetThuc chưa có hoặc ngày xét < NgayKetThuc)`. Phải tìm được đúng một kỳ. Với hóa đơn, so MaCN của kỳ với nơi lập. Với lịch, so NgayBatDau của kỳ với NgayBatDauCongTac. Thực hiện ở cả hai chiều khi ghi giao dịch và khi sửa CongTac. Riêng điều kiện các kỳ không giao nhau phải kiểm tra cả những ngày chưa phát sinh giao dịch.

##### Khả năng đáp ứng giao dịch và báo cáo

Đối chiếu [10 kịch bản](01-phan-tich.md#kich-ban) và [11 báo cáo](01-phan-tich.md#bao-cao) với đường liên kết sau phân rã. Đây là đánh giá khả năng truy xuất. Các phép thử đã chạy được ghi riêng bên dưới.

| Kịch bản | Đánh giá trên B | Báo cáo và vấn đề liên quan |
|---|---|---|
| K01–K02 · Hồ sơ, danh mục và tồn | Giữ nguyên hai phân cấp, HangHoiVien, TonKho và CungCap. Vẫn phải kiểm tra tính đầy đủ và loại trừ của các kiểu con theo B2.3 | CN4, CT3 |
| K03–K04 · Lập và thu hóa đơn | Tra nơi phát hành qua cặp (MaNV, NgayLap) để trừ đúng kho. Cấp gói theo từng dòng. Tính chi tiêu theo người mua và thời điểm thu vẫn đọc từ HoaDon cùng chi tiết bán | CN1, CN3, CT1, CT2, V4 |
| K05–K06 · Vào và ra | TV01–TV04 giữ được đường truy xuất cũ. Tra CungCap theo nơi vào, không cần nối nơi bán. CheckIn chưa xác định đơn vị gói đã dùng khi có nhiều gói hợp lệ | CN2, CN5, CN7, V1 |
| K07–K08 · Đặt và hoàn thành buổi | LichHen → KyDayTheoNgay → CongTac xác định nơi dạy và đơn giá. Đường về người mua qua ChiTietGoi giữ nguyên. Vẫn phải kiểm tra giao giờ, lượt còn lại và xử lý hai phiên đặt đồng thời | CN5, CN6, V2 |
| K09 · Tổng hợp | Tính tiền theo từng hóa đơn trước khi nhóm theo nơi phát hành. Tách riêng lượt vào và lịch. Tránh nhân doanh thu khi nối một dòng bán với nhiều đơn vị gói hoặc nhiều buổi | CN1–CN7, CT1–CT4, V3 |
| K10 · Điều chuyển và hoa hồng | Nhóm buổi hoàn thành theo PT và nơi của kỳ dạy. Cộng TienHoaHong đã ghi trên từng buổi. Giữ hai kỳ riêng khi PT quay lại cơ sở cũ | CT4, V5 |

Cả hai phương án có cùng giới hạn ở [A5.3](#kiem-chung-quan-niem). CN6 đếm được buổi dạy nhưng thiếu điểm đánh giá. CT4 chỉ có lương hiện tại. CT2 cần quy tắc phân bổ giảm giá chung nếu muốn tính thực thu theo gói. Các kết quả này chưa đủ để khẳng định đã đáp ứng trọn vẹn mọi báo cáo.

**Phương án đã chọn.** B2 dùng phương án B với một kỳ mỗi ngày và tham chiếu rõ đến kỳ dạy. Nếu cho phép đổi nơi trong ngày hoặc lưu lịch hủy ngoài kỳ sau điều chuyển, phải xét lại PTH tương ứng trước khi dùng khóa theo ngày. Trước khi chuyển từ A sang B, tìm và xử lý các nhóm có nhiều nơi lập, nhiều kỳ dạy hoặc sai khoảng công tác. Sau khi chuyển, đối soát từng mã hóa đơn, mã lịch và tổng theo từng cơ sở.

**Bước tiếp theo.** C03–C04 cần thống nhất biên kỳ và chính sách lịch hủy, lập bảng tầm ảnh hưởng trên 18 quan hệ, thử ghi đồng thời và thử điều chuyển khi còn lịch tương lai. Phần C dùng phương án B làm cơ sở. Có thể thử A để so sánh chi phí đọc và ghi trên cùng dữ liệu trước khi quyết định phi chuẩn hóa.

### B5. Dữ liệu kiểm chứng tối thiểu

| Dữ liệu thử | Kết quả mong đợi |
|---|---|
| Người P vừa là hội viên vừa là nhân viên có một kỳ công tác | Hợp lệ. Hai vai trò cùng tham chiếu một hồ sơ Nguoi |
| Mặt hàng G có cả hai kiểu con hoặc không thuộc kiểu con nào | Vi phạm phân cấp đầy đủ, loại trừ |
| Hóa đơn H có dòng 1 bán hai gói G và dòng 2 bán bình nước | (H,1,1) và (H,1,2) khác nhau. Trùng (H,1,2) vi phạm khóa. Dòng 2 thuộc kiểu sản phẩm |
| PT N có kỳ bắt đầu 01/06 tại A, 16/06 tại B. Hai buổi ngày 10 và 20 gắn hai kỳ tương ứng | Truy vấn lịch theo N trả hai buổi. Tổng theo nơi dạy phân mỗi buổi về đúng một nơi |
| Chi nhánh A chưa có kỳ công tác. Nhân viên N chưa có kỳ nào | A hợp lệ theo Tiếp nhận. N chưa thỏa bản số tối thiểu của Đảm nhiệm |
| Gói G do B cung cấp dù B chưa từng bán G | CungCap(B,G) hợp lệ. Thêm lại cùng cặp vi phạm khóa. Dùng mã của sản phẩm bán lẻ vi phạm tham chiếu |
| Hội viên có hai đơn vị gói và một lượt vào | Đếm một lượt theo MaCheckIn. Không nhân bản lượt theo số đơn vị gói |

<a id="vat-ly"></a>

## C. Thiết kế vật lý để thử nghiệm

[Bản A](../../results/baseline/) đo 14 truy vấn trên [18 quan hệ](#luoc-do-co-so). [Bản B](../../results/optimized/) đo riêng từng phương án. Xem [kết quả và đề xuất cho C](#quyet-dinh-vat-ly) cùng [điều kiện đối chứng](03-ke-hoach.md#abc).

<a id="workload"></a>

### Phân tích khối lượng truy vấn

Nguồn dự toán là [bản phân tích tần suất và tải trọng](../../../FitLifeHub-Tan-suat-va-tai-trong.pdf) trang 1–4. [Sổ chung](FitLifeHub.xlsx) dùng tần suất K01–K10 và phân bổ nhánh của bản này. Các hệ số chi tiết khác là giả định mô phỏng có thể điều chỉnh trong sổ. Xem kết quả [Q01–Q05](#q01-a) và [Q06–Q14](#q06-a) để đối chiếu với dự toán.

- **K** là một lượt nghiệp vụ. **T** là một thao tác bên trong lượt. Số lần gọi T mỗi ngày bằng lượt K nhân số lần thực hiện bình quân, kể cả trường hợp đọc rồi từ chối ghi.
- **TruyXuat** tách 166 dòng theo T, quan hệ và loại I/R/U/D. Với mỗi dòng, tải ngày bằng số lần gọi nhân số dòng dự kiến xét hoặc thay đổi. MaTran ghi các đường truy xuất nghiệp vụ. Số đọc nội bộ để kiểm tra khóa, số trang đọc và thời gian chờ phải đo riêng.
- **Q** là phạm vi đo. Một thao tác có thể xuất hiện trong nhiều phép đo. Các phiếu TV01–TV04 tại cổng cũng dùng lại các thao tác này. Tổng hệ thống chỉ tính một lần theo T.
- Giờ trung bình dùng 24 giờ. K01 và K03–K08 giả định 50% lượt trong ba giờ 17–20h. Giờ bận bằng lượt ngày chia 6. K02, K09 và K10 phát sinh theo đợt hoặc kỳ nên chưa ước lượng đỉnh giờ. Dấu gạch ngang biểu thị chưa có dự toán riêng.

#### Tần suất và khối lượng toàn chuỗi

| Mã | Nghiệp vụ | Lượt/ngày | Lượt/giờ bận | Gọi T/ngày | Lượt đọc và ghi dòng/ngày |
|---|---|---:|---:|---:|---:|
| K01 | Hồ sơ hội viên | 600 | 100 | 600 | 1.260 |
| K02 | Danh mục và tồn kho | 60 | — | 180 | 3.966 |
| K03 | Lập hóa đơn | 2.400 | 400 | 15.360 | 41.376 |
| K04 | Thanh toán và cấp gói | 2.000 | 333,33 | 20.100 | 111.700 |
| K05 | Check-in | 15.000 | 2.500 | 60.000 | 224.850 |
| K06 | Ghi giờ ra | 14.850 | 2.475 | 44.550 | 59.400 |
| K07 | Đặt và đổi lịch PT | 1.200 | 200 | 8.300 | 65.280 |
| K08 | Theo dõi buổi PT | 900 | 150 | 4.410 | 14.130 |
| K09 | Thống kê | 120 | — | 120 | 14.822.574 |
| K10 | Công tác và lương | 0,8 | — | 2 | 1.268,8 |
| **Tổng** | 10 kịch bản | **37.130,8** | — | **153.622** | **15.345.804,8** |

K05–K06 chiếm 29.850 / 37.130,8 = **80,39% lượt nghiệp vụ**. Khi tính theo thao tác, hai luồng gọi 104.550 / 153.622 = **68,06%**. K09 chỉ có 120 lượt chạy cho 11 báo cáo, nhưng ước tính xét 14.822.574 dòng mỗi ngày, tương đương 96,89% lượt đọc. Kết quả này nhạy với độ dài lịch sử, cách lọc và số dòng được tổng hợp.

#### Từ tần suất sang số dòng

1. **Hồ sơ.** 78.100 hội viên đầu kỳ cộng 60 người mới mỗi ngày trong 365 ngày cho 100.000 hội viên. Có 384 nhân viên, trong đó 48 người cũng là hội viên. Nguoi có 100.336 dòng.
2. **Hóa đơn.** 1.600 đơn bán lẻ và 200 đơn hỗn hợp có hai dòng mỗi đơn. 200 đơn chỉ bán gói và 400 đơn chưa thu hoặc hủy có một dòng mỗi đơn. Tổng cộng 4.200 dòng còn lại, trong đó 3.800 dòng đã thu. Mẫu T09 thêm 4.800 dòng, T10 thực hiện 960 điều chỉnh gồm 600 lần xóa và 360 lần sửa. 400 dòng gói đã thu × 1,25 đơn vị tạo 500 ChiTietGoi/ngày. Mỗi ngày có 48 cặp người lập và ngày lập.
3. **Cổng.** 15.000 lượt kiểm tra gồm 14.850 lượt được phép và 150 lượt từ chối. K06 cập nhật giờ ra cho 14.850 lượt. CheckIn tăng 445.500 dòng trong 30 ngày. Trong một giờ bận, 2.500 yêu cầu vào và 2.475 lượt ra là tần suất. Thử hơn 10.000 lượt đồng thời là một phép thử riêng.
4. **PT.** 900 lịch mới tạo dòng, 200 lần đổi giờ giữ nguyên mã, 100 yêu cầu bị từ chối. 810 buổi hoàn thành được xét hoa hồng và tiêu lượt. 90 buổi hủy không tiêu lượt. Mỗi ngày 12 cơ sở × 15 PT có lịch tạo 180 cặp PT và ngày, bình quân 5 lịch mỗi cặp.
5. **Nhân sự.** 12 điều chuyển/tháng × 12 tháng tạo thêm 144 kỳ công tác. T54 được giữ trong danh sách thao tác hỗ trợ, tần suất sửa lương riêng bằng 0 trong mẫu. T55 tính theo chi nhánh 12 lần/tháng. Đơn vị bình quân của K10 là một tháng 30 ngày.

#### Quy mô và tải theo 18 quan hệ

Số dòng danh mục và nhân sự tính tại cuối kỳ. Bảy bảng giao dịch chỉ tính lượng phát sinh trong 365 ngày. Đơn, dòng bán, gói và nơi lập trước kỳ cần được sinh riêng để hội viên cũ có dữ liệu hợp lệ. Khối lượng báo cáo tháng dùng kỳ 30 ngày, sáu tháng dùng 180 ngày và T46 dùng 12 kỳ 30 ngày. Khi chạy SQL, biên thời gian phải theo ngày lịch của tham số báo cáo.

| Quan hệ | Dòng | Phạm vi | Đọc/ngày | Thêm/ngày | Sửa/ngày | Xóa/ngày |
|---|---:|---|---:|---:|---:|---:|
| Nguoi | 100.336 | Cuối kỳ | 21.636,8 | 60 | 60 | 0 |
| HangHoiVien | 3 | Danh mục | 8.078 | 0 | 0 | 0 |
| HoiVien | 100.000 | Cuối kỳ | 650.942 | 60 | 100 | 0 |
| NhanVien | 384 | Cuối kỳ | 10.484,8 | 0 | 0 | 0 |
| HoaDon | 876.000 | Trong năm | 2.795.384 | 2.400 | 2.048 | 0 |
| CheckIn | 5.420.250 | Trong năm | 6.044.244 | 14.850 | 14.850 | 0 |
| ChiNhanh | 12 | Danh mục | 38.146,8 | 0 | 0 | 0 |
| CongTac | 528 | Cuối kỳ | 8.909,6 | 0,4 | 0,4 | 0 |
| TonKho | 2.400 | Danh mục | 11.620 | 0 | 3.460 | 0 |
| MatHang | 224 | Danh mục | 17.492 | 0 | 0 | 0 |
| ChiTietHoaDon | 1.533.000 | Trong năm | 5.272.284 | 4.800 | 360 | 600 |
| ChiTietGoi | 182.500 | Trong năm | 50.024 | 500 | 0 | 0 |
| LichHen | 328.500 | Trong năm | 234.416 | 900 | 1.910 | 0 |
| SanPhamBanLe | 200 | Danh mục | 8.260 | 0 | 0 | 0 |
| GoiDichVu | 24 | Danh mục | 34.132 | 0 | 0 | 0 |
| CungCap | 240 | Danh mục | 34.240 | 3 | 0 | 3 |
| NoiLapTheoNgay | 17.520 | Trong năm | 18.104 | 48 | 0 | 0 |
| KyDayTheoNgay | 65.700 | Trong năm | 40.214 | 180 | 0 | 0 |

Tổng tải theo 55 thao tác là **15.298.612 lượt đọc và 47.192,8 lượt ghi mỗi ngày**. CheckIn có 29.700 lượt ghi. T46 tìm lần đến cuối của người mua gói, ước xét 445.500 lượt vào của một cơ sở trong 360 ngày trên tổng 462.620 dòng mỗi lần. Kết quả không thấy lượt đến trong kỳ chưa đủ để kết luận hội viên chưa từng đến.

<a id="q14"></a>

#### Phạm vi 14 phép đo

Mỗi mã Q mở một tệp SQL độc lập trong [baseline/](../../baseline/). Các cột tần suất và số dòng là dự toán cho toàn chuỗi. Xem [quy trình đo và đối chiếu kết quả](03-ke-hoach.md#ssms) để ghi số liệu thực nghiệm riêng cho từng lần chạy. Q14 tách phần xét hạng khỏi Q04, bổ sung cho 13 phép đo trong bản PDF tải trọng ban đầu.

| Mã | Mục tiêu | Thao tác | Lần/ngày | TB/giờ | Giờ bận | Dòng/lần | Dòng/ngày |
|---|---|---|---:|---:|---:|---:|---:|
| [Q01](../../baseline/Q01-Tra-hoi-vien.sql) | Tra hồ sơ | T01 | 480 | 20 | 80 | 2 | 960 |
| [Q02](../../baseline/Q02-Goi-hop-le.sql) | Liệt kê gói | T23 | 15.000 | 625 | 2.500 | 10 | 150.000 |
| [Q03](../../baseline/Q03-Lap-hoa-don.sql) | Lập đơn | T07–T10 | 2.400 | 100 | 400 | 17,24 | 41.376 |
| [Q04](../../baseline/Q04-Thanh-toan.sql) | Thu và cấp gói | T11–T21 | 2.000 | 83,3333 | 333,33 | 55,85 | 111.700 |
| [Q05](../../baseline/Q05-Xac-thuc-vao-tap.sql) | Xác thực tại cổng | T22, T23, T25 | 15.000 | 625 | 2.500 | 13 | 195.000 |
| [Q06](../../baseline/Q06-Do-luot-mo.sql) | Dò lượt mở | T24 R, T26 | 29.850 | 1.243,75 | 4.975 | 1 | 29.850 |
| [Q07](../../baseline/Q07-Ghi-vao-ra.sql) | Ghi vào, ra | T24 I, T27 | 29.700 | 1.237,5 | 4.950 | 1 | 29.700 |
| [Q08](../../baseline/Q08-Trung-lich-PT.sql) | Kiểm tra trùng | T32 | 1.200 | 50 | 200 | 13 | 15.600 |
| [Q09](../../baseline/Q09-So-buoi-con-lai.sql) | Đếm buổi | T37 | 900 | 37,5 | 150 | 11 | 9.900 |
| [Q10](../../baseline/Q10-Doanh-thu-chi-nhanh.sql) | Doanh thu cơ sở | T40 | 18 | 0,75 | — | 14.620 | 263.160 |
| [Q11](../../baseline/Q11-Lap-day-theo-gio.sql) | Lấp đầy theo giờ | T41 | 18 | 0,75 | — | 37.126 | 668.268 |
| [Q12](../../baseline/Q12-Doanh-thu-goi.sql) | Doanh thu gói | T48 | 6 | 0,25 | — | 1.044.048 | 6.264.288 |
| [Q13](../../baseline/Q13-Hoa-hong-PT.sql) | Hoa hồng PT | T55 | 0,4 | 0,0167 | — | 2.732 | 1.092,8 |
| [Q14](../../baseline/Q14-Xet-hang.sql) | Xét lại hạng | T20–T21 | 2.000 | 83,3333 | 333,33 | 37,85 | 75.700 |

<a id="q01-a"></a>

##### Q01 · Kết quả bản A trên SQL Server 2022

[Tệp Q01.rpt](../../results/baseline/Q01/Q01.rpt) chứa 120 mẫu đo, mỗi ca có 40 mẫu và trạng thái bộ đếm `OK`. Thời gian trung bình và trung vị lấy từ khoảng đo quanh lần gọi. CPU và lượt đọc logic trung bình lấy từ chênh lệch bộ đếm của lô SQL. Ba ảnh bên dưới thuộc lượt thu kế hoạch riêng, xếp theo thứ tự ca trong [Q01](../../baseline/Q01-Tra-hoi-vien.sql).

| Ca và ảnh SSMS | Dòng trả về | TB (ms) | Trung vị (ms) | P95 (ms) | CPU TB (ms) | Đọc logic TB |
|---|---:|---:|---:|---:|---:|---:|
| [SĐT khớp](../../results/baseline/Q01/plan-01.png) | 1 | 17,188 | 17,267 | 20,042 | 16,894 | 1.385 |
| [CCCD khớp](../../results/baseline/Q01/plan-02.png) | 1 | 17,773 | 17,808 | 20,734 | 17,367 | 1.385 |
| [Không có hồ sơ](../../results/baseline/Q01/plan-03.png) | 0 | 15,910 | 15,899 | 18,038 | 15,453 | 1.377 |

Cả ba ảnh đều có Clustered Index Scan trên Nguoi, Nested Loops và Clustered Index Seek trên HoiVien. Bộ tối ưu ước lượng 2 dòng đầu ra ở bước quét và phân bổ 92% chi phí ước lượng cho bước này. Hai ca khớp trả về 1 dòng, ca còn lại trả về 0. Tỷ lệ 92% không đo thời gian thực tế.

Trong phần Messages của lượt đối chiếu, Nguoi luôn phát sinh 1.377 lượt đọc logic. Khi tìm thấy hồ sơ, HoiVien cần thêm 2 lượt đọc. Khi không tìm thấy, không ghi nhận lượt đọc HoiVien. Tổng 1.379 của lượt đối chiếu có phạm vi khác số trung bình 1.385 trong bảng. Chênh lệch 6 lượt đọc chưa xác định nguyên nhân.

Điểm cần thử ở bản B là giảm số trang đọc trên Nguoi khi lọc `SDT = @Khoa OR CCCD = @Khoa`. Đối chiếu phương án có chỉ mục riêng trên SDT và CCCD với cùng ba ca. Kiểm tra kết quả khi một người khớp cả hai điều kiện để tránh trả trùng nếu tách truy vấn.

<a id="q02-a"></a>

##### Q02 · Gói Gym hợp lệ tại CN01, bản A

[Q02](../../baseline/Q02-Goi-hop-le.sql) tra các đơn vị gói đã thanh toán còn hiệu lực tại chi nhánh sử dụng. [Q02.rpt](../../results/baseline/Q02/Q02.rpt) có đủ 20 mẫu mỗi ca, cả ba bộ đếm đều báo `OK`. Cột thời gian đo quanh lần gọi, gồm chi phí nhận kết quả vào biến bảng. CPU và lượt đọc logic trung bình lấy từ bộ đếm của lô SQL.

| Ca và ảnh SSMS | Số gói | TB (ms) | Trung vị (ms) | Min–Max (ms) | CPU TB (ms) | Đọc logic TB |
|---|---:|---:|---:|---:|---:|---:|
| [N000001 · 15/01/2025](../../results/baseline/Q02/plan-01.png) | 2 | 71,240 | 72,013 | 62,771–81,266 | 70,748 | 11.430 |
| [N000001 · 31/01/2025](../../results/baseline/Q02/plan-02.png) | 1 | 71,803 | 70,754 | 64,646–81,183 | 71,464 | 11.421 |
| [N077000 · 15/01/2025](../../results/baseline/Q02/plan-03.png) | 0 | 67,164 | 66,413 | 59,682–74,389 | 66,777 | 11.402 |

**Tính đúng.** Ngày 15/01, N000001 có hai đơn vị G03 trên hai hóa đơn H0002056 và H0080743. Ngày 31/01, đơn vị của H0002056 hết hiệu lực theo điều kiện `@Ngay < NgayKetThuc`, chỉ còn đơn vị của H0080743. N077000 không có gói phù hợp.

**Điểm nghẽn.** Cả ba kế hoạch đều quét chỉ mục phân cụm của HoaDon rồi nối bằng Nested Loops. Bước quét chiếm 89% chi phí ước lượng. Theo Messages, HoaDon phát sinh 11.402 lượt đọc logic trong mỗi lượt đối chiếu, chiếm từ 99,82% đến 100% tổng số lượt đọc tương ứng (11.422, 11.415 và 11.402). Ở ca thứ ba, bước quét trả 0 dòng nhưng vẫn đọc 11.402 trang logic. Các số này thuộc lượt đối chiếu riêng, khác phạm vi trung bình trong bảng.

**Liên hệ V1.** Cả 60 mẫu Q02 đều vượt 50 ms, nhanh nhất là 59,682 ms. Q02 liệt kê các gói, còn Q05 kiểm tra sự tồn tại của một gói hợp lệ. [Kết quả Q05](#q05-a) cho thấy phép kiểm tra có thể dừng sớm khi tìm thấy gói. Cần đo toàn bộ lượt xác thực dưới tải đồng thời để đánh giá mục tiêu tại cổng.

**Phương án thử cho bản B.** SSMS gợi ý chỉ mục không phân cụm trên `HoaDon(TrangThai, MaHV, ThoiDiemThanhToan)`. Mức tác động 99,723% là ước lượng của bộ tối ưu. Ưu tiên kiểm tra phương án đặt MaHV trước TrangThai để tra lịch sử một hội viên, sau đó lọc khoảng thời gian thanh toán. So sánh từng phương án trên Q02, Q05 và Q14, đồng thời đo chi phí ghi của Q03 và Q04 trước khi chọn.

<a id="q03-a"></a>

##### Q03 · Lập hóa đơn và điều chỉnh dòng bán, bản A

[Tệp Q03.rpt](../../results/baseline/Q03/Q03.rpt) ghi nhận 40 mẫu của [Q03](../../baseline/Q03-Lap-hoa-don.sql). Mỗi ca có 20 lượt đo và bộ đếm báo `OK`. Nhân viên N000016 lập đơn cho hội viên N034180 tại CN01 ngày 31/12/2025. Cả hai ca đều dùng lại nơi lập đã có của nhân viên trong ngày.

| Ca | TB (ms) | Trung vị (ms) | Min–Max (ms) | CPU TB (ms) | Đọc logic TB |
|---|---:|---:|---:|---:|---:|
| 1 · Lập đơn hai dòng | 0,727 | 1,001 | 0,000–1,540 | 0,286 | 68 |
| 2 · Lập đơn và điều chỉnh | 0,765 | 0,999 | 0,000–3,894 | 0,322 | 94 |

**Tính đúng.** Truy vấn danh mục trả ba mã G01, SP002 và SP003. Đơn ở ca 1 có một G01 và một SP002. Ca 2 tăng số lượng G01 lên hai, xóa dòng SP002 rồi thêm lại một SP002. Cả hai kết quả trước khi hoàn tác đều có đúng hai dòng. Phép thử dừng ở hóa đơn chưa thanh toán.

**Kế hoạch thực thi và số lượt đọc.** Hai cột ảnh liên kết tới từng câu lệnh theo thứ tự thực hiện trong SSMS. Số đọc dưới đây cộng theo bảng trong Messages của lượt đối chiếu từng ca.

| Thao tác | Ảnh ca 1 | Ảnh ca 2 | Đọc logic mỗi lần thực hiện |
|---|---|---|---:|
| Kiểm tra kỳ công tác | [Câu 1](../../results/baseline/Q03/plan-01-01.png) | [Câu 1](../../results/baseline/Q03/plan-02-01.png) | 2 |
| Tra nơi lập theo ngày | [Câu 2](../../results/baseline/Q03/plan-01-02.png) | [Câu 2](../../results/baseline/Q03/plan-02-02.png) | 2 |
| Đối chiếu chi nhánh | [Câu 3](../../results/baseline/Q03/plan-01-03.png) | [Câu 3](../../results/baseline/Q03/plan-02-03.png) | 2 |
| Tra mặt hàng, tồn kho và gói cung cấp | [Câu 4](../../results/baseline/Q03/plan-01-04.png) | [Câu 4](../../results/baseline/Q03/plan-02-04.png) | 18 |
| Thêm hóa đơn | [Câu 5](../../results/baseline/Q03/plan-01-05.png) | [Câu 5](../../results/baseline/Q03/plan-02-05.png) | 7 |
| Thêm hai dòng bán | [Câu 6](../../results/baseline/Q03/plan-01-06.png) | [Câu 6](../../results/baseline/Q03/plan-02-06.png) | 20 |
| Sửa số lượng G01 | — | [Câu 7](../../results/baseline/Q03/plan-02-07.png) | 3 |
| Xóa dòng SP002 | — | [Câu 8](../../results/baseline/Q03/plan-02-08.png) | 6 |
| Thêm lại SP002 | — | [Câu 9](../../results/baseline/Q03/plan-02-09.png) | 10 |

SQL Server dùng Clustered Index Seek để tra kỳ công tác, nơi lập, danh mục và kiểm tra các khóa ngoại. Khi xóa dòng bán, SQL Server dò ChiTietGoi để kiểm tra tham chiếu và không tìm thấy gói đã cấp cho dòng này. Các tỷ lệ chi phí trong ảnh chỉ có ý nghĩa trong từng câu lệnh.

Ba thao tác điều chỉnh phát sinh thêm 19 lượt đọc ở lượt đối chiếu, nâng tổng từ 51 lên 70. Trong 20 lượt đo mỗi ca, bộ đếm của lô SQL tăng từ 68 lên 94 lượt đọc trung bình, chênh 26 lượt (38,2%). Hai nguồn có phạm vi thu thập khác nhau. Chưa xác định nguyên nhân chênh lệch giữa hai nguồn.

**Đánh giá.** Mỗi ca có 8/20 mẫu hiển thị 0 ms. Độ phân giải thời gian ở thang đo này chưa đủ để kết luận từ chênh lệch trung bình 0,038 ms. Phép đo loại trừ hoàn tác và chưa tính chi phí COMMIT. Các kế hoạch hiện có chưa cho thấy điểm nghẽn cần thêm chỉ mục riêng cho Q03. Khi thử chỉ mục HoaDon cho Q02, Q05 và Q14, đo lại Q03 để đánh giá chi phí duy trì chỉ mục lúc ghi. Nhánh tạo mới NoiLapTheoNgay và tranh chấp giữa các phiên chưa được thử trong hai ca này.

<a id="q04-a"></a>

##### Q04 · Thanh toán, trừ kho, cấp gói và xét hạng, bản A

[Tệp Q04.rpt](../../results/baseline/Q04/Q04.rpt) ghi nhận 40 mẫu của [Q04](../../baseline/Q04-Thanh-toan.sql). Mỗi ca có 20 lượt đo, bộ đếm báo `OK`. Hóa đơn mẫu được lập trước khi bấm giờ. Mỗi lượt được hoàn tác sau khi đo nên số liệu chưa bao gồm chi phí COMMIT.

| Ca | TB (ms) | Trung vị (ms) | Min–Max (ms) | CPU TB (ms) | Đọc logic TB |
|---|---:|---:|---:|---:|---:|
| 1 · Hỗn hợp, lên Platinum | 141,942 | 141,155 | 134,370–161,712 | 141,264 | 11.534 |
| 2 · Bán lẻ, giữ Gold | 111,044 | 111,457 | 100,268–119,967 | 110,249 | 11.485 |

**Tính đúng.** Hội viên N034180 tại CN01 được giảm 5% theo hạng Gold trước khi xét lại hạng. Cả hai ca đều trừ một SP002 và còn tồn 0 trước khi hoàn tác. Chi tiêu trong kỳ từ 01/01/2025 đến hết 31/12/2025 bằng 11.335.010 đồng đã thu trước đó cộng số thực thu của đơn mới.

| Ca | Tổng tiền (đ) | Giảm (đ) | Thực thu (đ) | Chi tiêu 12 tháng (đ) | Điểm trong kỳ | Hạng sau thu | Gói cấp |
|---|---:|---:|---:|---:|---:|---|---:|
| 1 · Hai G01 và một SP002 | 8.620.000 | 431.000 | 8.189.000 | 19.524.010 | 195 | Platinum | 2 |
| 2 · Một SP002 | 220.000 | 11.000 | 209.000 | 11.544.010 | 115 | Gold | 0 |

Ca 1 tạo hai đơn vị G01 cùng dòng bán, có `ThuTuGoi` lần lượt là 1 và 2. Cảnh báo loại giá trị NULL xuất hiện khi `COUNT(DISTINCT sp.MaHang)` bỏ qua dòng G01 do phép nối trái với SanPhamBanLe. Phép đếm vẫn cho đúng một mã sản phẩm cần trừ kho. Ca 2 thực hiện câu cấp gói với 0 dòng được thêm và bỏ qua cập nhật HoiVien vì hạng giữ nguyên.

**Kế hoạch thực thi.** Mỗi liên kết mở ảnh SSMS của một câu lệnh. Hai cột số đọc lấy từ Messages của lượt đối chiếu riêng, gồm cả Worktable. Bảng thời gian phía trên dùng trung bình của 20 lượt đo mỗi ca.

| Thao tác | Ảnh ca 1 | Ảnh ca 2 | Đọc logic ca 1 | Đọc logic ca 2 |
|---|---|---|---:|---:|
| Tra hóa đơn và tỷ lệ giảm theo hạng | [Câu 1](../../results/baseline/Q04/plan-01-01.png) | [Câu 1](../../results/baseline/Q04/plan-02-01.png) | 9 | 9 |
| Tính tổng tiền, đếm sản phẩm và gói | [Câu 2](../../results/baseline/Q04/plan-01-02.png) | [Câu 2](../../results/baseline/Q04/plan-02-02.png) | 20 | 14 |
| Ghi nhận thanh toán | [Câu 3](../../results/baseline/Q04/plan-01-03.png) | [Câu 3](../../results/baseline/Q04/plan-02-03.png) | 3 | 3 |
| Trừ tồn kho | [Câu 4](../../results/baseline/Q04/plan-01-04.png) | [Câu 4](../../results/baseline/Q04/plan-02-04.png) | 9 | 7 |
| Cấp từng đơn vị gói | [Câu 5](../../results/baseline/Q04/plan-01-05.png) | [Câu 5](../../results/baseline/Q04/plan-02-05.png) | 32 | 5 |
| Đọc hạng hiện tại | [Câu 6](../../results/baseline/Q04/plan-01-06.png) | [Câu 6](../../results/baseline/Q04/plan-02-06.png) | 2 | 2 |
| Tính chi tiêu 12 tháng (T20) | [Câu 7](../../results/baseline/Q04/plan-01-07.png) | [Câu 7](../../results/baseline/Q04/plan-02-07.png) | 11.441 | 11.441 |
| Chọn hạng theo hạn mức | [Câu 8](../../results/baseline/Q04/plan-01-08.png) | [Câu 8](../../results/baseline/Q04/plan-02-08.png) | 2 | 2 |
| Cập nhật hạng khi thay đổi | [Câu 9](../../results/baseline/Q04/plan-01-09.png) | — | 4 | — |
| **Tổng** | | | **11.522** | **11.483** |

**Điểm nghẽn V4.** Ở cả hai ca, câu 7 quét chỉ mục phân cụm của HoaDon với 11.402 lượt đọc logic và 0 lượt đọc vật lý để lọc ra 13 hóa đơn, so với 4 hóa đơn ước lượng. SQL Server dùng Nested Loops để tra ChiTietHoaDon theo khóa, đọc thêm 39 trang logic và lấy 25 dòng ở ca 1, 24 dòng ở ca 2. Tổng 11.441 lượt đọc của T20 chiếm **99,30%** ở ca 1 và **99,63%** ở ca 2. Tỷ lệ này đo lượng đọc. Chênh lệch 30,898 ms giữa hai trung bình chưa thể quy riêng cho việc cấp gói hay đổi hạng.

**Phương án thử cho bản B.** Q04 và [Q02](#q02-a) cùng quét HoaDon khi tra lịch sử của một hội viên. SSMS gợi ý `HoaDon(TrangThai, MaHV, ThoiDiemThanhToan)` với mức tác động ước tính 99,863% cho câu 7. Thử thêm phương án `HoaDon(MaHV, TrangThai, ThoiDiemThanhToan) INCLUDE (GiamGiaTheoHang)` để đọc cả khoản giảm khi tính thực thu. Đo riêng T20–T21 qua Q14, kiểm tra lợi ích trên Q02, Q04, Q05 và chi phí duy trì chỉ mục khi lập đơn, thanh toán ở Q03–Q04. Hai ca đơn phiên chưa đánh giá thời gian chờ giữa các quầy cùng thu.

<a id="q05-a"></a>

##### Q05 · Xác thực quyền tập Gym tại cổng, bản A

[Q05](../../baseline/Q05-Xac-thuc-vao-tap.sql) kiểm tra quyền tập tại CN01 lúc 20 giờ 15 ngày 15/01/2025. [Q05.rpt](../../results/baseline/Q05/Q05.rpt) có 40 mẫu mỗi ca, cả hai bộ đếm đều báo `OK`. Kết quả khớp với danh sách gói của [Q02](#q02-a). N000001 có hai đơn vị G03 hợp lệ nên nhận `CoQuyenTap = 1`. N077000 không có gói phù hợp nên nhận `CoQuyenTap = 0`.

| Ca và ảnh SSMS | TB (ms) | Trung vị (ms) | P95 (ms) | Min–Max (ms) | CPU TB (ms) | Đọc logic TB | Dưới 50 ms |
|---|---:|---:|---:|---:|---:|---:|---:|
| [N000001 · Được vào](../../results/baseline/Q05/plan-01.png) | 0,431 | 0,000 | 1,141 | 0,000–1,894 | 0,303 | 53 | 40/40 |
| [N077000 · Từ chối](../../results/baseline/Q05/plan-02.png) | 66,659 | 66,849 | 74,826 | 57,747–79,054 | 66,241 | 11.415 | 0/40 |

**Vì sao cùng kế hoạch nhưng thời gian khác nhau?** Cả hai ca đều dùng Clustered Index Scan trên HoaDon và Nested Loops (Left Semi Join) để kiểm tra `EXISTS`. Trong lượt đối chiếu, Messages ghi nhận hai mức đọc khác nhau.

- **Được vào.** SQL Server tìm thấy gói hợp lệ đầu tiên sau 30 lượt đọc logic trên HoaDon nên có thể dừng sớm. Tổng cộng có 47 lượt đọc trên tất cả các bảng. Ở Q02, việc liệt kê đủ gói cho cùng hội viên và ngày cần 11.402 lượt đọc riêng trên HoaDon.
- **Từ chối.** Phép quét HoaDon không trả dòng nào và cần 11.402 trong tổng số 11.409 lượt đọc logic (99,94%). Dù số lượt đọc vật lý bằng 0, lần đo nhanh nhất của ca này vẫn mất 57,747 ms.

**Đánh giá V1.** Cả 40 lượt từ chối đều vượt ngưỡng 50 ms ngay trong một phiên. Ca được vào có 24 mẫu hiển thị 0 ms do độ phân giải thời gian. Kết quả nhanh của N000001 phụ thuộc vào việc tìm được gói sớm. Khi thử bản B, cần giữ cả hai ca và bổ sung hội viên có gói nằm cuối thứ tự quét. Tỷ lệ hai ca trong phép đo không đại diện cho lưu lượng thực tế tại cổng. Q05 chưa bao gồm dò lượt mở (Q06), ghi lượt vào (Q07) hay thời gian chờ dưới tải đồng thời.

**Phương án thử cho bản B.** SSMS đề xuất `HoaDon(TrangThai, MaHV, ThoiDiemThanhToan)` với mức tác động ước tính 99,6304%. Đối chiếu với phương án đặt MaHV trước tại [Q04](#q04-a). So sánh số lượt đọc, P95 và số lượt vượt ngưỡng của từng ca, đồng thời kiểm tra chi phí ghi ở Q03 và Q04.

#### Đọc kết quả Q06–Q14

Các bảng dưới đây lấy thời gian và số lượt đọc logic trung bình từ phần tổng hợp của từng tệp `.rpt`. Cả 18 ca có tổng cộng 330 lượt đo, bộ đếm đều báo `OK`. Số đọc theo từng bảng trong phần giải thích lấy từ lượt đối chiếu riêng có thu kế hoạch, nên tổng có thể khác trung bình. Một lượt đọc logic tính theo trang dữ liệu, còn dự toán ở trên tính theo dòng nghiệp vụ. CPU cộng trên các luồng có thể lớn hơn thời gian trôi qua khi SQL Server chạy song song.

<a id="q06-a"></a>

##### Q06 · Dò lượt mở trên toàn chuỗi · KB03

[Q06](../../baseline/Q06-Do-luot-mo.sql) tìm theo `MaHV` và `ThoiGianRa IS NULL` trên mọi chi nhánh. Dữ liệu gốc đã đóng hết lượt. Ca thứ hai tạo tạm lượt 900000001 của N000001 tại CN01 rồi hoàn tác sau khi thử.

[Số đo Q06](../../results/baseline/Q06/Q06.rpt)

| Ca | Mẫu | TB (ms) | Trung vị (ms) | Min–Max (ms) | CPU TB (ms) | Đọc logic TB |
|---|---:|---:|---:|---:|---:|---:|
| [Không có lượt mở](../../results/baseline/Q06/plan-01.png) | 20 | 58,295 | 56,248 | 51,693–70,223 | 636,870 | 29.698 |
| [Có lượt mở](../../results/baseline/Q06/plan-02.png) | 20 | 57,548 | 56,719 | 52,249–66,752 | 631,293 | 29.704 |

**Vì sao tìm thấy một lượt vẫn tốn gần bằng tìm không thấy?** Kế hoạch dùng Clustered Index Scan trên CheckIn và Gather Streams. Cả hai lượt đối chiếu đều đọc 29.698 trang CheckIn để trả về lần lượt 0 và 1 dòng. Truy vấn cần tìm tất cả lượt mở của hội viên. Khi quét theo khóa MaCheckIn, tìm thấy một dòng vẫn chưa loại trừ được các dòng khớp khác.

**Ảnh hưởng tại cổng.** Cả 40 mẫu đều trên 50 ms. Đây là thời gian dò lượt mở riêng, cần phân biệt với thời gian tra quyền [Q05](#q05-a). Với dự toán 29.850 lần dò/ngày, riêng Q06 có thể phát sinh khoảng 886 triệu lượt đọc logic/ngày nếu chi phí mỗi lần giữ ở mức đã đo. Đây là ước tính tải, chưa đo đồng thời.

**Phương án thử cho bản B.** So sánh gợi ý của SSMS `(ThoiGianRa, MaHV) INCLUDE (ThoiGianVao, MaCN)` với chỉ mục lọc theo MaHV cho các lượt chưa đóng. Thử tính duy nhất nếu áp dụng quy tắc mỗi người chỉ có một lượt mở toàn chuỗi. Đo thêm khi có nhiều hội viên đang tập và kiểm tra chi phí duy trì chỉ mục ở Q07.

<a id="q07-a"></a>

##### Q07 · Ghi giờ vào và giờ ra · KB03

[Q07](../../baseline/Q07-Ghi-vao-ra.sql) thử hai thao tác riêng trên lượt 900000001. Khi vào, giờ vào là 20 giờ 30 ngày 31/12/2025 và giờ ra để trống. Khi ra, câu lệnh đóng đúng lượt lúc 21 giờ 30. Mỗi lần thử đều hoàn tác.

[Số đo Q07](../../results/baseline/Q07/Q07.rpt)

| Ca | Mẫu | TB (ms) | Trung vị (ms) | Min–Max (ms) | CPU TB (ms) | Đọc logic TB |
|---|---:|---:|---:|---:|---:|---:|
| [Ghi giờ vào](../../results/baseline/Q07/plan-01.png) | 40 | 0,050 | 0,000 | 0,000–0,508 | 0,038 | 10 |
| [Ghi giờ ra](../../results/baseline/Q07/plan-02.png) | 40 | 0,100 | 0,000 | 0,000–1,001 | 0,032 | 4 |

**Chi phí ghi.** Khi thêm, Clustered Index Insert ghi vào CheckIn và hai phép Seek kiểm tra HoiVien, ChiNhanh. Lượt đối chiếu đọc lần lượt 3, 2 và 2 trang. Khi đóng lượt, SQL Server dùng Clustered Index Seek theo MaCheckIn rồi Update một dòng, với 3 lượt đọc trên CheckIn. Câu lệnh còn kiểm tra hội viên, chi nhánh, giờ ra đang trống và thời gian hợp lệ.

**Ý nghĩa đối với Q06.** Khi đã biết mã lượt, hai thao tác ghi đều có P95 không quá 0,500 ms. Trung vị hiển thị 0 ms do độ phân giải phép đo. Nên giữ Q07 làm đối chứng khi thay đổi chỉ mục CheckIn. Các mẫu này chưa bao gồm thời gian xác thực, dò lượt, chờ khóa hoặc xác nhận giao dịch bằng COMMIT.

<a id="q08-a"></a>

##### Q08 · Kiểm tra lịch giao nhau · KB04

[Q08](../../baseline/Q08-Trung-lich-PT.sql) kiểm tra PT N000001 và hội viên N001024 ngày 01/01/2025. Khoảng 17 giờ 30 đến 18 giờ trùng lịch L0000001 của PT và L0000004 của hội viên. Cả hai lịch kết thúc lúc 17 giờ 55. Ca bắt đầu đúng lúc đó trả về 0 dòng, đúng với hai điều kiện giao nhau nghiêm ngặt.

[Số đo Q08](../../results/baseline/Q08/Q08.rpt)

| Ca | Mẫu | TB (ms) | Trung vị (ms) | Min–Max (ms) | CPU TB (ms) | Đọc logic TB |
|---|---:|---:|---:|---:|---:|---:|
| [17:30–18:00 · giao nhau](../../results/baseline/Q08/plan-01.png) | 20 | 31,895 | 40,350 | 10,549–52,728 | 112,779 | 8.867,55 |
| [17:55–18:05 · tiếp giáp](../../results/baseline/Q08/plan-02.png) | 20 | 11,899 | 11,296 | 9,521–17,097 | 91,968 | 7.992 |

**Hai nhánh kiểm tra.** Hai nhánh của `UNION ALL` đều quét LichHen, tổng cộng 7.992 lượt đọc trong mỗi lần đối chiếu. Ở ca giao nhau, nhánh PT trả 1 dòng so với 37 ước lượng. Nhánh hội viên đưa 169 lịch qua Sort rồi dò HoaDon bằng Nested Loops để xác định người mua. HoaDon phát sinh 526 lượt đọc ở ca này và 0 ở ca tiếp giáp. Tổng đầu ra của ca giao nhau là 2 dòng so với 38 ước lượng.

**Phương án thử cho bản B.** Thử thu hẹp nhánh PT theo `(MaNV, Ngay, GioBatDau)` và nhánh hội viên theo ngày, giờ cùng khóa đơn vị gói. MaHV nằm trên HoaDon nên cần đo cả chi phí nối. Giữ ca tiếp giáp làm đối chứng. Q08 chỉ đọc lịch đã có, chưa chứng minh hai phiên cùng đặt một khung trống sẽ loại trừ nhau.

<a id="q09-a"></a>

##### Q09 · Số buổi PT còn lại · KB04

[Q09](../../baseline/Q09-So-buoi-con-lai.sql) xét riêng đơn vị `(MaHoaDon, STT, ThuTuGoi)` với STT và ThuTuGoi đều bằng 1. Trong 12 buổi được cấp, H0072305 hoàn thành 6 buổi, H0070485 hoàn thành 4 buổi.

[Số đo Q09](../../results/baseline/Q09/Q09.rpt)

| Ca | Mẫu | TB (ms) | Trung vị (ms) | Min–Max (ms) | CPU TB (ms) | Đọc logic TB |
|---|---:|---:|---:|---:|---:|---:|
| [H0072305 · còn 6](../../results/baseline/Q09/plan-01.png) | 20 | 33,831 | 33,104 | 28,626–47,685 | 33,339 | 3.822 |
| [H0070485 · còn 8](../../results/baseline/Q09/plan-02.png) | 20 | 29,093 | 28,549 | 26,047–35,153 | 28,634 | 3.822 |

**Chi phí đếm buổi.** Ba phép Seek trên ChiTietGoi, ChiTietHoaDon và GoiDichVu cộng lại chỉ đọc 8 trang. LichHen cần 3.808 trong 3.816 lượt đọc đối chiếu ở mỗi ca. Kế hoạch dùng Clustered Index Scan, Nested Loops (Left Outer Join) và Stream Aggregate. Cách đếm theo MaLichHen giữ được gói chưa có buổi hoàn thành.

**Phương án thử cho bản B.** Thử chỉ mục trên ba cột định danh đơn vị gói, lọc các lịch đã hoàn thành. Đối chiếu thêm gói chưa dùng và hai đơn vị trên cùng dòng hóa đơn. Q08 tìm theo thời gian, còn Q09 tìm theo đơn vị gói nên cần đo riêng hiệu quả của từng chỉ mục.

<a id="q10-a"></a>

##### Q10 · Doanh thu theo nơi phát hành · KB07

[Q10](../../baseline/Q10-Doanh-thu-chi-nhanh.sql) xét hóa đơn thanh toán trong tháng 06/2025. Nơi phát hành được xác định qua NoiLapTheoNgay theo MaNV và NgayLap. Truy vấn cộng tiền các dòng sau khuyến mãi rồi trừ giảm giá theo hạng một lần cho mỗi hóa đơn.

[Số đo Q10](../../results/baseline/Q10/Q10.rpt)

| Ca | Mẫu | TB (ms) | Trung vị (ms) | Min–Max (ms) | CPU TB (ms) | Đọc logic TB |
|---|---:|---:|---:|---:|---:|---:|
| [CN01 · tháng 06](../../results/baseline/Q10/plan-01.png) | 10 | 87,942 | 86,865 | 74,712–100,355 | 828,272 | 23.256 |
| [CN12 · tháng 06](../../results/baseline/Q10/plan-02.png) | 10 | 87,357 | 86,791 | 77,102–97,389 | 829,174 | 23.256 |

**Kết quả và chi phí.** CN01 thu 8.981.998.900 đồng từ 8.053 hóa đơn. CN12 thu 2.700.215.390 đồng từ 2.509 hóa đơn. Dù số hóa đơn chênh hơn ba lần, cả hai lượt đối chiếu đều đọc 11.964 trang HoaDon, 10.907 trang ChiTietHoaDon và 379 trang NoiLapTheoNgay. Hai bảng đầu chiếm 98,37% tổng lượt đọc. Kế hoạch song song dùng Clustered Index Scan, Bitmap và Hash Match để nối rồi gom theo hóa đơn.

**Phương án thử cho bản B.** Thử lọc HoaDon theo trạng thái và khoảng thanh toán trước khi nối chi tiết. Kiểm tra riêng số đọc ChiTietHoaDon vì giảm số đọc trên HoaDon vẫn có thể để lại phép quét lớn ở bảng này. Giữ cả hai chi nhánh và thử hóa đơn lập khác tháng thanh toán.

<a id="q11-a"></a>

##### Q11 · Lượt đến và tỷ lệ lấp đầy theo giờ · KB07

[Q11](../../baseline/Q11-Lap-day-theo-gio.sql) trả 18 khung giờ cho mỗi chi nhánh trong tháng 06/2025. Cả hai nơi có nhiều lượt đến nhất lúc 17 giờ, nhưng tỷ lệ lấp đầy cao nhất ở khung 18 giờ, đạt 51,92% tại CN01 và 35,07% tại CN12. Riêng CN01 lúc 16 giờ có 0 lượt đến nhưng vẫn có 22.547 phút hiện diện cộng dồn trong tháng do khách vào từ trước.

[Số đo Q11](../../results/baseline/Q11/Q11.rpt)

| Ca | Mẫu | TB (ms) | Trung vị (ms) | Min–Max (ms) | CPU TB (ms) | Đọc logic TB |
|---|---:|---:|---:|---:|---:|---:|
| CN01 · tháng 06 | 10 | 4.331,460 | 4.374,944 | 4.041,330–4.583,028 | 46.470,613 | 3.327.390,50 |
| CN12 · tháng 06 | 10 | 2.190,834 | 2.180,742 | 2.098,337–2.374,944 | 24.077,623 | 1.357.787,90 |

**Chi phí trung gian chiếm phần lớn.** Hai lượt đối chiếu cùng đọc 354.096 trang CheckIn và 4 trang ChiNhanh. Worktable phát sinh 2.951.526 lượt đọc tại CN01 và 995.430 tại CN12, tương ứng khoảng 89% và 74% tổng lượt đọc. Chênh lệch số đọc giữa hai ca gần như nằm trọn ở Worktable. Các số này chưa đủ để kết luận có tràn bộ nhớ ra đĩa.

**Đọc kế hoạch.** [Toàn cảnh](../../results/baseline/Q11/plan-01.png) và [nhánh xử lý khoảng giao](../../results/baseline/Q11/plan-01-detail-02.png) cho thấy Nested Loops kết hợp ngày, khung giờ và lượt tập. Một Table Spool trả cộng dồn 20.877.480 dòng so với 732.384 ước lượng. Đây là số dòng đi qua toán tử qua nhiều lần đọc lại. [Nhánh tổng hợp](../../results/baseline/Q11/plan-01-detail-01.png) có Window Spool phục vụ tính mốc giờ ra lớn nhất trước đó để tránh cộng trùng thời gian của cùng hội viên. Ba ảnh mô tả kế hoạch ở các mức chi tiết, không đủ căn cứ để gán riêng một ảnh cho CN12.

**Phương án thử cho bản B.** Đo riêng hai thay đổi. Đầu tiên thử chỉ mục CheckIn theo chi nhánh và thời gian. Tiếp theo thử chỉ sinh các khung giờ thực sự giao với mỗi lượt để giảm số dòng trung gian. Theo dõi cả Worktable và CheckIn. Đối chiếu đủ 18 dòng mỗi nơi, gồm lượt đến, lượt thiếu giờ ra, phút hiện diện và tỷ lệ lấp đầy. Bổ sung ca qua biên tháng, lượt mở và các khoảng chồng nhau.

<a id="q12-a"></a>

##### Q12 · Gói có doanh thu dòng cao nhất · KB08

[Q12](../../baseline/Q12-Doanh-thu-goi.sql) xét toàn chuỗi từ 01/07/2025 đến trước 01/01/2026. G04 đứng đầu với 9.265 đơn vị và 41.692.500.000 đồng. Doanh thu dòng đã trừ khuyến mãi từng dòng. Q10 còn trừ giảm giá theo hạng ở cấp hóa đơn nên không thể đối chiếu trực tiếp hai chỉ tiêu.

[Số đo Q12](../../results/baseline/Q12/Q12.rpt)

| Ca | Mẫu | TB (ms) | Trung vị (ms) | Min–Max (ms) | CPU TB (ms) | Đọc logic TB |
|---|---:|---:|---:|---:|---:|---:|
| [Toàn chuỗi · tháng 07–12/2025](../../results/baseline/Q12/plan-01.png) | 10 | 181,616 | 174,750 | 160,625–228,594 | 1.662,901 | 22.927 |

**Vì sao chỉ lấy hạng nhất vẫn phải đọc nhiều?** SQL Server phải tính doanh thu các gói trước khi áp dụng `TOP (1) WITH TIES`. Hai phép quét HoaDon và ChiTietHoaDon lần lượt đọc 11.964 và 10.907 trang. Kế hoạch dùng Hash Match để nối, đưa 73.600 dòng vào bước phân phối lại trước khi tổng hợp, sau đó mới xếp hạng 24 nhóm. Chi phí đọc hai bảng lớn tương đương Q10 dù khoảng xét dài hơn.

**Phương án thử cho bản B.** So sánh gợi ý của SSMS trên `ChiTietHoaDon(MaHang) INCLUDE (SoLuong, DonGiaBan, TienKhuyenMai)` với phương án lọc hóa đơn theo kỳ của Q10. Đo cả CPU và số đọc vì kỳ sáu tháng có thể vẫn cần quét nhiều dòng. Kiểm tra trường hợp đồng hạng và chi phí ghi ở Q03.

<a id="q13-a"></a>

##### Q13 · Hoa hồng theo nơi dạy trong tháng điều chuyển · KB06

[Q13](../../baseline/Q13-Hoa-hong-PT.sql) xác định kỳ công tác từ ngày dạy qua KyDayTheoNgay rồi nối CongTac theo nhân viên và ngày bắt đầu kỳ. Trong tháng 01/2025, N000001 có 64 buổi tại CN01 đến hết ngày 14, nhận 3.200.000 đồng. Từ ngày 15, PT này có 77 buổi tại CN02, nhận 4.235.000 đồng. Hai dòng cộng lại là 141 buổi và 7.435.000 đồng, đều đã chốt.

[Số đo Q13](../../results/baseline/Q13/Q13.rpt)

| Ca | Mẫu | TB (ms) | Trung vị (ms) | Min–Max (ms) | CPU TB (ms) | Đọc logic TB |
|---|---:|---:|---:|---:|---:|---:|
| [CN01 · tháng 01](../../results/baseline/Q13/plan-01.png) | 10 | 33,123 | 32,775 | 31,601–35,515 | 32,467 | 4.137 |
| [CN02 · tháng 01](../../results/baseline/Q13/plan-02.png) | 10 | 35,870 | 34,545 | 31,097–46,300 | 35,477 | 4.138 |

**Đường nối và chi phí.** LichHen chiếm 3.808 lượt đọc ở cả hai ca, trong khi CongTac chỉ cần 5 và KyDayTheoNgay cần 112–113. Tại CN01, Hash Match trả 2.117 dòng so với 144 ước lượng trước khi Sort và Stream Aggregate gom thành 16 dòng. Chi phí đọc tập trung ở lịch dạy. Việc giữ đường nối lịch sử giúp phân bổ đúng hai phần hoa hồng trong ca đã thử.

**Phương án thử cho bản B.** Thử `LichHen(TrangThai, Ngay) INCLUDE (TienHoaHong, MaNV)` theo gợi ý SSMS. Giữ nguyên cách xác định nơi dạy. Để kiểm chứng V5 cần đối chiếu từng MaLichHen khi PT quay về chi nhánh cũ và khi tiền hoa hồng chưa chốt. Hai dòng tổng hợp trên chưa kiểm tra được các trường hợp này.

<a id="q14-a"></a>

##### Q14 · Chi tiêu 12 tháng, điểm và hạng · KB02

[Q14](../../baseline/Q14-Xet-hang.sql) đo riêng bước xét hạng trong [Q04](#q04-a) cho kỳ từ 01/01/2025 đến trước 01/01/2026. Liên kết từng ca dưới đây mở kế hoạch tính chi tiêu.

[Số đo Q14](../../results/baseline/Q14/Q14.rpt)

| Ca | Mẫu | TB (ms) | Trung vị (ms) | Min–Max (ms) | CPU TB (ms) | Đọc logic TB |
|---|---:|---:|---:|---:|---:|---:|
| [N034180 · 12 hóa đơn](../../results/baseline/Q14/plan-01-02.png) | 20 | 21,549 | 21,345 | 17,050–28,104 | 190,949 | 12.004 |
| [N100000 · 1 hóa đơn](../../results/baseline/Q14/plan-02-02.png) | 20 | 24,611 | 24,324 | 19,558–29,602 | 191,511 | 11.971 |
| [N021868 · 25 hóa đơn](../../results/baseline/Q14/plan-03-02.png) | 20 | 21,779 | 21,336 | 16,753–27,578 | 199,734 | 12.043 |

**Kết quả.** N034180 chi 11.335.010 đồng, được 113 điểm và giữ hạng G. N100000 chi 4.410.000 đồng, được 44 điểm và giữ hạng S. N021868 chi 19.532.680 đồng, được 195 điểm và giữ hạng P. Cả ba ca đều bỏ qua nhánh `UPDATE HoiVien` do hạng mới trùng hạng cũ.

**Chi phí theo số hóa đơn.** [Đọc hạng cũ](../../results/baseline/Q14/plan-01-01.png) và [chọn hạng mới](../../results/baseline/Q14/plan-01-03.png) mỗi bước chỉ cần 2 lượt đọc ở ca đầu. Khi tính chi tiêu, Clustered Index Scan trên HoaDon cần 11.964 lượt đọc ở cả ba ca. Nested Loops kết hợp Seek trên ChiTietHoaDon chỉ cần lần lượt 36, 3 và 75 lượt đọc. Vì vậy ca có 1 hóa đơn vẫn mất trung bình 24,611 ms. Không nên cộng thời gian Q14 vào Q04 vì Q04 đã có bước xét hạng.

**Phương án thử cho bản B.** Đo cùng chỉ mục HoaDon đề xuất ở Q04 cho cả Q02, Q05 và Q14. So sánh số đọc khi số hóa đơn tăng và bổ sung ca đổi hạng thật. Chỉ cân nhắc lưu tổng dẫn xuất sau khi đo chi phí truy vấn theo chỉ mục và kiểm tra cách loại khoản thu vừa ra khỏi kỳ 12 tháng.

##### Ưu tiên thực nghiệm từ 14 truy vấn

| Kịch bản | Căn cứ từ bản A | Điều cần kiểm chứng ở bản B |
|---|---|---|
| KB01 · Q01 | Tìm theo SĐT hoặc CCCD vẫn phải quét Nguoi. | So sánh hai đường tra cứu, giữ đủ hồ sơ trùng và ca không tìm thấy. |
| KB02 · Q03, Q04, Q14 | Quét lịch sử HoaDon lặp lại khi xét hạng. | Thử chung chỉ mục với KB03, đo lại chi phí lập đơn và thanh toán. |
| KB03 · Q02, Q05–Q07 | Q05 từ chối và cả hai ca Q06 đều vượt 50 ms. Q07 ghi nhanh khi biết mã lượt. | Ưu tiên Q06 theo tần suất và Q05 theo ngưỡng tra quyền. Đo riêng chi phí ghi và thử hai cổng cùng nhận một người. |
| KB04 · Q08, Q09 | Hai phép dò đều quét LichHen nhưng điều kiện tìm khác nhau. | Kiểm tra cả lịch giao nhau, lịch tiếp giáp và hai phiên cùng đặt. |
| KB05 · Q03, Q04 | Phép đo một phiên chưa kiểm tra tranh chấp tồn kho. | Cho hai phiên mua đơn vị cuối, đối chiếu số giao dịch thành công, số tồn và trạng thái hóa đơn. |
| KB06 · Q13 | Ca chuyển nơi dạy phân bổ được hoa hồng theo ngày. | Bảo toàn kết quả từng kỳ khi PT quay lại nơi cũ. |
| KB07 · Q10, Q11 | Q11 chậm nhất mỗi lần chạy. Q10 đọc gần như bằng nhau giữa hai chi nhánh. | Ưu tiên giảm dữ liệu trung gian Q11. Đo mức giảm số trang đọc trên cả hai bảng hóa đơn ở Q10. |
| KB08 · Q12 | Phải tổng hợp toàn bộ gói đủ điều kiện trước khi lấy hạng nhất. | Kiểm tra tiền từng gói và trường hợp đồng hạng. |

##### Phạm vi đánh giá V1–V5

**V1.** Q02 đo phần lọc gói của Q05. Q05 giả định đọc hai dòng cho mỗi quan hệ trên đường gói, hai dòng xác minh người và hội viên, một dòng nơi vào. Q06 tìm lượt mở theo MaHV trên toàn chuỗi, dùng ở cả hai chiều. Q07 tách thêm lượt vào và cập nhật giờ ra theo MaCheckIn. Thời gian tra quyền thực tế phải bao gồm mọi kiểm tra bắt buộc trước khi cho vào. Phép đo bổ sung với gói PT hữu hạn cần đếm buổi đã hoàn thành, chưa tính vào mức 13 dòng của mẫu cơ bản.

**V2.** Q08 kiểm tra thời gian giao nhau của PT và người mua, kể cả đổi lịch. Q09 đo phép đếm buổi của đúng bộ (MaHoaDon, STT, ThuTuGoi) tại T37. T33 cũng dùng phép đếm khi xét quyền đặt. Thử hai phiên cùng đặt rồi kiểm tra số lịch được giữ.

**V3.** Q10 nhóm từng hóa đơn trước khi trừ giảm hạng. Q11 tính phần giao của khoảng hiện diện với từng khung. Q12 xét 360.000 hóa đơn, 684.000 dòng đã thu và 48 lượt tra danh mục gói trong mẫu 180 ngày. Kiểm tra thêm T46 vì độ dài lịch sử có ảnh hưởng lớn.

**V4.** Q14 nằm trong Q04 và được đo riêng. T20 xét mẫu khách thường xuyên có 12 hóa đơn, mỗi đơn 1,9 dòng. T21 kiểm tra 3 ngưỡng và giả định 5% lần xét cần cập nhật hạng. Kiểm tra chi tiêu trong 12 tháng, điểm theo quy tắc tích lũy và thời gian chờ in khi có hai quầy cùng thu. Không lấy số điểm toàn thời gian từ riêng tổng 12 tháng.

**V5.** Q13 tính theo nơi dạy qua KyDayTheoNgay và CongTac. Mẫu tháng tại một chi nhánh xét 2.250 lịch, 450 cặp PT và ngày, 32 kỳ nhân viên. Ca điều chuyển phải đối chiếu từng lịch theo kỳ thực tế kể cả khi PT trở lại nơi cũ.

### C1. Miền dữ liệu và tổ chức lưu trữ

| Nhóm | Phương án kiểm thử | Điều cần kiểm tra |
|---|---|---|
| Mã, STT, ThuTuGoi | Bản A dùng varchar(20) cho mã ngoại trừ MaCheckIn. MaCheckIn, STT và ThuTuGoi dùng int | Đồng nhất miền giữa khóa chính và khóa ngoại. Giữ nguyên mã có ký tự nếu đầu vào yêu cầu |
| SĐT, CCCD, Email, tên, địa chỉ | Chuỗi, hỗ trợ Unicode cho văn bản | Giữ số 0 đầu, kiểm tra độ dài trên mẫu thực tế. Không mặc định khóa duy nhất |
| Tiền, tỷ lệ | Tiền dùng decimal(18,2), TyLeGiam dùng decimal(5,2) với miền logic từ 0 đến 100% | Tránh số thực dấu phẩy động. Thử biên khi nhân số lượng và cộng nhiều dòng |
| Ngày và giờ | Ngày cho ngày sinh, ngày công tác và ngày hẹn. Giờ cho giờ mở, đóng và giờ hẹn. Dấu thời gian cho lượt vào, ra và thanh toán | Cùng quy ước thời gian. Khóa công tác theo ngày không phân biệt hai lần bắt đầu trong một ngày |
| ChiNhanh.SucChua | Số nguyên, đơn vị người | Khi tính tỷ lệ cần sức chứa dương. Sơ đồ chỉ lưu một giá trị cho mỗi chi nhánh |
| Thời hạn, số lượng, lượt, trạng thái | Số đếm nguyên, trạng thái theo từng nghiệp vụ. ThoiHan dùng int, cần thống nhất đơn vị | Xác định riêng giá trị trống và số 0. Kiểm tra khoảng thời gian, trạng thái hợp lệ và mức tồn sau giao dịch |

<a id="truy-xuat"></a>

### C2. V1 · Phiếu truy xuất check-in

| Mã | Đầu vào | Đường truy xuất | Đầu ra |
|---|---|---|---|
| TV01 | MaNguoi đã nhận diện | Nguoi → HoiVien | Hồ sơ hội viên. Việc giải mã thẻ nằm ngoài dữ liệu trên hình |
| TV02 | Mã hội viên, nơi vào, ngày xét, loại gói, trạng thái hóa đơn | HoaDon → ChiTietHoaDon → ChiTietGoi, đối chiếu GoiDichVu và CungCap | Các đơn vị gói còn hạn, đúng loại và được cung cấp tại nơi vào |
| TV03 | MaCheckIn, hội viên, chi nhánh, thời điểm | Đọc lượt chưa đóng theo hội viên trên toàn chuỗi rồi ghi CheckIn nếu hợp lệ | Một lượt vào |
| TV04 | MaHV, thời điểm ra và nơi cần đối chiếu | Tìm lượt mở và lấy MaCheckIn, đối chiếu ChiNhanh và HoiVien rồi cập nhật chính lượt đó | Giờ ra của lượt được chọn |

**TV02.** DX04 yêu cầu nơi vào cung cấp gói. Mẫu lọc theo loại dịch vụ yêu cầu và dùng ngày kết thúc làm cận trên loại trừ. Chi nhánh được truyền vào là nơi sử dụng, có thể khác nơi phát hành hóa đơn. Truy vấn chỉ lọc gói ứng viên. Cần xét thêm số lượt nếu loại gói có hạn mức.

```sql
SELECT g.MaHoaDon, g.STT, g.ThuTuGoi, g.NgayKetThuc
FROM HoaDon h
JOIN ChiTietHoaDon d ON d.MaHoaDon = h.MaHoaDon
JOIN ChiTietGoi g ON g.MaHoaDon = d.MaHoaDon AND g.STT = d.STT
JOIN GoiDichVu v ON v.MaHang = d.MaHang
JOIN CungCap c ON c.MaHang = v.MaHang AND c.MaCN = @chi_nhanh
WHERE v.Loai = @loai_goi AND h.MaHV = @hoi_vien AND h.TrangThai = @trang_thai
  AND g.NgayBatDau <= @ngay AND @ngay < g.NgayKetThuc;
```

Thử HoaDon(MaHV, TrangThai, MaHoaDon), dùng khóa ghép của hai quan hệ chi tiết và khóa của GoiDichVu và CungCap. Khi chỉ cần biết có gói phù hợp, so sánh phép kiểm tra tồn tại với việc đọc toàn bộ ứng viên. Kiểm thử hội viên có nhiều hóa đơn, không có gói và nhiều gói cùng hiệu lực.

**TV03.** Theo DX05, trước khi ghi phải kiểm tra lượt chưa đóng của cùng hội viên trên toàn chuỗi. Trong thử nghiệm đồng thời, hai cổng phải dùng chung cơ chế kiểm soát việc kiểm tra và ghi.

**TV04.** Tra theo MaHV trên toàn chuỗi với ThoiGianRa trống. Đóng đúng lượt theo MaCheckIn, cập nhật có điều kiện và kiểm tra số dòng bị tác động. Thử hai yêu cầu cùng đóng một lượt. Khi phân vùng theo thời gian vào, đo thêm chi phí tìm lượt theo mã và bảo đảm MaCheckIn vẫn duy nhất toàn cục.

### C3. V2–V5 · Phương án và đối chứng

| Vấn đề | Bản đối chứng | Phương án thử | Kiểm tra đúng dữ liệu |
|---|---|---|---|
| V2 | Hai phiên đọc lịch trống rồi cùng ghi trên dữ liệu thử | Khóa theo cả PT và hội viên trong giao dịch, đọc lại lịch mới nhất rồi mới ghi. Thử LichHen(MaNV, Ngay, GioBatDau) | Một phiên thành công nếu hai yêu cầu xung đột. Thử thêm, đổi giờ, chuyển PT, khôi phục lịch và chuyển chi nhánh |
| V3 | Đọc toàn bộ lịch sử rồi nhóm | So sánh chỉ mục CheckIn(MaCN, ThoiGianVao), phân vùng tháng theo ThoiGianVao và tổng hợp theo kỳ. Với doanh thu, thử NoiLapTheoNgay(MaCN, MaNV, NgayLap) và HoaDon(MaNV, NgayLap, TrangThai, ThoiDiemThanhToan) | Nối theo FK22 để lấy nơi phát hành. Đối chiếu doanh thu theo thời điểm thu và từng cơ sở. Ghi độ trễ cập nhật và chi phí ghi |
| V4 | Tính lại từ hóa đơn mỗi lần thanh toán | Thử chỉ mục HoaDon(MaHV, TrangThai, ThoiDiemThanhToan) và lưu kết quả dẫn xuất theo hội viên. Cập nhật khi thu và khi khoản thu ra khỏi kỳ | So với phép tính lại tại cùng thời điểm, kể cả ngày không phát sinh hóa đơn. Hai quầy cùng thu không làm mất thay đổi |
| V5 | Nối LichHen → KyDayTheoNgay → CongTac theo FK23 và FK14 | Thử CongTac(MaCN, NgayBatDau, MaNV), KyDayTheoNgay(MaNV, NgayBatDauCongTac, Ngay) và LichHen(MaNV, Ngay, TrangThai) | Kết quả khớp từng MaLichHen, tổng số buổi và tiền từng nơi, kể cả khi PT quay lại chi nhánh cũ |

**V2.** Với lịch trong ngày, giả sử hai buổi nối đuôi được phép. Hai khoảng giao nhau khi giờ bắt đầu của mỗi buổi nhỏ hơn giờ kết thúc của buổi kia. Xét mọi lịch còn chiếm chỗ của cùng MaNV và Ngay, qua cả những kỳ công tác khác nhau. Đồng thời xét lịch của hội viên qua tất cả đơn vị gói, kể cả lịch của PT khác. Khi đổi lịch, bỏ chính buổi đang sửa khỏi phép dò và khóa những người liên quan theo thứ tự cố định. Mọi thao tác có thể làm lịch chiếm chỗ phải dùng cùng cơ chế. Ràng buộc duy nhất trên giờ bắt đầu không chặn được hai buổi 09:00–10:00 và 09:30–10:30.

<a id="lap-day"></a>

**V3. Tỷ lệ lấp đầy bình quân theo khung giờ.** Với một chi nhánh và khung [a,b) nằm trong giờ mở cửa, lấy phần mỗi lượt hiện diện giao với khung. Tính cả lượt bắt đầu trước a và kết thúc sau a. Nếu một hội viên có nhiều khoảng chồng nhau tại cùng cơ sở, gộp phần giao trước khi cộng để tránh đếm trùng.

`Tỷ lệ lấp đầy bình quân = Tổng số phút hiện diện của các hội viên / (SucChua × số phút của khung) × 100%`

Ví dụ trong 60 phút, chi nhánh có sức chứa 20 người. Mười người có mặt trọn giờ và bốn người khác tập 30 phút tạo ra 720 người-phút. Tỷ lệ bình quân là 720 / 1.200 = 60%. Số người mới đến trong giờ có thể ít hơn 14 vì có người đã vào trước đó.

Nếu sức chứa chưa xác định, bằng 0 hoặc khung không có phút mở cửa, trả về chưa xác định. Đánh dấu lượt thiếu giờ ra để đối soát. Sức chứa trên hình là giá trị hiện tại, vì vậy việc áp dụng cho dữ liệu cũ cần giả định sức chứa ổn định trong kỳ báo cáo. Khi tổng hợp doanh thu, tránh cộng lặp tiền hóa đơn sau khi nối nhiều dòng.

**V4.** Đối soát từng hội viên trước khi so tốc độ. Lưu tổng 12 tháng đơn lẻ không cho biết khoản nào sắp rời kỳ. Cần giữ đường đọc hóa đơn theo thời gian, kiểm tra khoản hết kỳ và cập nhật hạng theo chính sách được duyệt. Không dùng tổng 12 tháng để tự suy ra số điểm tích lũy suốt đời.

**V5.** Truy vấn dưới đây dùng kỳ đã gắn với lịch. Kiểm tra riêng các buổi nằm ngoài kỳ và các khoản hoa hồng chưa ghi. Hàm SUM bỏ qua giá trị trống nên phải đối chiếu hai cột đếm.

```sql
SELECT l.MaNV, c.MaCN, COUNT(*) AS SoBuoi,
       COUNT(l.TienHoaHong) AS SoBuoiCoTien,
       SUM(l.TienHoaHong) AS TongHoaHong
FROM LichHen l
JOIN KyDayTheoNgay k ON k.MaNV = l.MaNV AND k.Ngay = l.Ngay
JOIN CongTac c ON c.MaNV = k.MaNV AND c.NgayBatDau = k.NgayBatDauCongTac
WHERE l.TrangThai = @hoan_thanh AND l.Ngay >= @tu AND l.Ngay < @den
GROUP BY l.MaNV, c.MaCN;
```

### C4. Kiểm soát ghi

Khi lập hóa đơn, đối chiếu kỳ công tác theo DX01. Tạo hoặc dùng lại NoiLapTheoNgay theo (MaNV, NgayLap) và kiểm tra đúng MaCN trước khi ghi HoaDon trong cùng giao dịch. Khi thanh toán, khóa hóa đơn, từ chối hóa đơn rỗng, đọc lại dòng, lấy nơi trừ tồn qua FK22 và kiểm tra gói cần cấp. Chỉ phiên chuyển được trạng thái hợp lệ mới tiếp tục. Thử lỗi sau khi cập nhật tồn và trước khi cấp gói để kiểm tra hoàn tác.

Khi đặt hoặc chuyển lịch, đối chiếu kỳ của PT theo DX06. Tạo hoặc dùng lại KyDayTheoNgay theo (MaNV, Ngay), kiểm tra đúng kỳ qua FK14 rồi ghi LichHen trong cùng giao dịch. Chuyển riêng lịch cần đổi sang cặp đích. Khi điều chuyển nhân viên, kiểm tra những bản ghi ngày chịu ảnh hưởng theo [B4.7](#danh-gia-chuan-hoa).

Dùng khóa và tham chiếu cho điều kiện cục bộ. Dùng thủ tục giao dịch hoặc cơ chế tương đương cho điều kiện liên quan nhiều dòng, như đảm bảo kiểu con và ngăn trùng lịch. Chỉ thêm chỉ mục sau khi đo cả chi phí ghi, dung lượng và kế hoạch thực thi. Dùng dữ liệu giả lập, giới hạn truy cập thông tin liên hệ và lương, kiểm tra khôi phục trước demo.

<a id="phuong-an-b"></a>

### C5. Thiết kế các phương án tối ưu vật lý cho bản B

C5 mô tả cấu trúc và điều kiện kiểm tra của từng PA. [Bảng phân công](../../optimized/README.md) chỉ rõ tệp SQL dùng cho từng cấu hình. Các biến thể dự phòng chỉ được tính là đã đo khi có báo cáo riêng.

| Thứ tự thử | Phương án | Truy vấn chính | Kịch bản và lý do |
|---|---|---|---|
| 1 | [PA03](#pa03) | Q06, Q07 | KB03 · 29.850 lần dò mỗi ngày theo dự toán, cả 40 mẫu Q06 vượt 50 ms |
| 2 | [PA02](#pa02) | Q02, Q04, Q05, Q14 | KB03, KB02 · Bốn truy vấn cùng đọc lịch sử hóa đơn. Đo thêm Q03 và kiểm tra tồn kho của KB05 |
| 3 | [PA07](#pa07) | Q11 | KB07 · Thời gian mỗi lần chạy cao nhất, phần lớn lượt đọc nằm ở Worktable |
| 4 | [PA04](#pa04), [PA05](#pa05), [PA08](#pa08) | Q08, Q09, Q13 | KB04, KB06 · Cùng truy cập LichHen nhưng tìm theo người, đơn vị gói hoặc kỳ |
| 5 | [PA06](#pa06), [PA01](#pa01) | Q10, Q12, Q01 | KB07, KB08, KB01 · Đo riêng truy vấn theo kỳ và tìm hồ sơ |
| 6 | [PA09](#pa09), [PA10](#pa10) | Q04, Q14, Q10–Q12 | Thử tại mốc 01/01/2026 và trên chỉ mục phân vùng tháng. Đánh giá riêng điều kiện áp dụng ở C |

#### C5.1. Chỉ mục và cách truy vấn

Các khóa đề xuất dưới đây dùng chỉ mục không phân cụm. Cột trong `INCLUDE` cung cấp dữ liệu khi đọc ở mức lá. Với các bảng đang có khóa chính phân cụm như ảnh kế hoạch bản A, khóa phân cụm đã có trong chỉ mục không phân cụm để định vị dòng. Kiểm tra lại cấu trúc thực tế trước khi cài đặt.

<a id="pa01"></a>

##### PA01 · Tìm hội viên theo SĐT hoặc CCCD

[Căn cứ Q01](#q01-a) · KB01. Ca không tìm thấy vẫn đọc 1.377 trang. Điều kiện `SDT = @Khoa OR CCCD = @Khoa` cần hai đường tìm độc lập. Chỉ mục ghép bắt đầu bằng SDT khó phục vụ riêng nhánh CCCD.

- **Thiết kế.** Cài đồng thời `Nguoi(SDT) WHERE SDT IS NOT NULL` và `Nguoi(CCCD) WHERE CCCD IS NOT NULL` với câu OR gốc. Giữ khả năng nhiều người dùng chung một giá trị. Chưa đưa HoTen và Email vào cả hai chỉ mục vì mỗi lần tìm thường trả ít hồ sơ.
- **Đối chứng.** Nếu vẫn quét, thử hợp hai tập MaNguoi bằng `UNION` rồi lấy hồ sơ. Kiểm tra một người khớp cả hai nhánh chỉ xuất hiện một lần và hai người trùng thông tin vẫn xuất hiện đầy đủ. Đo thêm ca không khớp và chi phí thêm người, đổi SDT hoặc CCCD. Giữ hai chỉ mục khi cả hai đường tìm đều có lợi đủ bù dung lượng và chi phí cập nhật.

<a id="pa02"></a>

##### PA02 · Tra hóa đơn theo hội viên

**Cấu hình B.** TV2 đo [PA02/B3](../../optimized/PA02/B3.sql) trên Q02–Q05 và Q14. Đối chiếu thêm Q08, Q10, Q12 ở C.

[Căn cứ Q02](#q02-a), [Q04](#q04-a), [Q05](#q05-a), [Q14](#q14-a) · KB03, KB02, KB05. Ca từ chối Q05 đọc 11.402 trang HoaDon. Q14 đọc 11.964 trang trên bảng này ngay cả khi chỉ có một hóa đơn. Hai nhóm đều lọc bằng MaHV, TrangThai và giới hạn thời điểm thanh toán.

- **Thiết kế.** Chọn `HoaDon(MaHV, TrangThai, ThoiDiemThanhToan)` cho B3. Đổi thứ tự hai cột đầu là hướng dự phòng. Giữ cột thời gian sau hai điều kiện bằng để tìm theo khoảng. B3 thêm `INCLUDE (GiamGiaTheoHang)` để giảm tra cứu khi tính thực thu. Q02 và Q05 chỉ cần MaHoaDon để nối chi tiết sau khi lọc.
- **Đối chứng.** Đo riêng Q05 được vào sớm, được vào muộn và bị từ chối. Kiểm tra toàn bộ danh sách Q02, chi tiêu và hạng Q14, rồi đo trọn Q04. Không cộng thời gian Q14 vào Q04. Đo chi phí thêm hóa đơn Q03 và chuyển trạng thái, ghi thời điểm thu ở Q04. Nếu hai thứ tự tương đương, giữ một chỉ mục, ưu tiên MaHV trước khi có thêm nhu cầu tra riêng hội viên.
- **Điều kiện nghiệp vụ.** Với KB05, kiểm tra hai phiên mua sản phẩm cuối cùng. Chỉ một giao dịch được trừ tồn thành công, giao dịch còn lại phải hoàn tác các thay đổi liên quan. Kiểm tra theo [C6.2](#ton-kho) vì chỉ mục HoaDon không bảo đảm điều kiện này.

<a id="pa03"></a>

##### PA03 · Dò lượt mở toàn chuỗi

**Cấu hình B.** TV1 đo [PA03/B2](../../optimized/PA03/B2.sql) trên Q06 và Q07. Giữ minh chứng B1 đã có. Đối chiếu Q11 ở C.

[Căn cứ Q06](#q06-a), [Q07](#q07-a) · KB03. Cả hai ca Q06 đọc 29.698 trang CheckIn trong lượt đối chiếu. Q07 đã tìm nhanh theo MaCheckIn khi đóng lượt.

- **Thiết kế.** B1 lập chỉ mục trên `CheckIn(ThoiGianRa, MaHV) INCLUDE (ThoiGianVao, MaCN)` cho toàn bộ lịch sử. B2 dùng chỉ mục duy nhất trên `CheckIn(MaHV) INCLUDE (ThoiGianRa, ThoiGianVao, MaCN) WHERE ThoiGianRa IS NULL`. Khóa chỉ gồm MaHV để ngăn một hội viên mở hai lượt ở hai chi nhánh theo DX05. B2 kiểm tra lượt mở trùng trước khi tạo chỉ mục.
- **Đối chứng.** Thử trên cùng tập dữ liệu có nhiều lượt mở ở cả A và B vì dữ liệu gốc đều đã đóng. Đo lại Q06 có và không có kết quả, Q07 khi thêm rồi đóng lượt. Chỉ mục lọc phải thêm và loại một mục qua mỗi vòng vào, ra. Thử hai cổng cùng nhận một hội viên và hai yêu cầu cùng đóng một lượt. Mỗi tình huống chỉ được ghi thành công một lần.
- **Tiêu chí.** Ưu tiên phương án giảm số đọc và CPU ở cả hai ca, giữ đúng ràng buộc và có chi phí ghi chấp nhận được. Đánh giá ngưỡng 50 ms trên toàn bộ bước tra quyền bắt buộc dưới tải, tách riêng thời gian ghi.

<a id="pa04"></a>

##### PA04 · Dò lịch giao nhau của PT và hội viên

[Căn cứ Q08](#q08-a) · KB04. Hai nhánh cùng quét LichHen, tổng 7.992 lượt đọc mỗi lần đối chiếu. Chỉ nhánh PT có thể lọc trực tiếp theo MaNV.

- **Thiết kế.** Nhánh PT thử `LichHen(MaNV, Ngay, GioBatDau) INCLUDE (GioKetThuc, TrangThai)`. Sau hai điều kiện bằng, giới hạn giờ bắt đầu trước cuối khung yêu cầu rồi kiểm tra giờ kết thúc và trạng thái. Nhánh hội viên dùng cùng cấu hình với `LichHen(Ngay, GioBatDau) INCLUDE (GioKetThuc, TrangThai, MaNV, MaHoaDon, STT, ThuTuGoi)` để thu hẹp lịch trong ngày trước khi nối về HoaDon. LichHen không có MaHV.
- **Đối chứng.** Đọc số dòng qua từng nhánh và số lượt dò HoaDon ở hai ca Q08. Thử lịch đã hủy, hai buổi tiếp giáp, đổi giờ bỏ qua chính lịch đang sửa và hội viên đặt với PT khác. Đo thêm chi phí tạo, dời và hủy lịch vì cả hai chỉ mục đều chịu cập nhật. Chỉ giữ chỉ mục thứ hai nếu giảm thêm chi phí sau khi đã thử PA05. Kiểm tra hai phiên theo [C6.1](#khoa-lich) trước khi kết luận về đặt trùng.

<a id="pa05"></a>

##### PA05 · Đếm buổi đã hoàn thành của từng đơn vị gói

[Căn cứ Q09](#q09-a) · KB04. LichHen chiếm 3.808 trong 3.816 lượt đọc đối chiếu. Cần phân biệt hai đơn vị gói trên cùng dòng hóa đơn.

- **Thiết kế.** [PA05/B](../../optimized/PA05/B.sql) lập chỉ mục trên `LichHen(MaHoaDon, STT, ThuTuGoi)` với bộ lọc `TrangThai = N'Đã hoàn thành'`. Chỉ mục này phục vụ phép đếm Q09. Q08 còn cần những lịch chưa hoàn thành để phát hiện trùng giờ.
- **Đối chứng.** Giữ LEFT JOIN và điều kiện trạng thái trong phép nối để trả cả gói chưa dùng. Kiểm tra số buổi còn lại 6 và 8, bổ sung gói chưa dùng, hết lượt và hai đơn vị cùng dòng. Đo chuyển trạng thái sang hoàn thành và sửa lại trạng thái. Nếu số đọc tương đương, xét dung lượng cùng lợi ích thực đo ở Q08 trước khi chọn.

<a id="pa06"></a>

##### PA06 · Báo cáo doanh thu theo kỳ

[Căn cứ Q10](#q10-a), [Q12](#q12-a) · KB07, KB08. Mỗi lượt đối chiếu đều đọc 11.964 trang HoaDon và 10.907 trang ChiTietHoaDon. PA02 đặt MaHV trước, trong khi cả hai báo cáo đều không biết trước hội viên.

- **Theo kỳ thu.** Thử `HoaDon(TrangThai, ThoiDiemThanhToan) INCLUDE (MaNV, NgayLap, GiamGiaTheoHang)`. Q10 dùng cột bổ sung để tìm nơi lập và trừ giảm hạng. Q12 chỉ xét doanh thu dòng. So sánh kỳ một tháng và sáu tháng vì khi lấy phần lớn dữ liệu, quét có thể ít tốn CPU hơn nhiều lần dò.
- **Theo gói.** Trong cùng cấu hình PA06, dùng `ChiTietHoaDon(MaHang) INCLUDE (SoLuong, DonGiaBan, TienKhuyenMai)` cho Q12. Giữ nếu giảm chi phí đọc hoặc CPU sau khi tính cả ghi dòng ở Q03. Kiểm tra Q10 với hóa đơn nhiều dòng, lập và thu khác tháng. Q12 phải giữ đầy đủ gói đồng hạng. Đo thêm Q04 vì thanh toán làm thay đổi khóa chỉ mục theo kỳ thu.

<a id="pa07"></a>

##### PA07 · Giảm số dòng trung gian khi tính lấp đầy

[Căn cứ Q11](#q11-a) · KB07. CN01 mất trung bình 4.331,460 ms. Worktable chiếm khoảng 89% lượt đọc đối chiếu ở CN01 và 74% ở CN12. Cần tách chi phí lấy lượt tập khỏi chi phí tạo các khoảng giao.

Bản B dùng [Q11 viết lại](../../optimized/PA07/Q11.sql) với `GENERATE_SERIES` và giữ nguyên cấu trúc lưu trữ của A.

**Cách viết lại.** Lấy lượt giao với kỳ, cắt theo từng ngày thực sự có mặt và giờ mở cửa. Chỉ sinh các khung giao với phần còn lại của lượt. Đếm lượt đến theo giờ vào gốc. Với lượt thiếu giờ ra, giữ cờ ở khung vào theo Q11 và không tự gán thời lượng. Gộp phần thời gian chồng nhau theo hội viên, ngày và khung trước khi cộng phút. Nối kết quả về danh sách khung hoạt động để giữ cả giờ trống.

**Điều kiện giữ.** Khớp đủ 18 dòng tại mỗi chi nhánh, kể cả khung 16 giờ tại CN01 có 0 lượt đến nhưng 22.547 phút hiện diện. Thử thêm lượt qua ngày, qua tháng, đúng biên và chồng nhau. Chỉ xem xét thêm chỉ mục theo chi nhánh và giờ vào nếu bản viết lại còn tốn nhiều lượt đọc CheckIn. Đo riêng [bảng tổng hợp giờ](#tong-hop-v3) để xác định lợi ích và chi phí tính lại khung bị sửa.

<a id="pa08"></a>

##### PA08 · Tổng hợp hoa hồng theo ngày dạy

[Căn cứ Q13](#q13-a) · KB06. LichHen cần 3.808 lượt đọc mỗi ca, CongTac chỉ cần 5. Ưu tiên thử trên lịch dạy trước khi thêm chỉ mục cho bảng kỳ công tác.

- **Đối chứng.** Giữ phép nối qua KyDayTheoNgay và CongTac. Kiểm tra 64 buổi ở CN01 và 77 buổi ở CN02 của N000001, đối chiếu từng MaLichHen khi PT quay về nơi cũ và khi chưa chốt tiền. Đo chi phí cập nhật TienHoaHong. Với dự toán 0,4 lần báo cáo/ngày, ưu tiên dùng lại chỉ mục nếu mức cải thiện riêng nhỏ.
- **Thiết kế.** [PA08/B](../../optimized/PA08/B.sql) dùng `LichHen(TrangThai, Ngay) INCLUDE (MaNV, TienHoaHong)` để tìm lịch đã hoàn thành trong tháng. Ở C, kiểm tra Q13 khi cùng có các chỉ mục lịch của PA04 và PA05.

#### C5.2. Thử nghiệm cấu trúc bổ sung

<a id="pa09"></a>

##### PA09 · Lưu tổng chi tiêu 12 tháng theo hội viên

[Căn cứ Q04](#q04-a), [Q14](#q14-a) · KB02. Trong [B của PA09](../../optimized/PA09/B.sql), đo tổng chi tiêu tại mốc 01/01/2026. Thử ở C và chỉ giữ cho ứng dụng nếu lợi ích bù được chi phí duy trì. Phần xử lý trượt kỳ dưới đây là yêu cầu mở rộng. Ba ca Q14 hiện tại đều giữ nguyên hạng nên phải bổ sung ca đổi hạng trước khi ra quyết định.

**Cấu trúc và duy trì.** PA09 lưu giá trị dẫn xuất TongChiTieu12Thang vào cột TongChiTieu cùng mốc TinhDen theo MaHV. Bản đo dùng mốc cố định. Quy trình dưới đây áp dụng khi mở rộng sang kỳ trượt. Giữ hóa đơn làm nguồn đối soát. Tại mốc t, tính thực thu từng đơn đúng một lần trong khoảng từ `DATEADD(month, -12, t)` đến trước t. Khi tiến mốc, cộng khoản mới vào kỳ và trừ khoản đã ra khỏi kỳ theo thời điểm thu. Dùng PA02 để tìm các khoản thay đổi. Nếu mốc cũ quá xa hoặc hóa đơn quá khứ bị sửa, tính lại toàn kỳ cho hội viên bị ảnh hưởng.

**Chi phí và tiêu chí.** Đồng bộ việc cập nhật tổng với giao dịch thu theo từng hội viên. Xử lý khoản hết kỳ cả ngày không mua hàng, kiểm tra độ mới trước khi dùng tổng xét hạng. Đối chiếu với phép tính lại của A tại cùng mốc cho hai quầy cùng thu, giao dịch hoàn tác, đúng biên 12 tháng và cuối tháng. Tách điểm trong kỳ khỏi điểm tích lũy suốt đời. Loại phương án nếu lệch tiền hoặc hạng, hay nếu thời gian tiết kiệm không bù chi phí đồng bộ, đối soát và xử lý hết kỳ.

<a id="pa10"></a>

##### PA10 · Chỉ mục phân vùng tháng cho báo cáo

[Căn cứ Q10](#q10-a), [Q11](#q11-a), [Q12](#q12-a) · KB07, KB08. Trong [B của PA10](../../optimized/PA10/B.sql), phân vùng hai chỉ mục không phân cụm trên HoaDon và CheckIn. Hai bảng gốc giữ nguyên. Các phân tích về chuyển dòng và khóa khi phân vùng cả bảng bên dưới là phương án mở rộng. Dùng bản sao có cùng dữ liệu và cùng chỉ mục đối chứng. Đo riêng từng bảng với ranh giới đầu tháng, mỗi tháng gồm cận dưới và loại cận trên.

- **HoaDon theo ThoiDiemThanhToan.** Đo số phân vùng Q10 và Q12 thực sự đọc. Tách trường hợp chưa thanh toán có thời điểm NULL và đo chi phí chuyển dòng khi thu ở Q04. ChiTietHoaDon nối theo MaHoaDon nên cần đo riêng số đọc bảng này.
- **CheckIn theo ThoiGianVao.** Q11 cần cả lượt bắt đầu trước tháng nhưng kết thúc trong tháng. Điều kiện giờ vào trước cuối kỳ có thể vẫn đọc nhiều tháng cũ. Không thêm cận dưới giờ vào chỉ để giảm số phân vùng. Kiểm tra Q06 và Q07 vì thao tác tại cổng không biết trước tháng vào.
- **Khóa và bảo trì.** Giữ MaHoaDon, MaCheckIn duy nhất toàn cục và các khóa ngoại hiện có. Kiểm tra khả năng dùng chỉ mục duy nhất không phân vùng cho các mã và cho tập lượt mở PA03. Không ghép thêm tháng vào khóa duy nhất rồi coi đó là cùng ràng buộc. Đo dung lượng, chi phí bảo trì và hạn chế khi chuyển phân vùng. Loại nếu không bảo toàn được khóa hoặc chi phí đọc không giảm đủ để bù chi phí ghi và quản trị.

#### C5.3. Cách nghiệm thu từng phương án

1. **Cố định đối chứng.** Theo [kế hoạch đo](03-ke-hoach.md), dùng cùng dữ liệu, cấu hình, tham số, số lượt làm nóng và số mẫu cho A và B. Ca mới phải chạy trên cả hai bản. Đo lại A nếu môi trường thay đổi. Nếu cần phân biệt lợi ích từng thành phần ở PA09 hoặc PA10, bổ sung phép đối chứng tương ứng.
2. **Kiểm tra dữ liệu trước.** So đầy đủ khóa, số lần xuất hiện, giá trị và trạng thái sau ghi. Tách phép đo một phiên khỏi kiểm thử tranh chấp. Bất kỳ sai lệch nghiệp vụ nào cũng loại phiên bản đang thử.
3. **Đo lợi ích và chi phí.** Ghi trung vị, khoảng min–max, CPU, lượt đọc logic, dung lượng tăng thêm và chi phí ghi liên quan. Chỉ báo P95 khi có đủ mẫu theo quy ước đo. Đối chiếu số dòng thực tế, ước lượng và số lần chạy toán tử. Phần trăm tác động SSMS là dự báo. Tính mức giảm bằng `(A − B) / A × 100%` khi A dương, dùng chênh lệch tuyệt đối khi A bằng 0.
4. **Chốt sau khi đo C.** Lặp lại các ca dao động mạnh. Nếu chênh lệch nằm trong dao động giữa các lần chạy, ghi chưa đủ bằng chứng. Đo lại Q01–Q14 trên tổ hợp cuối, chú ý Q03, Q04, Q07 và các thao tác ghi lịch. Cân nhắc tần suất thực hiện, tránh tính trùng Q02 trong Q05 và Q14 trong Q04. Lưu SQL, kết quả, kế hoạch và quyết định giữ hoặc loại theo mã PA trong [nhật ký thực nghiệm](FitLifeHub.xlsx) và thư mục `results/optimized/`.

<a id="kiem-soat-dong-thoi"></a>

### C6. Kiểm soát giao dịch cho KB04 và KB05

Đây là điều kiện đúng dữ liệu cho mọi cấu hình chỉ mục. [Q08](#q08-a) đo phép dò lịch và [Q04](#q04-a) đo thanh toán trong một phiên. Cả hai cần thử thêm bằng hai phiên độc lập trên dữ liệu thử, cho phép giao dịch thành công được COMMIT rồi đọc lại từ phiên thứ ba.

<a id="khoa-lich"></a>

#### C6.1. KB04 · Hai người đặt cùng PT

**Phạm vi khóa.** Trong một giao dịch SQL Server, dùng `sp_getapplock` với chế độ Exclusive, chủ sở hữu Transaction cho từng cặp (PT, ngày) và (hội viên, ngày). Chuẩn hóa mã theo định danh lưu trong CSDL, tách tiền tố PT và HV, bỏ trùng rồi lấy khóa theo cùng thứ tự ở mọi phiên. Khóa theo ngày thay vì theo giờ bắt đầu để hai khoảng lệch giờ vẫn tranh cùng tài nguyên. Phạm vi này áp dụng cho lịch trong ngày theo C3. Đổi lịch cần cả tập khóa cũ và mới.

1. Khi sửa, đọc trước định danh lịch và các bên liên quan để lập tập khóa. Sau khi nhận đủ khóa, đọc lại bằng READ COMMITTED trong câu lệnh mới. Nếu lịch đã đổi bên hoặc ngày, hoàn tác và lập lại tập khóa. Nếu không lấy được khóa, hoàn tác và trả trạng thái chờ quá hạn hoặc lỗi riêng.
2. Kiểm tra kỳ công tác, gói còn hiệu lực và số buổi theo đúng đơn vị gói. Chạy cả hai nhánh Q08 trên lịch chưa hủy với điều kiện `GioBatDau < @Den AND @Tu < GioKetThuc`. Khi sửa chỉ loại chính MaLichHen đang sửa. Q09 đếm buổi đã hoàn thành, chưa thể suy ra số buổi đang được giữ chỗ.
3. Nếu không xung đột, ghi kỳ dạy và lịch trong cùng giao dịch rồi COMMIT. Nếu trùng, hoàn tác và báo bên bị trùng. Tạo, đổi, hủy, khôi phục lịch và chuyển PT đều phải đi qua cùng cơ chế. Hạn chế quyền ghi trực tiếp để tránh bỏ qua khóa.

**Thử hai phiên.** A giữ khóa sau khi kiểm tra khung trống. B yêu cầu cùng PT, khác hội viên với khoảng giao một phần. Sau khi A xác nhận, B phải đọc lại và từ chối. Nếu A hoàn tác, B được đặt khi còn hợp lệ. Đổi vai và thử cùng hội viên với hai PT, hai buổi tiếp giáp, đổi giờ và khôi phục lịch. Kiểm tra không còn cặp lịch giao nhau của cùng PT hoặc hội viên. Ghi thời gian đợi khóa riêng vì các buổi không giao nhau trong cùng ngày cũng có thể phải chờ.

<a id="ton-kho"></a>

#### C6.2. KB05 · Hai quầy bán đơn vị cuối

**Cơ sở có sẵn.** [Q04](../../baseline/Q04-Thanh-toan.sql) đã gom số lượng theo MaHang, cập nhật TonKho tại MaCN với điều kiện `SoLuongTon >= b.SL` và kiểm tra ngay `@@ROWCOUNT` bằng số mã sản phẩm phân biệt. Giữ phép kiểm tra và trừ trong cùng lệnh. Số tồn hiển thị trước đó chỉ để tham khảo.

**Ranh giới giao dịch.** Khóa hóa đơn và ngăn sửa dòng trong lúc thu, kiểm tra số lượng dương, xác định nơi phát hành qua NoiLapTheoNgay. Chỉ cho phép chuyển từ trạng thái chưa thanh toán một lần. Trừ tồn, cấp gói, cập nhật hạng và xác nhận thanh toán trong cùng giao dịch. Nếu thiếu bất kỳ mặt hàng nào hoặc lỗi sau khi trừ, hoàn tác toàn bộ. Các quầy xử lý nhiều mã theo cùng thứ tự khi lấy khóa từng mặt hàng. Khi gặp deadlock, hoàn tác và kiểm tra lại trạng thái hóa đơn trước khi thử lại.

| Dữ liệu thử | Trình tự | Trạng thái sau cùng cần đối chiếu |
|---|---|---|
| Hai đơn khác nhau, cùng nơi bán, mỗi đơn mua một sản phẩm còn đúng 1 | A trừ tồn rồi tạm dừng. B bắt đầu thu. A xác nhận | Tồn bằng 0, đúng một đơn đã thu. Đơn thua vẫn chưa thanh toán, không cấp gói hay cộng điểm. Chi nhánh khác giữ nguyên tồn |
| Cùng dữ liệu, A gặp lỗi sau khi trừ | A hoàn tác, B tiếp tục | B có thể mua đơn vị cuối. Tổng doanh thu chỉ tăng một lần |
| Đơn hỗn hợp có một mã thiếu | Thử thu và đối chiếu từng dòng | Các mã khác giữ nguyên tồn, không phát sinh đơn vị gói, hạng giữ nguyên |
| Hai phiên thu cùng một đơn | Cả hai cùng yêu cầu xác nhận | Chỉ một lần chuyển trạng thái, một lần trừ tồn và cấp gói |

<a id="tong-hop-v3"></a>

### C7. Bảng tổng hợp cho KB07 và KB08

Đề xuất cho V3 gồm [phân vùng theo tháng](#pa10) và ba bảng tổng hợp dưới đây. Đo riêng từng bảng so với tính trực tiếp, sau đó mới kết hợp phân vùng. Giữ nguyên mã PA01–PA10. Đây là phương án bổ sung cho [PA06](#pa06) và [PA07](#pa07).

| Bảng dự kiến và khóa chính | Dữ liệu lưu | Cách dựng và đối chiếu |
|---|---|---|
| DoanhThuChiNhanhNgay (MaCN, NgayThu) | Số hóa đơn và tổng thực thu | Q10 lấy nơi phát hành theo người và ngày lập. Gom từng hóa đơn đã thu, trừ giảm hạng một lần rồi cộng theo ngày thanh toán |
| LapDayTheoGio (MaCN, Ngay, GioBatDau) | Lượt đến, lượt thiếu giờ ra, thời gian hiện diện và sức chứa nhân thời gian mở, cùng đơn vị mili giây | Q11 gộp phần giao chồng nhau theo hội viên trước khi cộng. Giữ khung trống. Tỷ lệ tháng bằng 100 nhân tổng thời gian hiện diện chia tổng sức chứa nhân thời gian mở. Không lấy trung bình các tỷ lệ ngày. Nếu mẫu số bằng 0 hoặc thiếu sức chứa, trả chưa xác định |
| DoanhThuGoiNgay (NgayThu, MaHang) | Số đơn vị gói và tổng tiền dòng sau khuyến mãi | Q12 chỉ lấy dòng gói đã thanh toán trên toàn chuỗi. Cộng theo gói trong sáu tháng rồi lấy mọi gói đồng hạng cao nhất. Không trừ thêm giảm hạng cấp hóa đơn |

**Làm mới.** Khi ghi dữ liệu nguồn, ghi kèm yêu cầu tính lại ngày và chi nhánh hoặc gói bị ảnh hưởng trong cùng giao dịch. Khi sửa ngày, nơi bán hay gói, đánh dấu cả khóa cũ và mới. Khi đóng hoặc sửa lượt, tính lại mọi ngày giao với khoảng cũ hoặc mới, kể cả qua tháng. Chạy tác vụ theo lô, gom các yêu cầu trùng khóa, tính lại từ dữ liệu đã xác nhận rồi thay thế cả nhóm trong một giao dịch. Xóa cả dòng tổng cũ nếu nguồn không còn giao dịch. Chỉ xác nhận các yêu cầu đã nhận ở đầu lô theo mã yêu cầu để giữ lại thay đổi đến sau. Mỗi khóa chỉ do một tác vụ xử lý tại một thời điểm.

**Độ mới và kiểm chứng.** Ghi thời điểm làm mới. Khi còn yêu cầu chưa xử lý, dùng truy vấn gốc cho phần kỳ bị ảnh hưởng, tránh cộng lại phần đã đọc trực tiếp. Với biên kỳ lẻ ngày, tính trực tiếp phần ngày thiếu. Đối chiếu cùng mốc dữ liệu với Q10–Q12 sau thêm, sửa, hoàn tác và chạy lại cùng lô hai lần. Kiểm tra lượt thiếu giờ ra, giờ trống, gói đồng hạng và hóa đơn nhiều dòng. Đo độ trễ làm mới, CPU, số đọc báo cáo, dung lượng và chi phí ghi thêm ở Q04, Q07. Chỉ giữ từng bảng nếu kết quả khớp và lợi ích ở tần suất K09 bù được chi phí duy trì.

<a id="quyet-dinh-vat-ly"></a>

### C8. Kết quả A/B và cấu hình thử tích hợp

[Minh chứng A](../../results/baseline/) gồm 30 ca của 14 truy vấn. Mười cấu hình B chính có **19 báo cáo và 40 ca** vì một số truy vấn được dùng để kiểm tra nhiều PA. Bộ đếm của cả 40 ca báo `OK`. Trạng thái này xác nhận việc thu số đo, chưa xác nhận tính đúng nghiệp vụ hay khả năng xử lý đồng thời. PA03/B1 là đối chứng bổ sung.

Bảng dùng số trung bình mỗi ca trong `AvgLogicalReads` và `AvgElapsed_ms` của tệp `.rpt`. Các số liệu so sánh A với B, riêng PA03 so sánh hai biến thể B. [Bảng A/B/C](04-ket-qua-ABC.md) ghi kết quả tích hợp của 30 ca và các điểm cần đối chứng thêm.

| PA và minh chứng | Kết quả quan sát | Đề xuất cho C |
|---|---|---|
| [PA01/B](../../results/optimized/PA01/B/) · KB01 | Q01 tìm theo SĐT hoặc CCCD giảm từ 1.385 xuống 17 lượt đọc. Khi không khớp, số đọc giảm từ 1.377 xuống 6. | Giữ cả hai chỉ mục. Đo thêm chi phí sửa hồ sơ. |
| [PA02/B3](../../results/optimized/PA02/B3/) · KB02, KB03, KB05 | Q02 còn 3–31 lượt đọc. Q05 từ chối giảm từ 11.415 xuống 16. Q04 thanh toán đơn hỗn hợp giảm từ 11.534 xuống 143. Q03 tăng 6 lượt đọc ở mỗi ca. | Giữ B3. Kiểm tra Q08, Q10, Q12 và đo lại đối chứng Q14. Chưa đủ căn cứ xếp hạng B1–B4. |
| [PA03/B2](../../results/optimized/PA03/B2/) · KB03 | So với [B1](../../results/optimized/PA03/B1/), Q06 giảm từ 3 xuống 2 và từ 9 xuống 8 lượt đọc. Q07 ghi ra giảm từ 15 xuống 9, ghi vào xấp xỉ 15 ở cả hai bản. | Giữ B2 để giới hạn một lượt mở mỗi hội viên. Đối chứng lại Q06, Q07 và thử hai cổng ghi cùng lúc. |
| [PA04/B](../../results/optimized/PA04/B/) · KB04 | Q08 giao nhau giảm từ 31,895 xuống 1,402 ms. Ca tiếp giáp giảm từ 11,899 xuống 0,476 ms. | Giữ cặp chỉ mục. Kiểm tra tranh chấp khi đặt lịch theo [C6.1](#khoa-lich). |
| [PA05/B](../../results/optimized/PA05/B/) · KB04 | Cả hai ca Q09 giảm từ 3.822 xuống 17 lượt đọc. | Giữ chỉ mục lọc. Đo chi phí chuyển lịch sang trạng thái hoàn thành. |
| [PA06/B](../../results/optimized/PA06/B/) · KB07, KB08 | Q10 giảm từ 23.256 xuống 11.319 lượt đọc. Q12 giảm từ 22.927 xuống 4.928 lượt đọc và giảm CPU, nhưng thời gian tăng từ 181,616 lên 392,234 ms. | Cài cùng PA10. Kiểm tra thời gian, CPU và chỉ mục thực dùng ở Q10, Q12 cùng chi phí ghi Q03, Q04. |
| [PA07/B](../../results/optimized/PA07/B/) · KB07 | Q11 tại CN01 giảm từ 4.331,460 xuống 397,993 ms. Tại CN12, trung vị B là 203,005 ms nhưng có lượt tới 9.408,193 ms. | Dùng Q11 viết lại. So đủ 18 khung giờ mỗi chi nhánh và kiểm tra lại độ dao động tại CN12. |
| [PA08/B](../../results/optimized/PA08/B/) · KB06 | Q13 tại CN01 giảm từ 33,123 xuống 12,773 ms nhưng lượt đọc tăng từ 4.137 lên 7.152. CN02 cũng nhanh hơn và đọc nhiều hơn. | Thử cùng PA04 và PA05. Đo chi phí cập nhật lịch và kiểm tra hoa hồng theo từng nơi dạy. |
| [PA09/B](../../results/optimized/PA09/B/) · KB02 | Q14 còn 7 lượt đọc mỗi ca với tổng lưu sẵn tại 01/01/2026. Chưa có số đo thời gian dựng và duy trì tổng khi kỳ thay đổi. | Dùng Q04 và Q14 riêng ở C. So với truy vấn gốc trên cùng cấu hình khi cần tách lợi ích tăng thêm so với PA02/B3. |
| [PA10/B](../../results/optimized/PA10/B/) · KB07, KB08 | Q12 giảm từ 181,616 xuống 143,893 ms. Q11 gốc tại CN01 giảm từ 4.331,460 xuống 1.903,739 ms. [Báo cáo phân vùng](../../results/optimized/PA10/B/partition.rpt) ghi 14 phân vùng trên mỗi chỉ mục. | Thử cả hai chỉ mục với Q11 của PA07. Kiểm tra Q03, Q04, Q07 và số phân vùng thực đọc. Chưa tách được lợi ích của phân vùng khỏi lợi ích thêm chỉ mục. |

**Lần thử C đầu tiên gồm cả 10 PA.** Dùng PA02/B3, PA03/B2 và bản B chính của các PA còn lại. [Bộ script C](../../optimized/C/README.md) cài 12 chỉ mục và bảng tổng PA09. Khi đo, dùng Q04 và Q14 của PA09, Q11 của PA07 cùng 11 truy vấn gốc. Chưa loại PA nào. Nếu có suy giảm, giữ nguyên các điều kiện khác và thử tháo riêng thành phần nghi ngờ trên các ca liên quan. Không cộng mức giảm từ các phép đo B. Kiểm tra [tồn kho KB05](#ton-kho) và [lịch KB04](#khoa-lich) bằng hai phiên riêng.

**Giới hạn đối chứng.** Kế hoạch A của Q01–Q05 ghi SQL Server 16.0, Q06–Q14 ghi 17.0. Các cặp khác phiên bản gồm PA02/Q14, PA03/Q06–Q07 và PA09/Q04. Không dùng chênh lệch thời gian của các cặp này để quy lợi ích cho PA. Các tệp `index.rpt` của PA04–PA06 và PA08–PA10 ghi 16.0 trong khi kế hoạch B tương ứng ghi 17.0. Chúng mô tả cấu trúc trên máy kiểm tra, chưa xác nhận cấu hình ở lần đo B. C đã đo trên 16.0.1000.6. Kết quả so sánh với A ở Q06–Q14 chỉ mang tính mô tả. Để tách tác động của một PA, dùng cùng máy, dữ liệu và cấu hình theo [kế hoạch thực nghiệm](03-ke-hoach.md#abc).

<a id="quyet-dinh-sau-c"></a>

### C9. Quyết định sau khi đo C và tác động lên mô hình

[Dựng và kiểm tra hai database demo](../../optimized/demo/README.md) · [Cài final độc lập trên nguồn](../../optimized/final/README.md)

Giữ cấu hình C đã đo làm mốc đối chiếu. Sau [đối chứng Q04 và Q14](04-ket-qua-ABC.md#doi-chung-pa09), demo chọn **18 bảng và 9 PA (PA01–PA08, PA10)**. Dùng Q04 và Q14 gốc với PA02/B3, giữ cách viết Q11 của PA07. Cài đặt C vẫn phục vụ tái lập phép đo 10 PA và có thêm bảng PA09.

| PA | Quyết định | Căn cứ và giới hạn |
|---|---|---|
| PA01 | Giữ hai chỉ mục tra cứu | Q01 tìm theo SĐT và CCCD. Hai chỉ mục không bảo đảm duy nhất khi đăng ký đồng thời. |
| PA02 | Giữ B3 | Q02 và Q05 hưởng lợi. Theo dõi số đọc tăng ở Q03 khi ghi hóa đơn trong C. |
| PA03 | Giữ B2 | Q06 tra lượt mở. Q07 chịu thêm chi phí ghi trong C, cần kiểm tra hai cổng cùng lúc. |
| PA04 | Giữ cặp chỉ mục lịch | Q08 tìm lịch giao nhau. Dùng thêm [giao dịch đặt lịch](#khoa-lich) để tránh hai phiên cùng đặt thành công. |
| PA05 | Giữ chỉ mục lọc | Q09 tra số buổi. Kiểm tra lại khi hai phiên cùng dùng buổi cuối. |
| PA06 | Giữ IX_PA06_Goi, tạm giữ IX_PA06_KyThu | Khi bật lại chỉ mục gói, Q12 giảm từ 22.187 xuống 4.931 lượt đọc. Q10 và Q12 trong C chọn IX_PA10_HoaDon. Cần thử riêng trước khi bỏ chỉ mục kỳ thu. |
| PA07 | Giữ cách viết Q11 | Khớp 18 khung giờ mỗi chi nhánh. Đây là thay đổi câu SQL. |
| PA08 | Giữ cho Q13 | Thời gian và CPU giảm trong số liệu quan sát, số đọc tăng. Đối soát chi nhánh theo ngày dạy khi chuyển PT. |
| PA09 | Loại khỏi demo, giữ minh chứng B và C | Tổng lưu sẵn giảm CPU và lượt đọc ở 5 ca nhưng không giảm độ trễ nhất quán. Tính từ nguồn tránh phải đồng bộ tổng khi ghi và trượt kỳ. |
| PA10 | Giữ hai chỉ mục phân vùng trong C | Q10 và Q12 dùng chỉ mục hóa đơn. Chưa tách được lợi ích của phân vùng. Hai bảng gốc và khóa chính giữ nguyên. |

**Đánh giá lại mô hình.** [Trước khi cài](../../results/optimized/C/before.rpt) có đủ 18 quan hệ cơ sở. [Script C](../../optimized/C/install.sql) giữ nguyên thuộc tính, khóa chính và khóa ngoại của các quan hệ này. EERD đã có thuộc tính dẫn xuất chi tiêu và quy tắc DX05. Kết quả [chuẩn hóa](#chuan-hoa) của 18 quan hệ vẫn áp dụng. C bổ sung 12 chỉ mục và một bảng dẫn xuất, nâng tổng số bảng của mô hình triển khai lên 19. Các bảng đề xuất ở C7 chưa được cài.

- **PA03 và KB03.** Chỉ mục duy nhất trên `CheckIn(MaHV)` chỉ áp dụng khi `ThoiGianRa IS NULL`. Đây là cách thực thi DX05 trên toàn chuỗi. MaHV không trở thành khóa của lịch sử CheckIn. Thử Q06–Q07 từ hai cổng với cùng hội viên, chỉ một lượt mở được ghi nhận. Sau khi ghi ra, hội viên phải vào lại được.
- **PA09 và KB01, KB02, KB05.** `PA09_ChiTieu(MaHV, TinhDen, TongChiTieu)` lưu một mốc gần nhất cho mỗi hội viên có trong bảng. Khóa MaHV xác định TinhDen và TongChiTieu. Bảng chưa có khóa ngoại tới HoiVien. Dữ liệu lặp lại tổng có thể tính từ HoaDon và ChiTietHoaDon, nên khóa chính không bảo đảm tổng đúng. [Đối soát C](../../results/optimized/C/verify.rpt) khớp 100.000 hội viên tại mốc 01/01/2026.
- **Nếu thử lại PA09 trong tương lai.** Khởi tạo tổng khi tạo hội viên hoặc tính từ nguồn nếu thiếu. Khi thanh toán, cập nhật hóa đơn, tổng và hạng trong cùng giao dịch, tuần tự hóa theo hội viên. Nếu khác mốc hoặc có sửa đổi chưa phản ánh, tính lại từ nguồn theo khoảng 12 tháng ở C5. Thử Q04 và Q14 với hai hóa đơn cùng hội viên, thanh toán lặp, rollback và khoản thu vừa ra khỏi kỳ. So tiền và hạng với truy vấn gốc sau từng ca. Chưa có minh chứng cho các ca này.

Nếu bổ sung cơ chế duy trì tổng, đo lại Q04, Q14 và các thao tác ghi liên quan. Nếu thay chỉ mục kỳ thu, kiểm tra Q03, Q04, Q10 và Q12. Giữ riêng kết quả cấu hình mới để so với C đã đo.

<a id="giao-dich-demo"></a>

### C10. Thiết kế giao dịch đồng thời cho tám kịch bản

Áp dụng cho [FitLifeHub_Final](../../optimized/demo/README.md). Khi chạy cùng nghiệp vụ trên FitLifeHub_A, giữ nguyên quy trình giao dịch và ghi nhận riêng trường hợp thiếu ràng buộc duy nhất PA03 ở KB03. Đây là thiết kế và tiêu chí kiểm thử. Các lần đo A/B/C một phiên chưa kiểm chứng các tình huống bên dưới.

**Quy ước chung.** Mỗi thao tác xác nhận dùng một giao dịch ngắn ở READ COMMITTED. Nhận dữ liệu nhập trước khi mở giao dịch, lấy khóa rồi đọc lại điều kiện ghi. Dùng `SET XACT_ABORT ON`, `TRY/CATCH`, hoàn tác khi `XACT_STATE() <> 0` trong nhánh lỗi và chỉ báo thành công sau COMMIT. Mã trả về âm của `sp_getapplock` phải dẫn tới hoàn tác. Phân biệt lỗi chờ quá hạn, deadlock và từ chối nghiệp vụ. Sau mất kết nối, tra lại trạng thái theo mã giao dịch trước khi gửi lại.

| Kịch bản | Ranh giới giao dịch và cách phối hợp | Hai phiên A, B và điều kiện đạt |
|---|---|---|
| [KB01](#kb01) · Hồ sơ | Khi đăng ký, khóa ứng dụng theo từng SĐT, CCCD đã chuẩn hóa và có giá trị. Khi sửa, khóa cả giá trị cũ và mới theo cùng thứ tự. Tra lại Nguoi và hai vai trò trước khi ghi. PA01 hỗ trợ tìm kiếm, không áp đặt duy nhất. | A và B đăng ký cùng khách. B đọc lại sau A, dùng lại định danh đã xác nhận hoặc yêu cầu phân biệt. Không tự ghép hai người chỉ vì trùng số điện thoại. |
| [KB02](#kb02) · Thu tiền | Mỗi lần sửa nháp khóa hóa đơn và kiểm tra còn nháp. Khi thu, khóa dòng HoiVien trước rồi HoaDon bằng `UPDLOCK, HOLDLOCK`. Kiểm tra lại chủ đơn, nơi bán và trạng thái. Áp dụng [C6.2](#ton-kho), tính hạng từ nguồn trong giao dịch. Q14 độc lập khi ghi hạng cũng khóa cùng hội viên. | Hai đơn khác nhau của cùng hội viên, cùng kỳ. B phải thấy khoản A đã xác nhận. So hạng cuối với Q14 tính lại sau cả hai khoản. Thử thu lặp cùng đơn và sửa nháp khi đang thu, không cấp gói hai lần. |
| [KB03](#kb03) · Cổng | Xác thực Q05, dò Q06 và ghi vào Q07 trong một giao dịch. PA03/B2 bảo vệ cả khi hai lần dò đều trống. Chỉ báo đã có lượt mở khi xác định xung đột đúng chỉ mục này. Ghi ra bằng UPDATE có điều kiện của Q07, kiểm tra ngay số dòng. | Hai cổng dùng hai MaCheckIn khác nhau cho cùng MaHV. Chỉ một lượt mở. Hai phiên đóng cùng lượt, đúng một lần đổi giờ ra. Sau đó được vào lại nếu còn quyền. |
| [KB04](#kb04) · Lịch PT | Trước [khóa ngày ở C6.1](#khoa-lich), lấy khóa Shared theo mã PT để phối hợp KB06. Khóa Exclusive theo đơn vị gói (MaHoaDon, STT, ThuTuGoi) trước khi kiểm tra và hoàn thành. Đọc lại trạng thái lịch và Q09 ngay trong khóa. | A và B đặt cùng PT với giờ giao nhau, chỉ một lịch được giữ. Thử thêm hai lịch khác ngày tranh buổi cuối của cùng gói. Chỉ một buổi được chuyển sang hoàn thành. |
| [KB05](#kb05) · Tồn kho | Dùng cùng quy trình thu của KB02 và [phép trừ có điều kiện ở C6.2](#ton-kho). Hai đơn của hai hội viên khác nhau để kiểm tra đúng tranh chấp trên TonKho. | Tồn ban đầu 1. A trừ, B chờ. Nếu A xác nhận thì B thiếu hàng. Nếu A hoàn tác thì B có thể mua. Kiểm tra cả đơn, tồn, gói, hạng và chi nhánh khác. |
| [KB06](#kb06) · Điều chuyển | Lấy khóa Exclusive trên cùng tài nguyên PT của KB04. Đọc lại CongTac, KyDayTheoNgay và lịch liên quan trước khi đóng kỳ cũ và mở kỳ mới. Đề xuất từ chối chuyển nếu còn liên kết ngày dạy không hợp lệ sau chuyển, giữ nguyên lịch sử. | A chuyển PT, B đặt lịch tại nơi cũ từ ngày chuyển. Nếu A xác nhận trước, B phải kiểm tra lại và từ chối. Nếu B giữ lịch trước, A phải báo vướng lịch. Q13 vẫn tính buổi cũ đúng nơi. |
| [KB07](#kb07) · Báo cáo chi nhánh | Đọc Q10 và Q11 của PA07 trong cùng giao dịch nhất quán theo quy ước báo cáo bên dưới. | A đang thu hoặc ghi lượt, B xem báo cáo. B không thấy thay đổi chưa xác nhận. Mở báo cáo mới sau COMMIT và đối chiếu theo nơi bán, nơi tập. |
| [KB08](#kb08) · Doanh thu gói | Đọc tổng từng gói và xếp hạng Q12 trên cùng tập dữ liệu đã xác nhận, giữ các gói đồng hạng. | A thu đơn hỗn hợp, B xem báo cáo. Sau COMMIT, lần xem mới chỉ tăng phần dòng gói. Sau ROLLBACK, tổng không đổi. |

**Thứ tự khóa lịch.** Mọi thao tác KB04 lấy khóa PT cấp nhân viên trước, rồi khóa ngày, rồi khóa đơn vị gói. Với mỗi nhóm, lấy đủ tài nguyên cũ và mới theo thứ tự mã cố định, bỏ trùng. KB06 lấy khóa PT cấp nhân viên ngay ở chế độ Exclusive. Dùng cùng tên tài nguyên, database, principal và chủ sở hữu Transaction. Nếu dữ liệu đọc lại làm thay đổi tập khóa, hoàn tác rồi lập lại tập khóa.

**Đọc báo cáo.** Với KB07–KB08, ưu tiên SNAPSHOT trong một giao dịch đọc khi `snapshot_isolation_state_desc = 'ON'` trong sys.databases. Nếu chưa bật, dùng SERIALIZABLE cho đợt kiểm thử ngắn và ghi nhận thời gian chờ. Giữ nguyên cấu hình database. READ_COMMITTED_SNAPSHOT riêng lẻ chỉ bảo đảm ảnh chụp theo câu lệnh. Trả mức cô lập của phiên về READ COMMITTED sau khi kết thúc. Khi B chờ khóa, cho A kết thúc trước rồi mới đợi kết quả B.

<a id="ung-dung"></a>

## D. Ứng dụng mô phỏng

### D1. Ánh xạ nghiệp vụ, truy vấn và phương án

[10 nghiệp vụ K01–K10](01-phan-tich.md#kich-ban) là cơ sở tính [tần suất](#workload). Tám kịch bản KB dưới đây kết hợp các thao tác đó để trình diễn. K03 và K04 dùng chung cho KB02 và KB05, K09 gồm nhiều báo cáo. Không cộng lại toàn bộ tần suất K cho từng KB. Mỗi Q là phép đo trọng tâm, các bước tạo dữ liệu, ghi lịch và điều chuyển cần thực hiện riêng.

| Nghiệp vụ | Truy vấn trọng tâm | Phương án và ràng buộc | Kịch bản demo |
|---|---|---|---|
| K01 | Q01 | [PA01](#pa01) | [KB01 · Hồ sơ hội viên](#kb01) |
| K02, K03, K04 | Q03, Q04, Q14 | [PA02/B3](#pa02), tính chi tiêu từ hóa đơn · V4 | [KB02 · Mua gói và xét hạng](#kb02) |
| K05, K06 | Q02, Q05, Q06, Q07 | [PA02](#pa02), [PA03](#pa03) · V1 | [KB03 · Vào và ra phòng tập](#kb03) |
| K07, K08 | Q08, Q09 | [PA04](#pa04), [PA05](#pa05), [khóa lịch](#khoa-lich) · V2 | [KB04 · Đặt và sử dụng buổi PT](#kb04) |
| K02, K03, K04 | Q03, Q04 | [Trừ tồn có điều kiện](#ton-kho), [PA02/B3](#pa02) khi xét hạng | [KB05 · Bán sản phẩm cuối](#kb05) |
| K08, K10 | Q13 | [PA08](#pa08), lịch sử công tác · V5 | [KB06 · Điều chuyển và hoa hồng](#kb06) |
| K09 | Q10, Q11 | [PA06](#pa06), [PA07](#pa07), [PA10](#pa10), [tổng hợp](#tong-hop-v3) · V3 | [KB07 · Hoạt động chi nhánh](#kb07) |
| K09 | Q12 | [PA06](#pa06), [PA10](#pa10), [tổng hợp](#tong-hop-v3) | [KB08 · Doanh thu gói toàn chuỗi](#kb08) |

### D2. Tám kịch bản và dữ liệu chuyển tiếp

<a id="kb01"></a>

#### KB01 · Tiếp nhận và quản lý hồ sơ hội viên

- **Đầu vào.** Lễ tân nhận SĐT hoặc CCCD cùng thông tin đăng ký của khách.
- **Thực hiện.** Tra cứu, đối chiếu từng MaNguoi. Khi người đã có hồ sơ nhân viên, dùng lại định danh. Tạo hội viên nếu chưa đăng ký hoặc sửa thông tin liên hệ sau khi xác nhận. Nếu nhiều hồ sơ khớp, yêu cầu phân biệt trước khi ghi.
- **Kết quả.** Tra lại bằng thông tin đã sửa. Giữ mã hai hội viên khác nhau cho KB02 và KB04, dùng một trong hai cho KB05.

<a id="kb02"></a>

#### KB02 · Mua gói dịch vụ, thanh toán và xét hạng

- **Đầu vào.** Nhân viên có kỳ công tác tại nơi bán, hội viên từ KB01 và gói trong CungCap. Chuẩn bị một người gần ngưỡng đổi hạng.
- **Thực hiện.** Lập đơn Gym và PT, thử thêm, sửa số lượng, xóa một dòng nháp rồi kiểm tra lại tổng. Bán hai đơn vị trên một dòng gói để kiểm tra ThuTuGoi. Thu tiền, cấp gói và đối chiếu chi tiêu 12 tháng, điểm trong kỳ và hạng. Từ chối đơn rỗng hoặc đã thu. Lập thêm đơn PT cho hội viên thứ hai.
- **Kết quả.** Lưu mã hóa đơn, (MaHoaDon, STT, ThuTuGoi), thời hạn và thời điểm thu. Dùng gói Gym ở KB03, hai gói PT của hai người ở KB04, doanh thu ở KB07 và KB08.

<a id="kb03"></a>

#### KB03 · Check-in và check-out giờ cao điểm

- **Đầu vào.** Nhân viên cổng nhận MaHV, chi nhánh có cung cấp gói Gym và thời điểm trong giờ mở cửa sau khi thu ở KB02.
- **Thực hiện.** Xác thực gói, dò lượt mở toàn chuỗi rồi ghi giờ vào. Thử lại tại cổng khác khi lượt còn mở và thử gói hết hạn. Cả hai phải bị từ chối. Đóng đúng MaCheckIn với giờ ra sau giờ vào, thử đóng lần hai.
- **Kết quả.** Có đúng một lượt hợp lệ đưa vào KB07. Đo riêng tra quyền và ghi lượt. Một lần thao tác trên giao diện chưa chứng minh ngưỡng 50 ms dưới tải V1.

<a id="kb04"></a>

#### KB04 · Đặt, đổi và hoàn thành buổi PT

- **Đầu vào.** Hai hội viên có gói PT còn hiệu lực từ KB02, PT đang công tác tại nơi dạy và một khung trống.
- **Thực hiện.** Hai phiên cùng đặt một PT. Chỉ một lịch được giữ. Người còn lại chọn giờ tiếp giáp, sau đó thử đổi và hủy. PT xác nhận buổi đã dạy, ghi tiền hoa hồng nếu đã chốt. Từ chối gói hết lượt.
- **Kết quả.** Đối chiếu số buổi trước và sau theo đúng đơn vị gói. Chỉ buổi hoàn thành làm giảm số buổi còn lại theo Q09. Chuyển MaLichHen, MaNV và ngày dạy sang KB06.

<a id="kb05"></a>

#### KB05 · Hai quầy bán sản phẩm cuối cùng

- **Đầu vào.** Hai nhân viên cùng nơi bán, hai khách từ KB01 và một mã sản phẩm còn một đơn vị tại chi nhánh. Ghi lại số tồn nơi khác.
- **Thực hiện.** Mỗi quầy lập một đơn riêng rồi cùng thu. Một quầy nhận hóa đơn đã thanh toán, quầy kia nhận thông báo thiếu hàng. Thử thêm trường hợp phiên đầu hoàn tác theo [C6.2](#ton-kho).
- **Kết quả.** Tồn tại nơi bán bằng 0, nơi khác không đổi. Chỉ đơn đã thu làm tăng doanh thu KB07. Sản phẩm bán lẻ không được cộng vào KB08.

<a id="kb06"></a>

#### KB06 · Điều chuyển PT và tính hoa hồng cuối tháng

- **Đầu vào.** Nhân sự chọn PT đã dạy ở A theo KB04, ngày chuyển sang B trong tháng và kỳ công tác hiện tại.
- **Thực hiện.** Kết thúc kỳ cũ và mở kỳ mới, kiểm tra lịch chịu ảnh hưởng. Từ chối kỳ chồng nhau. Lặp bước đặt và hoàn thành buổi của KB04 tại B với gói hợp lệ tại B. Kế toán tính hoa hồng theo ngày dạy, tách buổi chưa chốt.
- **Kết quả.** Đối chiếu từng MaLichHen với kỳ tương ứng. Buổi cũ vẫn thuộc A, buổi mới thuộc B. Thử PT trở lại A để kiểm tra hai kỳ ở A vẫn phân biệt được.

<a id="kb07"></a>

#### KB07 · Báo cáo hoạt động và doanh thu chi nhánh

- **Đầu vào.** Quản lý chọn tháng chứa giao dịch KB02, KB05 và lượt tập KB03. Ghi lại nơi phát hành và nơi tập nếu khác nhau.
- **Thực hiện.** Đối chiếu số đơn, thực thu, lượt đến và tỷ lệ lấp đầy với số liệu trước khi diễn tập. Đổi chi nhánh, kiểm tra giờ không có lượt đến nhưng còn người tập. Nếu thiếu sức chứa hợp lệ, hiển thị tỷ lệ chưa xác định.
- **Kết quả.** Doanh thu tăng theo nơi bán, phút hiện diện tăng theo nơi tập. Kiểm tra chênh lệch bằng đúng các mã đơn và mã lượt phát sinh.

<a id="kb08"></a>

#### KB08 · Doanh thu gói dịch vụ toàn hệ thống

- **Đầu vào.** Ban giám đốc chọn sáu tháng có hóa đơn gói từ KB02 và đơn bán lẻ từ KB05.
- **Thực hiện.** Tổng hợp số lượng và doanh thu dòng theo gói trên toàn chuỗi, lấy tất cả gói đứng đầu. Thử đồng hạng và kỳ không có giao dịch. Kiểm tra tổng từng gói trước khi xếp hạng vì đơn mới có thể không đổi gói dẫn đầu.
- **Kết quả.** Chỉ dòng gói đã thu làm tăng doanh thu gói. Đối chiếu cùng hóa đơn với KB07, lưu ý KB07 trừ giảm hạng toàn đơn còn KB08 tính sau khuyến mãi dòng.

### D3. Phạm vi màn hình dự kiến

| Màn hình dự kiến | Kịch bản | Thao tác và minh chứng |
|---|---|---|
| Hồ sơ và danh mục | K01, K02 | Tra người, xem cả hai vai trò, cập nhật danh mục gói của chi nhánh và cập nhật số tồn từng sản phẩm tại chi nhánh |
| Bán hàng | K03, K04 | Thêm, sửa, xóa dòng khi lập. Xem hóa đơn có cả hai kiểu mặt hàng và các đơn vị gói đã cấp |
| Tiếp nhận | K05, K06 | Tra gói ứng viên, ghi lượt vào, ghi giờ ra theo MaCheckIn và đối chiếu TV01–TV04 |
| Lịch PT | K07, K08 | Chọn đúng đơn vị gói và kỳ công tác. Thử hai người đặt trùng, ghi trạng thái buổi và số tiền |
| Báo cáo và nhân sự | K09, K10 | Lọc theo thời gian, xem từng kỳ và các buổi cấu thành tổng hoa hồng. Đối chiếu [11 báo cáo](01-phan-tich.md#bao-cao) |

Mỗi màn hình cần trường hợp có dữ liệu, không có dữ liệu và thao tác bị từ chối. Thử lại sau lỗi, đối chiếu trạng thái đã lưu và chỉ hiển thị kết quả mà mô hình có dữ liệu để xác định. Chọn nền tảng ứng dụng ở bước triển khai. [Kế hoạch nghiệm thu](03-ke-hoach.md) theo dõi riêng thiết kế, mã nguồn và kết quả đo.
