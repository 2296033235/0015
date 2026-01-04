<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.util.DBUtil" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.HashMap" %>
<div>
    <h2>编辑联系人</h2>
    <%
        // 1. 初始化变量，避免空指针
        String loginUser = null;
        String friendName = null;
        Map<String, String> friend = new HashMap<>();
        // 先给默认值，防止空指针
        friend.put("name", "");
        friend.put("phone", "");
        friend.put("email", "");
        friend.put("remark", "");

        try {
            // 2. 获取登录用户（加非空判断）
            loginUser = (String) session.getAttribute("loginUser");
            if (loginUser == null || loginUser.trim().isEmpty()) {
                out.write("<script>alert('请先登录！');location.href='login.jsp';</script>");
                return;
            }

            // 3. 获取联系人姓名（加非空判断）
            friendName = request.getParameter("name");
            if (friendName == null || friendName.trim().isEmpty()) {
                out.write("<script>alert('未选择要编辑的联系人！');location.href='layout.jsp?contentPage=listFriend.jsp';</script>");
                return;
            }

            // 4. 查询联系人信息（加try-catch防护）
            Connection conn = null;
            PreparedStatement ps = null;
            ResultSet rs = null;
            try {
                conn = DBUtil.getConnection();
                String sql = "SELECT name, phone, email, remark FROM friend WHERE userName=? AND name=?";
                ps = conn.prepareStatement(sql);
                ps.setString(1, loginUser);
                ps.setString(2, friendName);
                rs = ps.executeQuery();

                if (rs.next()) {
                    friend.put("name", rs.getString("name") == null ? "" : rs.getString("name"));
                    friend.put("phone", rs.getString("phone") == null ? "" : rs.getString("phone"));
                    friend.put("email", rs.getString("email") == null ? "" : rs.getString("email"));
                    friend.put("remark", rs.getString("remark") == null ? "" : rs.getString("remark"));
                } else {
                    out.write("<script>alert('未找到该联系人！');location.href='layout.jsp?contentPage=listFriend.jsp';</script>");
                    return;
                }
            } catch (Exception e) {
                out.write("查询联系人失败：" + e.getMessage());
                e.printStackTrace();
            } finally {
                // 关闭数据库连接，防止泄露
                if (rs != null) rs.close();
                if (ps != null) ps.close();
                if (conn != null) conn.close();
            }
        } catch (Exception e) {
            out.write("系统异常：" + e.getMessage());
            e.printStackTrace();
        }
    %>

    <%-- 编辑表单：提交到editFriendServlet --%>
    <form action="<%= request.getContextPath() %>/editFriendServlet" method="post" style="margin-top: 20px;">
        <input type="hidden" name="oldName" value="<%= friend.get("name") %>">

        <div style="margin: 10px 0;">
            <label style="display: inline-block; width: 80px;">姓名：</label>
            <input type="text" name="name" value="<%= friend.get("name") %>" required style="padding: 5px; width: 200px;">
        </div>

        <div style="margin: 10px 0;">
            <label style="display: inline-block; width: 80px;">电话：</label>
            <input type="text" name="phone" value="<%= friend.get("phone") %>" required style="padding: 5px; width: 200px;">
        </div>

        <div style="margin: 10px 0;">
            <label style="display: inline-block; width: 80px;">邮箱：</label>
            <input type="email" name="email" value="<%= friend.get("email") %>" style="padding: 5px; width: 200px;">
        </div>

        <div style="margin: 10px 0;">
            <label style="display: inline-block; width: 80px; vertical-align: top;">备注：</label>
            <textarea name="remark" rows="4" cols="50" style="padding: 5px;"><%= friend.get("remark") %></textarea>
        </div>

        <div style="margin: 10px 0; margin-left: 85px;">
            <button type="submit" style="padding: 6px 20px; background: #0088ff; color: white; border: none; border-radius: 4px; cursor: pointer;">
                保存修改
            </button>
            <a href="<%= request.getContextPath() %>/layout.jsp?contentPage=listFriend.jsp" style="margin-left: 10px; color: #0088ff; text-decoration: none;">
                返回列表
            </a>
        </div>
    </form>
</div>