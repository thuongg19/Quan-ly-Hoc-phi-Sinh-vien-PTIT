package com.mycompany.qlhpptit.controller;

import com.google.gson.Gson;
import com.mycompany.qlhpptit.util.DBUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

// Class hứng dữ liệu gửi lên
class ForgotRequest {
    String username;
    String email;
}

@WebServlet(name = "ForgotPasswordServlet", urlPatterns = {"/api/forgot-password"})
public class ForgotPasswordServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // Cấu hình trả về JSON
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        Gson gson = new Gson();
        
        // Đọc dữ liệu JSON từ Client gửi lên
        StringBuilder sb = new StringBuilder();
        try (BufferedReader reader = request.getReader()) {
            String line;
            while ((line = reader.readLine()) != null) sb.append(line);
        }
        ForgotRequest req = gson.fromJson(sb.toString(), ForgotRequest.class);

        try (Connection conn = DBUtil.getConnection()) {
            // 1. Kiểm tra: Phải khớp CẢ Tên đăng nhập VÀ Email
            String checkSql = "SELECT MaND FROM NguoiDung WHERE TenDangNhap = ? AND Email = ?";
            PreparedStatement psCheck = conn.prepareStatement(checkSql);
            psCheck.setString(1, req.username);
            psCheck.setString(2, req.email);
            
            ResultSet rs = psCheck.executeQuery();
            
            if (rs.next()) {
                // 2. Nếu tìm thấy -> Reset mật khẩu về 123456
                String updateSql = "UPDATE NguoiDung SET MatKhau = '123456' WHERE TenDangNhap = ?";
                PreparedStatement psUpdate = conn.prepareStatement(updateSql);
                psUpdate.setString(1, req.username);
                psUpdate.executeUpdate();
                
                out.print("{\"status\": \"success\", \"message\": \"Thành công! Mật khẩu đã được đặt lại là: 123456\"}");
            } else {
                // Nếu sai thông tin
                out.print("{\"status\": \"fail\", \"message\": \"Tên đăng nhập hoặc Email không chính xác!\"}");
            }
        } catch (Exception e) {
            e.printStackTrace();
            out.print("{\"status\": \"error\", \"message\": \"Lỗi hệ thống: " + e.getMessage() + "\"}");
        }
    }
}