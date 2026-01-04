<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<div style="width: 80%; margin: 0 auto; padding: 20px; background: white; border-radius: 4px; box-shadow: 0 1px 3px #eee;">
    <h2>添加新联系人</h2>
    <form action="<%= request.getContextPath() %>/addFriendServlet" method="post" style="margin-top: 20px;">
        <div style="margin: 10px 0;">
            <label style="display: inline-block; width: 80px;">姓名：</label>
            <input type="text" name="name" required style="padding: 5px; width: 200px;">
        </div>
        <div style="margin: 10px 0;">
            <label style="display: inline-block; width: 80px;">电话：</label>
            <input type="text" name="phone" required style="padding: 5px; width: 200px;">
        </div>
        <div style="margin: 10px 0;">
            <label style="display: inline-block; width: 80px;">邮箱：</label>
            <input type="email" name="email" style="padding: 5px; width: 200px;">
        </div>
        <div style="margin: 10px 0;">
            <label style="display: inline-block; width: 80px; vertical-align: top;">备注：</label>
            <textarea name="remark" rows="4" cols="50" style="padding: 5px;"></textarea>
        </div>
        <div style="margin: 10px 0; margin-left: 85px;">
            <button type="submit" style="padding: 6px 20px; background: #0088ff; color: white; border: none; border-radius: 4px; cursor: pointer;">
                保存联系人
            </button>
            <a href="<%= request.getContextPath() %>/index.jsp" style="margin-left: 10px; color: #0088ff; text-decoration: none;">
                返回首页
            </a>
        </div>
    </form>
</div>