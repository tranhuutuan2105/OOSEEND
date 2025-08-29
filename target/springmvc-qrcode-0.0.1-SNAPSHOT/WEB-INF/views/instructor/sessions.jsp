<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Danh sách phiên điểm danh</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        .session-card {
            transition: transform 0.2s;
            border-left: 4px solid #007bff;
        }
        .session-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(0,0,0,0.1);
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
        .filter-section {
            background-color: #f8f9fa;
            border-radius: 8px;
            padding: 20px;
            margin-bottom: 20px;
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
                <a class="nav-link active" href="<c:url value='/instructor/sessions'/>">
                    <i class="fas fa-list me-1"></i>Danh sách phiên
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
                        <li class="breadcrumb-item active">Danh sách phiên điểm danh</li>
                    </ol>
                </nav>
            </div>
        </div>

        <div class="row">
            <div class="col-12">
                <div class="card">
                    <div class="card-header d-flex justify-content-between align-items-center">
                        <h4><i class="fas fa-list"></i> Danh sách phiên điểm danh</h4>
                        <a href="<c:url value='/instructor/session/create'/>" class="btn btn-primary">
                            <i class="fas fa-plus"></i> Tạo phiên mới
                        </a>
                    </div>
                    <div class="card-body">
                        <!-- Filter Section -->
                        <div class="filter-section">
                            <form method="GET" action="<c:url value='/instructor/sessions'/>" class="row g-3">
                                <div class="col-md-4">
                                    <label for="instructorId" class="form-label">Giảng viên</label>
                                    <input type="text" class="form-control" id="instructorId" name="instructorId" 
                                           value="${param.instructorId}" placeholder="Nhập mã giảng viên">
                                </div>
                                <div class="col-md-4">
                                    <label for="status" class="form-label">Trạng thái</label>
                                                                         <select class="form-select" id="status" name="status">
                                         <option value="">Tất cả</option>
                                         <option value="ACTIVE" ${param.status == 'ACTIVE' ? 'selected' : ''}>Đang hoạt động</option>
                                         <option value="COMPLETED" ${param.status == 'COMPLETED' ? 'selected' : ''}>Hoàn thành</option>
                                         <option value="UPCOMING" ${param.status == 'UPCOMING' ? 'selected' : ''}>Sắp bắt đầu</option>
                                     </select>
                                </div>
                                <div class="col-md-4">
                                    <label class="form-label">&nbsp;</label>
                                    <div class="d-grid">
                                        <button type="submit" class="btn btn-outline-primary">
                                            <i class="fas fa-search"></i> Lọc
                                        </button>
                                    </div>
                                </div>
                            </form>
                        </div>

                        <!-- Statistics -->
                        <jsp:useBean id="now" class="java.util.Date" />

                        <div class="row mb-4">
                            <div class="col-md-3">
                                <div class="card bg-primary text-white">
                                    <div class="card-body text-center">
                                        <h3>${sessions.size()}</h3>
                                        <small>Tổng số phiên</small>
                                    </div>
                                </div>
                            </div>
                            <div class="col-md-3">
                                <div class="card bg-success text-white">
                                    <div class="card-body text-center">
                                        <h3>${sessions.stream().filter(s -> s.status == 'ACTIVE').count()}</h3>
                                        <small>Đang hoạt động</small>
                                    </div>
                                </div>
                            </div>
                                                         <div class="col-md-3">
                                 <div class="card bg-warning text-white">
                                     <div class="card-body text-center">
                                         <h3>${sessions.stream().filter(s -> s.startTimeAsDate != null && s.startTimeAsDate.time > now.time).count()}</h3>
                                         <small>Sắp bắt đầu</small>
                                     </div>
                                 </div>
                             </div>
                            <div class="col-md-3">
                                <div class="card bg-secondary text-white">
                                    <div class="card-body text-center">
                                        <h3>${sessions.stream().filter(s -> s.status == 'COMPLETED').count()}</h3>
                                        <small>Hoàn thành</small>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Sessions List -->
                        <c:if test="${not empty sessions}">
                            <div class="row">
                                <c:forEach var="session" items="${sessions}">
                                    <div class="col-md-6 col-lg-4 mb-3">
                                        <div class="card session-card h-100">
                                            <div class="card-header">
                                                <div class="d-flex justify-content-between align-items-center">
                                                    <h6 class="mb-0">${session.sessionName}</h6>
                                                    <c:choose>
                                                        <c:when test="${session.startTimeAsDate != null && session.startTimeAsDate.time > now.time}">
                                                            <span class="badge bg-warning">UPCOMING</span>
                                                        </c:when>
                                                        <c:when test="${session.status == 'ACTIVE'}">
                                                            <span class="badge bg-success">ACTIVE</span>
                                                        </c:when>
                                                        <c:when test="${session.status == 'COMPLETED'}">
                                                            <span class="badge bg-secondary">COMPLETED</span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="badge bg-secondary">${session.status}</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </div>
                                            </div>
                                            <div class="card-body">
                                                <p><strong>Giảng viên:</strong> ${session.instructorId}</p>
                                                <p><strong>Thời gian:</strong><br>
                                                                                    <small class="text-muted">
                                    <c:choose>
                                        <c:when test="${session.startTime != null}">
                                            <fmt:formatDate value="${session.startTimeAsDate}" pattern="dd/MM/yyyy HH:mm"/>
                                        </c:when>
                                        <c:otherwise>N/A</c:otherwise>
                                    </c:choose> -
                                    <c:choose>
                                        <c:when test="${session.endTime != null}">
                                            <fmt:formatDate value="${session.endTimeAsDate}" pattern="dd/MM/yyyy HH:mm"/>
                                        </c:when>
                                        <c:otherwise>N/A</c:otherwise>
                                    </c:choose>
                                </small>
                                                </p>
                                                <p><strong>Thời lượng:</strong> ${session.totalDuration} phút (${session.slotDuration} giây/mã)</p>
                                                
                                                <div class="mt-3">
                                                    <div class="d-grid gap-2">
                                                        <a href="<c:url value='/instructor/session/${session.id}'/>" 
                                                           class="btn btn-primary btn-sm">
                                                            <i class="fas fa-eye"></i> Xem chi tiết
                                                        </a>
                                                        <c:if test="${session.startTimeAsDate != null && session.startTimeAsDate.time <= now.time}">
                                                            <a href="<c:url value='/instructor/session/${session.id}/current-qr'/>" 
                                                               class="btn btn-outline-primary btn-sm">
                                                                <i class="fas fa-qrcode"></i> Mã QR
                                                            </a>
                                                        </c:if>
                                                        <a href="<c:url value='/instructor/session/${session.id}/attendance'/>" 
                                                           class="btn btn-outline-success btn-sm">
                                                            <i class="fas fa-chart-bar"></i> Báo cáo
                                                        </a>
                                                    </div>
                                                </div>
                                            </div>
                                            <div class="card-footer text-muted">
                                                <small>
                                                    Tạo lúc: <c:choose>
                                    <c:when test="${session.createdAt != null}">
                                        <fmt:formatDate value="${session.createdAtAsDate}" pattern="dd/MM/yyyy HH:mm"/>
                                    </c:when>
                                    <c:otherwise>N/A</c:otherwise>
                                </c:choose>
                                                </small>
                                            </div>
                                        </div>
                                    </div>
                                </c:forEach>
                            </div>
                        </c:if>

                        <c:if test="${empty sessions}">
                            <div class="text-center py-5">
                                <i class="fas fa-calendar-times fa-3x text-muted mb-3"></i>
                                <h5>Không có phiên điểm danh nào</h5>
                                <p class="text-muted">
                                    <c:if test="${not empty param.instructorId}">
                                        Không tìm thấy phiên điểm danh cho giảng viên "${param.instructorId}".
                                    </c:if>
                                    <c:if test="${empty param.instructorId}">
                                        Chưa có phiên điểm danh nào được tạo.
                                    </c:if>
                                </p>
                                <a href="<c:url value='/instructor/session/create'/>" class="btn btn-primary">
                                    <i class="fas fa-plus"></i> Tạo phiên đầu tiên
                                </a>
                            </div>
                        </c:if>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Auto-submit form when status changes
        document.getElementById('status').addEventListener('change', function() {
            this.form.submit();
        });

        // Clear filters
        function clearFilters() {
            document.getElementById('instructorId').value = '';
            document.getElementById('status').value = '';
            document.querySelector('form').submit();
        }
    </script>
</body>
</html> 