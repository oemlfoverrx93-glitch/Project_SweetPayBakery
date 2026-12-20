# SweetPay Bakery – Nhóm 3

## Cập nhật cơ sở dữ liệu đã có

Chạy [10_reviews.sql](sql/10_reviews.sql) một lần trong SSMS để bổ sung bảng đánh giá. Khách có thể đánh giá từng bánh trong đơn hoàn tất. Quản trị viên duyệt, ẩn và phản hồi tại mục Đánh giá.

## Chạy trên máy mới

Cần SQL Server 2022, SSMS, JDK 21, NetBeans và Tomcat 9.

1. Tải **Code → Download ZIP**, giải nén. Trong SSMS, kết nối SQL Server bằng tài khoản có quyền tạo database. Mở [SweetPayBakery_Nhom3.sql](sql/SweetPayBakery_Nhom3.sql) và nhấn **F5** chạy toàn bộ. File tạo 17 bảng, 15 sản phẩm và 15 đơn mẫu. Nếu đã có SweetPayBakery, script dừng để bảo vệ dữ liệu. Chỉ cần chạy file này. Tránh chạy 01_schema.sql vì script đó xóa database cũ.
2. Mở PowerShell tại thư mục chứa README này và chạy lệnh dưới để tải JDBC và ZXing từ Maven Central. Script kiểm tra SHA-256 của từng thư viện.

   ~~~powershell
   .\setup-libs.ps1
   ~~~

3. Bật TCP/IP cho SQL Server. Trong **Environment Variables → User variables** của Windows, tạo các biến dưới đây theo máy của bạn. Tài khoản SQL Server cần quyền đọc và ghi trong SweetPayBakery. Đây là tài khoản kết nối SQL Server, khác với tài khoản đăng nhập website.

   | Biến | Giá trị |
   |---|---|
   | SWEETPAY_DB_URL | jdbc:sqlserver://localhost:1433;databaseName=SweetPayBakery;encrypt=true;trustServerCertificate=true; |
   | SWEETPAY_DB_USER | Tên đăng nhập SQL Server của bạn |
   | SWEETPAY_DB_PASSWORD | Mật khẩu SQL Server của bạn |

   URL ví dụ dùng cho máy cục bộ. Đổi 1433 nếu SQL Server dùng cổng khác. Khởi động lại NetBeans và Tomcat để nhận cấu hình.
4. Trong NetBeans, chọn **File → Open Project**, mở thư mục có build.xml. Chọn **Properties → Run → Tomcat 9**, đặt Context Path là /SweetBakery-Nhom3. Chọn **Clean and Build → Run**. Mở [trang đăng nhập](http://localhost:8080/SweetBakery-Nhom3/login) nếu Tomcat dùng cổng 8080.

## Tài khoản thử trên máy cá nhân

| Vai trò | Email | Mật khẩu |
|---|---|---|
| Quản trị viên | admin@sweetpay.com | admin123 |
| Khách hàng | customer@sweetpay.test | 123456 |
