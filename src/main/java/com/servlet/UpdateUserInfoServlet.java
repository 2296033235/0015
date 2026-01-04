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

@WebServlet("/updateUserInfoServlet") // 确保注解路径和userCenter.jsp的form action一致
public class UpdateUserInfoServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // 1. 保留原有编码设置（若无则添加）
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        // 2. 保留原有参数获取（补充phone/school/email，删除无关参数）
        String username = request.getParameter("username"); // 必须保留：用于定位用户
        String phone = request.getParameter("phone");       // 新增/保留
        String school = request.getParameter("school");     // 新增/保留
        String email = request.getParameter("email");       // 新增/保留

        // 3. 保留原有登录校验（补充username匹配校验）
        String loginUser = (String) request.getSession().getAttribute("loginUser");
        if (loginUser == null || !loginUser.equals(username)) { // 新增：防止越权修改
            response.sendRedirect("login.jsp");
            return;
        }

        // 4. 修改SQL语句（匹配user表字段，对齐参数顺序）
        try (Connection conn = DBUtil.getConnection()) {
            // 核心：SQL字段要和user表一致，参数顺序和ps.setString对应
            String sql = "UPDATE user SET phone=?, school=?, email=? WHERE username=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, phone);
            ps.setString(2, school);
            ps.setString(3, email);
            ps.setString(4, username);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace(); // 保留原有异常处理
        }

        // 5. 调整跳转路径（必须跳回userCenter.jsp，而非其他页面）
        response.sendRedirect("userCenter.jsp");
    }

    // 保留原有doGet方法（若有），无需修改
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        doPost(request, response); // 让GET请求也走POST逻辑，避免报错
    }
}