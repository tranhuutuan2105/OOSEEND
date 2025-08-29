package com.example.qrcode.controller;

import java.time.Duration;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

import org.springframework.beans.factory.annotation.Autowired;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import com.example.qrcode.model.AttendanceRecord;
import com.example.qrcode.model.AttendanceSession;
import com.example.qrcode.model.QRCodeSlot;
import com.example.qrcode.service.AttendanceService;
import com.example.qrcode.service.QRCodeService;

@Controller
@RequestMapping("/instructor")
public class InstructorController {

    @Autowired
    private AttendanceService attendanceService;

    @Autowired
    private QRCodeService qrCodeService;



    @GetMapping("/dashboard")
    public String dashboard(Model model) {
        // Auto-mark sessions completed before fetching lists to avoid misclassification
        attendanceService.autoCompleteFinishedSessions();
        List<AttendanceSession> activeSessions = attendanceService.getActiveSessions();
        List<AttendanceSession> upcomingSessions = attendanceService.getUpcomingSessions();
        List<AttendanceSession> completedSessions = attendanceService.getCompletedSessions();
        int todayAttendance = attendanceService.getTodayAttendanceCount();
        model.addAttribute("activeSessions", activeSessions);
        model.addAttribute("upcomingSessions", upcomingSessions);
        model.addAttribute("completedSessions", completedSessions);
        model.addAttribute("todayAttendance", todayAttendance);
        return "instructor/dashboard";
    }

    @GetMapping("/session/create")
    public String createSessionForm(Model model) {
        return "instructor/create-session";
    }

    @PostMapping("/session/create")
    public String createSession(@RequestParam String sessionName,
                              @RequestParam String startTime,
                              @RequestParam String endTime,
                              @RequestParam int totalDuration,
                              @RequestParam int slotDuration,
                              @RequestParam(required = false) String instructorId,
                              HttpServletRequest request) {

        try {
            // Lấy instructor ID từ session
            HttpSession session = request.getSession();
            String sessionInstructorId = (String) session.getAttribute("instructorId");
            // Ưu tiên instructorId do form gửi lên; nếu trống thì lấy từ session đăng nhập
            if (instructorId == null || instructorId.trim().isEmpty()) {
                instructorId = sessionInstructorId;
            }
            if (instructorId == null || instructorId.trim().isEmpty()) {
                return "redirect:/login";
            }

            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm");
            LocalDateTime startDateTime = LocalDateTime.parse(startTime, formatter);
            LocalDateTime endDateTime = LocalDateTime.parse(endTime, formatter);

            // Tính lại tổng thời lượng dựa trên start/end để đảm bảo chính xác
            int computedTotalDuration = (int) Duration.between(startDateTime, endDateTime).toMinutes();

            AttendanceSession attendanceSession = new AttendanceSession(
                sessionName, instructorId, startDateTime, endDateTime, computedTotalDuration, slotDuration
            );

            // Set default values
            attendanceSession.setStatus("ACTIVE");
            attendanceSession.setCreatedAt(LocalDateTime.now());
            attendanceSession.setUpdatedAt(LocalDateTime.now());

            // Tạo session và kiểm tra ID
            attendanceSession = attendanceService.createSession(attendanceSession);

            if (attendanceSession.getId() == null) {
                throw new RuntimeException("Không thể tạo session - ID không hợp lệ");
            }

            // Tạo QR code slots (nếu lỗi, vẫn cho phép phiên tồn tại và hiển thị cảnh báo)
            String baseUrl = getBaseUrl(request);
            try {
                attendanceService.createAllSlotsForSession(attendanceSession, baseUrl);

                // Nếu giảng viên tạo khác với người đăng nhập, chuyển sang trang chi tiết để tránh chặn quyền
                String loggedInInstructor = (String) session.getAttribute("instructorId");
                if (loggedInInstructor != null && !loggedInInstructor.equals(instructorId)) {
                    return "redirect:/instructor/session/" + attendanceSession.getId();
                }

                // Mặc định chuyển tới trang QR hiện tại
                return "redirect:/instructor/session/" + attendanceSession.getId() + "/current-qr";
            } catch (Exception slotEx) {
                return "redirect:/instructor/session/" + attendanceSession.getId() + "?warning=slots_failed";
            }

        } catch (Exception e) {
            return "redirect:/instructor/session/create?error=create_failed";
        }
    }

    @GetMapping("/session/{sessionId}")
    public String viewSession(@PathVariable Long sessionId, Model model) {
        AttendanceSession session = attendanceService.getSessionById(sessionId);
        if (session == null) {
            return "redirect:/instructor/dashboard";
        }

        // Get QR code slots for this session
        List<QRCodeSlot> slots = qrCodeService.getSlotsBySessionId(sessionId);
        int totalSlots = slots.size();

        // Get attendance records for this session
        List<AttendanceRecord> records = attendanceService.getAttendanceRecordsBySession(sessionId);
        int totalAttendance = records.size();

        model.addAttribute("session", session);
        model.addAttribute("totalSlots", totalSlots);
        model.addAttribute("totalAttendance", totalAttendance);
        return "instructor/view-session";
    }

