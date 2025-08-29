<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Điểm danh - Hệ thống QR Code</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        body {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
        }
        .attendance-card {
            background: white;
            border-radius: 15px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.1);
        }
        .camera-container {
            border: 2px dashed #dee2e6;
            border-radius: 10px;
            min-height: 200px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: #f8f9fa;
        }
        .camera-active {
            border-color: #28a745;
            background: #d4edda;
        }
        .photo-preview {
            max-width: 100%;
            max-height: 200px;
            border-radius: 10px;
        }
        .btn-camera {
            background: #28a745;
            border: none;
            border-radius: 50%;
            width: 60px;
            height: 60px;
            color: white;
            font-size: 24px;
            transition: all 0.3s ease;
        }
        .btn-camera:hover {
            background: #218838;
            transform: scale(1.1);
        }
        .btn-camera:disabled {
            background: #6c757d;
        }
        .loading {
            display: none;
        }
        .success-animation {
            animation: successPulse 0.6s ease-in-out;
        }
        @keyframes successPulse {
            0% { transform: scale(1); }
            50% { transform: scale(1.05); }
            100% { transform: scale(1); }
        }
    </style>
</head>
<body>
    <div class="container mt-4">
        <div class="row justify-content-center">
            <div class="col-md-8 col-lg-6">
                <div class="attendance-card p-4">
                    <!-- Header -->
                    <div class="text-center mb-4">
                        <i class="fas fa-qrcode fa-3x text-primary mb-3"></i>
                        <h3 class="text-primary">Điểm danh</h3>
                        <p class="text-muted">Vui lòng nhập thông tin và chụp ảnh để hoàn tất điểm danh</p>
                    </div>

                    <!-- Session Info -->
                    <div class="alert alert-info mb-4">
                        <div class="row">
                            <div class="col-6">
                                <strong>Slot:</strong> ${slot.slotNumber}
                            </div>
                            <div class="col-6">
                                                                <strong>Thời gian:</strong> 
                                <c:choose>
                                    <c:when test="${slot.startTime != null}">
                                        <fmt:formatDate value="${slot.startTimeAsDate}" pattern="HH:mm"/>
                                    </c:when>
                                    <c:otherwise>N/A</c:otherwise>
                                </c:choose> -
                                <c:choose>
                                    <c:when test="${slot.endTime != null}">
                                        <fmt:formatDate value="${slot.endTimeAsDate}" pattern="HH:mm"/>
                                    </c:when>
                                    <c:otherwise>N/A</c:otherwise>
                                </c:choose>
                            </div>
                        </div>
                    </div>

                    <!-- Attendance Form -->
                    <form id="attendanceForm">
                        <input type="hidden" id="token" value="${token}">
                        
                        <!-- Student Information -->
                        <div class="mb-3">
                            <label for="studentId" class="form-label">
                                <i class="fas fa-id-card me-2"></i>Mã số sinh viên
                            </label>
                            <input type="text" class="form-control form-control-lg" id="studentId" 
                                   name="studentId" required placeholder="Nhập mã số sinh viên">
                        </div>

                        <div class="mb-3">
                            <label for="studentName" class="form-label">
                                <i class="fas fa-user me-2"></i>Họ và tên
                            </label>
                            <input type="text" class="form-control form-control-lg" id="studentName" 
                                   name="studentName" required placeholder="Nhập họ và tên">
                        </div>

                        <div class="mb-3">
                            <label for="email" class="form-label">
                                <i class="fas fa-envelope me-2"></i>Email
                            </label>
                            <input type="email" class="form-control" id="email" 
                                   name="email" placeholder="Nhập email (không bắt buộc)">
                            <div class="form-text">Nếu chưa có email, hệ thống sẽ tự động tạo email mặc định</div>
                        </div>

                        <div class="mb-3">
                            <label for="phone" class="form-label">
                                <i class="fas fa-phone me-2"></i>Số điện thoại
                            </label>
                            <input type="tel" class="form-control" id="phone" 
                                   name="phone" placeholder="Nhập số điện thoại (không bắt buộc)">
                        </div>

                        <div class="row">
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="className" class="form-label">
                                        <i class="fas fa-graduation-cap me-2"></i>Lớp
                                    </label>
                                    <input type="text" class="form-control" id="className" 
                                           name="className" placeholder="VD: CNTT-K62 (không bắt buộc)">
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label for="major" class="form-label">
                                        <i class="fas fa-book me-2"></i>Ngành học
                                    </label>
                                    <input type="text" class="form-control" id="major" 
                                           name="major" placeholder="VD: Công nghệ thông tin (không bắt buộc)">
                                </div>
                            </div>
                        </div>

                        <!-- Camera Section -->
                        <div class="mb-4">
                            <label class="form-label">
                                <i class="fas fa-camera me-2"></i>Chụp ảnh điểm danh
                            </label>
                            <div class="camera-container" id="cameraContainer">
                                <div class="text-center" id="cameraPlaceholder">
                                    <i class="fas fa-camera fa-3x text-muted mb-3"></i>
                                    <p class="text-muted">Nhấn nút camera để chụp ảnh</p>
                                    <button type="button" class="btn-camera" id="cameraBtn" onclick="startCamera()">
                                        <i class="fas fa-camera"></i>
                                    </button>
                                </div>
                                <video id="video" style="display: none; width: 100%; border-radius: 10px;"></video>
                                <canvas id="canvas" style="display: none;"></canvas>
                                <img id="photoPreview" class="photo-preview" style="display: none;">
                            </div>
                            <div class="text-center mt-3" id="cameraControls" style="display: none;">
                                <button type="button" class="btn btn-success me-2" onclick="capturePhoto()">
                                    <i class="fas fa-camera me-1"></i>Chụp ảnh
                                </button>
                                <button type="button" class="btn btn-secondary" onclick="stopCamera()">
                                    <i class="fas fa-times me-1"></i>Đóng camera
                                </button>
                            </div>
                        </div>

                        <!-- Đã loại bỏ tính năng tải ảnh mã QR theo yêu cầu -->

                        <!-- Submit Button -->
                        <div class="d-grid gap-2">
                            <button type="submit" class="btn btn-primary btn-lg" id="submitBtn">
                                <i class="fas fa-check me-2"></i>Xác nhận điểm danh
                            </button>
                        </div>
                    </form>

                    <!-- Loading -->
                    <div class="loading text-center mt-4" id="loading">
                        <div class="spinner-border text-primary" role="status">
                            <span class="visually-hidden">Đang xử lý...</span>
                        </div>
                        <p class="mt-2">Đang xử lý điểm danh...</p>
                    </div>

                    <!-- Success Message -->
                    <div class="alert alert-success mt-4" id="successMessage" style="display: none;">
                        <i class="fas fa-check-circle me-2"></i>
                        <strong>Điểm danh thành công!</strong>
                        <p class="mb-0 mt-2">Bạn đã được ghi nhận điểm danh cho phiên này.</p>
                    </div>

                    <!-- Error Message -->
                    <div class="alert alert-danger mt-4" id="errorMessage" style="display: none;">
                        <i class="fas fa-exclamation-triangle me-2"></i>
                        <strong>Lỗi!</strong>
                        <p class="mb-0 mt-2" id="errorText"></p>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <!-- Bỏ jsQR vì không dùng tải ảnh QR -->
    <script>
        const contextPath = '<%= request.getContextPath() %>';
        let stream = null;
        let photoData = null;
        let decoding = false;

        // Start camera
        async function startCamera() {
            try {
                stream = await navigator.mediaDevices.getUserMedia({ 
                    video: { 
                        facingMode: 'user',
                        width: { ideal: 640 },
                        height: { ideal: 480 }
                    } 
                });
                
                const video = document.getElementById('video');
                video.srcObject = stream;
                video.play();
                
                document.getElementById('cameraPlaceholder').style.display = 'none';
                document.getElementById('video').style.display = 'block';
                document.getElementById('cameraControls').style.display = 'block';
                document.getElementById('cameraContainer').classList.add('camera-active');
                
            } catch (err) {
                console.error('Error accessing camera:', err);
                alert('Không thể truy cập camera. Vui lòng kiểm tra quyền truy cập.');
            }
        }

        // Đã loại bỏ các hàm xử lý tải ảnh QR

        // Capture photo
        function capturePhoto() {
            const video = document.getElementById('video');
            const canvas = document.getElementById('canvas');
            const photoPreview = document.getElementById('photoPreview');
            
            // Resize về kích thước hợp lý để tránh payload quá lớn
            const targetWidth = 480;
            const ratio = video.videoHeight / video.videoWidth;
            const targetHeight = Math.round(targetWidth * ratio);
            canvas.width = targetWidth;
            canvas.height = targetHeight;
            canvas.getContext('2d').drawImage(video, 0, 0, targetWidth, targetHeight);
            
            photoData = canvas.toDataURL('image/jpeg', 0.7);
            photoPreview.src = photoData;
            
            video.style.display = 'none';
            photoPreview.style.display = 'block';
            
            stopCamera();
        }

        // Stop camera
        function stopCamera() {
            if (stream) {
                stream.getTracks().forEach(track => track.stop());
                stream = null;
            }
            
            document.getElementById('video').style.display = 'none';
            document.getElementById('cameraControls').style.display = 'none';
            document.getElementById('cameraContainer').classList.remove('camera-active');
            
            if (!photoData) {
                document.getElementById('cameraPlaceholder').style.display = 'block';
            }
        }

        // Form submission
        document.getElementById('attendanceForm').addEventListener('submit', async function(e) {
            e.preventDefault();
            
            const studentId = document.getElementById('studentId').value.trim();
            const studentName = document.getElementById('studentName').value.trim();
            const token = document.getElementById('token').value;
            
            if (!studentId || !studentName) {
                showError('Vui lòng nhập đầy đủ thông tin sinh viên.');
                return;
            }
            
            if (!photoData) {
                showError('Vui lòng chụp ảnh để hoàn tất điểm danh.');
                return;
            }
            
            // Show loading
            showLoading(true);
            
            try {
                // Gửi dữ liệu dạng application/x-www-form-urlencoded để tránh phụ thuộc multipart resolver
                const params = new URLSearchParams();
                params.append('studentId', studentId);
                params.append('studentName', studentName);
                params.append('photoData', photoData);
                params.append('token', token);

                // Thêm các trường thông tin bổ sung
                const email = document.getElementById('email').value.trim();
                const phone = document.getElementById('phone').value.trim();
                const className = document.getElementById('className').value.trim();
                const major = document.getElementById('major').value.trim();

                if (email) params.append('email', email);
                if (phone) params.append('phone', phone);
                if (className) params.append('className', className);
                if (major) params.append('major', major);

                // Gửi tới đúng endpoint theo context path để tránh 404
                const submitUrl = contextPath + '/attendance/submit';
                // Submitting attendance data
                const response = await fetch(submitUrl, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8', 'Accept': 'application/json' },
                    credentials: 'same-origin',
                    body: params.toString()
                });

                let result;
                const contentType = response.headers.get('content-type') || '';
                if (contentType.includes('application/json')) {
                    result = await response.json();
                } else {
                    const text = await response.text();
                    throw new Error(`HTTP ${response.status}: ${text.substring(0, 300)}`);
                }
                
                if (result.success) {
                    showSuccess();
                    document.getElementById('attendanceForm').reset();
                    photoData = null;
                    document.getElementById('photoPreview').style.display = 'none';
                    document.getElementById('cameraPlaceholder').style.display = 'block';
                } else {
                    showError(result.message || 'Có lỗi xảy ra khi điểm danh.');
                }
                
            } catch (error) {
                console.error('Error:', error);
                showError(error.message || 'Có lỗi xảy ra khi kết nối với máy chủ.');
            } finally {
                showLoading(false);
            }
        });

        function showLoading(show) {
            document.getElementById('loading').style.display = show ? 'block' : 'none';
            document.getElementById('submitBtn').disabled = show;
        }

        function showSuccess() {
            document.getElementById('successMessage').style.display = 'block';
            document.getElementById('successMessage').classList.add('success-animation');
            document.getElementById('errorMessage').style.display = 'none';
            
            // Tự động quay về trang chủ sau 2 giây
            setTimeout(() => {
                window.location.href = contextPath + '/';
            }, 2000);
        }

        function showError(message) {
            document.getElementById('errorText').textContent = message;
            document.getElementById('errorMessage').style.display = 'block';
            document.getElementById('successMessage').style.display = 'none';
            
            setTimeout(() => {
                document.getElementById('errorMessage').style.display = 'none';
            }, 5000);
        }

        // Auto-focus on student ID field
        document.addEventListener('DOMContentLoaded', function() {
            document.getElementById('studentId').focus();
        });
    </script>
</body>
</html> 