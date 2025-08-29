<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Điểm danh hôm nay - Hệ thống điểm danh QR Code</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        .status-present {
            color: #28a745;
            font-weight: 600;
        }
        .status-absent {
            color: #dc3545;
            font-weight: 600;
        }
        .status-late {
            color: #fd7e14;
            font-weight: 600;
        }
        .photo-thumbnail {
            width: 50px;
            height: 50px;
            object-fit: cover;
            border-radius: 5px;
            cursor: pointer;
            border: 2px solid #dee2e6;
        }
        .modal-image {
            max-width: 100%;
            max-height: 80vh;
        }
        .table th {
            background-color: #f8f9fa;
            color: #495057;
            font-weight: 600;
            border-bottom: 2px solid #dee2e6;
        }
        .table td {
            vertical-align: middle;
            color: #212529;
        }
        .badge {
            font-size: 0.85rem;
            padding: 0.5rem 0.75rem;
            font-weight: 600;
            text-shadow: 0 1px 2px rgba(0,0,0,0.3);
        }
        .badge.bg-success {
            background-color: #198754 !important;
            color: #ffffff !important;
            border: 1px solid #146c43;
        }
        .badge.bg-danger {
            background-color: #dc3545 !important;
            color: #ffffff !important;
            border: 1px solid #b02a37;
        }
        .badge.bg-warning {
            background-color: #fd7e14 !important;
            color: #ffffff !important;
            border: 1px solid #ca6702;
        }
        .card-title {
            font-weight: 700;
            font-size: 2rem;
        }
        .card-text {
            font-weight: 500;
            font-size: 1rem;
        }
        .text-muted {
            color: #6c757d !important;
            font-weight: 500;
        }
        .form-control {
            border: 2px solid #ced4da;
            font-weight: 500;
        }
        .form-control:focus {
            border-color: #0d6efd;
            box-shadow: 0 0 0 0.2rem rgba(13, 110, 253, 0.25);
        }
        .btn {
            font-weight: 500;
        }
        .breadcrumb-item.active {
            color: #0d6efd;
            font-weight: 600;
        }
        .navbar-brand {
            font-weight: 700;
        }
        .nav-link {
            font-weight: 500;
        }
    </style>
