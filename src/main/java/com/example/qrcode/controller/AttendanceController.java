package com.example.qrcode.controller;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.Map;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.servlet.view.RedirectView;

import com.example.qrcode.model.AttendanceRecord;
import com.example.qrcode.model.QRCodeSlot;
import com.example.qrcode.model.Student;
import com.example.qrcode.service.AttendanceService;
import com.example.qrcode.service.QRCodeService;
import com.example.qrcode.service.StudentService;

@Controller
@RequestMapping("/attendance")
public class AttendanceController {

    @Autowired
    private AttendanceService attendanceService;

    @Autowired
    private QRCodeService qrCodeService;

    @Autowired
    private StudentService studentService;

    @Value("${attendance.googleFormUrl:}")
    private String googleFormUrl;

    @GetMapping("/form")
    public String attendanceForm(@RequestParam String token, Model model, HttpSession session) {
        // Validate token
        if (!qrCodeService.isTokenValidWithGrace(token, 10)) {
            model.addAttribute("error", "Mã QR đã hết hạn hoặc không hợp lệ. Vui lòng quét lại mã QR mới.");
            return "attendance/error";
        }

        QRCodeSlot slot = qrCodeService.getSlotByToken(token);
        if (slot == null) {
            model.addAttribute("error", "Không tìm thấy phiên điểm danh.");
            return "attendance/error";
        }

        // Check if slot is active
        if (!qrCodeService.isSlotActive(slot)) {
            if (qrCodeService.isSlotExpired(slot)) {
                model.addAttribute("error", "QR code đã hết hạn. Vui lòng quét mã QR mới.");
            } else {
                model.addAttribute("error", "QR code chưa được kích hoạt.");
            }
            return "attendance/error";
        }

        // Check if slot is full
        if (qrCodeService.isSlotFull(slot)) {
            model.addAttribute("error", "Mã QR đã đạt giới hạn tối đa sinh viên (100 sinh viên). Vui lòng quét mã QR mới.");
            return "attendance/error";
        }

        // Check if slot has available capacity
        if (!qrCodeService.hasSlotCapacity(token)) {
            model.addAttribute("error", "Mã QR đã đạt giới hạn tối đa sinh viên. Vui lòng quét mã QR mới.");
            return "attendance/error";
        }

        // Store token in session for form submission
        session.setAttribute("attendance_token", token);
        session.setAttribute("slot_id", slot.getId());

        model.addAttribute("token", token);
        model.addAttribute("slot", slot);
        return "attendance/form";
    }

    // Endpoint trung gian: kiểm tra hiệu lực token/thời gian rồi redirect sang Google Form cố định
    @GetMapping("/check")
    public Object checkAndRedirect(@RequestParam String token, Model model) {
        // Kiểm tra token còn hiệu lực và slot đang ACTIVE, nằm trong khung thời gian cho phép
        if (!qrCodeService.isTokenValid(token)) {
            model.addAttribute("error", "QR code đã hết hạn hoặc không hợp lệ. Vui lòng quét mã mới.");
            return "attendance/error";
        }

        QRCodeSlot slot = qrCodeService.getSlotByToken(token);
        if (slot == null || !qrCodeService.isSlotActive(slot)) {
            model.addAttribute("error", "QR code không còn hiệu lực để điểm danh.");
            return "attendance/error";
        }

        // Check if slot is full
        if (qrCodeService.isSlotFull(slot)) {
            model.addAttribute("error", "Mã QR đã đạt giới hạn tối đa sinh viên (100 sinh viên). Vui lòng quét mã QR mới.");
            return "attendance/error";
        }

        // Check if slot has available capacity
        if (!qrCodeService.hasSlotCapacity(token)) {
            model.addAttribute("error", "Mã QR đã đạt giới hạn tối đa sinh viên. Vui lòng quét mã QR mới.");
            return "attendance/error";
        }

        // Đọc URL Google Form từ cấu hình
        if (googleFormUrl == null || googleFormUrl.trim().isEmpty()) {
            model.addAttribute("error", "Chưa cấu hình URL Google Form (attendance.googleFormUrl). Vui lòng liên hệ quản trị viên.");
            return "attendance/error";
        }

        return new RedirectView(googleFormUrl);
    }