    @GetMapping("/session/{sessionId}/attendance")
    public String viewAttendance(@PathVariable Long sessionId, Model model) {
        AttendanceSession session = attendanceService.getSessionById(sessionId);
        if (session == null) {
            return "redirect:/instructor/dashboard";
        }

        List<AttendanceRecord> records = attendanceService.getAttendanceRecordsBySession(sessionId);
        int totalAttendance = attendanceService.getAttendanceCountBySession(sessionId);

        model.addAttribute("session", session);
        model.addAttribute("records", records);
        model.addAttribute("totalAttendance", totalAttendance);
        return "instructor/attendance";
    }

    @PostMapping("/session/{sessionId}/status")
    @ResponseBody
    public String updateSessionStatus(@PathVariable Long sessionId, @RequestParam String status) {
        try {
            attendanceService.updateSessionStatus(sessionId, status);
            return "success";
        } catch (Exception e) {
            return "error: " + e.getMessage();
        }
    }

    @PostMapping("/session/{sessionId}/delete")
    public String deleteSession(@PathVariable Long sessionId) {
        try {
            attendanceService.deleteSession(sessionId);
        } catch (Exception e) {
            // Handle error
        }
        return "redirect:/instructor/dashboard";
    }

    @GetMapping("/sessions")
    public String listSessions(@RequestParam(required = false) String instructorId, 
                              @RequestParam(required = false) String status, 
                              Model model) {
        List<AttendanceSession> sessions;
        
        // Lọc theo instructorId nếu có
        if (instructorId != null && !instructorId.isEmpty()) {
            sessions = attendanceService.getSessionsByInstructor(instructorId);
        } else {
            sessions = attendanceService.getAllSessions();
        }
        
        // Lọc theo status nếu có
        if (status != null && !status.isEmpty()) {
            if ("UPCOMING".equals(status)) {
                // Lọc theo thời gian sắp bắt đầu
                sessions = sessions.stream()
                    .filter(session -> session.getStartTime() != null && 
                                     session.getStartTime().isAfter(java.time.LocalDateTime.now()))
                    .collect(java.util.stream.Collectors.toList());
            } else if ("ACTIVE".equals(status)) {
                // Lọc theo trạng thái ACTIVE và đã bắt đầu (không phải upcoming)
                sessions = sessions.stream()
                    .filter(session -> "ACTIVE".equals(session.getStatus()) &&
                                     session.getStartTime() != null && 
                                     session.getStartTime().isBefore(java.time.LocalDateTime.now()))
                    .collect(java.util.stream.Collectors.toList());
            } else {
                // Lọc theo trạng thái thông thường
                sessions = sessions.stream()
                    .filter(session -> status.equals(session.getStatus()))
                    .collect(java.util.stream.Collectors.toList());
            }
        }
        
        model.addAttribute("sessions", sessions);
        return "instructor/sessions";
    }



    @GetMapping("/session/{sessionId}/current-qr")
    public String showCurrentQR(@PathVariable Long sessionId, Model model, HttpServletRequest request) {
        try {
            // Kiểm tra quyền truy cập
            HttpSession session = request.getSession();
            String instructorId = (String) session.getAttribute("instructorId");
            if (instructorId == null) {
                return "redirect:/login";
            }

            // Lấy thông tin session
            AttendanceSession attendanceSession = attendanceService.getSessionById(sessionId);
            if (attendanceSession == null) {
                return "redirect:/instructor/dashboard";
            }

            // Cho phép truy cập QR code bất kể tên giảng viên đã thay đổi
            // Chỉ cần đăng nhập là có thể xem QR code

            // Lấy slot hiện tại đang hoạt động
            QRCodeSlot currentSlot = qrCodeService.getCurrentActiveSlot(sessionId);
            
            // Lấy slot tiếp theo (nếu có)
            QRCodeSlot nextSlot = qrCodeService.getNextSlot(sessionId);

            String baseUrl = getBaseUrl(request);
            String qrCodeUrl = null;
            String qrCodeImage = null;

            if (currentSlot != null) {
                // Tạo QR code URL và image cho slot hiện tại
                qrCodeUrl = baseUrl + "/attendance/check-session?token=" + currentSlot.getToken();
                qrCodeImage = qrCodeService.generateQRCodeImage(qrCodeUrl, 400, 400);
                
                // Lấy số lượng sinh viên đã quét slot này
                int studentCount = qrCodeService.getStudentCountForSlot(currentSlot.getToken());
                currentSlot.setCurrentStudentCount(studentCount);
            }

            model.addAttribute("session", attendanceSession);
            model.addAttribute("currentSlot", currentSlot);
            model.addAttribute("nextSlot", nextSlot);
            model.addAttribute("qrCodeUrl", qrCodeUrl);
            model.addAttribute("qrCodeImage", qrCodeImage);

            return "instructor/current-qr";

        } catch (Exception e) {
            return "redirect:/instructor/dashboard?error=" + java.net.URLEncoder.encode(e.getMessage(), java.nio.charset.StandardCharsets.UTF_8);
        }
    }

