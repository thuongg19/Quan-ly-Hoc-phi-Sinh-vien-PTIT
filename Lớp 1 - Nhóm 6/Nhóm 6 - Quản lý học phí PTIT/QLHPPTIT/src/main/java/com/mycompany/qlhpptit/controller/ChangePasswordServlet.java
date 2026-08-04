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

// Class phụ để hứng dữ liệu JSON từ app.jsp gửi lên
class PasswordRequest {
    String username;
    String oldPassword;
    String newPassword;
}

@WebServlet(name = "ChangePasswordServlet", urlPatterns = {"/api/change-password"})
public class ChangePasswordServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        // 1. Đọc dữ liệu JSON gửi lên
        StringBuilder sb = new StringBuilder();
        try (BufferedReader reader = request.getReader()) {
            String line;
            while ((line = reader.readLine()) != null) sb.append(line);
        }
        
        Gson gson = new Gson();
        PasswordRequest req = gson.fromJson(sb.toString(), PasswordRequest.class);
        
        String status = "fail";
        String message = "Lỗi hệ thống";

        try (Connection conn = DBUtil.getConnection()) {
            // 2. Kiểm tra mật khẩu cũ
            String checkSql = "SELECT MatKhau FROM NguoiDung WHERE TenDangNhap = ?";
            PreparedStatement psCheck = conn.prepareStatement(checkSql);
            psCheck.setString(1, req.username);
            ResultSet rs = psCheck.executeQuery();
            
            if (rs.next()) {
                String currentDbPass = rs.getString("MatKhau");
                if (!currentDbPass.equals(req.oldPassword)) {
                    message = "Mật khẩu hiện tại không đúng!";
                } else {
                    // 3. Cập nhật mật khẩu mới
                    String updateSql = "UPDATE NguoiDung SET MatKhau = ? WHERE TenDangNhap = ?";
                    PreparedStatement psUpdate = conn.prepareStatement(updateSql);
                    psUpdate.setString(1, req.newPassword);
                    psUpdate.setString(2, req.username);
                    psUpdate.executeUpdate();
                    
                    status = "success";
                    message = "Đổi mật khẩu thành công!";
                }
            } else {
                message = "Tài khoản không tồn tại!";
            }
        } catch (Exception e) {
            e.printStackTrace();
            message = "Lỗi kết nối cơ sở dữ liệu: " + e.getMessage();
        }
        
        // Trả kết quả về cho JSP
        out.print("{\"status\": \"" + status + "\", \"message\": \"" + message + "\"}");
        out.flush();
    }
}