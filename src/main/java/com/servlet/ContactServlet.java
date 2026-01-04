package com.servlet;

import com.util.DBUtil;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLDecoder;
import java.sql.Connection;
import java.sql.PreparedStatement;

@WebServlet("/contactServlet")
public class ContactServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        String userName = (String) request.getSession().getAttribute("loginUser");

        // 新增联系人
        if ("add".equals(action)) {
            String name = request.getParameter("name");
            String phone = request.getParameter("phone");
            String email = request.getParameter("email");
            String remark = request.getParameter("remark");
            String school = request.getParameter("school");
            String birthday = request.getParameter("birthday");
            String qq = request.getParameter("qq");

            try (Connection conn = DBUtil.getConnection()) {
                String sql = "INSERT INTO friend (name, phone, email, remark, userName, school, birthday, qq) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";                PreparedStatement ps = conn.prepareStatement(sql);
                ps.setString(1, name);
                ps.setString(2, phone);
                ps.setString(3, email);
                ps.setString(4, remark);
                ps.setString(5, userName);
                ps.setString(6, school);
                ps.setString(7, birthday);
                ps.setString(8, qq);
                ps.executeUpdate();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        // 编辑联系人
        else if ("edit".equals(action)) {
            String oldName = request.getParameter("oldName");
            String newName = request.getParameter("name");
            String phone = request.getParameter("phone");
            String email = request.getParameter("email");
            String remark = request.getParameter("remark");
            String school = request.getParameter("school");
            String birthday = request.getParameter("birthday");
            String qq = request.getParameter("qq");

            try (Connection conn = DBUtil.getConnection()) {
                // 补全SQL：包含school、birthday、qq
                String sql = "UPDATE friend SET name=?, phone=?, email=?, remark=?, school=?, birthday=?, qq=? WHERE name=? AND userName=?";
                PreparedStatement ps = conn.prepareStatement(sql);
                // 1-4：原有字段
                ps.setString(1, newName);
                ps.setString(2, phone);
                ps.setString(3, email);
                ps.setString(4, remark);
                // 5-7：新增字段（学校、生日、QQ）
                ps.setString(5, school);
                ps.setString(6, birthday);
                ps.setString(7, qq);
                // 8-9：WHERE条件（旧姓名、用户名）
                ps.setString(8, oldName);
                ps.setString(9, userName);
                ps.executeUpdate();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        // 重定向回主页
        response.sendRedirect("index.jsp");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // 1. 强制设置编码（双重保障）
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        // 2. 打印所有参数（排查参数传递）
        String action = request.getParameter("action");
        String name = request.getParameter("name");
        String userName = (String) request.getSession().getAttribute("loginUser");
        System.out.println("===== 删除请求参数 =====");
        System.out.println("action: " + action);
        System.out.println("name: " + name);
        System.out.println("loginUser: " + userName);
        System.out.println("========================");

        // 3. 严格判空
        if (action == null || !"delete".equals(action)) {
            System.out.println("删除失败：action参数错误");
            response.sendRedirect("index.jsp");
            return;
        }
        if (name == null || name.trim().isEmpty()) {
            System.out.println("删除失败：姓名参数为空");
            response.sendRedirect("index.jsp");
            return;
        }
        if (userName == null || userName.trim().isEmpty()) {
            System.out.println("删除失败：未登录（userName为空）");
            response.sendRedirect("login.jsp");
            return;
        }

        // 4. 执行删除（加异常捕获+日志）
        try (Connection conn = DBUtil.getConnection()) {
            String sql = "DELETE FROM friend WHERE name=? AND userName=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            // 解码中文姓名（防止编码后匹配不到）
            String decodeName = URLDecoder.decode(name, "UTF-8");
            ps.setString(1, decodeName);
            ps.setString(2, userName);

            int rows = ps.executeUpdate();
            System.out.println("删除SQL执行结果：受影响行数=" + rows);

            // 5. 提示删除结果（可选）
            if (rows > 0) {
                System.out.println("删除成功：" + decodeName);
            } else {
                System.out.println("删除失败：未找到该联系人（姓名=" + decodeName + ", 用户=" + userName + "）");
            }
        } catch (Exception e) {
            System.out.println("删除失败：SQL异常");
            e.printStackTrace(); // 打印完整异常栈
        }

        // 6. 强制跳转回主页
        response.sendRedirect("index.jsp");
    }
}