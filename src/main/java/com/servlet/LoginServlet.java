package com.servlet;

import com.util.DBUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

@WebServlet("/loginServlet") // 关键：路径必须是loginServlet
public class LoginServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        // 1. 获取登录参数
        String username = request.getParameter("username");
        String password = request.getParameter("password");

        // 2. 验证账号密码
        try (Connection conn = DBUtil.getConnection()) {
            String sql = "SELECT * FROM user WHERE username=? AND password=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, username);
            ps.setString(2, password);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                // 登录成功：创建Session
                HttpSession session = request.getSession();
                session.setAttribute("loginUser", username);
                // 跳转到首页（确保index.jsp在webapp根目录）
                response.sendRedirect(request.getContextPath() + "/index.jsp");
            } else {
                // 登录失败：返回登录页
                response.sendRedirect(request.getContextPath() + "/login.jsp?error=1");

            }
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("登录出错：" + e.getMessage());
        }
    }
}