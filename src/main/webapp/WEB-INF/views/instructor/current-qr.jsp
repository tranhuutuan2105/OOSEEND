<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>QR Code Hiện Tại - ${session.sessionName}</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        body {
            background: #f4f6f8;
            min-height: 100vh;
            color: #1f2d3d;
        }
        .qr-display-container {
            background: #ffffff;
            border-radius: 16px;
            box-shadow: 0 6px 18px rgba(0,0,0,0.08);
            overflow: hidden;
            max-width: 800px;
            margin: 0 auto;
        }
        .qr-header {
            background: #0d6efd;
            color: #ffffff;
            padding: 28px;
            text-align: center;
        }
        .qr-content {
            padding: 32px;
            text-align: center;
        }
        .qr-image {
            max-width: 400px;
            width: 100%;
            height: auto;
            border: 3px solid #0d6efd;
            border-radius: 12px;
            box-shadow: 0 8px 22px rgba(13,110,253,0.15);
        }
        .countdown-timer {
            background: #e9f2ff;
            border: 1px solid #cfe2ff;
            border-radius: 12px;
            padding: 12px 18px;
            margin: 16px 0 24px;
            font-size: 1.05rem;
            font-weight: 600;
            color: #084298;
        }
        .slot-info {
            background: #ffffff;
            border: 1px solid #e9ecef;
            border-radius: 12px;
            padding: 20px;
            margin: 16px 0 24px;
            text-align: left;
        }
        .status-badge {
            font-size: 0.95rem;
            padding: 6px 12px;
            border-radius: 999px;
        }
        .auto-refresh-indicator {
            position: fixed;
            top: 20px;
            right: 20px;
            background: #0d6efd;
            color: #ffffff;
            padding: 8px 12px;
            border-radius: 999px;
            font-size: 0.9rem;
            box-shadow: 0 6px 18px rgba(13,110,253,0.25);
            z-index: 1000;
        }
        .loading-overlay {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0,0,0,0.35);
            display: none;
            justify-content: center;
            align-items: center;
            z-index: 9999;
        }
        .loading-spinner {
            background: #ffffff;
            padding: 2rem;
            border-radius: 12px;
            box-shadow: 0 6px 18px rgba(0,0,0,0.1);
            text-align: center;
        }
        .next-slot-info {
            background: #f1f8ff;
            border: 1px solid #e0efff;
            border-radius: 10px;
            padding: 14px 16px;
            margin-top: 20px;
            text-align: left;
        }
        @media print {
            .no-print {
                display: none !important;
            }
            .qr-display-container {
                box-shadow: none;
                border: 2px solid #000;
            }
        }
    </style>
