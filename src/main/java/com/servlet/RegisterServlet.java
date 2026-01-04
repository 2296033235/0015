package com.servlet;

import com.util.DBUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

@WebServlet("/registerServlet")
public class RegisterServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        // 1. 获取表单参数（对应register.jsp的input name）
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String phone = request.getParameter("phone");
        String school = request.getParameter("school");
        String email = request.getParameter("email");

        // 打印参数，确认是否拿到值
        System.out.println("表单参数：");
        System.out.println("username=" + username);
        System.out.println("password=" + password);
        System.out.println("phone=" + phone);

        // 2. 插入数据库（字段完全匹配你的user表）
        try (Connection conn = DBUtil.getConnection()) {
            String sql = "INSERT INTO user (username, password, phone, school, email) VALUES (?, ?, ?, ?, ?)";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, username);
            ps.setString(2, password);
            ps.setString(3, phone);
            ps.setString(4, school);
            ps.setString(5, email);

            int rows = ps.executeUpdate();
            System.out.println("插入行数：" + rows);

            if (rows > 0) {
                // 重定向到登录页（避免刷新重复提交）
                response.sendRedirect(request.getContextPath() + "/login.jsp");
            } else {
                response.getWriter().write("注册失败：无数据插入");
            }
        } catch (Exception e) {
            System.out.println("注册报错：" + e.getMessage());
            if (e.getMessage().contains("Duplicate entry")) {
                response.getWriter().write("注册失败：用户名/手机号已存在");
            } else {
                response.getWriter().write("注册失败：" + e.getMessage());
            }
        }
    }
}