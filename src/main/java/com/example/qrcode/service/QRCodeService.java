package com.example.qrcode.service;

import java.awt.Color;
import java.awt.Graphics2D;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.time.LocalDateTime;
import java.util.Base64;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import javax.imageio.ImageIO;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.example.qrcode.dao.QRCodeSlotDAO;
import com.example.qrcode.model.QRCodeSlot;
import com.google.zxing.BarcodeFormat;
import com.google.zxing.EncodeHintType;
import com.google.zxing.WriterException;
import com.google.zxing.common.BitMatrix;
import com.google.zxing.qrcode.QRCodeWriter;
import com.google.zxing.qrcode.decoder.ErrorCorrectionLevel;

@Service
public class QRCodeService {

    @Autowired
    private QRCodeSlotDAO qrCodeSlotDAO;

    public String generateToken() {
        return UUID.randomUUID().toString().replace("-", "");
    }

    public String generateQRCodeImage(String content, int width, int height) throws WriterException, IOException {
        QRCodeWriter qrCodeWriter = new QRCodeWriter();
        Map<EncodeHintType, Object> hints = new HashMap<>();
        hints.put(EncodeHintType.ERROR_CORRECTION, ErrorCorrectionLevel.H);
        hints.put(EncodeHintType.CHARACTER_SET, "UTF-8");
        hints.put(EncodeHintType.MARGIN, 2);

        BitMatrix bitMatrix = qrCodeWriter.encode(content, BarcodeFormat.QR_CODE, width, height, hints);

        BufferedImage image = new BufferedImage(width, height, BufferedImage.TYPE_INT_RGB);
        Graphics2D graphics = image.createGraphics();
        graphics.setColor(Color.WHITE);
        graphics.fillRect(0, 0, width, height);
        graphics.setColor(Color.BLACK);

        for (int x = 0; x < width; x++) {
            for (int y = 0; y < height; y++) {
                if (bitMatrix.get(x, y)) {
                    graphics.fillRect(x, y, 1, 1);
                }
            }
        }

        graphics.dispose();

        ByteArrayOutputStream baos = new ByteArrayOutputStream();
        ImageIO.write(image, "PNG", baos);
        byte[] imageBytes = baos.toByteArray();
        baos.close();

        return Base64.getEncoder().encodeToString(imageBytes);
    }

    public String generateQRCodeURL(String baseUrl, String token) {
        // Trỏ trực tiếp tới endpoint nội bộ kiểm tra phiên và chuyển form
        return baseUrl + "/attendance/check-session?token=" + token;
    }
    
    // Removed unused helper generateQRCodeImageForSlot

    public QRCodeSlot createQRCodeSlot(Long sessionId, int slotNumber, LocalDateTime startTime, LocalDateTime endTime, String baseUrl) {
        // Kiểm tra session có tồn tại không
        if (sessionId == null) {
            throw new RuntimeException("Session ID cannot be null");
        }

        String token = generateToken();
        QRCodeSlot slot = new QRCodeSlot(sessionId, token, slotNumber, startTime, endTime);
        slot.setQrCodeUrl(generateQRCodeURL(baseUrl, token));

        try {
            return qrCodeSlotDAO.createSlot(slot);
        } catch (Exception e) {
            throw new RuntimeException("Failed to create QR code slot: " + e.getMessage(), e);
        }
    }

    public boolean isTokenValid(String token) {
        return qrCodeSlotDAO.isTokenValid(token);
    }

    /**
     * Kiểm tra hiệu lực token với thời gian gia hạn (grace period) tính bằng giây.
     * Cho phép trễ một chút giữa lúc quét và lúc điều hướng tới form.
     */
    public boolean isTokenValidWithGrace(String token, int graceSeconds) {
        QRCodeSlot slot = getSlotByToken(token);
        if (slot == null) {
            return false;
        }
        LocalDateTime now = LocalDateTime.now();
        LocalDateTime endWithGrace = slot.getEndTime().plusSeconds(Math.max(0, graceSeconds));
        return "ACTIVE".equals(slot.getStatus())
                && now.isAfter(slot.getStartTime())
                && now.isBefore(endWithGrace);
    }

