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
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/listFriendServlet")
public class ListFriendServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        // 1. 获取当前登录用户名
        HttpSession session = request.getSession();
        String loginUser = (String) session.getAttribute("loginUser");
        if (loginUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        // 2. 获取搜索关键词（前端传递的参数名：keyword）
        String keyword = request.getParameter("keyword");
        // 处理空值：无搜索词时置为空字符串，避免SQL报错
        keyword = (keyword == null || keyword.trim().isEmpty()) ? "" : keyword.trim();

        // 3. 查询当前用户的联系人（支持多条件模糊搜索）
        List<Map<String, String>> friendList = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection()) {
            String sql;
            PreparedStatement ps;

            if (keyword.isEmpty()) {
                // 无搜索词：查询全部
                sql = "SELECT name, phone, email, workplace, place, qq, school FROM friend WHERE userName=?";
                ps = conn.prepareStatement(sql);
                ps.setString(1, loginUser);
            } else {
                // 有搜索词：多条件模糊查询（姓名/电话/学校/住址/QQ/工作单位）
                sql = "SELECT name, phone, email, workplace, place, qq, school " +
                        "FROM friend WHERE userName=? " +
                        "AND (name LIKE ? OR phone LIKE ? OR school LIKE ? OR place LIKE ? OR qq LIKE ? OR workplace LIKE ?)";
                ps = conn.prepareStatement(sql);
                ps.setString(1, loginUser);
                // 拼接模糊查询通配符（%表示任意字符）
                String likeKeyword = "%" + keyword + "%";
                ps.setString(2, likeKeyword); // 姓名
                ps.setString(3, likeKeyword); // 电话
                ps.setString(4, likeKeyword); // 学校
                ps.setString(5, likeKeyword); // 住址
                ps.setString(6, likeKeyword); // QQ
                ps.setString(7, likeKeyword); // 工作单位
            }

            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Map<String, String> friend = new HashMap<>();
                friend.put("name", rs.getString("name"));
                friend.put("phone", rs.getString("phone"));
                friend.put("email", rs.getString("email"));
                friend.put("workplace", rs.getString("workplace"));
                friend.put("place", rs.getString("place"));
                friend.put("qq", rs.getString("qq"));
                friend.put("school", rs.getString("school")); // 新增学校字段
                friendList.add(friend);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        // 4. 回传数据到页面（含搜索关键词，保持输入框状态）
        request.setAttribute("friendList", friendList);
        request.setAttribute("keyword", keyword);
        request.getRequestDispatcher("/listFriend.jsp").forward(request, response);
    }
}