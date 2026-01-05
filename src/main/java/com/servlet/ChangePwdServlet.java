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
import java.sql.ResultSet;

@WebServlet("/changePwdServlet")
public class ChangePwdServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        // 1. 获取参数
        String username = request.getParameter("username");
        String oldPwd = request.getParameter("oldPwd");
        String newPwd = request.getParameter("newPwd");
        String confirmPwd = request.getParameter("confirmPwd");

        // 2. 基础校验（后端兜底）
        if (newPwd == null || newPwd.length() < 6) {
            response.sendRedirect("userCenter.jsp?tipMsg=新密码不少于6位！&tipType=tip-error");
            return;
        }
        if (!newPwd.equals(confirmPwd)) {
            response.sendRedirect("userCenter.jsp?tipMsg=两次密码不一致！&tipType=tip-error");
            return;
        }

        // 3. 校验原密码（核心：查数据库对比）
        try (Connection conn = DBUtil.getConnection()) {
            String sql = "SELECT password FROM user WHERE username=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, username);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                String dbPwd = rs.getString("password");
                // 原密码错误
                if (!dbPwd.equals(oldPwd)) {
                    response.sendRedirect("userCenter.jsp?tipMsg=原密码错误！&tipType=tip-error");
                    return;
                }
                // 原密码正确，更新密码
                String updateSql = "UPDATE user SET password=? WHERE username=?";
                ps = conn.prepareStatement(updateSql);
                ps.setString(1, newPwd);
                ps.setString(2, username);
                ps.executeUpdate();
                // 修改成功
                response.sendRedirect("userCenter.jsp?tipMsg=密码修改成功！&tipType=tip-success");
            } else {
                response.sendRedirect("userCenter.jsp?tipMsg=用户不存在！&tipType=tip-error");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("userCenter.jsp?tipMsg=修改失败，请重试！&tipType=tip-error");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        doPost(request, response);
    }
}