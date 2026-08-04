package com.mycompany.qlhpptit.util;

import java.sql.Connection;
import java.sql.DriverManager;

public class DBUtil {
    private static final String URL = "jdbc:mysql://localhost:3306/QLHP";
    private static final String USER = "root"; // đổi nếu cần
    private static final String PASS = "20050219"; // đổi nếu cần

    public static Connection getConnection() throws Exception {
        Class.forName("com.mysql.cj.jdbc.Driver");
        return DriverManager.getConnection(URL, USER, PASS);
    }
}