</head>
<body>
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
                <a class="nav-link" href="<c:url value='/instructor/session/create'/>">
                    <i class="fas fa-plus me-1"></i>Tạo phiên mới
                </a>
            </div>
        </div>
    </nav>

    <div class="container mt-4">
        <div class="row">
            <div class="col-12">
                <nav aria-label="breadcrumb">
                    <ol class="breadcrumb">
                        <li class="breadcrumb-item"><a href="<c:url value='/instructor/dashboard'/>">Dashboard</a></li>
                        <li class="breadcrumb-item active">Điểm danh theo ngày</li>
                    </ol>
                </nav>
            </div>
        </div>

        <div class="row mb-3 align-items-end">
            <div class="col-md-6">
                <h2 class="mb-0">
                    <i class="fas fa-calendar-day me-2"></i>
                    <c:choose>
                        <c:when test="${not empty selectedDate and not empty selectedSessionId}">
                            Điểm danh ngày ${selectedDate} - Phiên: 
                            <c:forEach items="${sessions}" var="session">
                                <c:if test="${session.id == selectedSessionId}">${session.sessionName}</c:if>
                            </c:forEach>
                        </c:when>
                        <c:otherwise>Điểm danh hôm nay - <fmt:formatDate value="<%= new java.util.Date() %>" pattern="dd/MM/yyyy"/></c:otherwise>
                    </c:choose>
                </h2>
            </div>
            <div class="col-md-6">
                <form class="row g-2 justify-content-md-end" method="get" action="<c:url value='/instructor/attendance-by-date'/>">
                    <div class="col-auto">
                        <label class="form-label small text-muted mb-1">Chọn ngày:</label>
                        <input type="date" class="form-control" name="date" value="${selectedDate}" required>
                    </div>
                    <div class="col-auto">
                        <label class="form-label small text-muted mb-1">Chọn phiên:</label>
                        <select class="form-control" name="sessionId" required>
                            <option value="">-- Chọn phiên --</option>
                            <c:forEach items="${sessions}" var="session">
                                <option value="${session.id}" ${selectedSessionId == session.id ? 'selected' : ''}>
                                    ${session.sessionName}
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="col-auto">
                        <label class="form-label small text-muted mb-1">&nbsp;</label>
                        <button type="submit" class="btn btn-primary d-block">
                            <i class="fas fa-filter me-1"></i>Lọc
                        </button>
                    </div>
                    <div class="col-auto">
                        <label class="form-label small text-muted mb-1">&nbsp;</label>
                        <a href="<c:url value='/instructor/today-attendance'/>" class="btn btn-outline-secondary d-block">
                            Hôm nay
                        </a>
                    </div>
                </form>
            </div>
        </div>

        <!-- Thống kê -->
        <div class="row mb-4">
            <div class="col-md-3">
                <div class="card bg-primary text-white">
                    <div class="card-body text-center">
                        <h4 class="card-title">${totalToday}</h4>
                        <p class="card-text">Tổng số điểm danh</p>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="card bg-success text-white">
                    <div class="card-body text-center">
                        <h4 class="card-title">${presentCount}</h4>
                        <p class="card-text">Có mặt</p>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="card bg-warning text-white">
                    <div class="card-body text-center">
                        <h4 class="card-title">${lateCount}</h4>
                        <p class="card-text">Đi muộn</p>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="card bg-danger text-white">
                    <div class="card-body text-center">
                        <h4 class="card-title">${absentCount}</h4>
                        <p class="card-text">Vắng mặt</p>
                    </div>
                </div>
            </div>
        </div>

        <!-- Danh sách điểm danh -->
        <div class="row">
            <div class="col-12">
                <div class="card">
                    <div class="card-header">
                        <h5 class="mb-0">
                            <i class="fas fa-list me-2"></i>
                            Danh sách điểm danh hôm nay
                        </h5>
                    </div>
                    <div class="card-body">
                        <c:if test="${empty todayRecords}">
                            <div class="text-center py-4">
                                <i class="fas fa-inbox fa-3x text-muted mb-3"></i>
                                <p class="text-muted">Chưa có điểm danh nào hôm nay</p>
                            </div>
                        </c:if>
                        
                        <c:if test="${not empty todayRecords}">
                            <div class="table-responsive">
                                <table class="table table-hover">
                                    <thead>
                                        <tr>
                                            <th>STT</th>
                                            <th>Mã SV</th>
                                            <th>Tên sinh viên</th>
                                            <th>Thời gian điểm danh</th>
                                            <th>Trạng thái</th>
                                            <th>Thông tin môn học</th>
                                            <th>Ảnh</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach items="${todayRecords}" var="record" varStatus="status">
                                            <tr>
                                                <td>${status.index + 1}</td>
                                                <td>
                                                    <strong>${record.studentIdNumber}</strong>
                                                </td>
                                                <td>${record.studentName}</td>
                                                <td>
                                                    <fmt:formatDate value="${record.attendanceTimeAsDate}" pattern="HH:mm:ss"/>
                                                </td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${record.status == 'PRESENT'}">
                                                            <span class="badge bg-success status-present">
                                                                <i class="fas fa-check-circle me-1"></i>Có mặt
                                                            </span>
                                                        </c:when>
                                                        <c:when test="${record.status == 'LATE'}">
                                                            <span class="badge bg-warning status-late">
                                                                <i class="fas fa-clock me-1"></i>Đi muộn
                                                            </span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="badge bg-danger status-absent">
                                                                <i class="fas fa-times-circle me-1"></i>Vắng mặt
                                                            </span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td>
                                                    <small class="text-muted">${record.notes}</small>
                                                </td>
                                                <td>
                                                    <c:if test="${not empty record.photoUrl}">
                                                        <img src="data:image/png;base64,${record.photoUrl}" 
                                                             alt="Ảnh điểm danh" 
                                                             class="photo-thumbnail" 
                                                             data-photo-url="${record.photoUrl}">
                                                    </c:if>
                                                    <c:if test="${empty record.photoUrl}">
                                                        <span class="text-muted">-</span>
                                                    </c:if>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </c:if>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Modal xem ảnh -->
    <div class="modal fade" id="photoModal" tabindex="-1">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">Ảnh điểm danh</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body text-center">
                    <img id="modalPhoto" src="" alt="Ảnh điểm danh" class="modal-image">
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Xử lý click vào ảnh để mở modal
        document.addEventListener('DOMContentLoaded', function() {
            document.querySelectorAll('.photo-thumbnail').forEach(function(img) {
                img.addEventListener('click', function() {
                    const photoUrl = this.getAttribute('data-photo-url');
                    if (photoUrl) {
                        document.getElementById('modalPhoto').src = 'data:image/png;base64,' + photoUrl;
                        new bootstrap.Modal(document.getElementById('photoModal')).show();
                    }
                });
            });
        });
    </script>
</body>
</html>
