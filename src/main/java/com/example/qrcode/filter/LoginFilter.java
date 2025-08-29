package com.example.qrcode.filter;

import java.io.IOException;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class LoginFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        // Không cần khởi tạo gì
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;
        HttpSession session = httpRequest.getSession(false);

        // Kiểm tra xem user đã đăng nhập chưa (chỉ cho instructor routes)
        boolean isLoggedIn = (session != null && session.getAttribute("instructorLoggedIn") != null);

        // Nếu chưa đăng nhập và đang truy cập trang instructor
        if (!isLoggedIn) {
            // Lưu URL hiện tại để redirect sau khi đăng nhập
            String loginURI = httpRequest.getContextPath() + "/login";
            httpResponse.sendRedirect(loginURI);
            return;
        }

        // Nếu đã đăng nhập, tiếp tục
        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
        // Không cần cleanup gì
    }
}
