package com.example.qrcode.service;

import java.time.LocalDateTime;
import java.util.List;

import javax.servlet.http.HttpServletRequest;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.example.qrcode.dao.AttendanceRecordDAO;
import com.example.qrcode.dao.AttendanceSessionDAO;
import com.example.qrcode.dao.StudentDAO;
import com.example.qrcode.model.AttendanceRecord;
import com.example.qrcode.model.AttendanceSession;
import com.example.qrcode.model.QRCodeSlot;
import com.example.qrcode.model.Student;

@Service
public class AttendanceService {

    @Autowired
    private AttendanceSessionDAO attendanceSessionDAO;

    @Autowired
    private AttendanceRecordDAO attendanceRecordDAO;

    @Autowired
    private StudentDAO studentDAO;

    @Autowired
    private QRCodeService qrCodeService;

    public AttendanceSession createSession(AttendanceSession session) {
        try {
            AttendanceSession createdSession = attendanceSessionDAO.createSession(session);

            // Kiểm tra session đã được tạo thành công
            if (createdSession == null || createdSession.getId() == null) {
                throw new RuntimeException("Failed to create session - session ID is null");
            }

            // Verify session exists in database
            AttendanceSession verifySession = attendanceSessionDAO.getSessionById(createdSession.getId());
            if (verifySession == null) {
                throw new RuntimeException("Session was not properly saved to database");
            }

            return createdSession;
        } catch (Exception e) {
            throw new RuntimeException("Failed to create attendance session: " + e.getMessage(), e);
        }
    }

    @Transactional
    public void createAllSlotsForSession(AttendanceSession session, String baseUrl) {
        LocalDateTime currentTime = session.getStartTime();
        int slotNumber = 1;
        while (currentTime.isBefore(session.getEndTime())) {
            // slotDuration hiện được tính theo giây để hỗ trợ 30s/slot
            LocalDateTime slotEndTime = currentTime.plusSeconds(session.getSlotDuration());
            if (slotEndTime.isAfter(session.getEndTime())) {
                slotEndTime = session.getEndTime();
            }
            qrCodeService.createQRCodeSlot(session.getId(), slotNumber, currentTime, slotEndTime, baseUrl);
            currentTime = slotEndTime;
            slotNumber++;
        }
    }

    public AttendanceSession getSessionById(Long sessionId) {
        return attendanceSessionDAO.getSessionById(sessionId);
    }

    public List<AttendanceSession> getSessionsByInstructor(String instructorId) {
        return attendanceSessionDAO.getSessionsByInstructor(instructorId);
    }

    public List<AttendanceSession> getActiveSessions() {
        try {
            return attendanceSessionDAO.getActiveSessions(LocalDateTime.now());
        } catch (Exception e) {
            throw new RuntimeException("Database error: " + e.getMessage(), e);
        }
    }

