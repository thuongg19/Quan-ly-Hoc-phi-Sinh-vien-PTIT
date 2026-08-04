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

@WebServlet(name = "EditUserServlet", urlPatterns = {"/api/edit-user"})
public class EditUserServlet extends HttpServlet {

    static class EditUserRequest {
        String username;   // Dùng để tìm user
        String fullName;
        String email;
        String phone;
        String address;
        String password;   // Nếu có thay đổi mật khẩu

        // Thêm cho sinh viên
        String role;
        String studentClass;
        String major;
        String course;
        String block;
        String educationType;
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        PrintWriter out = response.getWriter();
        Gson gson = new Gson();

        // Đọc JSON từ body
        StringBuilder sb = new StringBuilder();
        try (BufferedReader reader = request.getReader()) {
            String line;
            while ((line = reader.readLine()) != null) {
                sb.append(line);
            }
        }

        EditUserRequest req = gson.fromJson(sb.toString(), EditUserRequest.class);

        if (req == null || req.username == null || req.username.trim().isEmpty()) {
            out.print("{\"status\": \"fail\", \"message\": \"Thiếu tên đăng nhập!\"}");
            out.flush();
            return;
        }

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            // Lấy MaND & VaiTro hiện tại
            String sqlInfo = "SELECT MaND, VaiTro FROM NguoiDung WHERE TenDangNhap = ?";
            ps = conn.prepareStatement(sqlInfo);
            ps.setString(1, req.username.trim());
            rs = ps.executeQuery();

            if (!rs.next()) {
                out.print("{\"status\": \"fail\", \"message\": \"Không tìm thấy người dùng!\"}");
                out.flush();
                return;
            }

            int maND = rs.getInt("MaND");
            String currentRole = rs.getString("VaiTro");

            // Cập nhật bảng NguoiDung
            String updateSql;
            PreparedStatement psUpdate;

            if (req.password != null && !req.password.isEmpty()) {
                updateSql = "UPDATE NguoiDung SET HoTen = ?, Email = ?, SDT = ?, DiaChi = ?, MatKhau = ? WHERE TenDangNhap = ?";
                psUpdate = conn.prepareStatement(updateSql);
                psUpdate.setString(1, req.fullName);
                psUpdate.setString(2, req.email);
                psUpdate.setString(3, req.phone);
                psUpdate.setString(4, req.address);
                psUpdate.setString(5, req.password);
                psUpdate.setString(6, req.username);
            } else {
                updateSql = "UPDATE NguoiDung SET HoTen = ?, Email = ?, SDT = ?, DiaChi = ? WHERE TenDangNhap = ?";
                psUpdate = conn.prepareStatement(updateSql);
                psUpdate.setString(1, req.fullName);
                psUpdate.setString(2, req.email);
                psUpdate.setString(3, req.phone);
                psUpdate.setString(4, req.address);
                psUpdate.setString(5, req.username);
            }

            int affected = psUpdate.executeUpdate();

            // Nếu là sinh viên thì cập nhật luôn bảng SinhVien
            if ("SinhVien".equals(currentRole)) {
                String sqlSv = "UPDATE SinhVien SET Lop = ?, NganhHoc = ?, KhoiNganh = ?, KhoaHoc = ?, HeDaoTao = ? WHERE MaND = ?";
                PreparedStatement psSv = conn.prepareStatement(sqlSv);
                psSv.setString(1, req.studentClass != null ? req.studentClass : "");
                psSv.setString(2, req.major != null ? req.major : "");
                psSv.setString(3, req.block != null ? req.block : "Kinh tế");
                psSv.setString(4, req.course != null ? req.course : "");
                psSv.setString(5, req.educationType != null ? req.educationType : "ChinhQuy");
                psSv.setInt(6, maND);
                psSv.executeUpdate();
            }

            if (affected > 0) {
                out.print("{\"status\": \"success\", \"message\": \"Cập nhật thành công!\"}");
            } else {
                out.print("{\"status\": \"fail\", \"message\": \"Không có thay đổi nào!\"}");
            }

        } catch (Exception e) {
            e.printStackTrace();
            out.print("{\"status\": \"error\", \"message\": \"Lỗi: " + e.getMessage() + "\"}");
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }

        out.flush();
    }
}
