<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.util.DBUtil" %>
<%@ page import="java.net.URLDecoder" %>
<html>
<head>
    <title>通讯录管理系统 - 主页</title>
    <style>
        /* 全局样式：适配扩展，统一风格 */
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: "微软雅黑", Arial, sans-serif;
        }
        body {
            background-color: #f5f7fa;
            padding: 20px;
        }

        /* 顶部导航栏：放全局功能（退出、个人中心），易扩展 */
        .header {
            background-color: #2c3e50;
            color: white;
            padding: 15px 20px;
            border-radius: 8px;
            margin-bottom: 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .header .title {
            font-size: 20px;
            font-weight: bold;
        }
        .header .user-actions button {
            background-color: #3498db;
            color: white;
            border: none;
            padding: 8px 15px;
            border-radius: 4px;
            cursor: pointer;
            margin-left: 10px;
            transition: background-color 0.3s;
        }
        .header .user-actions button:hover {
            background-color: #2980b9;
        }

        /* 功能按钮区：模块化，新增功能只需加button */
        .function-bar {
            background-color: white;
            padding: 15px;
            border-radius: 8px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
            margin-bottom: 20px;
            display: flex;
            gap: 10px;
            flex-wrap: wrap; /* 按钮多了自动换行，适配扩展 */
        }
        .function-btn {
            background-color: #27ae60;
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 4px;
            cursor: pointer;
            transition: all 0.3s;
        }
        .function-btn:hover {
            background-color: #219653;
            transform: translateY(-2px);
        }
        .function-btn.secondary {
            background-color: #95a5a6;
        }
        .function-btn.secondary:hover {
            background-color: #7f8c8d;
        }

        /* 联系人列表区：核心展示模块 */
        .contact-container {
            background-color: white;
            padding: 20px;
            border-radius: 8px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
        }
        .contact-title {
            font-size: 18px;
            margin-bottom: 15px;
            color: #2c3e50;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .contact-table {
            width: 100%;
            border-collapse: collapse;
        }
        .contact-table th, .contact-table td {
            border: 1px solid #ddd;
            padding: 12px 15px;
            text-align: left;
        }
        .contact-table th {
            background-color: #f8f9fa;
            color: #2c3e50;
            font-weight: bold;
        }
        .contact-table tr:hover {
            background-color: #f5f5f5;
        }
        .operate-btn {
            padding: 5px 10px;
            border: none;
            border-radius: 3px;
            cursor: pointer;
            margin-right: 5px;
        }
        .edit-btn {
            background-color: #3498db;
            color: white;
        }
        .delete-btn {
            background-color: #e74c3c;
            color: white;
        }

        /* 弹窗样式：新增/编辑联系人用，后续扩展功能可复用 */
        .modal {
            display: none; /* 默认隐藏，点击新增按钮显示 */
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background-color: rgba(0,0,0,0.5);
            z-index: 999;
            justify-content: center;
            align-items: center;
        }
        .modal-content {
            background-color: white;
            padding: 25px;
            border-radius: 8px;
            width: 500px;
            max-width: 90%;
        }
        .modal-title {
            font-size: 18px;
            margin-bottom: 20px;
            color: #2c3e50;
        }
        .form-group {
            margin-bottom: 15px;
        }
        .form-group label {
            display: block;
            margin-bottom: 5px;
            color: #34495e;
        }
        .form-group input {
            width: 100%;
            padding: 8px 10px;
            border: 1px solid #ddd;
            border-radius: 4px;
        }
        .modal-actions {
            display: flex;
            justify-content: flex-end;
            gap: 10px;
            margin-top: 20px;
        }
        .modal-btn {
            padding: 8px 15px;
            border: none;
            border-radius: 4px;
            cursor: pointer;
        }
        .confirm-btn {
            background-color: #27ae60;
            color: white;
        }
        .cancel-btn {
            background-color: #95a5a6;
            color: white;
        }

        /* 空数据提示：提升用户体验 */
        .empty-tip {
            text-align: center;
            padding: 30px;
            color: #7f8c8d;
            font-size: 16px;
        }
    </style>
</head>
<body>
<%-- 登录验证：未登录自动跳转到登录页 --%>
<%
    String loginUser = (String) session.getAttribute("loginUser");
    if (loginUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>

<%-- 1. 顶部导航栏：全局功能区（易扩展） --%>
<div class="header">
    <div class="title">通讯录管理系统 - 欢迎您，<%= loginUser %></div>
    <div class="user-actions">
        <button onclick="window.location.href='userCenter.jsp'">个人中心</button>
        <button onclick="location.href='logoutServlet'">安全退出</button>
    </div>
</div>

<%-- 2. 功能按钮区：核心操作（新增功能只需加button） --%>
<div class="function-bar">
    <button class="function-btn" onclick="openModal('add')">新增联系人</button>
    <button class="function-btn secondary" onclick="refreshTable()">刷新列表</button>
    <button class="function-btn secondary" onclick="exportContacts()">导出通讯录</button>
    <button class="function-btn secondary" onclick="importContacts()">导入通讯录</button>
    <%-- 后续新增功能示例：
    <button class="function-btn" onclick="goToModule('统计分析')">统计分析</button>
    <button class="function-btn" onclick="goToModule('批量操作')">批量操作</button>
    --%>
</div>
<%-- 替换index.jsp中原有的多输入框搜索栏，保留单个输入框 --%>
<div class="search-bar">
    <style>
        .search-bar {
            background-color: white;
            padding: 15px;
            border-radius: 8px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
            margin-bottom: 20px;
            display: flex;
            gap: 10px;
            align-items: center;
        }
        .search-input {
            padding: 8px 12px;
            border: 1px solid #ddd;
            border-radius: 4px;
            width: 300px;
        }
        .search-btn {
            background-color: #3498db;
            color: white;
            border: none;
            padding: 8px 20px;
            border-radius: 4px;
            cursor: pointer;
        }
        .reset-btn {
            background-color: #6c757d;
            color: white;
            border: none;
            padding: 8px 20px;
            border-radius: 4px;
            cursor: pointer;
        }
    </style>
    <input type="text" class="search-input" id="searchKeyword" placeholder="输入姓名/号码/学校/住址等关键词搜索..."
           value="<%= request.getParameter("keyword") == null ? "" : URLDecoder.decode(request.getParameter("keyword"), "UTF-8") %>">
    <a href="searchFriend.jsp"><button class="search-btn">搜索联系人</button></a>
    <button class="reset-btn" onclick="resetSearch()">重置</button>
</div>

<%-- 原有：联系人列表区 --%>
<div class="contact-container">
    <!-- 列表内容不变 -->
</div>
<%-- 3. 联系人列表展示区 --%>
<div class="contact-container">
    <div class="contact-title">
        <span>联系人列表</span>
        <span>共 <%= getContactCount(loginUser) %> 条记录</span>
    </div>

    <%-- 联系人表格 --%>
    <table class="contact-table" id="contactTable">
        <thead>
        <tr>
            <th>姓名</th>
            <th>手机号</th>
            <th>邮箱</th>
            <th>备注</th>
            <th>操作</th>
        </tr>
        </thead>
        <tbody>
        <%
            // 查询联系人列表
            List<Map<String, String>> friendList = getContactList(loginUser);
            if (friendList.isEmpty()) {
        %>
        <tr>
            <td colspan="5" class="empty-tip">暂无联系人，点击「新增联系人」添加</td>
        </tr>
        <%
        } else {
            for (Map<String, String> friend : friendList) {
        %>
        <tr>
            <td>
                <a href="contactDetail.jsp?name=<%= friend.get("name") %>" style="color: #3498db; text-decoration: none;">
                    <%= friend.get("name") %>
                </a>
            </td>
            <td><%= friend.get("phone") %></td>
            <td><%= friend.get("email") %></td>
            <td><%= friend.get("remark") == null ? "无" : friend.get("remark") %></td>
            <td>
                <button class="operate-btn edit-btn" onclick="openModal('edit',
                        '<%= friend.get("name") %>',
                        '<%= friend.get("phone") %>',
                        '<%= friend.get("email") %>',
                        '<%= friend.get("remark") %>',
                        '<%= friend.get("school") %>',
                        '<%= friend.get("birthday") %>',
                        '<%= friend.get("qq") %>'
                        )">编辑</button>
                <button class="operate-btn delete-btn" onclick="deleteContact('<%= friend.get("name") %>')">删除</button>
            </td>
        </tr>
        <%
                }
            }
        %>
        </tbody>
    </table>
</div>

<%-- 4. 新增/编辑联系人弹窗（复用型，易扩展） --%>
<div class="modal" id="contactModal">
    <div class="modal-content">
        <div class="modal-title" id="modalTitle">新增联系人</div>
        <form id="contactForm" method="post" action="contactServlet">
            <input type="hidden" name="action" id="formAction" value="add">
            <input type="hidden" name="oldName" id="oldName" value="">

            <div class="form-group">
                <label for="name">姓名 *</label>
                <input type="text" id="name" name="name" required placeholder="请输入姓名">
            </div>
            <div class="form-group">
                <label for="phone">手机号 *</label>
                <input type="text" id="phone" name="phone" required placeholder="请输入手机号">
            </div>
            <div class="form-group">
                <label for="email">邮箱</label>
                <input type="email" id="email" name="email" placeholder="请输入邮箱（选填）">
            </div>
            <div class="form-group">
                <label for="remark">备注</label>
                <input type="text" id="remark" name="remark" placeholder="请输入备注（选填）">
            </div>
            <%-- 在弹窗的form-group区域新增以下代码 --%>
            <div class="form-group">
                <label for="school">学校</label>
                <input type="text" id="school" name="school" placeholder="请输入学校（选填）">
            </div>
            <div class="form-group">
                <label for="birthday">生日</label>
                <input type="text" id="birthday" name="birthday" placeholder="如：2000-01-01（选填）">
            </div>
            <div class="form-group">
                <label for="qq">QQ号</label>
                <input type="text" id="qq" name="qq" placeholder="请输入QQ号（选填）">
            </div>
            <div class="modal-actions">
                <button type="button" class="modal-btn cancel-btn" onclick="closeModal()">取消</button>
                <button type="submit" class="modal-btn confirm-btn">确认保存</button>
            </div>
        </form>
    </div>
</div>

<%-- 5. 核心JS：控制弹窗、刷新、删除等功能（易扩展） --%>
<script>
    // 打开新增/编辑弹窗
    function openModal(type, name, phone, email, remark, school, birthday, qq) {
        const modal = document.getElementById('contactModal');
        const modalTitle = document.getElementById('modalTitle');
        const formAction = document.getElementById('formAction');
        const oldName = document.getElementById('oldName');

        // 重置表单
        document.getElementById('contactForm').reset();

        if (type === 'add') {
            modalTitle.innerText = '新增联系人';
            formAction.value = 'add';
            oldName.value = '';
        } else if (type === 'edit') {
            modalTitle.innerText = '编辑联系人';
            formAction.value = 'edit';
            oldName.value = name;
            // 填充原有数据
            document.getElementById('name').value = name;
            document.getElementById('phone').value = phone;
            document.getElementById('email').value = email || '';
            document.getElementById('remark').value = remark || '';
            document.getElementById('school').value = school || '';
            document.getElementById('birthday').value = birthday || '';
            document.getElementById('qq').value = qq || '';
        }
        modal.style.display = 'flex';
    }

    // 关闭弹窗
    function closeModal() {
        document.getElementById('contactModal').style.display = 'none';
    }

    // 刷新联系人列表
    function refreshTable() {
        window.location.reload();
    }

    // 删除联系人
    function deleteContact(name) {
        // 1. 强制确认弹窗，避免误点
        let isConfirm = window.confirm(`确定要删除联系人「${name}」吗？`);
        if (!isConfirm) {
            return; // 取消则直接返回
        }

        // 2. 手动拼接URL，确保参数不丢失
        let baseUrl = "contactServlet";
        let encodeName = encodeURIComponent(name); // 中文编码
        let fullUrl = baseUrl + "?action=delete&name=" + encodeName;

        // 3. 强制跳转（替代location.href，避免浏览器拦截）
        window.location.replace(fullUrl);
    }

    // 导出通讯录（预留扩展）
    function exportContacts() {
        alert('导出功能开发中，后续可集成Excel导出！');
        // 后续扩展：location.href = 'exportServlet';
    }

    // 导入通讯录（预留扩展）
    function importContacts() {
        alert('导入功能开发中，后续可集成Excel导入！');
        // 后续扩展：打开文件上传弹窗
    }

    // 跳转到其他模块（预留扩展）
    function goToModule(moduleName) {
        alert(`进入「${moduleName}」模块，后续可开发对应功能！`);
        // 后续扩展：location.href = `${moduleName}.jsp`;
    }

    // 点击弹窗外部关闭
    window.onclick = function(event) {
        const modal = document.getElementById('contactModal');
        if (event.target === modal) {
            closeModal();
        }
    }
    // 搜索联系人（拼接参数跳转到带搜索条件的主页）
    // 简化搜索函数：只传递单个关键词
    function searchContacts() {
        let keyword = document.getElementById('searchKeyword').value.trim();
        let encodeKeyword = encodeURIComponent(keyword); // 中文编码
        window.location.href = 'index.jsp?keyword=' + encodeKeyword;
    }

    // 重置函数：清空关键词并刷新
    function resetSearch() {
        document.getElementById('searchKeyword').value = '';
        window.location.href = 'index.jsp';
    }

    // 重置搜索条件
    function resetSearch() {
        document.getElementById('searchName').value = '';
        document.getElementById('searchPhone').value = '';
        document.getElementById('searchSchool').value = '';
        document.getElementById('searchBirthday').value = '';
        document.getElementById('searchAddress').value = '';
        // 重置后刷新主页（清空搜索结果）
        window.location.href = 'index.jsp';
    }
</script>
<%-- 6. 数据库操作工具方法（封装复用） --%>
<%!
    // 获取联系人列表
    private List<Map<String, String>> getContactList(String userName) {
        List<Map<String, String>> list = new java.util.ArrayList<>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT name, phone, email, remark, school, birthday, qq FROM friend WHERE userName=?";
            ps = conn.prepareStatement(sql);
            ps.setString(1, userName);
            rs = ps.executeQuery();
            while (rs.next()) {
                Map<String, String> map = new java.util.HashMap<>();
                map.put("name", rs.getString("name"));
                map.put("phone", rs.getString("phone"));
                map.put("email", rs.getString("email"));
                map.put("remark", rs.getString("remark"));
                map.put("school", rs.getString("school"));
                map.put("birthday", rs.getString("birthday"));
                map.put("qq", rs.getString("qq"));
                list.add(map);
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
        return list;
    }

    // 获取联系人总数
    private int getContactCount(String userName) {
        int count = 0;
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM friend WHERE userName=?";
            ps = conn.prepareStatement(sql);
            ps.setString(1, userName);
            rs = ps.executeQuery();
            if (rs.next()) {
                count = rs.getInt(1);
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
        return count;
    }
%>

</body>
</html>