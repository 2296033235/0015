<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <title>搜索联系人</title>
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
        /* 返回主页按钮 */
        .top-btn-group {
            max-width: 800px;
            margin: 0 auto 20px;
        }
        .back-home-btn {
            padding: 10px 20px;
            background-color: #95a5a6;
            color: white;
            border: none;
            border-radius: 4px;
            cursor: pointer;
        }
        /* 搜索框 */
        .search-container {
            max-width: 800px;
            margin: 0 auto 20px;
            display: flex;
            gap: 10px;
        }
        .search-input {
            flex: 1;
            padding: 10px 15px;
            border: 1px solid #ddd;
            border-radius: 4px;
        }
        .search-btn {
            padding: 10px 20px;
            background-color: #3498db;
            color: white;
            border: none;
            border-radius: 4px;
            cursor: pointer;
        }
        /* 联系人列表 */
        .contact-list {
            max-width: 800px;
            margin: 0 auto;
            background: white;
            border-radius: 8px;
            padding: 20px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
        }
        table {
            width: 100%;
            border-collapse: collapse;
        }
        th, td {
            border: 1px solid #eee;
            padding: 12px;
            text-align: center;
        }
        th {
            background-color: #f8f9fa;
        }
        .edit-btn {
            padding: 5px 10px;
            background-color: #2ecc71;
            color: white;
            border: none;
            border-radius: 4px;
            cursor: pointer;
        }
        .empty-tip {
            text-align: center;
            padding: 30px;
            color: #999;
        }
        /* 编辑弹窗 */
        .edit-modal {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0,0,0,0.5);
            z-index: 999;
            justify-content: center;
            align-items: center;
        }
        .modal-content {
            background: white;
            padding: 30px;
            border-radius: 8px;
            width: 500px;
            box-shadow: 0 2px 20px rgba(0,0,0,0.2);
        }
        .modal-content h3 {
            margin-bottom: 20px;
            text-align: center;
        }
        .form-item {
            margin: 15px 0;
        }
        .form-item label {
            display: inline-block;
            width: 80px;
            text-align: right;
            margin-right: 10px;
        }
        .form-item input {
            padding: 8px;
            width: 300px;
            border: 1px solid #ddd;
            border-radius: 4px;
        }
        .modal-btn-group {
            text-align: center;
            margin-top: 20px;
        }
        .save-btn, .cancel-btn {
            padding: 8px 20px;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            margin: 0 10px;
        }
        .save-btn {
            background: #2ecc71;
            color: white;
        }
        .cancel-btn {
            background: #e74c3c;
            color: white;
        }
    </style>
</head>
<body>
<%-- 返回主页按钮 --%>
<div class="top-btn-group">
    <button class="back-home-btn" onclick="window.location.href='index.jsp'">返回主页</button>
</div>

<%-- 搜索框（提交到listFriendServlet） --%>
<div class="search-container">
    <form action="${pageContext.request.contextPath}/listFriendServlet" method="get">
        <input type="text" name="keyword" class="search-input"
               placeholder="输入联系人姓名搜索..." value="${param.keyword}">
        <button type="submit" class="search-btn">搜索</button>
    </form>
</div>

<%-- 搜索结果展示 --%>
<div class="contact-list">
    <c:if test="${not empty friendList}">
        <table>
            <tr>
                <th>姓名</th>
                <th>电话</th>
                <th>邮箱</th>
                <th>学校</th>
                <th>QQ</th>
                <th>工作单位</th>
                <th>住址</th>
                <th>操作</th>
            </tr>
            <c:forEach items="${friendList}" var="friend">
                <tr>
                    <td>${friend.name}</td>
                    <td>${friend.phone}</td>
                    <td>${friend.email}</td>
                    <td>${friend.school}</td>
                    <td>${friend.qq}</td>
                    <td>${friend.workplace}</td>
                    <td>${friend.place}</td>
                    <td>
                            <%-- 编辑按钮：打开弹窗 --%>
                        <button class="edit-btn" onclick="openEditModal('${friend.id}', '${friend.name}', '${friend.phone}', '${friend.email}', '${friend.school}', '${friend.qq}', '${friend.workplace}', '${friend.place}')">
                            编辑
                        </button>
                    </td>
                </tr>
            </c:forEach>
        </table>
    </c:if>

    <c:if test="${empty friendList and not empty param.keyword}">
        <div class="empty-tip">未找到包含「${param.keyword}」的联系人</div>
    </c:if>
    <c:if test="${empty friendList and empty param.keyword}">
        <div class="empty-tip">请输入姓名搜索联系人</div>
    </c:if>
</div>

<%-- 编辑弹窗（核心：表单直接POST到EditFriendServlet，无AJAX） --%>
<div class="edit-modal" id="editModal">
    <div class="modal-content">
        <h3>编辑联系人</h3>
        <%-- 表单直接提交到EditFriendServlet，路径绝对正确 --%>
        <form action="${pageContext.request.contextPath}/EditFriendServlet" method="post">
            <input type="hidden" name="id" id="friendId">
            <div class="form-item">
                <label>姓名：</label>
                <input type="text" name="name" id="name" required>
            </div>
            <div class="form-item">
                <label>电话：</label>
                <input type="text" name="phone" id="phone" required>
            </div>
            <div class="form-item">
                <label>邮箱：</label>
                <input type="email" name="email" id="email">
            </div>
            <div class="form-item">
                <label>学校：</label>
                <input type="text" name="school" id="school">
            </div>
            <div class="form-item">
                <label>QQ：</label>
                <input type="text" name="qq" id="qq">
            </div>
            <div class="form-item">
                <label>工作单位：</label>
                <input type="text" name="workplace" id="workplace">
            </div>
            <div class="form-item">
                <label>住址：</label>
                <input type="text" name="place" id="place">
            </div>
            <div class="modal-btn-group">
                <button type="submit" class="save-btn">保存修改</button>
                <button type="button" class="cancel-btn" onclick="closeEditModal()">取消</button>
            </div>
        </form>
    </div>
</div>

<script>
    // 打开编辑弹窗，填充数据
    function openEditModal(id, name, phone, email, school, qq, workplace, place) {
        document.getElementById("friendId").value = id;
        document.getElementById("name").value = name;
        document.getElementById("phone").value = phone;
        document.getElementById("email").value = email;
        document.getElementById("school").value = school;
        document.getElementById("qq").value = qq;
        document.getElementById("workplace").value = workplace;
        document.getElementById("place").value = place;
        document.getElementById("editModal").style.display = "flex";
    }

    // 关闭编辑弹窗
    function closeEditModal() {
        document.getElementById("editModal").style.display = "none";
    }

    // 点击弹窗外部关闭
    window.onclick = function(e) {
        if (e.target.classList.contains("edit-modal")) closeEditModal();
    }
</script>
</body>
</html>