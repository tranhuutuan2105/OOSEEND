<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>QR Attendance System - Home</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet" crossorigin="anonymous">
    <style>
        body {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            font-family: Arial, sans-serif;
        }
        .hero-section {
            padding: 80px 0;
            color: white;
            text-align: center;
        }
        .hero-title {
            font-size: 3rem;
            font-weight: bold;
            margin-bottom: 20px;
        }
        .hero-subtitle {
            font-size: 1.2rem;
            margin-bottom: 40px;
            opacity: 0.9;
        }
        .action-cards {
            padding: 40px 0;
        }
        .action-card {
            background: white;
            border-radius: 15px;
            padding: 30px;
            text-align: center;
            box-shadow: 0 10px 30px rgba(0,0,0,0.1);
            transition: transform 0.3s ease;
            height: 100%;
        }
        .action-card:hover {
            transform: translateY(-5px);
        }
        .action-icon {
            font-size: 3rem;
            margin-bottom: 20px;
        }
        .instructor-icon {
            color: #007bff;
        }
        .student-icon {
            color: #28a745;
        }
        .btn-custom {
            padding: 12px 30px;
            border-radius: 25px;
            font-weight: 600;
            text-decoration: none;
            display: inline-block;
            transition: all 0.3s ease;
        }
        .btn-instructor {
            background: linear-gradient(135deg, #007bff 0%, #0056b3 100%);
            color: white;
            border: none;
        }
        .btn-instructor:hover {
            color: white;
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0,123,255,0.3);
        }
        .btn-student {
            background: linear-gradient(135deg, #28a745 0%, #1e7e34 100%);
            color: white;
            border: none;
        }
        .btn-student:hover {
            color: white;
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(40,167,69,0.3);
        }
        .footer {
            background: rgba(255,255,255,0.1);
            color: white;
            text-align: center;
            padding: 20px 0;
            margin-top: 40px;
        }
    </style>
</head>
<body>
    <div class="hero-section">
        <div class="container">
            <div class="hero-title">
                <i class="fas fa-qrcode me-3"></i>
                QR Attendance System
            </div>
            <div class="hero-subtitle">
                Hệ thống điểm danh thông minh sử dụng mã QR
            </div>
        </div>
    </div>

    <div class="action-cards">
        <div class="container">
            <div class="row justify-content-center">
                <div class="col-md-5 mb-4">
                    <div class="action-card">
                        <div class="action-icon instructor-icon">
                            <i class="fas fa-chalkboard-teacher"></i>
                        </div>
                        <h4>Giảng viên</h4>
                        <p class="text-muted mb-4">
                            Quản lý phiên điểm danh, tạo mã QR và xem báo cáo
                        </p>
                        <a href="<%= request.getContextPath() %>/login" class="btn-custom btn-instructor">
                            <i class="fas fa-sign-in-alt me-2"></i>
                            Đăng nhập
                        </a>
                    </div>
                </div>
                
                <div class="col-md-5 mb-4">
                    <div class="action-card">
                        <div class="action-icon student-icon">
                            <i class="fas fa-qrcode"></i>
                        </div>
                        <h4>Sinh viên</h4>
                        <p class="text-muted mb-4">
                            Quét mã QR để điểm danh nhanh chóng
                        </p>
                        <a href="<%= request.getContextPath() %>/student/classes" class="btn-custom btn-student">
                            <i class="fas fa-camera me-2"></i>
                            Mở camera QR
                        </a>
                        <div class="mt-2">
                            <small class="text-muted">
                                <i class="fas fa-info-circle me-1"></i>Không cần đăng nhập
                            </small>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="footer">
        <div class="container">
            <p class="mb-0">
                <i class="fas fa-code me-2"></i>
                QR Attendance System v1.0 | 
                <i class="fas fa-calendar me-2"></i>
                <%= new java.util.Date() %>
            </p>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js" crossorigin="anonymous"></script>
</body>
</html>
