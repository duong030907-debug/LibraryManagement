# LibraryManagement — Các chức năng hiện có

Tài liệu mô tả mã nguồn đã triển khai, dựa trên nhánh main được khảo sát ngày 13/12/2026. Các luồng nghiệp vụ chưa được kiểm thử đầy đủ khi chạy ứng dụng.

## 1. Tài khoản và phân quyền

- Đăng ký, đăng nhập, đăng xuất và xem thông tin cá nhân.
- Xác thực bằng session, mã hóa mật khẩu BCrypt.
- Ba vai trò: STUDENT (thành viên), LIBRARIAN (thủ thư), ADMIN (quản trị viên).
- Quản lý trạng thái kích hoạt/vô hiệu hóa tài khoản.
- Thủ thư và quản trị viên xem danh sách người dùng và lịch sử mượn của từng người.
- Quản trị viên tạo, sửa tài khoản, cập nhật mật khẩu và vai trò, thăng/hạ cấp thủ thư, vô hiệu hóa và kích hoạt lại tài khoản.
- Controller cung cấp các biến `isLoggedIn`, `isAdmin`, `canManage` cho JSP.

## 2. Danh mục sách

- Xem sách dạng lưới hoặc danh sách, tìm kiếm theo từ khóa, lọc thể loại và tình trạng còn sách.
- Popup chi tiết sách và đăng ký mượn.
- Thông tin sách: tên, tác giả, thể loại, nhà xuất bản, năm xuất bản và mô tả.
- Tải lên và hiển thị ảnh bìa.
- Thủ thư và quản trị viên thêm, sửa, xóa sách và quản lý số lượng bản sách.
- Không cho xóa sách đã có lịch sử mượn.
- Theo dõi riêng tổng số bản sách và số bản còn khả dụng.

## 3. Đăng ký mượn và nhận sách

1. Thành viên đăng nhập, đăng ký mượn sách còn khả dụng và có thể nhập ghi chú.
2. Hệ thống giữ trước một bản sách, tạo phiếu PENDING và sinh mã lấy sách gồm 5 chữ số.
3. Popup đăng ký thành công hiển thị mã và lịch lấy sách vào ngày hôm sau: 07:00–11:30 hoặc 13:00–17:00.
4. Thành viên có thể xem lại mã trong các trang mượn sách.
5. Thủ thư chọn phiếu chưa lấy và nhập mã xác nhận.
6. Mã hợp lệ chuyển phiếu sang ACTIVE, cập nhật ngày mượn thực tế, hạn trả sau 14 ngày, xóa mã lấy sách và tạo mã trả sách.

Không cho đăng ký sách đã hết hoặc đăng ký trùng sách đang mượn/chưa lấy của cùng thành viên. Mã lấy sách sai không làm thay đổi phiếu.

## 4. Trang đang mượn và lịch sử

- Trang Đang mượn hiển thị phiếu chưa lấy và đang mượn.
- Thành viên chỉ xem phiếu của mình; thủ thư và quản trị viên xem tất cả.
- Trang Lịch sử hiển thị mọi trạng thái trong phạm vi quyền của người dùng.
- Tìm kiếm theo tên sách, tên người mượn, mã phiếu, mã lấy hoặc mã trả sách; hỗ trợ tiền tố #.
- Chi tiết phiếu gồm sách, người mượn, ngày tháng, trạng thái, ghi chú và tiền phạt.
- Controller giới hạn hiển thị trực tiếp mã tại trang chi tiết cho chủ phiếu.
- Thủ thư và quản trị viên xem danh sách quá hạn.
- Nhân viên có thể tạo phiếu thay người dùng, sửa hạn trả/ghi chú của phiếu đang mượn và xóa phiếu. Xóa phiếu chưa đóng hoàn lại một bản sách khả dụng.

## 5. Trả sách và tiền phạt

- Sinh mã trả sách 5 chữ số khi xác nhận lấy sách, kể cả các phiếu đang mượn được tạo sẵn trong dữ liệu mẫu.
- Popup xác nhận yêu cầu mã lấy hoặc mã trả tương ứng.
- Máy chủ kiểm tra trạng thái, mã và quyền nhân viên trước khi xác nhận trả.
- Trả thành công cập nhật ngày trả, xóa mã trả và hoàn lại một bản sách khả dụng.
- Phạt trả trễ 2.000 đồng/ngày quá hạn.
- Thanh toán phạt chỉ cập nhật trạng thái đã thanh toán, chưa tích hợp cổng thanh toán.
- Thông báo thành công hoặc thất bại khi thực hiện thao tác.

| Trạng thái | Nhãn hiển thị | Ý nghĩa |
| --- | --- | --- |
| PENDING | Chưa lấy | Đã giữ sách, chờ nhận |
| ACTIVE | Đang mượn | Đã nhận, chưa trả |
| RETURNED | Đã trả | Trả đúng hạn |
| RETURNED_LATE | Trả trễ | Trả sau hạn |

Quá hạn được xác định từ hạn trả của phiếu ACTIVE, không phải trạng thái lưu riêng.

## 6. Tài liệu số

