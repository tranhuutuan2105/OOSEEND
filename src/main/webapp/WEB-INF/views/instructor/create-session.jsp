<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tạo phiên điểm danh - Hệ thống QR Code</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        .form-card {
            background: white;
            border-radius: 15px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
        }
        .form-control:focus {
            border-color: #007bff;
            box-shadow: 0 0 0 0.2rem rgba(0,123,255,0.25);
        }
    </style>
</head>
<body class="bg-light">
    <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
        <div class="container">
            <a class="navbar-brand" href="<c:url value='/instructor/dashboard'/>">
                <i class="fas fa-qrcode me-2"></i>
                Hệ thống điểm danh QR Code
            </a>
            <div class="navbar-nav ms-auto">
                <a class="nav-link" href="<c:url value='/instructor/dashboard'/>">
                    <i class="fas fa-arrow-left me-1"></i>Quay lại Dashboard
                </a>
            </div>
        </div>
    </nav>

    <div class="container mt-4">
        <div class="row justify-content-center">
            <div class="col-md-8">
                <div class="form-card p-4">
                    <!-- Error Message -->
                    <c:if test="${param.error == 'create_failed'}">
                        <div class="alert alert-danger alert-dismissible fade show" role="alert">
                            <i class="fas fa-exclamation-triangle me-2"></i>
                            <strong>Lỗi!</strong> Không thể tạo phiên điểm danh. Vui lòng thử lại hoặc kiểm tra thông tin nhập vào.
                            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                        </div>
                    </c:if>

                    <div class="text-center mb-4">
                        <i class="fas fa-plus-circle fa-3x text-primary mb-3"></i>
                        <h3 class="text-primary">Tạo phiên điểm danh mới</h3>
                        <p class="text-muted">Thiết lập thông tin phiên điểm danh và thời gian hoạt động</p>
                    </div>

                    <form action="<c:url value='/instructor/session/create'/>" method="post" id="sessionForm">
                        <!-- Thông tin cơ bản -->
                        <div class="row mb-4">
                            <div class="col-12">
                                <h5 class="border-bottom pb-2 mb-3">
                                    <i class="fas fa-info-circle me-2"></i>Thông tin phiên
                                </h5>
                            </div>
                        </div>

                        <div class="row mb-3">
                            <div class="col-md-6">
                                <label for="sessionName" class="form-label">
                                    <i class="fas fa-tag me-2"></i>Tên phiên điểm danh
                                </label>
                                <input type="text" class="form-control" id="sessionName" name="sessionName" 
                                       required placeholder="VD: Lớp học Spring MVC - Buổi 1">
                            </div>
                            <div class="col-md-6">
                                <label for="instructorId" class="form-label">
                                    <i class="fas fa-user-tie me-2"></i>Giảng viên (mã giảng viên)
                                </label>
                                <input type="text" class="form-control" id="instructorId" name="instructorId"
                                       value="${empty param.instructorId ? sessionScope.instructorId : param.instructorId}" placeholder="Nhập mã giảng viên">
                                <div class="form-text">Mặc định lấy mã từ đăng nhập, có thể thay đổi nếu cần</div>
                            </div>
                        </div>

                        <!-- Thời gian -->
                        <div class="row mb-4">
                            <div class="col-12">
                                <h5 class="border-bottom pb-2 mb-3">
                                    <i class="fas fa-clock me-2"></i>Thời gian hoạt động
                                </h5>
                            </div>
                        </div>

                        <div class="row mb-3">
                            <div class="col-md-6">
                                <label for="startTime" class="form-label">
                                    <i class="fas fa-play me-2"></i>Thời gian bắt đầu
                                </label>
                                <input type="datetime-local" class="form-control" id="startTime" name="startTime" required>
                            </div>
                            <div class="col-md-6">
                                <label for="endTime" class="form-label">
                                    <i class="fas fa-stop me-2"></i>Thời gian kết thúc
                                </label>
                                <input type="datetime-local" class="form-control" id="endTime" name="endTime" required>
                            </div>
                        </div>

                        <!-- Cấu hình slot -->
                        <div class="row mb-4">
                            <div class="col-12">
                                <h5 class="border-bottom pb-2 mb-3">
                                    <i class="fas fa-cogs me-2"></i>Cấu hình mã theo thời gian
                                </h5>
                            </div>
                        </div>

                        <div class="row mb-3">
                            <div class="col-md-6">
                                <label for="totalDuration" class="form-label">
                                    <i class="fas fa-hourglass-half me-2"></i>Tổng thời lượng (phút)
                                </label>
                                <input type="number" class="form-control" id="totalDuration" name="totalDuration" 
                                       min="15" max="480" required placeholder="VD: 120">
                                <div class="form-text">Tổng thời gian của phiên điểm danh (15-480 phút)</div>
                            </div>
                            <div class="col-md-6">
                                <label for="slotDuration" class="form-label">
                                    <i class="fas fa-stopwatch me-2"></i>Thời lượng mỗi mã (giây)
                                </label>
                                <input type="number" class="form-control" id="slotDuration" name="slotDuration" 
                                       min="10" max="3600" required placeholder="VD: 30">
                                <div class="form-text">Thời gian hoạt động của mỗi mã QR (10-3600 giây)</div>
                            </div>
                        </div>

                        <!-- Thông tin bổ sung -->
                        <div class="alert alert-info">
                            <h6><i class="fas fa-lightbulb me-2"></i>Thông tin bổ sung:</h6>
                            <ul class="mb-0">
                                <li>Hệ thống sẽ tự động chia phiên thành các mã theo thời gian</li>
                                <li>Mỗi mã sẽ có một QR code riêng biệt</li>
                                <li>QR code sẽ tự động hết hạn sau khi được sử dụng</li>
                                <li>Sinh viên chỉ có thể điểm danh một lần cho mỗi mã</li>
                            </ul>
                        </div>

                        <!-- Buttons -->
                        <div class="row mt-4">
                            <div class="col-12">
                                <div class="d-flex justify-content-between">
                                   
                                    <button type="submit" class="btn btn-primary">
                                        <i class="fas fa-save me-2"></i>Tạo phiên
                                    </button>
                                </div>
                            </div>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Set default datetime values (theo giờ local, không dùng UTC toISOString)
        document.addEventListener('DOMContentLoaded', function() {
            const now = new Date();
            const startTime = new Date(now.getTime());
            const endTime = new Date(now.getTime() + 120 * 60000);

            function toLocalDatetimeInputValue(d) {
                const pad = (n) => n.toString().padStart(2, '0');
                const year = d.getFullYear();
                const month = pad(d.getMonth() + 1);
                const day = pad(d.getDate());
                const hours = pad(d.getHours());
                const minutes = pad(d.getMinutes());
                return `${year}-${month}-${day}T${hours}:${minutes}`;
            }

            document.getElementById('startTime').value = toLocalDatetimeInputValue(startTime);
            document.getElementById('endTime').value = toLocalDatetimeInputValue(endTime);

            // Calculate total duration
            updateTotalDuration();
        });

        // Update total duration when times change
        document.getElementById('startTime').addEventListener('change', updateTotalDuration);
        document.getElementById('endTime').addEventListener('change', updateTotalDuration);

        function updateTotalDuration() {
            const startTime = new Date(document.getElementById('startTime').value);
            const endTime = new Date(document.getElementById('endTime').value);
            
            if (startTime && endTime && endTime > startTime) {
                const duration = Math.round((endTime - startTime) / (1000 * 60));
                document.getElementById('totalDuration').value = duration;
            }
        }

        // Form validation
        document.getElementById('sessionForm').addEventListener('submit', function(e) {
            const startTime = new Date(document.getElementById('startTime').value);
            const endTime = new Date(document.getElementById('endTime').value);
            const totalDuration = parseInt(document.getElementById('totalDuration').value);
            const slotDuration = parseInt(document.getElementById('slotDuration').value);

            if (endTime <= startTime) {
                e.preventDefault();
                alert('Thời gian kết thúc phải sau thời gian bắt đầu!');
                return;
            }

            if (totalDuration < 15 || totalDuration > 480) {
                e.preventDefault();
                alert('Tổng thời lượng phải từ 15 đến 480 phút!');
                return;
            }

            // slotDuration theo giây: 10-3600
            if (slotDuration < 10 || slotDuration > 3600) {
                e.preventDefault();
                alert('Thời lượng slot phải từ 10 đến 3600 giây!');
                return;
            }

            // Tổng thời lượng là phút -> đổi sang giây để so sánh
            if (slotDuration > totalDuration * 60) {
                e.preventDefault();
                alert('Thời lượng slot (giây) không được lớn hơn tổng thời lượng (phút)!');
                return;
            }

            // Show loading
            const submitBtn = document.querySelector('button[type="submit"]');
            submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin me-2"></i>Đang tạo...';
            submitBtn.disabled = true;
        });
    </script>
</body>
</html> 