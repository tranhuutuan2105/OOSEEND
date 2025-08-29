package com.example.qrcode.model;

import java.time.LocalDateTime;
import java.time.ZoneId;
import java.util.Date;

public class AttendanceSession {
    private Long id;
    private String sessionName;
    private String instructorId;
    private LocalDateTime startTime;
    private LocalDateTime endTime;
    private int totalDuration; // in minutes
    private int slotDuration; // in seconds
    private String status; // ACTIVE, INACTIVE, COMPLETED
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    // Constructors
    public AttendanceSession() {}

    public AttendanceSession(String sessionName, String instructorId, LocalDateTime startTime,
                           LocalDateTime endTime, int totalDuration, int slotDuration) {
        this.sessionName = sessionName;
        this.instructorId = instructorId;
        this.startTime = startTime;
        this.endTime = endTime;
        this.totalDuration = totalDuration;
        this.slotDuration = slotDuration;
        this.status = "ACTIVE";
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

    public String getSessionName() {
        return sessionName;
    }

    public void setSessionName(String sessionName) {
        this.sessionName = sessionName;
    }

    public String getInstructorId() {
        return instructorId;
    }

    public void setInstructorId(String instructorId) {
        this.instructorId = instructorId;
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

    public int getTotalDuration() {
        return totalDuration;
    }

    public void setTotalDuration(int totalDuration) {
        this.totalDuration = totalDuration;
    }

    public int getSlotDuration() {
        return slotDuration;
    }

    public void setSlotDuration(int slotDuration) {
        this.slotDuration = slotDuration;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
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
        return "AttendanceSession{" +
                "id=" + id +
                ", sessionName='" + sessionName + '\'' +
                ", instructorId='" + instructorId + '\'' +
                ", startTime=" + startTime +
                ", endTime=" + endTime +
                ", totalDuration=" + totalDuration +
                ", slotDuration=" + slotDuration +
                ", status='" + status + '\'' +
                ", createdAt=" + createdAt +
                ", updatedAt=" + updatedAt +
                '}';
    }
}