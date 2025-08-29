package com.example.qrcode.model;

import java.time.LocalDateTime;
import java.time.ZoneId;
import java.util.Date;

public class QRCodeSlot {
    private Long id;
    private Long sessionId;
    private String token;
    private int slotNumber;
    private LocalDateTime startTime;
    private LocalDateTime endTime;
    private String status; // ACTIVE, EXPIRED, FULL
    private int maxStudents; // Số lượng sinh viên tối đa có thể quét
    private String qrCodeUrl;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    // Transient field for current student count
    private int currentStudentCount;

    // Constructors
    public QRCodeSlot() {}

    public QRCodeSlot(Long sessionId, String token, int slotNumber,
                     LocalDateTime startTime, LocalDateTime endTime) {
        this.sessionId = sessionId;
        this.token = token;
        this.slotNumber = slotNumber;
        this.startTime = startTime;
        this.endTime = endTime;
        this.status = "ACTIVE";
        this.maxStudents = 100; // Mặc định 100 sinh viên
        this.createdAt = LocalDateTime.now();
        this.updatedAt = LocalDateTime.now();
    }

    // Getters and Setters
    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Long getSessionId() {
        return sessionId;
    }

    public void setSessionId(Long sessionId) {
        this.sessionId = sessionId;
    }

    public String getToken() {
        return token;
    }

    public void setToken(String token) {
        this.token = token;
    }

    public int getSlotNumber() {
        return slotNumber;
    }

    public void setSlotNumber(int slotNumber) {
        this.slotNumber = slotNumber;
    }

    public LocalDateTime getStartTime() {
        return startTime;
    }

    public void setStartTime(LocalDateTime startTime) {
        this.startTime = startTime;
    }

    public LocalDateTime getEndTime() {
        return endTime;
    }

    public void setEndTime(LocalDateTime endTime) {
        this.endTime = endTime;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public int getMaxStudents() {
        return maxStudents;
    }

    public void setMaxStudents(int maxStudents) {
        this.maxStudents = maxStudents;
    }

    public String getQrCodeUrl() {
        return qrCodeUrl;
    }

    public void setQrCodeUrl(String qrCodeUrl) {
        this.qrCodeUrl = qrCodeUrl;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }

    public LocalDateTime getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(LocalDateTime updatedAt) {
        this.updatedAt = updatedAt;
    }

    public int getCurrentStudentCount() {
        return currentStudentCount;
    }

    public void setCurrentStudentCount(int currentStudentCount) {
        this.currentStudentCount = currentStudentCount;
    }

    public Date getStartTimeAsDate() {
        if (startTime != null) {
            return Date.from(startTime.atZone(ZoneId.systemDefault()).toInstant());
        }
        return null;
    }

    public Date getEndTimeAsDate() {
        if (endTime != null) {
            return Date.from(endTime.atZone(ZoneId.systemDefault()).toInstant());
        }
        return null;
    }

    public Date getCreatedAtAsDate() {
        if (createdAt != null) {
            return Date.from(createdAt.atZone(ZoneId.systemDefault()).toInstant());
        }
        return null;
    }

    public Date getUpdatedAtAsDate() {
        if (updatedAt != null) {
            return Date.from(updatedAt.atZone(ZoneId.systemDefault()).toInstant());
        }
        return null;
    }

    @Override
    public String toString() {
        return "QRCodeSlot{" +
                "id=" + id +
                ", sessionId=" + sessionId +
                ", token='" + token + '\'' +
                ", slotNumber=" + slotNumber +
                ", startTime=" + startTime +
                ", endTime=" + endTime +
                ", status='" + status + '\'' +
                ", maxStudents=" + maxStudents +
                ", qrCodeUrl='" + qrCodeUrl + '\'' +
                ", createdAt=" + createdAt +
                ", updatedAt=" + updatedAt +
                '}';
    }
}