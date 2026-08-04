package com.mycompany.qlhpptit.controller;

import com.google.gson.Gson;
import com.mycompany.qlhpptit.model.User;
import com.mycompany.qlhpptit.util.DBUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;

class ProfileRequest {
    String username;
    String phone;
    String email;
    String address;
}

@WebServlet(name = "UpdateProfileServlet", urlPatterns = {"/api/update-profile"})
public class UpdateProfileServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        StringBuilder sb = new StringBuilder();
        try (BufferedReader reader = request.getReader()) {
            String line;
            while ((line = reader.readLine()) != null) sb.append(line);
        }
        
        Gson gson = new Gson();
        ProfileRequest req = gson.fromJson(sb.toString(), ProfileRequest.class);
        PrintWriter out = response.getWriter();
        
        try (Connection conn = DBUtil.getConnection()) {
            String sql = "UPDATE NguoiDung SET Email = ?, SDT = ?, DiaChi = ? WHERE TenDangNhap = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, req.email);
            ps.setString(2, req.phone);
            ps.setString(3, req.address);
            ps.setString(4, req.username);
            
            int row = ps.executeUpdate();
            if (row > 0) {
                // Cập nhật lại session (nếu User model có setter tương ứng)
                HttpSession session = request.getSession();
                User currentUser = (User) session.getAttribute("CURRENT_USER");
                if(currentUser != null) {
                    currentUser.setEmail(req.email);
                    // Nếu User model chưa có setPhone/setAddress thì chỉ cập nhật Email trong session tạm
                }
                out.print("{\"status\": \"success\", \"message\": \"Cập nhật thông tin thành công!\"}");
            } else {
                out.print("{\"status\": \"fail\", \"message\": \"Lỗi cập nhật.\"}");
            }
        } catch (Exception e) {
            e.printStackTrace();
            out.print("{\"status\": \"error\", \"message\": \"Lỗi hệ thống: " + e.getMessage() + "\"}");
        }
        out.flush();
    }
}