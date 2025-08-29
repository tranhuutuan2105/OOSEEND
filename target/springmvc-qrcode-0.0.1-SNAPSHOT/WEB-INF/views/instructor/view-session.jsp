<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Chi tiết phiên điểm danh</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        .session-card {
            border-left: 4px solid #007bff;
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
        .action-buttons {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }
        .stats-card {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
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
                <a class="nav-link" href="<c:url value='/instructor/sessions'/>">
                    <i class="fas fa-list me-1"></i>Danh sách phiên
                </a>
            </div>
        </div>
    </nav>

    <div class="container mt-4">
        <div class="row">
            <c:if test="${param.warning == 'slots_failed'}">
                <div class="alert alert-warning">
                    <i class="fas fa-exclamation-triangle"></i>
                    Phiên đã được tạo nhưng gặp lỗi khi tạo QR slots. Bạn có thể thử tạo lại QR hoặc kiểm tra kết nối DB.
                </div>
            </c:if>
            <div class="col-12">
                <nav aria-label="breadcrumb">
                    <ol class="breadcrumb">
                        <li class="breadcrumb-item"><a href="<c:url value='/instructor/dashboard'/>">Dashboard</a></li>
                        <li class="breadcrumb-item active">Chi tiết phiên điểm danh</li>
                    </ol>
                </nav>
            </div>
        </div>

        <c:if test="${session != null}">
            <div class="row">
                <div class="col-md-8">
                    <div class="card session-card">
                        <div class="card-header">
                            <h4><i class="fas fa-calendar-alt"></i> ${session.sessionName}</h4>
                        </div>
                        <div class="card-body">
                            <div class="row">
                                <div class="col-md-6">
                                    <p><strong>Giảng viên:</strong> ${session.instructorId}</p>
                                    <p><strong>Thời gian bắt đầu:</strong> 
                                        <c:choose>
                                            <c:when test="${session.startTime != null}">
                                                <fmt:formatDate value="${session.startTimeAsDate}" pattern="dd/MM/yyyy HH:mm"/>
                                            </c:when>
                                            <c:otherwise>N/A</c:otherwise>
                                        </c:choose>
                                    </p>
                                    <p><strong>Thời gian kết thúc:</strong> 
                                        <c:choose>
                                            <c:when test="${session.endTime != null}">
                                                <fmt:formatDate value="${session.endTimeAsDate}" pattern="dd/MM/yyyy HH:mm"/>
                                            </c:when>
                                            <c:otherwise>N/A</c:otherwise>
                                        </c:choose>
                                    </p>
                                </div>
                                <div class="col-md-6">
                                    <p><strong>Tổng thời lượng:</strong> ${session.totalDuration} phút</p>
                                    <p><strong>Thời lượng mỗi mã:</strong> ${session.slotDuration} giây</p>
                                    <jsp:useBean id="now" class="java.util.Date" />
                                    <p><strong>Trạng thái:</strong> 
                                        <c:choose>
                                            <c:when test="${session.startTimeAsDate != null && session.startTimeAsDate.time > now.time}">
                                                <span class="text-warning"><i class="fas fa-clock"></i> Sắp bắt đầu</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="status-${session.status.toLowerCase()}">
                                                    <c:choose>
                                                        <c:when test="${session.status == 'ACTIVE'}">
                                                            <i class="fas fa-play-circle"></i> Đang hoạt động
                                                        </c:when>
                                                        <c:when test="${session.status == 'INACTIVE'}">
                                                            <i class="fas fa-pause-circle"></i> Tạm dừng
                                                        </c:when>
                                                        <c:when test="${session.status == 'COMPLETED'}">
                                                            <i class="fas fa-check-circle"></i> Hoàn thành
                                                        </c:when>
                                                        <c:otherwise>
                                                            <i class="fas fa-question-circle"></i> ${session.status}
                                                        </c:otherwise>
                                                    </c:choose>
                                                </span>
                                            </c:otherwise>
                                        </c:choose>
                                    </p>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="col-md-4">
                    <div class="card stats-card">
                        <div class="card-body text-center">
                            <h5><i class="fas fa-chart-bar"></i> Thống kê</h5>
                            <div class="row">
                                <div class="col-12">
                                    <h3>${totalAttendance}</h3>
                                    <small>Lượt điểm danh</small>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="row mt-4">
                <div class="col-12">
                    <div class="card">
                        <div class="card-header">
                            <h5><i class="fas fa-cogs"></i> Quản lý phiên</h5>
                        </div>
                        <div class="card-body">
                                                         <div class="action-buttons">
                                 <c:if test="${session.startTimeAsDate != null && session.startTimeAsDate.time <= now.time}">
                                     <a href="<c:url value='/instructor/session/${session.id}/current-qr'/>" 
                                        class="btn btn-primary">
                                         <i class="fas fa-qrcode"></i> QR Code Hiện Tại
                                     </a>
                                 </c:if>
                                 <a href="<c:url value='/instructor/session/${session.id}/attendance'/>" 
                                    class="btn btn-success">
                                     <i class="fas fa-list"></i> Xem điểm danh
                                 </a>
                                 <button class="btn btn-danger" onclick="deleteSession()">
                                     <i class="fas fa-trash"></i> Xóa phiên
                                 </button>
                                 <a href="<c:url value='/instructor/dashboard'/>" class="btn btn-secondary">
                                     <i class="fas fa-arrow-left"></i> Quay lại
                                 </a>
                             </div>
                        </div>
                    </div>
                </div>
            </div>
        </c:if>

        <c:if test="${session == null}">
            <div class="alert alert-danger">
                <i class="fas fa-exclamation-triangle"></i> Không tìm thấy phiên điểm danh.
            </div>
        </c:if>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function deleteSession() {
            if (confirm('Bạn có chắc chắn muốn xóa phiên điểm danh này? Hành động này không thể hoàn tác.')) {
                const form = document.createElement('form');
                form.method = 'POST';
                form.action = '<c:url value="/instructor/session/${session.id}/delete"/>';
                document.body.appendChild(form);
                form.submit();
            }
        }
    </script>
</body>
</html> 