    @GetMapping("/today-attendance")
    public String todayAttendance(Model model) {
        try {
            // Lấy danh sách điểm danh hôm nay
            List<AttendanceRecord> todayRecords = attendanceService.getTodayAttendanceRecords();
            
            // Lấy danh sách tất cả phiên để hiển thị trong dropdown
            List<AttendanceSession> sessions = attendanceService.getAllSessions();
            
            // Thống kê
            int totalToday = todayRecords.size();
            int presentCount = (int) todayRecords.stream()
                .filter(record -> "PRESENT".equals(record.getStatus()))
                .count();
            int lateCount = (int) todayRecords.stream()
                .filter(record -> "LATE".equals(record.getStatus()))
                .count();
            int absentCount = totalToday - presentCount - lateCount;
            
            model.addAttribute("todayRecords", todayRecords);
            model.addAttribute("totalToday", totalToday);
            model.addAttribute("presentCount", presentCount);
            model.addAttribute("lateCount", lateCount);
            model.addAttribute("absentCount", absentCount);
            model.addAttribute("sessions", sessions);
            
            return "instructor/today-attendance";
        } catch (Exception e) {
            model.addAttribute("error", "Không thể tải danh sách điểm danh hôm nay: " + e.getMessage());
            return "instructor/today-attendance";
        }
    }

    @GetMapping("/attendance-by-date")
    public String attendanceByDate(@RequestParam(required = false) String date, 
                                  @RequestParam(required = false) Long sessionId, 
                                  Model model) {
        try {
            java.util.List<com.example.qrcode.model.AttendanceRecord> records;
            
            // Bắt buộc phải có cả ngày và phiên để lọc
            if (date == null || date.trim().isEmpty() || sessionId == null) {
                // Nếu thiếu thông tin, trả về hôm nay
                records = attendanceService.getTodayAttendanceRecords();
            } else {
                // Lọc theo ngày và session cụ thể
                java.time.LocalDate localDate = java.time.LocalDate.parse(date);
                records = attendanceService.getAttendanceRecordsByDateAndSession(localDate, sessionId);
            }

            // Lấy danh sách tất cả phiên để hiển thị trong dropdown
            List<AttendanceSession> sessions = attendanceService.getAllSessions();

            int total = records.size();
            int present = (int) records.stream().filter(r -> "PRESENT".equals(r.getStatus())).count();
            int late = (int) records.stream().filter(r -> "LATE".equals(r.getStatus())).count();
            int absent = total - present - late;

            model.addAttribute("selectedDate", date);
            model.addAttribute("selectedSessionId", sessionId);
            model.addAttribute("todayRecords", records);
            model.addAttribute("totalToday", total);
            model.addAttribute("presentCount", present);
            model.addAttribute("lateCount", late);
            model.addAttribute("absentCount", absent);
            model.addAttribute("sessions", sessions);

            return "instructor/today-attendance";
        } catch (Exception e) {
            model.addAttribute("error", "Không thể tải dữ liệu ngày " + date + ": " + e.getMessage());
            model.addAttribute("selectedDate", date);
            model.addAttribute("selectedSessionId", sessionId);
            model.addAttribute("todayRecords", java.util.Collections.emptyList());
            model.addAttribute("totalToday", 0);
            model.addAttribute("presentCount", 0);
            model.addAttribute("lateCount", 0);
            model.addAttribute("absentCount", 0);
            model.addAttribute("sessions", attendanceService.getAllSessions());
            return "instructor/today-attendance";
        }
    }

    // Removed unused private method generateQRCodeSlots

    private String getBaseUrl(HttpServletRequest request) {
        String scheme = request.getScheme();
        String serverName = request.getServerName();
        int serverPort = request.getServerPort();
        String contextPath = request.getContextPath();

        StringBuilder baseUrl = new StringBuilder();
        baseUrl.append(scheme).append("://").append(serverName);

        if (serverPort != 80 && serverPort != 443) {
            baseUrl.append(":").append(serverPort);
        }

        baseUrl.append(contextPath);

        return baseUrl.toString();
    }
}