    public QRCodeSlot getSlotByToken(String token) {
        return qrCodeSlotDAO.getSlotByToken(token);
    }

    /**
     * Kiểm tra xem slot có còn chỗ cho sinh viên mới không
     */
    public boolean hasSlotCapacity(String token) {
        QRCodeSlot slot = getSlotByToken(token);
        if (slot == null) {
            return false;
        }
        return qrCodeSlotDAO.hasAvailableCapacity(slot.getId());
    }

    /**
     * Đếm số lượng sinh viên đã quét mã QR của slot này
     */
    public int getStudentCountForSlot(String token) {
        QRCodeSlot slot = getSlotByToken(token);
        if (slot == null) {
            return 0;
        }
        return qrCodeSlotDAO.getStudentCountBySlotId(slot.getId());
    }

    /**
     * Cập nhật trạng thái slot thành FULL khi đã đạt giới hạn sinh viên
     */
    public void updateSlotToFullIfNeeded(String token) {
        QRCodeSlot slot = getSlotByToken(token);
        if (slot != null) {
            qrCodeSlotDAO.updateSlotToFullIfNeeded(slot.getId());
        }
    }

    // Removed deprecated markSlotAsUsed

    public void markSlotAsExpired(String token) {
        qrCodeSlotDAO.updateSlotStatusByToken(token, "EXPIRED");
    }

    public List<QRCodeSlot> getExpiredSlots() {
        return qrCodeSlotDAO.getExpiredSlots();
    }

    public void cleanupExpiredSlots() {
        List<QRCodeSlot> expiredSlots = getExpiredSlots();
        for (QRCodeSlot slot : expiredSlots) {
            markSlotAsExpired(slot.getToken());
        }
    }

    public boolean isSlotActive(QRCodeSlot slot) {
        if (slot == null) {
			return false;
		}

        LocalDateTime now = LocalDateTime.now();
        return "ACTIVE".equals(slot.getStatus()) &&
               !now.isBefore(slot.getStartTime()) &&
               !now.isAfter(slot.getEndTime());
    }

    public boolean isSlotExpired(QRCodeSlot slot) {
        if (slot == null) {
			return true;
		}

        LocalDateTime now = LocalDateTime.now();
        return now.isAfter(slot.getEndTime());
    }

    public boolean isSlotFull(QRCodeSlot slot) {
        return slot != null && "FULL".equals(slot.getStatus());
    }

    // Removed deprecated isSlotUsed

    public QRCodeSlot getSlotById(Long id) {
        return qrCodeSlotDAO.getSlotById(id);
    }

    public List<QRCodeSlot> getSlotsBySessionId(Long sessionId) {
        return qrCodeSlotDAO.getSlotsBySessionId(sessionId);
    }

    public QRCodeSlot getCurrentActiveSlot(Long sessionId) {
        List<QRCodeSlot> slots = qrCodeSlotDAO.getActiveSlotsBySessionId(sessionId);
        LocalDateTime now = LocalDateTime.now();
        QRCodeSlot current = null;
        for (QRCodeSlot s : slots) {
            if (!now.isBefore(s.getStartTime()) && !now.isAfter(s.getEndTime())) {
                current = s;
                break;
            }
        }
        return current;
    }

    public QRCodeSlot getNextSlot(Long sessionId) {
        List<QRCodeSlot> slots = qrCodeSlotDAO.getActiveSlotsBySessionId(sessionId);
        LocalDateTime now = LocalDateTime.now();
        QRCodeSlot next = null;
        
        for (QRCodeSlot s : slots) {
            if (now.isBefore(s.getStartTime())) {
                next = s;
                break;
            }
        }
        return next;
    }
}