- Danh mục tài liệu công khai.
- Người đã đăng nhập có thể tải lên PDF, DOC, DOCX (giới hạn được ghi trong README: 50 MB).
- Thông tin tài liệu: tên, tác giả, mô tả, loại tài liệu.
- Xem PDF trực tiếp, tải tệp và thống kê lượt tải.
- Thủ thư và quản trị viên sửa thông tin, thay tệp và xóa tài liệu.

## 7. Trung tâm quản trị và báo cáo

Trang quản trị mặc định chuyển đến báo cáo. Các mục quản lý gồm sách, mượn trả, người dùng, tài liệu và báo cáo.

Dữ liệu thống kê hiện có:

- Tổng số đầu sách và bản sách.
- Số bản khả dụng và không khả dụng (tổng trừ số còn, bao gồm sách đã giữ trước).
- Số lượt mượn trong tháng, không tính phiếu chưa lấy.
- Số lượt trả trong tháng.
- Số phiếu đang quá hạn.
- Tổng tiền phạt đã thu.
- Top 10 sách được mượn nhiều nhất, không tính phiếu chưa lấy.

## 8. Các đường dẫn chính

| Đường dẫn | Chức năng |
| --- | --- |
| /login, /register, /logout, /profile | Tài khoản |
| /books | Danh mục sách |
| /borrow/active | Phiếu chưa lấy và đang mượn |
| /borrow/history | Lịch sử mượn |
| /borrow/detail/{id} | Chi tiết phiếu |
| /borrow/overdue | Danh sách quá hạn dành cho nhân viên |
| /documents | Danh mục tài liệu số |
| /documents/upload | Tải lên tài liệu |
| /documents/download/{id} | Xem hoặc tải tệp |
| /admin/books | Quản lý sách |
| /admin/borrowing | Quản lý mượn trả |
| /admin/users | Quản lý người dùng |
| /admin/users/{id}/history | Lịch sử từng người dùng |
| /admin/documents | Quản lý tài liệu |
| /admin/reports | Báo cáo |

## 9. Kiến trúc và giao diện

- Java 17, Spring MVC 5, JSP/JSTL, Maven WAR, Tomcat 9.
- Package Java gốc: `com.tdc.nhom6.doanjava1`.
- Controller: Admin, Auth, Book, Borrow, Document.
- Service: Account, Book, Borrow, Document.
- Model: Account, Book, BorrowRecord, DigitalDocument.
- Giao diện tiếng Việt, CSS và JavaScript dùng chung tại `static/app.css` và `static/app.js`, biểu tượng Bootstrap Icons.
- Lưu dữ liệu trong bộ nhớ và có dữ liệu mẫu, không sử dụng cơ sở dữ liệu.
- Build bằng `mvn clean package`, triển khai WAR trên Tomcat 9 (xem README).

## 10. Bình luận và đánh giá sách

- Người đã mượn và trả sách có thể bình luận và đánh giá từ 1 đến 10.
- Một đánh giá mỗi người mỗi đầu sách, có thể chỉnh sửa.
- Hiển thị chi tiết sách, điểm trung bình, số lượt đánh giá và bình luận tại `/books/{id}/detail`.
- Truy cập từ popup chi tiết sách hoặc lịch sử mượn.

## 11. Giới hạn và chức năng dự kiến

- Dữ liệu và tệp tải lên bị đặt lại khi khởi động lại ứng dụng.
- Giờ lấy sách chỉ mang tính thông báo, chưa tự động hết hạn giữ sách.
- Mã được sinh ngẫu nhiên theo phiếu, không bảo đảm duy nhất toàn hệ thống; xác nhận dựa trên mã phiếu và mã xác nhận.
- Biểu đồ cột lượt mượn theo tuần đã triển khai, chọn tháng/năm tại trang báo cáo; cần kiểm thử.
- Bình luận và đánh giá sách từ 1 đến 10: đã triển khai; cần kiểm thử.
- Trang phản hồi: đã triển khai, cần kiểm thử.
- Tài liệu dựa trên kiểm tra mã nguồn tĩnh; cần kiểm thử Maven, biên dịch JSP và các luồng trên trình duyệt.

Giữ kiến trúc Controller–Service–Model đơn giản, phù hợp đồ án. Mỗi chức năng mới nên được triển khai trong pull request riêng dựa trên main mới nhất.

## Trang phản hồi

- `/feedback`: người dùng đăng nhập gửi tiêu đề và nội dung, nhận thông báo kết quả; không hiển thị lịch sử phản hồi.
- `/admin/feedback`: admin và thủ thư xem tất cả, đánh dấu đã xử lý.
- Dữ liệu lưu trong bộ nhớ; kiểm tra quyền phía server.

- Biểu đồ lượt mượn theo tuần tại `/admin/reports?month=YYYY-MM`, không tính phiếu chưa lấy; tuần chia theo ngày 1–7, 8–14, 15–21, 22–28 và 29 đến cuối tháng nếu có.

- Phản hồi ẩn danh: không lưu tên, mã tài khoản hoặc liên kết danh tính người gửi trong bản ghi phản hồi.
