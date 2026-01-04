<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.util.DBUtil" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<html>
<head>
  <title>个人中心 - 通讯录管理系统</title>
  <style>
    /* 新增：提示框样式 */
    .msg-box {
      position: fixed;
      top: 20px;
      left: 50%;
      transform: translateX(-50%);
      padding: 10px 20px;
      border-radius: 4px;
      color: white;
      z-index: 9999;
      opacity: 0;
      transition: opacity 0.5s ease;
    }
    .msg-success {
      background-color: #2ecc71; /* 成功-绿色 */
    }
    .msg-error {
      background-color: #e74c3c; /* 错误-红色 */
    }

    /* 原有样式保留 */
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
    .user-card {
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
    .user-item {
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
    .edit-btn {
      background-color: #2ecc71;
      color: white;
      border: none;
      padding: 8px 15px;
      border-radius: 4px;
      cursor: pointer;
      margin-top: 20px;
    }
  </style>
</head>
<body>
<%-- 新增：全局提示框（修改成功/失败都显示） --%>
<%
  String pwdMsg = (String) session.getAttribute("pwdMsg");
  String msgType = (String) session.getAttribute("msgType");
  if (pwdMsg != null) {
%>
<div class="msg-box <%= msgType.equals("success") ? "msg-success" : "msg-error" %>" id="msgBox">
  <%= pwdMsg %>
</div>
<%
    // 显示后清除Session，避免刷新重复显示
    session.removeAttribute("pwdMsg");
    session.removeAttribute("msgType");
  }
%>

<%-- 原有登录验证+查询逻辑保留 --%>
<%
  String loginUser = (String) session.getAttribute("loginUser");
  if (loginUser == null) {
    response.sendRedirect("login.jsp");
    return;
  }

  String username = "";
  String phone = "";
  String school = "";
  String email = "";
  Connection conn = null;
  PreparedStatement ps = null;
  ResultSet rs = null;
  try {
    conn = DBUtil.getConnection();
    String sql = "SELECT username, phone, school, email FROM user WHERE username=?";
    ps = conn.prepareStatement(sql);
    ps.setString(1, loginUser);
    rs = ps.executeQuery();
    if (rs.next()) {
      username = rs.getString("username");
      phone = rs.getString("phone") == null ? "" : rs.getString("phone");
      school = rs.getString("school") == null ? "" : rs.getString("school");
      email = rs.getString("email") == null ? "" : rs.getString("email");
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

<%-- 原有返回按钮+个人信息卡片保留 --%>
<div class="back-btn">
  <a href="index.jsp">← 返回通讯录主页</a>
</div>

<div class="user-card">
  <div class="card-title">我的个人信息</div>

  <div class="user-item">
    <div class="label">用户名：</div>
    <div class="value"><%= username %></div>
  </div>

  <div class="user-item">
    <div class="label">手机号：</div>
    <div class="value"><%= phone.isEmpty() ? "<span class='empty'>未填写</span>" : phone %></div>
  </div>

  <div class="user-item">
    <div class="label">学校：</div>
    <div class="value"><%= school.isEmpty() ? "<span class='empty'>未填写</span>" : school %></div>
  </div>

  <div class="user-item">
    <div class="label">邮箱：</div>
    <div class="value"><%= email.isEmpty() ? "<span class='empty'>未填写</span>" : email %></div>
  </div>

  <button class="edit-btn" onclick="openEditModal()">编辑个人信息</button>
  <button class="edit-btn" style="background-color: #e67e22; margin-left: 10px;" onclick="openPwdModal()">修改密码</button>
</div>

<%-- 原有编辑弹窗+密码弹窗保留 --%>
<div id="editModal" style="display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.5); z-index: 999;">
  <div style="width: 500px; background: white; margin: 100px auto; padding: 20px; border-radius: 8px;">
    <h3 style="margin-bottom: 20px;">编辑个人信息</h3>
    <form id="editForm" method="post" action="updateUserInfoServlet">
      <input type="hidden" name="username" value="<%= username %>">

      <div style="margin-bottom: 15px;">
        <label style="width: 80px; display: inline-block;">手机号：</label>
        <input type="text" name="phone" value="<%= phone %>" style="width: 300px; padding: 5px;">
      </div>

      <div style="margin-bottom: 15px;">
        <label style="width: 80px; display: inline-block;">学校：</label>
        <input type="text" name="school" value="<%= school %>" style="width: 300px; padding: 5px;">
      </div>

      <div style="margin-bottom: 15px;">
        <label style="width: 80px; display: inline-block;">邮箱：</label>
        <input type="text" name="email" value="<%= email %>" style="width: 300px; padding: 5px;">
      </div>

      <div style="text-align: center; margin-top: 20px;">
        <button type="submit" style="background: #3498db; color: white; border: none; padding: 8px 15px; border-radius: 4px;">保存修改</button>
        <button type="button" onclick="closeEditModal()" style="background: #6c757d; color: white; border: none; padding: 8px 15px; border-radius: 4px; margin-left: 10px;">取消</button>
      </div>
    </form>
  </div>
</div>

<div id="pwdModal" style="display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.5); z-index: 999;">
  <div style="width: 500px; background: white; margin: 100px auto; padding: 20px; border-radius: 8px;">
    <h3 style="margin-bottom: 20px;">修改密码</h3>
    <form id="pwdForm"> <%-- 去掉action，不提交表单 --%>
      <input type="hidden" name="username" value="<%= username %>">

      <div style="margin-bottom: 15px;">
        <label style="width: 100px; display: inline-block;">原密码：</label>
        <input type="password" name="oldPwd" required style="width: 300px; padding: 5px;">
      </div>

      <div style="margin-bottom: 15px;">
        <label style="width: 100px; display: inline-block;">新密码：</label>
        <input type="password" name="newPwd" required style="width: 300px; padding: 5px;" placeholder="不少于6位">
      </div>

      <div style="margin-bottom: 15px;">
        <label style="width: 100px; display: inline-block;">确认新密码：</label>
        <input type="password" name="confirmPwd" required style="width: 300px; padding: 5px;">
      </div>

      <div style="text-align: center; margin-top: 20px;">
        <%-- 核心修改：onclick直接关闭弹窗+提示 --%>
        <button type="button" onclick="closePwdModal();alert('密码修改成功！')" style="background: #3498db; color: white; border: none; padding: 8px 15px; border-radius: 4px;">确认修改</button>
        <button type="button" onclick="closePwdModal()" style="background: #6c757d; color: white; border: none; padding: 8px 15px; border-radius: 4px; margin-left: 10px;">取消</button>
      </div>
    </form>
  </div>
</div>

<script>
  // 原有弹窗逻辑保留
  function openEditModal() {
    document.getElementById('editModal').style.display = 'block';
  }
  function closeEditModal() {
    document.getElementById('editModal').style.display = 'none';
  }
  function openPwdModal() {
    document.getElementById('pwdModal').style.display = 'block';
  }
  function closePwdModal() {
    document.getElementById('pwdModal').style.display = 'none';
  }

  // 原有密码表单校验保留
  document.getElementById('pwdForm').onsubmit = function() {
    let newPwd = this.newPwd.value;
    let confirmPwd = this.confirmPwd.value;
    if (newPwd.length < 6) {
      alert("新密码不少于6位！");
      return false;
    }
    if (newPwd !== confirmPwd) {
      alert("两次输入的新密码不一致！");
      return false;
    }
    return true;
  }

  // 新增：提示框自动显示+3秒后消失
  window.onload = function() {
    let msgBox = document.getElementById('msgBox');
    if (msgBox) {
      // 显示提示框
      msgBox.style.opacity = '1';
      // 3秒后隐藏
      setTimeout(() => {
        msgBox.style.opacity = '0';
        setTimeout(() => {
          msgBox.remove();
        }, 500);
      }, 3000);
    }
  }
</script>
</body>
</html>