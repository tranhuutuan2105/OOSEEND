<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Lỗi điểm danh</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        .error-container {
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            background: linear-gradient(135deg, #ff6b6b 0%, #ee5a24 100%);
        }
        .error-card {
            background: white;
            border-radius: 15px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.2);
            overflow: hidden;
            max-width: 500px;
            width: 100%;
        }
        .error-header {
            background: linear-gradient(135deg, #ff6b6b 0%, #ee5a24 100%);
            color: white;
            padding: 30px;
            text-align: center;
        }
        .error-icon {
            font-size: 4rem;
            margin-bottom: 20px;
        }
        .error-body {
            padding: 30px;
        }
        .error-message {
            background-color: #f8f9fa;
            border-left: 4px solid #dc3545;
            padding: 15px;
            margin-bottom: 20px;
            border-radius: 5px;
        }
        .action-buttons {
            margin-top: 30px;
            text-align: center;
        }
        .btn-retry {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border: none;
            color: white;
            padding: 12px 30px;
            border-radius: 25px;
            text-decoration: none;
            display: inline-block;
            transition: transform 0.2s;
            margin-right: 10px;
        }
        .btn-retry:hover {
            transform: translateY(-2px);
            color: white;
            text-decoration: none;
        }
        .btn-home {
            background: #6c757d;
            border: none;
            color: white;
            padding: 12px 30px;
            border-radius: 25px;
            text-decoration: none;
            display: inline-block;
            transition: transform 0.2s;
        }
        .btn-home:hover {
            transform: translateY(-2px);
            color: white;
            text-decoration: none;
        }
        .troubleshooting {
            background-color: #e3f2fd;
            border-radius: 8px;
            padding: 20px;
            margin-top: 20px;
        }
        .troubleshooting h6 {
            color: #1976d2;
            margin-bottom: 15px;
        }
        .troubleshooting ul {
            margin-bottom: 0;
            padding-left: 20px;
        }
        .troubleshooting li {
            margin-bottom: 8px;
            color: #424242;
        }
    </style>
</head>
<body>
    <div class="error-container">
        <div class="error-card">
            <div class="error-header">
                <div class="error-icon">
                    <i class="fas fa-exclamation-triangle"></i>
                </div>
                <h2>Lỗi điểm danh</h2>
                <p class="mb-0">Đã xảy ra lỗi trong quá trình điểm danh</p>
            </div>
            
            <div class="error-body">
                <c:if test="${not empty error}">
                    <div class="error-message">
                        <i class="fas fa-exclamation-circle text-danger"></i>
                        <strong>Lỗi:</strong> ${error}
                    </div>
                </c:if>
                
                <c:if test="${empty error}">
                    <div class="error-message">
                        <i class="fas fa-exclamation-circle text-danger"></i>
                        <strong>Lỗi:</strong> Đã xảy ra lỗi không xác định trong quá trình điểm danh.
                    </div>
                </c:if>
                
                <div class="troubleshooting">
                    <h6><i class="fas fa-lightbulb"></i> Hướng dẫn khắc phục:</h6>
                    <ul>
                        <li>Kiểm tra lại kết nối internet</li>
                        <li>Đảm bảo mã QR còn hiệu lực và chưa được sử dụng</li>
                        <li>Thử quét lại mã QR</li>
                        <li>Kiểm tra thông tin sinh viên có chính xác không</li>
                        <li>Nếu vẫn gặp lỗi, vui lòng liên hệ giảng viên</li>
                    </ul>
                </div>
                
                <div class="action-buttons">
                    <a href="<c:url value='/student/classes'/>" class="btn-retry">
                        <i class="fas fa-camera"></i> Quay lại camera
                    </a>
                    <a href="javascript:history.back()" class="btn-retry">
                        <i class="fas fa-redo"></i> Thử lại
                    </a>
                    <a href="<c:url value='/'/>" class="btn-home">
                        <i class="fas fa-home"></i> Về trang chủ
                    </a>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Auto-redirect after 15 seconds
        setTimeout(function() {
            window.location.href = '<c:url value="/"/>';
        }, 15000);
        
        // Show countdown
        let countdown = 15;
        const countdownElement = document.createElement('div');
        countdownElement.className = 'text-center mt-3';
        countdownElement.innerHTML = '<small class="text-muted">Tự động chuyển về trang chủ sau <span id="countdown">15</span> giây</small>';
        document.querySelector('.action-buttons').appendChild(countdownElement);
        
        const countdownInterval = setInterval(function() {
            countdown--;
            document.getElementById('countdown').textContent = countdown;
            if (countdown <= 0) {
                clearInterval(countdownInterval);
            }
        }, 1000);
        
        // Add error logging
        console.error('Attendance Error:', '${error}');
    </script>
</body>
</html> 