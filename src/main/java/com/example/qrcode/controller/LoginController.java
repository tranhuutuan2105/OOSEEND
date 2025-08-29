package com.example.qrcode.controller;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;

@Controller
@RequestMapping("/login")
public class LoginController {

    private static final String ADMIN_USERNAME = "admin";
    private static final String ADMIN_PASSWORD = "admin123";
    private static final String INSTRUCTOR_ROLE = "INSTRUCTOR";

    @GetMapping
    public String loginForm(HttpServletRequest request) {
        // Nếu đã đăng nhập, chuyển hướng về dashboard
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("instructorLoggedIn") != null) {
            return "redirect:/instructor/dashboard";
        }
        return "login";
    }

    @PostMapping
    public String login(@RequestParam String username,
                       @RequestParam String password,
                       HttpServletRequest request,
                       Model model) {

        // Kiểm tra thông tin đăng nhập
        if (ADMIN_USERNAME.equals(username) && ADMIN_PASSWORD.equals(password)) {
            // Tạo session và lưu thông tin đăng nhập
            HttpSession session = request.getSession();
            session.setAttribute("instructorLoggedIn", true);
            session.setAttribute("instructorUsername", username);
            session.setAttribute("instructorRole", INSTRUCTOR_ROLE);
            session.setAttribute("instructorId", "GV001"); // ID mặc định cho admin

            // Chuyển hướng về dashboard
            return "redirect:/instructor/dashboard";
        } else {
            // Đăng nhập thất bại
            model.addAttribute("error", "Tên đăng nhập hoặc mật khẩu không đúng!");
            return "login";
        }
    }

    @GetMapping("/logout")
    public String logout(HttpServletRequest request) {
        // Hủy session
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        return "redirect:/login";
    }
}