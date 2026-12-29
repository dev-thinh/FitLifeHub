# 02 · Thiết kế dữ liệu FitLife Hub

[Phân tích](01-phan-tich.md) · [Kế hoạch](03-ke-hoach.md) · [Slide](README.md#slides)

[Quan niệm](#eerd) · [18 quan hệ sau chuẩn hóa](#luoc-do-co-so) · [Khóa chính](#khoa-chinh) · [Khóa ngoại](#khoa-ngoai) · [Vật lý](#vat-ly) · [Phiếu truy xuất](#truy-xuat) · [Ứng dụng](#ung-dung)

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

Môi trường dự kiến để đo [18 quan hệ ở B2](#luoc-do-co-so) là SQL Server 2022. Các truy vấn được thực thi và phân tích trực tiếp trong SSMS 22 theo [quy trình thu minh chứng](03-ke-hoach.md#ssms). Các chỉ mục và cấu trúc lưu trữ đề xuất cho bản B chưa được đo. Các mẫu T-SQL dùng tham số `@...` cần khai báo theo kiểu cột và dữ liệu của từng ca thử.

<a id="workload"></a>

### Phân tích khối lượng truy vấn

Nguồn dự toán là [bản phân tích tần suất và tải trọng](../../../FitLifeHub-Tan-suat-va-tai-trong.pdf) trang 1–4. [Sổ chung](FitLifeHub.xlsx) dùng tần suất K01–K10 và phân bổ nhánh của bản này. Các hệ số chi tiết khác là giả định mô phỏng có thể điều chỉnh trong sổ. Xem số đo thực nghiệm [Q01](#q01-a), [Q02](#q02-a), [Q03](#q03-a), [Q04](#q04-a) và [Q05](#q05-a) để đối chiếu với dự toán.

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

<a id="ung-dung"></a>

## D. Ứng dụng mô phỏng

| Màn hình dự kiến | Kịch bản | Thao tác và minh chứng |
|---|---|---|
| Hồ sơ và danh mục | K01, K02 | Tra người, xem cả hai vai trò, cập nhật danh mục gói của chi nhánh và cập nhật số tồn từng sản phẩm tại chi nhánh |
| Bán hàng | K03, K04 | Thêm, sửa, xóa dòng khi lập. Xem hóa đơn có cả hai kiểu mặt hàng và các đơn vị gói đã cấp |
| Tiếp nhận | K05, K06 | Tra gói ứng viên, ghi lượt vào, ghi giờ ra theo MaCheckIn và đối chiếu TV01–TV04 |
| Lịch PT | K07, K08 | Chọn đúng đơn vị gói và kỳ công tác. Thử hai người đặt trùng, ghi trạng thái buổi và số tiền |
| Báo cáo và nhân sự | K09, K10 | Lọc theo thời gian, xem từng kỳ và các buổi cấu thành tổng hoa hồng. Đối chiếu [11 báo cáo](01-phan-tich.md#bao-cao) |

Mỗi màn hình cần trường hợp có dữ liệu, không có dữ liệu và thao tác bị từ chối. Thử lại sau lỗi, đối chiếu trạng thái đã lưu và chỉ hiển thị kết quả mà mô hình có dữ liệu để xác định. Chọn nền tảng ứng dụng ở bước triển khai. [Kế hoạch nghiệm thu](03-ke-hoach.md) theo dõi riêng thiết kế, mã nguồn và kết quả đo.