    public AttendanceRecord markAttendance(String token, String studentId, String studentName,
                                         String photoUrl, HttpServletRequest request) {
        // Validate token with a small grace period to allow time between scan and submit
        boolean withinGrace = qrCodeService.isTokenValidWithGrace(token, 15);
        if (!qrCodeService.isTokenValid(token) && !withinGrace) {
            throw new RuntimeException("Invalid or expired token");
        }

        QRCodeSlot slot = qrCodeService.getSlotByToken(token);
        if (slot == null) {
            throw new RuntimeException("QR code slot not found");
        }

        // Check if slot is active; allow if still within grace period
        if (!qrCodeService.isSlotActive(slot) && !withinGrace) {
            throw new RuntimeException("QR code slot is not active");
        }

        // Check if slot is full
        if (qrCodeService.isSlotFull(slot)) {
            throw new RuntimeException("QR code slot is full (maximum students reached)");
        }

        // Check if slot has available capacity
        if (!qrCodeService.hasSlotCapacity(token)) {
            throw new RuntimeException("QR code slot has reached maximum capacity");
        }

        // Check if student already attended this slot
        Student student = studentDAO.getStudentByStudentId(studentId);
        if (student == null) {
            throw new RuntimeException("Student not found");
        }

        if (attendanceRecordDAO.hasStudentAttendedSlot(student.getId(), slot.getId())) {
            throw new RuntimeException("Student already attended this slot");
        }

        // Create attendance record
        AttendanceRecord record = new AttendanceRecord(
            slot.getSessionId(),
            slot.getId(),
            student.getId(),
            studentName,
            studentId,
            LocalDateTime.now()
        );

        // Mark LATE if after 10 minutes from session start
        AttendanceSession session = attendanceSessionDAO.getSessionById(slot.getSessionId());
        if (session != null) {
            LocalDateTime lateCutoff = session.getStartTime().plusMinutes(10);
            if (record.getAttendanceTime().isAfter(lateCutoff)) {
                record.setStatus("LATE");
            }
        }

        // Set additional information (ảnh lưu base64 tạm thời)
        record.setPhotoUrl(photoUrl != null && photoUrl.length() > 4000 ? photoUrl.substring(0, 4000) : photoUrl);
        record.setDeviceInfo(getDeviceInfo(request));
        record.setIpAddress(getClientIpAddress(request));
        record.setLocation(""); // Can be enhanced with GPS location

        // Save record
        record = attendanceRecordDAO.createRecord(record);

        // Update slot status to FULL if needed
        qrCodeService.updateSlotToFullIfNeeded(token);

        return record;
    }

    /**
     * Mark attendance without enforcing time validity once the student has already
     * reached the form (token stored in session). Still enforces capacity and
     * duplicate prevention.
     */
    public AttendanceRecord markAttendanceIgnoringTime(String token, String studentId, String studentName,
                                                      String photoUrl, HttpServletRequest request) {
        QRCodeSlot slot = qrCodeService.getSlotByToken(token);
        if (slot == null) {
            throw new RuntimeException("QR code slot not found");
        }

        // Do NOT enforce time-based active/expiry checks here

        // Enforce capacity-related rules
        if (qrCodeService.isSlotFull(slot)) {
            throw new RuntimeException("QR code slot is full (maximum students reached)");
        }

        if (!qrCodeService.hasSlotCapacity(token)) {
            throw new RuntimeException("QR code slot has reached maximum capacity");
        }

        // Check if student already attended this session (any slot in session)
        Student student = studentDAO.getStudentByStudentId(studentId);
        if (student == null) {
            throw new RuntimeException("Student not found");
        }

        if (attendanceRecordDAO.hasStudentAttendedSession(student.getId(), slot.getSessionId())) {
            throw new RuntimeException("Student already attended this session");
        }

        // Create attendance record
        AttendanceRecord record = new AttendanceRecord(
            slot.getSessionId(),
            slot.getId(),
            student.getId(),
            studentName,
            studentId,
            LocalDateTime.now()
        );

        // Mark LATE if after 10 minutes from session start
        AttendanceSession session = attendanceSessionDAO.getSessionById(slot.getSessionId());
        if (session != null) {
            LocalDateTime lateCutoff = session.getStartTime().plusMinutes(10);
            if (record.getAttendanceTime().isAfter(lateCutoff)) {
                record.setStatus("LATE");
            }
        }

        record.setPhotoUrl(photoUrl != null && photoUrl.length() > 4000 ? photoUrl.substring(0, 4000) : photoUrl);
        record.setDeviceInfo(getDeviceInfo(request));
        record.setIpAddress(getClientIpAddress(request));
        record.setLocation("");

        record = attendanceRecordDAO.createRecord(record);

        qrCodeService.updateSlotToFullIfNeeded(token);

        return record;
    }

    public List<AttendanceRecord> getAttendanceRecordsBySession(Long sessionId) {
        return attendanceRecordDAO.getRecordsBySessionId(sessionId);
    }

    public List<AttendanceRecord> getAttendanceRecordsByStudent(Long studentId) {
        return attendanceRecordDAO.getRecordsByStudentId(studentId);
    }

    public List<AttendanceRecord> getAttendanceRecordsBySlot(Long slotId) {
        return attendanceRecordDAO.getRecordsBySlotId(slotId);
    }

