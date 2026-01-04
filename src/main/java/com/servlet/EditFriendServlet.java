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

@WebServlet("/editFriendServlet")
public class EditFriendServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        // 1. 初始化变量
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            // 2. 验证登录
            HttpSession session = request.getSession();
            String loginUser = (String) session.getAttribute("loginUser");
            if (loginUser == null || loginUser.trim().isEmpty()) {
                response.sendRedirect(request.getContextPath() + "/login.jsp");
                return;
            }

            // 3. 获取参数（加非空判断）
            String oldName = request.getParameter("oldName");
            String newName = request.getParameter("name");
            String newPhone = request.getParameter("phone");
            String newEmail = request.getParameter("email");
            String newRemark = request.getParameter("remark");

            if (oldName == null || newName == null || newPhone == null) {
                response.getWriter().write("<script>alert('姓名/电话不能为空！');history.back();</script>");
                return;
            }

            // 4. 数据库更新
            conn = DBUtil.getConnection();
            String sql = "UPDATE friend SET name=?, phone=?, email=?, remark=? WHERE userName=? AND name=?";
            ps = conn.prepareStatement(sql);
            ps.setString(1, newName);
            ps.setString(2, newPhone);
            ps.setString(3, newEmail == null ? "" : newEmail);
            ps.setString(4, newRemark == null ? "" : newRemark);
            ps.setString(5, loginUser);
            ps.setString(6, oldName);

            int rows = ps.executeUpdate();
            if (rows > 0) {
                response.sendRedirect(request.getContextPath() + "/index.jsp");
            } else {
                response.getWriter().write("<script>alert('编辑失败：未找到联系人或无修改！');history.back();</script>");
            }
        } catch (Exception e) {
            // 友好提示，避免500
            response.getWriter().write("<script>alert('编辑出错：" + e.getMessage().replace("'", "\"") + "');history.back();</script>");
            e.printStackTrace();
        } finally {
            // 强制关闭连接，防止泄露
            try {
                if (ps != null) ps.close();
                if (conn != null) conn.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/layout.jsp?contentPage=listFriend.jsp");
    }
}