<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<div>
  <h2>修改密码</h2>
  <form action="${pageContext.request.contextPath}/changePwdServlet" method="post">
    <div style="margin: 10px 0;">
      <label>原密码：</label>
      <input type="password" name="oldPwd" required>
    </div>
    <div style="margin: 10px 0;">
      <label>新密码：</label>
      <input type="password" name="newPwd" required>
    </div>
    <div style="margin: 10px 0;">
      <label>确认新密码：</label>
      <input type="password" name="confirmPwd" required>
    </div>
    <button type="submit">确认修改</button>
  </form>
</div>