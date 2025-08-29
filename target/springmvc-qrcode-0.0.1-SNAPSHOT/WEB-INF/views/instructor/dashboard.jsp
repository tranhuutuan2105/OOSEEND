<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - Hệ thống điểm danh QR Code</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        .card-hover:hover {
            transform: translateY(-5px);
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
            transition: all 0.3s ease;
        }
        .status-active {
            color: #28a745;
        }
        .status-inactive {
            color: #dc3545;
        }
        .status-completed {
            color: #6c757d;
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
                <a class="nav-link" href="<c:url value='/instructor/session/create'/>">
                    <i class="fas fa-plus me-1"></i>Tạo phiên mới
                </a>
                <a class="nav-link" href="<c:url value='/instructor/sessions'/>">
                    <i class="fas fa-list me-1"></i>Danh sách phiên
                </a>
                <div class="nav-item dropdown">
                    <a class="nav-link dropdown-toggle" href="#" id="userDropdown" role="button" data-bs-toggle="dropdown">
                        <i class="fas fa-user me-1"></i>${sessionScope.instructorUsername}
                    </a>
                    <ul class="dropdown-menu dropdown-menu-end">
                        <li><span class="dropdown-item-text text-muted">
                            <i class="fas fa-id-badge me-2"></i>${sessionScope.instructorRole}
                        </span></li>
                        <li><hr class="dropdown-divider"></li>
                        <li><a class="dropdown-item" href="<c:url value='/login/logout'/>">
                            <i class="fas fa-sign-out-alt me-2"></i>Đăng xuất
                        </a></li>
                    </ul>
                </div>
            </div>
        </div>
    </nav>

    <div class="container mt-4">
        <div class="row">
            <div class="col-12">
                <h2 class="mb-4">
                    <i class="fas fa-tachometer-alt me-2"></i>
                    Dashboard
                </h2>
            </div>
        </div>

        <!-- Thống kê tổng quan -->
        <c:set var="activeCount" value="${activeSessions != null ? activeSessions.size() : 0}" />
        <c:set var="upcomingCount" value="${upcomingSessions != null ? upcomingSessions.size() : 0}" />
        <c:set var="completedCount" value="${completedSessions != null ? completedSessions.size() : 0}" />

        <div class="row mb-4">
            <div class="col-md-3">
                <div class="card bg-primary text-white card-hover">
                    <div class="card-body">
                        <div class="d-flex justify-content-between">
                            <div>
                                <h4 class="card-title">${activeCount}</h4>
                                <p class="card-text">Phiên đang hoạt động</p>
                            </div>
                            <div class="align-self-center">
                                <i class="fas fa-play-circle fa-2x"></i>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <a href="<c:url value='/instructor/today-attendance'/>" class="text-decoration-none">
                <div class="card bg-success text-white card-hover" style="cursor: pointer;">
                    <div class="card-body">
                        <div class="d-flex justify-content-between">
                            <div>
                                <h4 class="card-title">${todayAttendance != null ? todayAttendance : 0}</h4>
                                <p class="card-text">Sinh viên đã điểm danh hôm nay</p>
                            </div>
                            <div class="align-self-center">
                                <i class="fas fa-users fa-2x"></i>
                            </div>
                        </div>
                    </div>
                </div>
                </a>
            </div>
            <div class="col-md-3">
                <div class="card bg-warning text-white card-hover">
                    <div class="card-body">
                        <div class="d-flex justify-content-between">
                            <div>
                                <h4 class="card-title">${upcomingCount}</h4>
                                <p class="card-text">Phiên sắp bắt đầu</p>
                            </div>
                            <div class="align-self-center">
                                <i class="fas fa-clock fa-2x"></i>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="card bg-secondary text-white card-hover">
                    <div class="card-body">
                        <div class="d-flex justify-content-between">
                            <div>
                                <h4 class="card-title">${completedCount}</h4>
                                <p class="card-text">Phiên hoàn thành</p>
                            </div>
                            <div class="align-self-center">
                                <i class="fas fa-flag-checkered fa-2x"></i>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Danh sách phiên đang hoạt động -->
        <div class="row">
            <div class="col-12">
                <div class="card">
                    <div class="card-header">
                        <h5 class="mb-0">
                            <i class="fas fa-list me-2"></i>
                            Phiên đang hoạt động
                        </h5>
                    </div>
                    <div class="card-body">
                        <c:if test="${empty activeSessions}">
                            <div class="text-center py-4">
                                <i class="fas fa-inbox fa-3x text-muted mb-3"></i>
                                <p class="text-muted">Chưa có phiên nào đang hoạt động</p>
                                <a href="<c:url value='/instructor/session/create'/>" class="btn btn-primary">
                                    <i class="fas fa-plus me-1"></i>Tạo phiên mới
                                </a>
                            </div>
                        </c:if>
                        
                        <c:if test="${not empty activeSessions}">
                            <div class="table-responsive">
                                <table class="table table-hover">
                                    <thead>
                                        <tr>
                                            <th>Tên phiên</th>
                                            <th>Giảng viên</th>
                                            <th>Thời gian bắt đầu</th>
                                            <th>Thời gian kết thúc</th>
                                            <th>Trạng thái</th>
                                            <th>Thao tác</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach items="${activeSessions}" var="session">
                                            <tr>
                                                <td>
                                                    <strong>${session.sessionName}</strong>
                                                </td>
                                                <td>${session.instructorId}</td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${session.startTime != null}">
                                                            <fmt:formatDate value="${session.startTimeAsDate}" pattern="dd/MM/yyyy HH:mm"/>
                                                        </c:when>
                                                        <c:otherwise>N/A</c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${session.endTime != null}">
                                                            <fmt:formatDate value="${session.endTimeAsDate}" pattern="dd/MM/yyyy HH:mm"/>
                                                        </c:when>
                                                        <c:otherwise>N/A</c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td>
                                                    <span class="badge bg-success status-active">
                                                        <i class="fas fa-circle me-1"></i>${session.status}
                                                    </span>
                                                </td>
                                                <td>
                                                    <div class="btn-group" role="group">
                                                        <a href="<c:url value='/instructor/session/${session.id}/current-qr'/>" class="btn btn-sm btn-primary" title="QR Code Hiện Tại">
                                                            <i class="fas fa-qrcode"></i>
                                                        </a>
                                                        <a href="<c:url value='/instructor/session/${session.id}'/>" class="btn btn-sm btn-outline-primary" title="Xem chi tiết">
                                                            <i class="fas fa-eye"></i>
                                                        </a>
                                                        <a href="<c:url value='/instructor/session/${session.id}/attendance'/>" class="btn btn-sm btn-outline-info" title="Xem điểm danh">
                                                            <i class="fas fa-users"></i>
                                                        </a>
                                                    </div>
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

        <!-- Danh sách phiên sắp bắt đầu -->
        <div class="row mt-4">
            <div class="col-12">
                <div class="card">
                    <div class="card-header">
                        <h5 class="mb-0">
                            <i class="fas fa-clock me-2"></i>
                            Phiên sắp bắt đầu
                        </h5>
                    </div>
                    <div class="card-body">
                        <c:if test="${empty upcomingSessions}">
                            <div class="text-center py-4">
                                <i class="fas fa-inbox fa-3x text-muted mb-3"></i>
                                <p class="text-muted">Không có phiên sắp bắt đầu</p>
                            </div>
                        </c:if>

                        <c:if test="${not empty upcomingSessions}">
                            <div class="table-responsive">
                                <table class="table table-hover">
                                    <thead>
                                        <tr>
                                            <th>Tên phiên</th>
                                            <th>Giảng viên</th>
                                            <th>Thời gian bắt đầu</th>
                                            <th>Thời gian kết thúc</th>
                                            <th>Trạng thái</th>
                                            <th>Thao tác</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach items="${upcomingSessions}" var="session">
                                            <tr>
                                                <td>
                                                    <strong>${session.sessionName}</strong>
                                                </td>
                                                <td>${session.instructorId}</td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${session.startTime != null}">
                                                            <fmt:formatDate value="${session.startTimeAsDate}" pattern="dd/MM/yyyy HH:mm"/>
                                                        </c:when>
                                                        <c:otherwise>N/A</c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${session.endTime != null}">
                                                            <fmt:formatDate value="${session.endTimeAsDate}" pattern="dd/MM/yyyy HH:mm"/>
                                                        </c:when>
                                                        <c:otherwise>N/A</c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td>
                                                    <span class="badge bg-secondary">
                                                        <i class="fas fa-clock me-1"></i>UPCOMING
                                                    </span>
                                                </td>
                                                <td>
                                                    <div class="btn-group" role="group">
                                                        <a href="<c:url value='/instructor/session/${session.id}'/>" class="btn btn-sm btn-outline-primary" title="Xem chi tiết">
                                                            <i class="fas fa-eye"></i>
                                                        </a>
                                                    </div>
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

        <!-- Danh sách phiên đã hoàn thành -->
        <div class="row mt-4">
            <div class="col-12">
                <div class="card">
                    <div class="card-header">
                        <h5 class="mb-0">
                            <i class="fas fa-flag-checkered me-2"></i>
                            Phiên đã hoàn thành
                        </h5>
                    </div>
                    <div class="card-body">
                        <c:if test="${empty completedSessions}">
                            <div class="text-center py-4">
                                <i class="fas fa-inbox fa-3x text-muted mb-3"></i>
                                <p class="text-muted">Chưa có phiên nào hoàn thành</p>
                            </div>
                        </c:if>

                        <c:if test="${not empty completedSessions}">
                            <div class="table-responsive">
                                <table class="table table-hover">
                                    <thead>
                                        <tr>
                                            <th>Tên phiên</th>
                                            <th>Giảng viên</th>
                                            <th>Bắt đầu</th>
                                            <th>Kết thúc</th>
                                            <th>Trạng thái</th>
                                            <th>Thao tác</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach items="${completedSessions}" var="session">
                                            <tr>
                                                <td><strong>${session.sessionName}</strong></td>
                                                <td>${session.instructorId}</td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${session.startTime != null}">
                                                            <fmt:formatDate value="${session.startTimeAsDate}" pattern="dd/MM/yyyy HH:mm"/>
                                                        </c:when>
                                                        <c:otherwise>N/A</c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${session.endTime != null}">
                                                            <fmt:formatDate value="${session.endTimeAsDate}" pattern="dd/MM/yyyy HH:mm"/>
                                                        </c:when>
                                                        <c:otherwise>N/A</c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td>
                                                    <span class="badge bg-secondary">
                                                        <i class="fas fa-check-circle me-1"></i>COMPLETED
                                                    </span>
                                                </td>
                                                <td>
                                                    <div class="btn-group" role="group">
                                                        <a href="<c:url value='/instructor/session/${session.id}/attendance'/>" class="btn btn-sm btn-outline-success" title="Xem điểm danh">
                                                            <i class="fas fa-users"></i>
                                                        </a>
                                                    </div>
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

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Auto refresh every 30 seconds
        setTimeout(function() {
            location.reload();
        }, 30000);
    </script>
</body>
</html> 