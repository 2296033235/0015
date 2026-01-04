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

@WebServlet("/addFriendServlet")
public class AddFriendServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        // 1. 获取当前登录用户名（核心关联）
        HttpSession session = request.getSession();
        String loginUser = (String) session.getAttribute("loginUser");
        if (loginUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        // 2. 获取表单参数
        String name = request.getParameter("name");
        String phone = request.getParameter("phone");
        String email = request.getParameter("email");
        String workplace = request.getParameter("workplace");
        String place = request.getParameter("place");
        String qq = request.getParameter("qq");

        // 3. 插入数据（包含userName）
        try (Connection conn = DBUtil.getConnection()) {
            String sql = "INSERT INTO friend (userName, name, phone, email, workplace, place, qq) VALUES (?, ?, ?, ?, ?, ?, ?)";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, loginUser); // 关联当前登录用户
            ps.setString(2, name);
            ps.setString(3, phone);
            ps.setString(4, email);
            ps.setString(5, workplace);
            ps.setString(6, place);
            ps.setString(7, qq);

            int rows = ps.executeUpdate();
            if (rows > 0) {
                response.sendRedirect(request.getContextPath() + "/index.jsp");
            } else {
                response.getWriter().write("添加失败！");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("添加出错：" + e.getMessage());
        }
    }
}