</head>
<body>
    <!-- Loading Overlay -->
    <div class="loading-overlay" id="loadingOverlay">
        <div class="loading-spinner">
            <div class="spinner-border text-primary" role="status">
                <span class="visually-hidden">Đang cập nhật...</span>
            </div>
            <p class="mt-2">Đang chuyển sang mã mới...</p>
        </div>
    </div>

    <!-- Auto-refresh Indicator removed as per request -->

    <nav class="navbar navbar-expand-lg navbar-dark bg-primary no-print">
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
                <nav aria-label="breadcrumb" class="no-print">
                    <ol class="breadcrumb">
                        <li class="breadcrumb-item"><a href="<c:url value='/instructor/dashboard'/>">Dashboard</a></li>
                        <li class="breadcrumb-item"><a href="<c:url value='/instructor/session/${session.id}'/>">${session.sessionName}</a></li>
                        <li class="breadcrumb-item active">QR Code Hiện Tại</li>
                    </ol>
                </nav>
            </div>
        </div>

        <c:if test="${error != null}">
            <div class="alert alert-danger">
                <i class="fas fa-exclamation-triangle"></i> ${error}
            </div>
        </c:if>

        <div class="qr-display-container">
            <div class="qr-header">
                <h2><i class="fas fa-qrcode me-3"></i>QR Code Hiện Tại</h2>
                <p class="mb-0">${session.sessionName}</p>
            </div>

            <div class="qr-content">
                <c:if test="${currentSlot != null}">
                    <span id="slotEndMs" data-ms="${currentSlot.endTimeAsDate != null ? currentSlot.endTimeAsDate.time : 0}" style="display:none"></span>
                    <!-- Current Code Info -->
                    <div class="slot-info">
                        <h4>Mã ${currentSlot.slotNumber}</h4>
                        <span class="badge bg-success status-badge">
                            <i class="fas fa-play-circle me-1"></i>Đang hoạt động
                        </span>
                        <div class="mt-2">
                            <strong>Thời gian:</strong> 
                            <fmt:formatDate value="${currentSlot.startTimeAsDate}" pattern="HH:mm"/> - 
                            <fmt:formatDate value="${currentSlot.endTimeAsDate}" pattern="HH:mm"/>
                        </div>
                        <div class="mt-2">
                            <strong>Sinh viên đã quét:</strong> 
                            <span class="text-primary fw-bold">${currentSlot.currentStudentCount}</span> / 
                            <span class="text-success fw-bold">${currentSlot.maxStudents}</span>
                            <div class="progress mt-1" style="height: 8px;">
                                <div class="progress-bar bg-success js-progress-bar" role="progressbar" 
                                     style="width: 0%"
                                     data-progress="${(currentSlot.currentStudentCount * 100) / currentSlot.maxStudents}"
                                     aria-valuenow="${currentSlot.currentStudentCount}" 
                                     aria-valuemin="0" 
                                     aria-valuemax="${currentSlot.maxStudents}">
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Countdown Timer -->
                    <div class="countdown-timer" id="countdownTimer">
                        <i class="fas fa-clock me-2"></i>
                        Còn lại: <span id="timeRemaining">Đang tính...</span>
                    </div>

                    <!-- QR Code Image -->
                    <div class="qr-image-container">
                        <c:if test="${qrCodeImage != null}">
                            <img src="data:image/png;base64,${qrCodeImage}" alt="QR Code" class="qr-image" id="qrImage">
                        </c:if>
                        <c:if test="${qrCodeImage == null}">
                            <div class="alert alert-warning">
                                <i class="fas fa-exclamation-triangle"></i> Không thể tạo mã QR
                            </div>
                        </c:if>
                    </div>

                    <!-- QR URL -->
                    <div class="mt-4">
                        <h6>URL mã QR:</h6>
                        <div class="input-group">
                            <input type="text" class="form-control" value="${qrCodeUrl}" readonly id="qrUrl">
                            <button class="btn btn-outline-primary" onclick="copyToClipboard()">
                                <i class="fas fa-copy"></i> Sao chép
                            </button>
                        </div>
                    </div>

                    <!-- Next Code Info -->
                    <c:if test="${nextSlot != null}">
                        <div class="next-slot-info">
                            <h6><i class="fas fa-arrow-right me-2"></i>Mã tiếp theo</h6>
                            <p class="mb-1"><strong>Mã ${nextSlot.slotNumber}</strong></p>
                            <p class="mb-0">
                                <fmt:formatDate value="${nextSlot.startTimeAsDate}" pattern="HH:mm"/> - 
                                <fmt:formatDate value="${nextSlot.endTimeAsDate}" pattern="HH:mm"/>
                            </p>
                        </div>
                    </c:if>

                </c:if>

                <c:if test="${currentSlot == null}">
                    <div class="alert alert-info">
                        <i class="fas fa-info-circle me-2"></i>
                        Hiện tại không có mã nào đang hoạt động. 
                        Vui lòng đợi đến khung giờ điểm danh tiếp theo.
                    </div>
                </c:if>
            </div>
        </div>

        <!-- Control Buttons -->
        <div class="text-center mt-4 no-print">
            <button class="btn btn-primary btn-lg me-3" onclick="refreshQR()">
                <i class="fas fa-sync-alt me-2"></i>Làm mới ngay
            </button>
            <a href="<c:url value='/instructor/session/${session.id}'/>" class="btn btn-outline-secondary btn-lg">
                <i class="fas fa-arrow-left me-2"></i>Quay lại
            </a>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        const sessionId = Number('${session.id}');
        function getCurrentSlotEndTimeMs(){
            const el = document.getElementById('slotEndMs');
            if (!el) return 0;
            const raw = el.getAttribute('data-ms') || '0';
            const ms = parseInt(raw, 10);
            return isNaN(ms) ? 0 : ms;
        }
        let timeRemaining = '';

        // Update countdown timer
        function updateCountdown() {
            const endMs = getCurrentSlotEndTimeMs();
            const labelEl = document.getElementById('timeRemaining');
            if (!labelEl) return;
            if (endMs > 0) {
                const now = Date.now();
                const distance = endMs - now;
                
                if (distance > 0) {
                    const minutes = Math.floor((distance % (1000 * 60 * 60)) / (1000 * 60));
                    const seconds = Math.floor((distance % (1000 * 60)) / 1000);
                    timeRemaining = `${minutes}:${seconds.toString().padStart(2, '0')}`;
                    labelEl.textContent = timeRemaining;
                    
                    // Auto refresh when time is up
                    if (distance <= 1000) {
                        showLoading();
                        setTimeout(() => {
                            window.location.reload();
                        }, 1000);
                    }
                } else {
                    timeRemaining = 'Hết thời gian';
                    labelEl.textContent = timeRemaining;
                    labelEl.style.color = '#dc3545';
                }
            } else {
                labelEl.textContent = '--:--';
            }
        }

        // Show loading overlay
        function showLoading() {
            document.getElementById('loadingOverlay').style.display = 'flex';
        }

        // Hide loading overlay
        function hideLoading() {
            document.getElementById('loadingOverlay').style.display = 'none';
        }

        // Refresh QR code
        function refreshQR() {
            showLoading();
            window.location.reload();
        }

        // Copy to clipboard
        function copyToClipboard() {
            const urlInput = document.getElementById('qrUrl');
            urlInput.select();
            urlInput.setSelectionRange(0, 99999);
            document.execCommand('copy');
            
            // Show feedback
            const button = event.target.closest('button');
            const originalText = button.innerHTML;
            button.innerHTML = '<i class="fas fa-check"></i> Đã sao chép';
            button.classList.remove('btn-outline-primary');
            button.classList.add('btn-success');
            
            setTimeout(() => {
                button.innerHTML = originalText;
                button.classList.remove('btn-success');
                button.classList.add('btn-outline-primary');
            }, 2000);
        }

        // Initialize timers
        document.addEventListener('DOMContentLoaded', function() {
            // Update countdown every second
            setInterval(updateCountdown, 1000);
            
            // Initial update
            updateCountdown();

            // Apply progress width from data-progress
            document.querySelectorAll('.js-progress-bar').forEach(function(el){
                const p = parseFloat(el.getAttribute('data-progress')) || 0;
                el.style.width = Math.max(0, Math.min(100, p)) + '%';
            });
        });

        // Hide loading when page is fully loaded
        window.addEventListener('load', function() {
            hideLoading();
        });
    </script>
</body>
</html>