    // Endpoint mới cho camera QR scanner - chỉ cần token
    @GetMapping("/check-session")
    public Object checkSession(@RequestParam String token, Model model) {
        QRCodeSlot slot = qrCodeService.getSlotByToken(token);

        // Cho phép gia hạn 10 giây để chuyển trang sau khi quét
        if (!qrCodeService.isTokenValidWithGrace(token, 10)) {
            model.addAttribute("error", "QR code đã hết hạn hoặc không hợp lệ. Vui lòng quét mã mới.");
            return "attendance/error";
        }

        if (slot == null || !qrCodeService.isSlotActive(slot)) {
            model.addAttribute("error", "QR code không còn hiệu lực để điểm danh.");
            return "attendance/error";
        }

        // Check if slot is full
        if (qrCodeService.isSlotFull(slot)) {
            model.addAttribute("error", "QR code đã đạt giới hạn tối đa sinh viên (100 sinh viên). Vui lòng quét mã QR mới.");
            return "attendance/error";
        }

        // Check if slot has available capacity
        if (!qrCodeService.hasSlotCapacity(token)) {
            model.addAttribute("error", "QR code đã đạt giới hạn tối đa sinh viên. Vui lòng quét mã QR mới.");
            return "attendance/error";
        }

        // Hợp lệ trong khung giờ: chuyển tới form nội bộ để điền thông tin
        return "redirect:/attendance/form?token=" + token;
    }

    // Kiểm tra token thuộc đúng phiên và đang trong khung giờ, rồi chuyển đến form nội bộ
    @GetMapping("/check-session-with-id")
    public Object checkWithinSession(@RequestParam String token,
                                     @RequestParam Long sessionId,
                                     Model model) {
        QRCodeSlot slot = qrCodeService.getSlotByToken(token);
        
        if (!qrCodeService.isTokenValidWithGrace(token, 10)) {
            model.addAttribute("error", "QR code đã hết hạn hoặc không hợp lệ. Vui lòng quét mã mới.");
            return "attendance/error";
        }

        if (slot == null || !qrCodeService.isSlotActive(slot)) {
            model.addAttribute("error", "QR code không còn hiệu lực để điểm danh.");
            return "attendance/error";
        }

        if (!slot.getSessionId().equals(sessionId)) {
            model.addAttribute("error", "Mã QR không thuộc phiên lớp học này.");
            return "attendance/error";
        }

        // Check if slot is full
        if (qrCodeService.isSlotFull(slot)) {
            model.addAttribute("error", "QR code đã đạt giới hạn tối đa sinh viên (100 sinh viên). Vui lòng quét mã QR mới.");
            return "attendance/error";
        }

        // Check if slot has available capacity
        if (!qrCodeService.hasSlotCapacity(token)) {
            model.addAttribute("error", "QR code đã đạt giới hạn tối đa sinh viên. Vui lòng quét mã QR mới.");
            return "attendance/error";
        }
        // Hợp lệ trong khung giờ và đúng phiên: chuyển tới form nội bộ để điền thông tin
        return "redirect:/attendance/form?token=" + token;
    }

