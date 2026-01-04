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