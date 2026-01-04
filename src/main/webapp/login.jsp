<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
  <title>登录页</title>
  <style>
    .login-box {width: 300px; margin: 50px auto; padding: 20px; border: 1px solid #ccc;}
    input {width: 100%; margin: 8px 0; padding: 8px; box-sizing: border-box;}
    button {width: 100%; padding: 10px; background: #0088ff; color: white; border: none; cursor: pointer;}
  </style>
</head>
<body>
<div class="login-box">
  <h2>用户登录</h2>
  <form action="loginServlet" method="post">
    用户名：<input type="text" name="username" required><br>
    密码：<input type="password" name="password" required><br>
    <button type="submit">登录</button>
  </form>
  <p style="text-align: center; margin-top: 10px;">
    还没账号？<a href="register.jsp">去注册</a>
  </p>
</div>
</body>
</html>