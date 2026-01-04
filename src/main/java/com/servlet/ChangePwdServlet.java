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

@WebServlet("/changePwdServlet")
public class ChangePwdServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // 1. 设置编码
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        // 2. 获取参数
        String username = request.getParameter("username");
        String oldPwd = request.getParameter("oldPwd");
        String newPwd = request.getParameter("newPwd");
        String confirmPwd = request.getParameter("confirmPwd");

        // 3. 登录态校验
        HttpSession session = request.getSession();
        String loginUser = (String) session.getAttribute("loginUser");
        if (loginUser == null || !loginUser.equals(username)) {
            response.sendRedirect("login.jsp");
            return;
        }

        // 4. 后端二次校验
        if (newPwd.length() < 6) {
            session.setAttribute("pwdMsg", "新密码不少于6位！");
            session.setAttribute("msgType", "error");
            response.sendRedirect("userCenter.jsp");
            return;
        }
        if (!newPwd.equals(confirmPwd)) {
            session.setAttribute("pwdMsg", "两次输入的新密码不一致！");
            session.setAttribute("msgType", "error");
            response.sendRedirect("userCenter.jsp");
            return;
        }

        // 5. 验证原密码+更新新密码
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            // 验证原密码
            String checkSql = "SELECT password FROM user WHERE username=?";
            ps = conn.prepareStatement(checkSql);
            ps.setString(1, username);
            rs = ps.executeQuery();

            if (rs.next()) {
                String dbOldPwd = rs.getString("password");
                if (!dbOldPwd.equals(oldPwd)) {
                    session.setAttribute("pwdMsg", "原密码错误！");
                    session.setAttribute("msgType", "error");
                } else {
                    // 更新新密码
                    String updateSql = "UPDATE user SET password=? WHERE username=?";
                    ps = conn.prepareStatement(updateSql);
                    ps.setString(1, newPwd);
                    ps.setString(2, username);
                    ps.executeUpdate();

                    // 修改成功提示
                    session.setAttribute("pwdMsg", "密码修改成功！");
                    session.setAttribute("msgType", "success");
                }
            } else {
                session.setAttribute("pwdMsg", "用户不存在！");
                session.setAttribute("msgType", "error");
            }
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("pwdMsg", "密码修改失败，请重试！");
            session.setAttribute("msgType", "error");
        } finally {
            try {
                if (rs != null) rs.close();
                if (ps != null) ps.close();
                if (conn != null) conn.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        // 6. 跳回个人中心（核心：始终返回原界面）
        response.sendRedirect("userCenter.jsp");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        doPost(request, response);
    }
}