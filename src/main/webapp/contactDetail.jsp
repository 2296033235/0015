<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.util.DBUtil" %>
<html>
<head>
    <title>联系人详情 - 通讯录管理系统</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: "微软雅黑";
        }
        body {
            background-color: #f5f7fa;
            padding: 30px;
        }
        .back-btn {
            margin-bottom: 20px;
        }
        .back-btn a {
            background-color: #3498db;
            color: white;
            padding: 8px 15px;
            border-radius: 4px;
            text-decoration: none;
        }
        .detail-card {
            background-color: white;
            padding: 30px;
            border-radius: 8px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
            max-width: 600px;
            margin: 0 auto;
        }
        .card-title {
            font-size: 22px;
            color: #2c3e50;
            margin-bottom: 25px;
            padding-bottom: 10px;
            border-bottom: 1px solid #eee;
            text-align: center;
        }
        .detail-item {
            display: flex;
            margin-bottom: 18px;
        }
        .label {
            width: 100px;
            font-weight: bold;
            color: #34495e;
            line-height: 30px;
        }
        .value {
            flex: 1;
            color: #2c3e50;
            line-height: 30px;
            padding-left: 10px;
        }
        .empty {
            color: #95a5a6;
        }
    </style>
</head>
<body>
<%-- 登录验证：未登录跳回登录页 --%>
<%
    String loginUser = (String) session.getAttribute("loginUser");
    if (loginUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    // 获取点击的联系人姓名
    String name = request.getParameter("name");
    if (name == null || name.isEmpty()) {
        response.sendRedirect("index.jsp");
        return;
    }
    // 从数据库查询该联系人的所有详情
    String phone = "";
    String email = "";
    String remark = "";
    String school = "";
    String birthday = "";
    String qq = "";
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    try {
        conn = DBUtil.getConnection();
        // 注意：这里的字段顺序要和数据库一致
        String sql = "SELECT phone, email, remark, school, birthday, qq FROM friend WHERE name=? AND userName=?";
        ps = conn.prepareStatement(sql);
        ps.setString(1, name);
        ps.setString(2, loginUser);
        rs = ps.executeQuery();
        if (rs.next()) {
            phone = rs.getString("phone") == null ? "" : rs.getString("phone");
            email = rs.getString("email") == null ? "" : rs.getString("email");
            remark = rs.getString("remark") == null ? "" : rs.getString("remark");
            school = rs.getString("school") == null ? "" : rs.getString("school");
            birthday = rs.getString("birthday") == null ? "" : rs.getString("birthday");
            qq = rs.getString("qq") == null ? "" : rs.getString("qq");
        } else {
            // 没有找到该联系人，跳回主页
            response.sendRedirect("index.jsp");
            return;
        }
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        try {
            if (rs != null) rs.close();
            if (ps != null) ps.close();
            if (conn != null) conn.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
%>

<%-- 返回主页按钮 --%>
<div class="back-btn">
    <a href="index.jsp">← 返回通讯录主页</a>
</div>

<%-- 联系人详情卡片 --%>
<div class="detail-card">
    <div class="card-title"><%= name %> 的联系人详情</div>

    <div class="detail-item">
        <div class="label">姓名：</div>
        <div class="value"><%= name %></div>
    </div>

    <div class="detail-item">
        <div class="label">手机号：</div>
        <div class="value"><%= phone.isEmpty() ? "<span class='empty'>未填写</span>" : phone %></div>
    </div>

    <div class="detail-item">
        <div class="label">邮箱：</div>
        <div class="value"><%= email.isEmpty() ? "<span class='empty'>未填写</span>" : email %></div>
    </div>

    <div class="detail-item">
        <div class="label">学校：</div>
        <div class="value"><%= school.isEmpty() ? "<span class='empty'>未填写</span>" : school %></div>
    </div>

    <div class="detail-item">
        <div class="label">生日：</div>
        <div class="value"><%= birthday.isEmpty() ? "<span class='empty'>未填写</span>" : birthday %></div>
    </div>

    <div class="detail-item">
        <div class="label">QQ号：</div>
        <div class="value"><%= qq.isEmpty() ? "<span class='empty'>未填写</span>" : qq %></div>
    </div>

    <div class="detail-item">
        <div class="label">备注：</div>
        <div class="value"><%= remark.isEmpty() ? "<span class='empty'>未填写</span>" : remark %></div>
    </div>
</div>
</body>
</html>