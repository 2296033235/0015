<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>

<%-- 该页面作为layout.jsp的主内容，无需重复写布局 --%>
<div>
  <h2>我的联系人列表</h2>
  <%-- 联系人表格：增加“操作列”放编辑按钮 --%>
  <table style="width: 100%; border-collapse: collapse; margin-top: 20px;">
    <tr style="background: #f5f5f5;">
      <th style="border: 1px solid #ddd; padding: 12px; text-align: center;">姓名</th>
      <th style="border: 1px solid #ddd; padding: 12px; text-align: center;">电话</th>
      <th style="border: 1px solid #ddd; padding: 12px; text-align: center;">邮箱</th>
      <th style="border: 1px solid #ddd; padding: 12px; text-align: center;">备注</th>
      <th style="border: 1px solid #ddd; padding: 12px; text-align: center;">操作</th>
    </tr>
    <%
      // 从request中获取ListFriendServlet传递的联系人列表
      List<Map<String, String>> friendList = (List<Map<String, String>>) request.getAttribute("friendList");
      if (friendList != null && !friendList.isEmpty()) {
        // 遍历每个联系人，渲染表格行
        for (Map<String, String> friend : friendList) {
    %>
    <tr>
      <td style="border: 1px solid #ddd; padding: 12px; text-align: center;"><%= friend.get("name") %></td>
      <td style="border: 1px solid #ddd; padding: 12px; text-align: center;"><%= friend.get("phone") %></td>
      <td style="border: 1px solid #ddd; padding: 12px; text-align: center;"><%= friend.get("email") == null ? "" : friend.get("email") %></td>
      <td style="border: 1px solid #ddd; padding: 12px; text-align: center;"><%= friend.get("remark") == null ? "" : friend.get("remark") %></td>
      <td style="border: 1px solid #ddd; padding: 12px; text-align: center;">
        <%-- 编辑按钮：用绝对路径拼接，避免404 --%>
        <a href="<%= request.getContextPath() %>/layout.jsp?contentPage=editFriend.jsp&name=<%= friend.get("name") %>"
           style="color: #0088ff; text-decoration: none; padding: 4px 8px; border: 1px solid #0088ff; border-radius: 2px;">
          编辑
        </a>
      </td>
    </tr>
    <%
      }
    } else {
    %>
    <tr>
      <td colspan="5" style="border: 1px solid #ddd; padding: 12px; text-align: center;">暂无联系人，点击左侧「添加新联系人」创建</td>
    </tr>
    <%
      }
    %>
  </table>
</div>
