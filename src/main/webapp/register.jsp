<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
    <title>用户注册</title>
    <style>
        /* 页面样式，让注册框居中美观 */
        .register-box {
            width: 300px;
            margin: 50px auto;
            padding: 20px;
            border: 1px solid #ccc;
            border-radius: 5px;
        }
        /* 输入框样式 */
        input {
            width: 100%;
            margin: 8px 0;
            padding: 8px;
            box-sizing: border-box;
            border: 1px solid #ddd;
            border-radius: 3px;
        }
        /* 按钮样式 */
        button {
            width: 100%;
            padding: 10px;
            background: #0088ff;
            color: white;
            border: none;
            border-radius: 3px;
            cursor: pointer;
        }
        button:hover {
            background: #0066cc;
        }
        /* 错误提示文字样式 */
        .error {
            color: red;
            font-size: 12px;
            text-align: center;
            margin-bottom: 10px;
        }
        /* 跳转登录的文字样式 */
        .link {
            text-align: center;
            margin-top: 10px;
            font-size: 12px;
        }
        .link a {
            color: #0088ff;
            text-decoration: none;
        }
    </style>
    <script>
        // 前端表单验证函数（提交前触发）
        function checkForm() {
            // 获取输入框的值
            let username = document.getElementById("username").value;
            let phone = document.getElementById("phone").value;
            let password = document.getElementById("password").value;
            let tip = document.getElementById("tip"); // 错误提示框

            // 1. 验证用户名（至少3位）
            if (username.length < 3) {
                tip.innerText = "用户名至少需要3个字符！";
                return false; // 阻止表单提交
            }
            // 2. 验证手机号（11位，以13/14/15/16/17/18/19开头）
            if (!/^1[3-9]\d{9}$/.test(phone)) {
                tip.innerText = "请输入正确的手机号！";
                return false;
            }
            // 3. 验证密码（至少6位）
            if (password.length < 6) {
                tip.innerText = "密码至少需要6个字符！";
                return false;
            }

            // 所有验证通过，清空提示，允许提交
            tip.innerText = "";
            return true;
        }
    </script>
</head>
<body>
<div class="register-box">
    <h2 style="text-align: center;">用户注册</h2>
    <!-- 错误提示框 -->
    <div class="error" id="tip"></div>
    <!-- 注册表单：提交时触发checkForm验证，action指向注册Servlet -->
    <form action="registerServlet" method="post" onsubmit="return checkForm()">
        用户名：<input type="text" name="username" id="username" placeholder="请输入用户名" required><br>
        手机号：<input type="text" name="phone" id="phone" placeholder="请输入手机号" required><br>
        密码：<input type="password" name="password" id="password" placeholder="请输入密码" required><br>
        学校：<input type="text" name="school" id="school" placeholder="选填：学校"><br>
        邮箱：<input type="email" name="email" id="email" placeholder="选填：邮箱"><br>
        <button type="submit">提交注册</button>
    </form>
    <!-- 跳转到登录页的链接 -->
    <div class="link">
        已有账号？<a href="login.jsp">点击登录</a>
    </div>
</div>
</body>
</html>