    public int getAttendanceCountBySession(Long sessionId) {
        return attendanceRecordDAO.getAttendanceCountBySession(sessionId);
    }

    public int getAttendanceCountBySlot(Long slotId) {
        return attendanceRecordDAO.getAttendanceCountBySlot(slotId);
    }

    public void updateSessionStatus(Long sessionId, String status) {
        attendanceSessionDAO.updateSessionStatus(sessionId, status);
    }

    public void deleteSession(Long sessionId) {
        // Delete related records first
        List<AttendanceRecord> records = getAttendanceRecordsBySession(sessionId);
        for (AttendanceRecord record : records) {
            attendanceRecordDAO.deleteRecord(record.getId());
        }

        // Delete session
        attendanceSessionDAO.deleteSession(sessionId);
    }

    public boolean isStudentEligibleForAttendance(String studentId, Long slotId) {
        Student student = studentDAO.getStudentByStudentId(studentId);
        if (student == null || !"ACTIVE".equals(student.getStatus())) {
            return false;
        }

        return !attendanceRecordDAO.hasStudentAttendedSlot(student.getId(), slotId);
    }

    public boolean hasStudentAttendedSession(String studentId, Long sessionId) {
        Student student = studentDAO.getStudentByStudentId(studentId);
        if (student == null) {
            return false;
        }
        return attendanceRecordDAO.hasStudentAttendedSession(student.getId(), sessionId);
    }

    private String getDeviceInfo(HttpServletRequest request) {
        String userAgent = request.getHeader("User-Agent");
        return userAgent != null ? userAgent : "Unknown";
    }

    private String getClientIpAddress(HttpServletRequest request) {
        String xForwardedFor = request.getHeader("X-Forwarded-For");
        if (xForwardedFor != null && !xForwardedFor.isEmpty() && !"unknown".equalsIgnoreCase(xForwardedFor)) {
            return xForwardedFor.split(",")[0];
        }

        String xRealIp = request.getHeader("X-Real-IP");
        if (xRealIp != null && !xRealIp.isEmpty() && !"unknown".equalsIgnoreCase(xRealIp)) {
            return xRealIp;
        }

        return request.getRemoteAddr();
    }

    public List<AttendanceRecord> getAttendanceRecordsByDateRange(LocalDateTime startDate, LocalDateTime endDate) {
        return attendanceRecordDAO.getRecordsByDateRange(startDate, endDate);
    }

    public List<AttendanceRecord> getAttendanceRecordsByStatus(String status) {
        return attendanceRecordDAO.getRecordsByStatus(status);
    }

    public List<AttendanceSession> getAllSessions() {
        return attendanceSessionDAO.getAllSessions();
    }

    public List<AttendanceSession> getUpcomingSessions() {
        return attendanceSessionDAO.getUpcomingSessions(LocalDateTime.now());
    }

    public List<AttendanceSession> getCompletedSessions() {
        return attendanceSessionDAO.getCompletedSessions(LocalDateTime.now());
    }

    public void autoCompleteFinishedSessions() {
        attendanceSessionDAO.markCompletedSessions(LocalDateTime.now());
    }

    public int getTodayAttendanceCount() {
        return attendanceRecordDAO.getTodayAttendanceCount();
    }

    public List<AttendanceRecord> getTodayAttendanceRecords() {
        return attendanceRecordDAO.getTodayAttendanceRecords();
    }

    public List<AttendanceRecord> getAttendanceRecordsByDate(java.time.LocalDate date) {
        return attendanceRecordDAO.getAttendanceRecordsByDate(date);
    }

    public List<AttendanceRecord> getAttendanceRecordsByDateAndSession(java.time.LocalDate date, Long sessionId) {
        return attendanceRecordDAO.getAttendanceRecordsByDateAndSession(date, sessionId);
    }

    public boolean hasStudentAttendedSlot(String studentId, Long slotId) {
        Student student = studentDAO.getStudentByStudentId(studentId);
        if (student == null) {
            return false;
        }
        return attendanceRecordDAO.hasStudentAttendedSlot(student.getId(), slotId);
    }
}