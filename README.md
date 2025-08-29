# Hệ thống điểm danh QR Code với Camera

Hệ thống điểm danh sử dụng QR Code với camera trực tiếp để quét mã QR, có 2 phần riêng biệt cho giảng viên và sinh viên.

## Tính năng chính

### 🏠 Trang chủ với 2 lựa chọn
- **Giảng viên**: Đăng nhập để quản lý phiên điểm danh
- **Sinh viên**: Click để mở camera QR scanner ngay lập tức

### 📱 Camera QR Scanner (Sinh viên)
- **Camera trực tiếp**: Quét mã QR bằng camera của thiết bị
- **Chuyển đổi camera**: Chuyển đổi giữa camera trước và sau
- **Chụp ảnh**: Chụp ảnh QR code để xử lý
- **Tải ảnh**: Upload ảnh QR code từ thư viện
- **Không cần đăng nhập**: Sinh viên có thể sử dụng ngay

### 👨‍🏫 Quản lý giảng viên
- **Đăng nhập**: Truy cập hệ thống quản lý với tài khoản giảng viên
- **Tạo phiên điểm danh**: Thiết lập thời gian và slot cho từng phiên
- **QR Code hiện tại**: Hiển thị 1 mã QR duy nhất cho khung giờ hiện tại
- **Tự động chuyển đổi**: QR code tự động thay đổi khi đến khung giờ mới
- **Countdown timer**: Hiển thị thời gian còn lại của khung giờ hiện tại
- **Xem báo cáo**: Theo dõi điểm danh và thống kê

### 🎯 Quy trình điểm danh đơn giản
1. **Truy cập trang chủ**: Chọn "Sinh viên" → "Mở camera QR"
2. **Camera khởi động**: Tự động yêu cầu quyền truy cập camera
3. **Quét QR**: Đưa mã QR vào khung hình để quét
4. **Điền form**: Tự động chuyển đến form điểm danh khi quét thành công
5. **Chụp ảnh**: Chụp ảnh để xác nhận điểm danh
6. **Hoàn tất**: Ghi nhận điểm danh thành công

### ⚡ Xử lý lỗi thông minh
- **Token hết hạn**: Hiển thị thông báo rõ ràng khi QR code hết hạn
- **Token không hợp lệ**: Kiểm tra và báo lỗi token không đúng
- **Quay lại camera**: Nút quay lại camera để thử lại
- **Tự động chuyển khung giờ**: QR code tự động cập nhật khi đến khung giờ mới

## Cách sử dụng

### Cho sinh viên
1. Truy cập trang web: `http://localhost:8080/springmvc-qrcode`
2. Click vào card "Sinh viên" → "Mở camera QR"
3. Cho phép truy cập camera khi được yêu cầu
4. Đưa mã QR vào khung hình để quét
5. Khi quét thành công, tự động chuyển đến form điểm danh
6. Điền thông tin và chụp ảnh để hoàn tất

### Cho giảng viên
1. Truy cập trang web: `http://localhost:8080/springmvc-qrcode`
2. Click vào card "Giảng viên" → "Đăng nhập"
3. Đăng nhập vào hệ thống quản lý
4. Tạo phiên điểm danh mới
5. Click "QR Code Hiện Tại" để hiển thị mã QR duy nhất
6. Hệ thống tự động chuyển đổi QR code theo thời gian slot

## Cài đặt và chạy

### Yêu cầu hệ thống
- Java 8 trở lên
- Maven
- MySQL/MariaDB
- Webcam hoặc camera thiết bị

### Bước 1: Cài đặt database
```bash
# Chạy script tạo database
./setup-database.bat
```

### Bước 2: Build và deploy
```bash
# Build project
mvn clean package

# Deploy lên Tomcat
./build-and-deploy.bat
```

