<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quét mã QR - Hệ thống điểm danh</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        body {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            margin: 0;
            padding: 0;
        }
        
        .camera-container {
            position: relative;
            width: 100%;
            max-width: 600px;
            margin: 0 auto;
            background: #000;
            border-radius: 15px;
            overflow: hidden;
            box-shadow: 0 10px 30px rgba(0,0,0,0.3);
        }
        
        #video {
            width: 100%;
            height: auto;
            display: block;
        }
        
        .camera-overlay {
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            pointer-events: none;
        }
        
        .scan-area {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            width: 250px;
            height: 250px;
            border: 3px solid #28a745;
            border-radius: 15px;
            box-shadow: 0 0 0 9999px rgba(0, 0, 0, 0.5);
        }
        
        .scan-area::before {
            content: '';
            position: absolute;
            top: -3px;
            left: -3px;
            right: -3px;
            bottom: -3px;
            border: 2px solid transparent;
            border-radius: 15px;
            background: linear-gradient(45deg, #28a745, #20c997, #28a745) border-box;
            -webkit-mask: linear-gradient(#fff 0 0) padding-box, linear-gradient(#fff 0 0);
            -webkit-mask-composite: destination-out;
            mask: linear-gradient(#fff 0 0) padding-box, linear-gradient(#fff 0 0);
            mask-composite: exclude;
            animation: scan 2s linear infinite;
        }
        
        @keyframes scan {
            0% { background-position: 0% 0%; }
            100% { background-position: 200% 0%; }
        }
        
        .camera-controls {
            position: absolute;
            bottom: 20px;
            left: 50%;
            transform: translateX(-50%);
            display: flex;
            gap: 15px;
            z-index: 10;
        }
        
        .control-btn {
            width: 60px;
            height: 60px;
            border-radius: 50%;
            border: none;
            background: rgba(255, 255, 255, 0.9);
            color: #333;
            font-size: 20px;
            cursor: pointer;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .control-btn:hover {
            background: white;
            transform: scale(1.1);
        }
        
        .control-btn:active {
            transform: scale(0.95);
        }
        
        .header-section {
            background: rgba(255,255,255,0.1);
            backdrop-filter: blur(10px);
            border-radius: 20px;
            margin: 20px;
            padding: 20px;
            text-align: center;
        }
        
        .status-message {
            position: absolute;
            top: 20px;
            left: 50%;
            transform: translateX(-50%);
            background: rgba(0, 0, 0, 0.8);
            color: white;
            padding: 10px 20px;
            border-radius: 25px;
            font-size: 14px;
            z-index: 10;
        }
        
        .loading-overlay {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0,0,0,0.8);
            display: none;
            justify-content: center;
            align-items: center;
            z-index: 9999;
        }
        
        .loading-spinner {
            background: white;
            padding: 2rem;
            border-radius: 15px;
            text-align: center;
        }
        
        .error-message {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            background: rgba(220, 53, 69, 0.9);
            color: white;
            padding: 15px 25px;
            border-radius: 10px;
            text-align: center;
            z-index: 10;
            display: none;
        }
        
        .success-message {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            background: rgba(40, 167, 69, 0.9);
            color: white;
            padding: 15px 25px;
            border-radius: 10px;
            text-align: center;
            z-index: 10;
            display: none;
        }
    </style>
</head>
<body>
    <!-- Loading Overlay -->
    <div class="loading-overlay" id="loadingOverlay">
        <div class="loading-spinner">
            <div class="spinner-border text-primary" role="status">
                <span class="visually-hidden">Đang xử lý...</span>
            </div>
            <p class="mt-2">Đang xử lý mã QR...</p>
        </div>
    </div>

    <div class="container-fluid p-0">
        <!-- Header -->
        <div class="header-section">
            <h1 class="text-white mb-2">
                <i class="fas fa-qrcode me-3"></i>
                Quét mã QR điểm danh
            </h1>
            <p class="text-white-50 mb-0">
                Đưa camera vào khung hình để quét mã QR
            </p>
        </div>

        <!-- Camera Container -->
        <div class="camera-container">
            <video id="video" autoplay playsinline></video>
            
            <!-- Camera Overlay -->
            <div class="camera-overlay">
                <div class="scan-area"></div>
                <div class="status-message" id="statusMessage">
                    <i class="fas fa-camera me-2"></i>Đang khởi tạo camera...
                </div>
                <div class="error-message" id="errorMessage"></div>
                <div class="success-message" id="successMessage"></div>
            </div>
            
            <!-- Camera Controls -->
            <div class="camera-controls">
                <button class="control-btn" id="switchCamera" title="Chuyển camera">
                    <i class="fas fa-sync-alt"></i>
                </button>
                <button class="control-btn" id="captureBtn" title="Chụp ảnh">
                    <i class="fas fa-camera"></i>
                </button>
                <button class="control-btn" id="uploadBtn" title="Tải ảnh lên">
                    <i class="fas fa-upload"></i>
                </button>
            </div>
        </div>
    </div>

    <!-- Hidden file input for upload -->
    <input type="file" id="fileInput" accept="image/*" style="display: none;">

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/jsqr@1.4.0/dist/jsQR.js"></script>
    <script>
        const contextPath = '<%= request.getContextPath() %>';
        let stream = null;
        let currentFacingMode = 'environment'; // Start with back camera
        let isScanning = false;
        let jsQRLoaded = false;

        // DOM elements
        const video = document.getElementById('video');
        const statusMessage = document.getElementById('statusMessage');
        const errorMessage = document.getElementById('errorMessage');
        const successMessage = document.getElementById('successMessage');
        const loadingOverlay = document.getElementById('loadingOverlay');
        const switchCameraBtn = document.getElementById('switchCamera');
        const captureBtn = document.getElementById('captureBtn');
        const uploadBtn = document.getElementById('uploadBtn');
        const fileInput = document.getElementById('fileInput');

        // Initialize camera
        async function initCamera() {
            try {
                updateStatus('Đang khởi tạo camera...');
                
                if (stream) {
                    stream.getTracks().forEach(track => track.stop());
                }

                const constraints = {
                    video: {
                        facingMode: currentFacingMode,
                        width: { ideal: 1280 },
                        height: { ideal: 720 }
                    }
                };

                stream = await navigator.mediaDevices.getUserMedia(constraints);
                video.srcObject = stream;
                
                updateStatus('Camera sẵn sàng - Đưa mã QR vào khung hình');
                startScanning();
                
            } catch (error) {
                console.error('Camera error:', error);
                updateStatus('Không thể truy cập camera: ' + error.message);
                showError('Không thể truy cập camera. Vui lòng kiểm tra quyền truy cập.');
            }
        }

        // Update status message
        function updateStatus(message) {
            statusMessage.innerHTML = `<i class="fas fa-camera me-2"></i>${message}`;
        }

        // Show error message
        function showError(message) {
            errorMessage.textContent = message;
            errorMessage.style.display = 'block';
            setTimeout(() => {
                errorMessage.style.display = 'none';
            }, 3000);
        }

        // Show success message
        function showSuccess(message) {
            successMessage.textContent = message;
            successMessage.style.display = 'block';
            setTimeout(() => {
                successMessage.style.display = 'none';
            }, 2000);
        }

        // Show/hide loading
        function showLoading(show) {
            loadingOverlay.style.display = show ? 'flex' : 'none';
        }

        // Start QR scanning
        function startScanning() {
            if (isScanning) return;
            isScanning = true;
            
            const canvas = document.createElement('canvas');
            const context = canvas.getContext('2d');
            
            function scan() {
                if (!isScanning) return;
                
                try {
                    canvas.width = video.videoWidth;
                    canvas.height = video.videoHeight;
                    context.drawImage(video, 0, 0);
                    
                    const imageData = context.getImageData(0, 0, canvas.width, canvas.height);
                    const code = jsQR(imageData.data, imageData.width, imageData.height);
                    
                    if (code && code.data) {
                        handleQRCode(code.data);
                    }
                } catch (error) {
                    console.error('Scan error:', error);
                }
                
                requestAnimationFrame(scan);
            }
            
            scan();
        }

        // Stop scanning
        function stopScanning() {
            isScanning = false;
        }

        // Handle QR code data
        async function handleQRCode(data) {
            stopScanning();
            showLoading(true);
            
            try {
                const token = extractTokenFromData(data);
                if (token) {
                    showSuccess('Quét thành công! Đang chuyển hướng...');
                    
                    // Redirect to attendance form
                    setTimeout(() => {
                        window.location.href = contextPath + '/attendance/check-session?token=' + encodeURIComponent(token);
                    }, 1000);
                } else {
                    showError('Mã QR không hợp lệ');
                    setTimeout(() => {
                        startScanning();
                    }, 2000);
                }
            } catch (error) {
                console.error('QR processing error:', error);
                showError('Lỗi xử lý mã QR');
                setTimeout(() => {
                    startScanning();
                }, 2000);
            } finally {
                showLoading(false);
            }
        }

        // Extract token from QR data
        function extractTokenFromData(data) {
            const trimmed = (data || '').trim();
            if (!trimmed) return '';
            
            try {
                const url = new URL(trimmed, window.location.origin);
                const token = url.searchParams.get('token');
                if (token) return token;
            } catch (_) {}
            
            const match = trimmed.match(/(?:\?|&|#)token=([^&\s]+)/i) || trimmed.match(/token=([^&\s]+)/i);
            if (match && match[1]) return decodeURIComponent(match[1]);
            
            if (trimmed.length >= 12 && /^[A-Za-z0-9_-]+$/.test(trimmed)) return trimmed;
            return '';
        }

        // Process uploaded image
        async function processUploadedImage(file) {
            showLoading(true);
            
            try {
                const result = await processQRImage(file);
                if (result.success) {
                    showSuccess('Đọc thành công! Đang chuyển hướng...');
                    setTimeout(() => {
                        window.location.href = contextPath + '/attendance/check-session?token=' + encodeURIComponent(result.token);
                    }, 1000);
                } else {
                    showError(result.error);
                }
            } catch (error) {
                console.error('Error processing image:', error);
                showError('Lỗi xử lý ảnh: ' + error.message);
            } finally {
                showLoading(false);
            }
        }

        // Process QR image
        function processQRImage(file) {
            return new Promise((resolve, reject) => {
                const reader = new FileReader();
                reader.onload = function(e) {
                    const img = new Image();
                    img.onload = function() {
                        try {
                            const canvas = document.createElement('canvas');
                            const ctx = canvas.getContext('2d');
                            
                            const maxDim = 800;
                            const iw = img.naturalWidth || img.width;
                            const ih = img.naturalHeight || img.height;
                            const scale = Math.min(1, maxDim / Math.max(iw, ih));
                            const w = Math.max(1, Math.round(iw * scale));
                            const h = Math.max(1, Math.round(ih * scale));
                            
                            canvas.width = w;
                            canvas.height = h;
                            ctx.drawImage(img, 0, 0, w, h);

                            const imageData = ctx.getImageData(0, 0, w, h);
                            const code = jsQR(imageData.data, w, h);
                            
                            if (code && code.data) {
                                const token = extractTokenFromData(code.data);
                                if (token) {
                                    resolve({ success: true, token: token });
                                } else {
                                    resolve({ success: false, error: 'Không tìm thấy token trong ảnh QR.' });
                                }
                            } else {
                                resolve({ success: false, error: 'Không đọc được mã QR từ ảnh.' });
                            }
                        } catch (err) {
                            resolve({ success: false, error: 'Lỗi xử lý ảnh: ' + err.message });
                        }
                    };
                    img.onerror = () => resolve({ success: false, error: 'Không thể đọc ảnh.' });
                    img.src = e.target.result;
                };
                reader.onerror = () => resolve({ success: false, error: 'Không thể đọc file.' });
                reader.readAsDataURL(file);
            });
        }

        // Event listeners
        switchCameraBtn.addEventListener('click', () => {
            currentFacingMode = currentFacingMode === 'environment' ? 'user' : 'environment';
            initCamera();
        });

        captureBtn.addEventListener('click', () => {
            if (!stream) {
                showError('Camera chưa sẵn sàng');
                return;
            }
            
            const canvas = document.createElement('canvas');
            const context = canvas.getContext('2d');
            canvas.width = video.videoWidth;
            canvas.height = video.videoHeight;
            context.drawImage(video, 0, 0);
            
            canvas.toBlob((blob) => {
                const file = new File([blob], 'captured-qr.jpg', { type: 'image/jpeg' });
                processUploadedImage(file);
            }, 'image/jpeg');
        });

        uploadBtn.addEventListener('click', () => {
            fileInput.click();
        });

        fileInput.addEventListener('change', (event) => {
            const file = event.target.files[0];
            if (file) {
                processUploadedImage(file);
            }
        });

        // Initialize when page loads
        document.addEventListener('DOMContentLoaded', () => {
            // Check if jsQR is loaded
            if (typeof jsQR === 'function') {
                jsQRLoaded = true;
                initCamera();
            } else {
                // Load jsQR dynamically
                const script = document.createElement('script');
                script.src = 'https://cdn.jsdelivr.net/npm/jsqr@1.4.0/dist/jsQR.js';
                script.onload = () => {
                    jsQRLoaded = true;
                    initCamera();
                };
                script.onerror = () => {
                    showError('Không thể tải thư viện QR scanner');
                };
                document.head.appendChild(script);
            }
        });

        // Cleanup on page unload
        window.addEventListener('beforeunload', () => {
            if (stream) {
                stream.getTracks().forEach(track => track.stop());
            }
        });
    </script>
</body>
</html> 