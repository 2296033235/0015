<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<div>
  <h2>修改个人信息</h2>
  <form action="${pageContext.request.contextPath}/updateUserInfoServlet" method="post">
    <div style="margin: 10px 0;">
      <label>用户名：</label>
      <input type="text" name="username" value="<%= session.getAttribute("loginUser") %>" readonly>
    </div>
    <div style="margin: 10px 0;">
      <label>手机号：</label>
      <input type="text" name="phone" placeholder="请输入新手机号" required>
    </div>
    <div style="margin: 10px 0;">
      <label>邮箱：</label>
      <input type="email" name="email" placeholder="请输入新邮箱" required>
    </div>
    <button type="submit">保存修改</button>
  </form>
</div>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<html>
<head>
  <title>通讯录管理系统</title>
  <style>
    * {margin: 0; padding: 0; box-sizing: border-box;}
    body {font-family: "微软雅黑";}
    .container {
      display: flex;
      width: 100%;
      height: 100vh;
    }
    .sidebar {
      width: 200px;
      background: #2c3e50;
      color: white;
      padding: 20px 0;
      flex-shrink: 0;
    }
    .sidebar h3 {
      text-align: center;
      margin: 0 0 20px;
      padding-bottom: 10px;
      border-bottom: 1px solid #34495e;
    }
    .sidebar h4 {
      padding-left: 20px;
      margin: 15px 0 5px;
      font-size: 14px;
      color: #bdc3c7;
    }
    .sidebar ul {
      list-style: none;
      padding: 0;
    }
    .sidebar li {
      margin: 5px 0;
    }
    .sidebar a {
      color: white;
      text-decoration: none;
      padding: 8px 20px;
      display: block;
      font-size: 14px;
    }
    .sidebar a:hover {
      background: #34495e;
    }
    .main-content {
      flex: 1;
      padding: 20px;
      background: #f8f9fa;
      overflow: auto;
    }
    .user-info {
      text-align: right;
      margin-bottom: 20px;
      padding: 10px;
      background: white;
      border-radius: 4px;
      box-shadow: 0 1px 2px #eee;
    }
  </style>
</head>
<body>
<%
  // 1. 登录验证
  String loginUser = (String) session.getAttribute("loginUser");
  if (loginUser == null) {
    response.sendRedirect(request.getContextPath() + "/login.jsp");
    return;
  }
  // 2. 确定要加载的内容页（直接写死默认值，避免解析错误）
  String contentPage = "listFriend.jsp";
  String paramPage = request.getParameter("contentPage");
  if (paramPage != null && paramPage.endsWith(".jsp")) {
    contentPage = paramPage;
  }
%>

<div class="container">
  <!-- 左侧功能模块 -->
  <div class="sidebar">
    <h3>功能模块</h3>
    <ul>
      <li><h4>个人中心</h4></li>
      <li><a href="<%= request.getContextPath() %>/layout.jsp?contentPage=userInfo.jsp">修改个人信息</a></li>
      <li><a href="<%= request.getContextPath() %>/layout.jsp?contentPage=changePwd.jsp">修改密码</a></li>

      <li><h4>通讯录</h4></li>
      <li><a href="<%= request.getContextPath() %>/layout.jsp?contentPage=listFriend.jsp">查看所有联系人</a></li>
      <li><a href="<%= request.getContextPath() %>/layout.jsp?contentPage=addfriend.jsp">添加新联系人</a></li>
    </ul>
  </div>

  <!-- 右侧主内容区 -->
  <div class="main-content">
    <div class="user-info">
      当前登录：<%= loginUser %> |
      <a href="<%= request.getContextPath() %>/logoutServlet" style="color: #e74c3c;">退出登录</a>
    </div>

    <!-- 核心：直接写死contentPage，避免EL表达式解析错误 -->
    <jsp:include page="<%= contentPage %>" />
  </div>
</div>
</body>
</html>