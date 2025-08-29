<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Báo cáo điểm danh - ${session.sessionName}</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        .stats-card {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
        }
        .attendance-table th {
            background-color: #f8f9fa;
            border-top: none;
        }
        .status-present {
            color: #28a745;
        }
        .status-absent {
            color: #dc3545;
        }
        .status-late {
            color: #ffc107;
        }
        .photo-thumbnail {
            width: 50px;
            height: 50px;
            object-fit: cover;
            border-radius: 5px;
            cursor: pointer;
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
            </div>
        </div>
    </nav>

    <div class="container mt-4">
        <div class="row">
            <div class="col-12">
                <nav aria-label="breadcrumb">
                    <ol class="breadcrumb">
                        <li class="breadcrumb-item"><a href="<c:url value='/instructor/dashboard'/>">Dashboard</a></li>
                        <li class="breadcrumb-item"><a href="<c:url value='/instructor/session/${session.id}'/>">${session.sessionName}</a></li>
                        <li class="breadcrumb-item active">Báo cáo điểm danh</li>
                    </ol>
                </nav>
            </div>
        </div>

        <c:if test="${session != null}">
            <div class="row">
                <div class="col-12">
                    <div class="card">
                        <div class="card-header d-flex justify-content-between align-items-center">
                            <h4><i class="fas fa-chart-bar"></i> Báo cáo điểm danh - ${session.sessionName}</h4>
                            <a href="<c:url value='/instructor/session/${session.id}'/>" class="btn btn-secondary">
                                <i class="fas fa-arrow-left"></i> Quay lại
                            </a>
                        </div>
                        <div class="card-body">
                            <div class="row mb-4">
                                <div class="col-md-3">
                                    <div class="card stats-card">
                                        <div class="card-body text-center">
                                            <h3>${totalAttendance}</h3>
                                            <small>Tổng lượt điểm danh</small>
                                        </div>
                                    </div>
                                </div>
                                <div class="col-md-3">
                                    <div class="card bg-success text-white">
                                        <div class="card-body text-center">
                                            <h3>${records.stream().filter(r -> r.status == 'PRESENT').count()}</h3>
                                            <small>Có mặt</small>
                                        </div>
                                    </div>
                                </div>
                                <div class="col-md-3">
                                    <div class="card bg-warning text-white">
                                        <div class="card-body text-center">
                                            <h3>${records.stream().filter(r -> r.status == 'LATE').count()}</h3>
                                            <small>Đi muộn</small>
                                        </div>
                                    </div>
                                </div>
                                <div class="col-md-3">
                                    <div class="card bg-danger text-white">
                                        <div class="card-body text-center">
                                            <h3>${records.stream().filter(r -> r.status == 'ABSENT').count()}</h3>
                                            <small>Vắng mặt</small>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <div class="row mb-3">
                                <div class="col-12">
                                    <div class="d-flex justify-content-between align-items-center">
                                        <h5><i class="fas fa-list"></i> Danh sách điểm danh</h5>
                                    </div>
                                </div>
                            </div>

                            <c:if test="${not empty records}">
                                <div class="table-responsive">
                                    <table class="table table-striped attendance-table">
                                        <thead>
                                            <tr>
                                                <th>STT</th>
                                                <th>Mã số SV</th>
                                                <th>Họ tên</th>
                                                <th>Slot</th>
                                                <th>Thời gian điểm danh</th>
                                                <th>Trạng thái</th>
                                                <th>Ảnh</th>
                                                <th>Thiết bị</th>
                                                <th>IP</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <c:forEach var="record" items="${records}" varStatus="status">
                                                <tr>
                                                    <td>${status.index + 1}</td>
                                                    <td><strong>${record.studentIdNumber}</strong></td>
                                                    <td>${record.studentName}</td>
                                                    <td>
                                                        <span class="badge bg-primary">Slot ${record.slotId}</span>
                                                    </td>
                                                                                    <td>
                                    <c:choose>
                                        <c:when test="${record.attendanceTime != null}">
                                                                                            <fmt:formatDate value="${record.attendanceTimeAsDate}" pattern="dd/MM/yyyy HH:mm:ss"/>
                                        </c:when>
                                        <c:otherwise>N/A</c:otherwise>
                                    </c:choose>
                                </td>
                                                    <td>
                                                        <span class="status-${record.status.toLowerCase()}">
                                                            <c:choose>
                                                                <c:when test="${record.status == 'PRESENT'}">
                                                                    <i class="fas fa-check-circle"></i> Có mặt
                                                                </c:when>
                                                                <c:when test="${record.status == 'LATE'}">
                                                                    <i class="fas fa-clock"></i> Đi muộn
                                                                </c:when>
                                                                <c:when test="${record.status == 'ABSENT'}">
                                                                    <i class="fas fa-times-circle"></i> Vắng mặt
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <i class="fas fa-question-circle"></i> ${record.status}
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </span>
                                                    </td>
                                                    <td>
                                                        <c:if test="${not empty record.photoUrl}">
                                                            <img src="data:image/jpeg;base64,${record.photoUrl}" alt="Ảnh điểm danh" 
                                                                 class="photo-thumbnail" data-photo-url="data:image/jpeg;base64,${record.photoUrl}">
                                                        </c:if>
                                                        <c:if test="${empty record.photoUrl}">
                                                            <span class="text-muted">-</span>
                                                        </c:if>
                                                    </td>
                                                    <td>
                                                        <small class="text-muted">${record.deviceInfo}</small>
                                                    </td>
                                                    <td>
                                                        <code class="small">${record.ipAddress}</code>
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                        </tbody>
                                    </table>
                                </div>
                            </c:if>

                            <c:if test="${empty records}">
                                <div class="text-center py-5">
                                    <i class="fas fa-clipboard-list fa-3x text-muted mb-3"></i>
                                    <h5>Chưa có dữ liệu điểm danh</h5>
                                    <p class="text-muted">Chưa có sinh viên nào điểm danh trong phiên này.</p>
                                </div>
                            </c:if>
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

    <!-- Photo Modal -->
    <div class="modal fade" id="photoModal" tabindex="-1">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">Ảnh điểm danh</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body text-center">
                    <img id="photoModalImage" src="" alt="Ảnh điểm danh" class="img-fluid">
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        document.addEventListener('click', function(e) {
            var target = e.target;
            if (target && target.classList.contains('photo-thumbnail')) {
                var url = target.getAttribute('data-photo-url') || target.getAttribute('src');
                var imgEl = document.getElementById('photoModalImage');
                imgEl.src = url || '';
                new bootstrap.Modal(document.getElementById('photoModal')).show();
            }
        });
    </script>
</body>
</html> 