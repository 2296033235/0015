<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
  <title>登录</title>
  <style>
    /* 基础样式 */
    .login-box {
      width: 350px;
      margin: 100px auto;
      padding: 20px;
      border: 1px solid #ccc;
      border-radius: 5px;
    }
    .form-item {
      margin: 15px 0;
    }
    .form-item input {
      width: 100%;
      padding: 8px;
      box-sizing: border-box;
    }
    .login-btn {
      width: 100%;
      padding: 10px;
      background: #0088ff;
      color: white;
      border: none;
      border-radius: 5px;
      cursor: pointer;
      margin-bottom: 10px;
    }
    /* 错误提示样式 */
    .error-tip {
      padding: 10px;
      background: #fef0f0;
      color: #ff4444;
      border: 1px solid #ffcccc;
      border-radius: 5px;
      text-align: center;
      margin-bottom: 15px;
      display: none;
    }
    /* 注册链接样式 */
    .register-link {
      text-align: center;
    }
    .register-link a {
      color: #0088ff;
      text-decoration: none;
    }
    .register-link a:hover {
      text-decoration: underline;
    }
  </style>
</head>
<body>
<div class="login-box">
  <h2 style="text-align: center;">用户登录</h2>

  <!-- 错误提示框 -->
  <div class="error-tip" id="errorTip">用户名或密码错误！</div>

  <!-- 登录表单 -->
  <form action="${pageContext.request.contextPath}/loginServlet" method="post">
    <div class="form-item">
      <label>用户名：</label>
      <input type="text" name="username" required>
    </div>
    <div class="form-item">
      <label>密码：</label>
      <input type="password" name="password" required>
    </div>
    <button type="submit" class="login-btn">登录</button>

    <!-- 注册按钮/链接 -->
    <div class="register-link">
      还没有账号？<a href="${pageContext.request.contextPath}/register.jsp">点击注册</a>
    </div>
  </form>
</div>

<script>
  // 检测URL中的error参数，显示提示
  if (location.href.indexOf("error=1") > -1) {
    document.getElementById("errorTip").style.display = "block";
    // 3秒后自动隐藏
    setTimeout(() => {
      document.getElementById("errorTip").style.display = "none";
    }, 3000);
  }
</script>
</body>
</html>