### Bước 3: Truy cập
- **Trang chủ**: `http://localhost:8080/springmvc-qrcode`
- **Camera QR**: `http://localhost:8080/springmvc-qrcode/student/classes`
- **Quản lý**: `http://localhost:8080/springmvc-qrcode/instructor`

## Cấu trúc project

```
src/main/
├── java/com/example/qrcode/
│   ├── controller/
│   │   ├── AttendanceController.java    # Xử lý điểm danh
│   │   ├── StudentController.java       # Controller camera
│   │   ├── HomeController.java          # Trang chủ
│   │   └── InstructorController.java    # Quản lý giảng viên
│   ├── service/
│   │   ├── QRCodeService.java           # Tạo và validate QR
│   │   └── AttendanceService.java       # Xử lý điểm danh
│   └── model/
│       ├── QRCodeSlot.java              # Model slot QR
│       └── AttendanceRecord.java        # Model điểm danh
└── webapp/WEB-INF/views/
    ├── home.jsp                         # Trang chủ với 2 lựa chọn
    ├── student/
    │   └── classes.jsp                  # Trang camera QR
    └── attendance/
        ├── form.jsp                     # Form điểm danh
        └── error.jsp                    # Trang lỗi
```

## API Endpoints

### Trang chủ
- `GET /` - Trang chủ với 2 lựa chọn (giảng viên/sinh viên)

### Camera QR Scanner
- `GET /student/classes` - Trang camera QR scanner
- `GET /attendance/check-session?token={token}` - Kiểm tra token và chuyển form

### Điểm danh
- `GET /attendance/form?token={token}` - Form điểm danh
- `POST /attendance/submit` - Gửi điểm danh

### Quản lý (cần đăng nhập)
- `GET /login` - Trang đăng nhập giảng viên
- `GET /instructor/session/{id}/current-qr` - QR Code hiện tại với tự động chuyển đổi
- `GET /instructor/*` - Các trang quản lý giảng viên

## Tính năng kỹ thuật

### Camera API
- Sử dụng WebRTC `getUserMedia()` để truy cập camera
- Hỗ trợ chuyển đổi camera trước/sau
- Xử lý ảnh real-time để quét QR

### QR Code Processing
- Sử dụng thư viện jsQR để đọc mã QR
- Xử lý ảnh với Canvas API
- Hỗ trợ nhiều định dạng QR code

### Auto-switching QR Code
- Tự động chuyển đổi QR code theo thời gian slot
- Countdown timer hiển thị thời gian còn lại
- Tự động refresh khi hết thời gian slot

### Validation
- Kiểm tra token hợp lệ
- Kiểm tra thời gian slot
- Kiểm tra trạng thái slot (ACTIVE/USED/EXPIRED)

## Bảo mật

- Token QR code có thời hạn tự động
- Mỗi token chỉ sử dụng được một lần
- Kiểm tra thời gian slot nghiêm ngặt
- Session timeout tự động
- Phần giảng viên yêu cầu đăng nhập

## Troubleshooting

### Camera không hoạt động
- Kiểm tra quyền truy cập camera
- Đảm bảo sử dụng HTTPS (production)
- Thử refresh trang

### QR code không đọc được
- Kiểm tra chất lượng ảnh QR
- Đảm bảo QR code còn hiệu lực
- Thử chụp ảnh QR và upload

### QR code không tự động chuyển đổi
- Kiểm tra thời gian slot trong database
- Đảm bảo slot có trạng thái ACTIVE
- Refresh trang để cập nhật

### Lỗi database
- Chạy lại `setup-database.bat`
- Kiểm tra kết nối database
- Xem log trong console

## Phát triển

### Thêm tính năng mới
1. Tạo controller method mới
2. Cập nhật service layer
3. Tạo view JSP
4. Cập nhật routing

### Customize giao diện
- Chỉnh sửa CSS trong các file JSP
- Thêm Bootstrap components
- Tùy chỉnh responsive design

## License

MIT License - Xem file LICENSE để biết thêm chi tiết. 