    @PostMapping(value = "/submit", produces = "application/json", consumes = "application/x-www-form-urlencoded")
    @ResponseBody
    public Map<String, Object> submitAttendance(@RequestParam String studentId,
                                               @RequestParam String studentName,
                                               @RequestParam(required = false) String photoData,
                                               @RequestParam(required = false) String email,
                                               @RequestParam(required = false) String phone,
                                               @RequestParam(required = false) String className,
                                               @RequestParam(required = false) String major,
                                               HttpServletRequest request,
                                               HttpSession session) {
        Map<String, Object> response = new HashMap<>();

        try {
            String token = (String) session.getAttribute("attendance_token");
            if (token == null) {
                // Thử lấy từ request trong trường hợp session mất do cookie không gửi kèm
                token = request.getParameter("token");
            }
            if (token == null) {
                response.put("success", false);
                response.put("message", "Phiên làm việc đã hết hạn. Vui lòng quét lại mã QR.");
                return response;
            }

            // Lấy thông tin slot từ token để kiểm tra trùng lặp
            QRCodeSlot slot = qrCodeService.getSlotByToken(token);
            if (slot == null) {
                response.put("success", false);
                response.put("message", "QR code không hợp lệ hoặc đã hết hạn.");
                return response;
            }

            // Kiểm tra sinh viên đã tồn tại chưa
            Student student = studentService.getStudentByStudentId(studentId);
            
            if (student == null) {
                // Sinh viên chưa tồn tại - tạo mới
                try {
                    student = new Student();
                    student.setStudentId(studentId);
                    student.setFullName(studentName);
                    student.setEmail(email != null ? email : studentId + "@example.com");
                    student.setPhone(phone != null ? phone : "");
                    student.setClassName(className != null ? className : "");
                    student.setMajor(major != null ? major : "");
                    student.setStatus("ACTIVE");
                    student.setCreatedAt(LocalDateTime.now());
                    student.setUpdatedAt(LocalDateTime.now());
                    
                    student = studentService.createStudent(student);
                    response.put("message", "Điểm danh thành công! Thông tin sinh viên đã được đăng ký mới.");
                } catch (Exception e) {
                    response.put("success", false);
                    response.put("message", "Lỗi khi tạo thông tin sinh viên mới: " + e.getMessage());
                    return response;
                }
            } else {
                // Sinh viên đã tồn tại - kiểm tra trạng thái
                if (!"ACTIVE".equals(student.getStatus())) {
                    response.put("success", false);
                    response.put("message", "Tài khoản sinh viên đã bị khóa.");
                    return response;
                }
                // Kiểm tra đã điểm danh cho cả phiên (session) này chưa
                boolean hasAttendedSession = attendanceService.hasStudentAttendedSession(studentId, slot.getSessionId());
                if (hasAttendedSession) {
                    response.put("success", false);
                    response.put("message", "Bạn đã điểm danh rồi cho phiên học này.");
                    return response;
                }
                response.put("message", "Điểm danh thành công!");
            }

            // Mark attendance (ignore time once student already reached the form)
            AttendanceRecord record = attendanceService.markAttendanceIgnoringTime(token, studentId, studentName, photoData, request);

            // Clear session
            session.removeAttribute("attendance_token");
            session.removeAttribute("slot_id");

            response.put("success", true);
            // Trả về DTO đơn giản để tránh lỗi serialize LocalDateTime
            Map<String, Object> recordDto = new HashMap<>();
            recordDto.put("id", record.getId());
            recordDto.put("sessionId", record.getSessionId());
            recordDto.put("slotId", record.getSlotId());
            recordDto.put("studentId", record.getStudentId());
            recordDto.put("studentName", record.getStudentName());
            recordDto.put("studentIdNumber", record.getStudentIdNumber());
            recordDto.put("status", record.getStatus());
            recordDto.put("attendanceTime", record.getAttendanceTime() != null ? record.getAttendanceTime().toString() : null);
            recordDto.put("createdAt", record.getCreatedAt() != null ? record.getCreatedAt().toString() : null);
            recordDto.put("updatedAt", record.getUpdatedAt() != null ? record.getUpdatedAt().toString() : null);
            response.put("record", recordDto);

        } catch (Exception e) {
            response.put("success", false);
            String msg = e.getMessage();
            if (msg != null) {
                String lower = msg.toLowerCase();
                if (lower.contains("already attended this session")) {
                    msg = "Bạn đã điểm danh rồi cho phiên học này.";
                } else if (lower.contains("already attended")) {
                    msg = "Bạn đã điểm danh rồi.";
                }
            }
            response.put("message", "Lỗi: " + msg);
        }

        return response;
    }



    @GetMapping("/error")
    public String attendanceError(@RequestParam(required = false) String message, Model model) {
        if (message != null) {
            model.addAttribute("error", message);
        }
        return "attendance/error";
    }

    @GetMapping("/check-status")
    @ResponseBody
    public Map<String, Object> checkAttendanceStatus(@RequestParam String studentId,
                                                    @RequestParam String token) {
        Map<String, Object> response = new HashMap<>();

        try {
            QRCodeSlot slot = qrCodeService.getSlotByToken(token);
            if (slot == null) {
                response.put("valid", false);
                response.put("message", "Token không hợp lệ");
                return response;
            }

            Student student = studentService.getStudentByStudentId(studentId);
            if (student == null) {
                response.put("valid", false);
                response.put("message", "Sinh viên không tồn tại");
                return response;
            }

            boolean hasAttended = attendanceService.hasStudentAttendedSlot(studentId, slot.getId());

            response.put("valid", true);
            response.put("hasAttended", hasAttended);
            response.put("message", hasAttended ? "Đã điểm danh" : "Chưa điểm danh");

        } catch (Exception e) {
            response.put("valid", false);
            response.put("message", "Lỗi: " + e.getMessage());
        }

        return response;
    }
}