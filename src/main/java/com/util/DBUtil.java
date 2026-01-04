package com.util;

import java.sql.Connection;
import java.sql.DriverManager;

public class DBUtil {
    // 1. 定义数据库连接参数（全局常量，方便修改）
    private static final String URL = "jdbc:mysql://localhost:3306/address_book?useSSL=false&serverTimezone=Asia/Shanghai";
    private static final String USERNAME = "root";
    private static final String PASSWORD = "123456"; // 你的密码

    // 2. 供外部调用的获取连接方法（核心！）
    public static Connection getConnection() throws Exception {
        Class.forName("com.mysql.cj.jdbc.Driver");
        return DriverManager.getConnection(URL, USERNAME, PASSWORD);
    }

    // 3. 测试连接的main方法（保留，方便验证）
    public static void main(String[] args) {
        try {
            Connection conn = getConnection();
            System.out.println("连接成功！");
            conn.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}