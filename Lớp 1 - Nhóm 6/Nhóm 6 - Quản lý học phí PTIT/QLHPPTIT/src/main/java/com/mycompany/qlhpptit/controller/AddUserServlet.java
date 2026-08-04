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
import java.sql.Statement;

class AddUserRequest {
    String username;
    String password;
    String fullName;
    String email;
    String phone;
    String address;
    String role; // "QuanTriVien", "NhanVienTaiVu", "SinhVien"
    
    // Thông tin bổ sung cho Sinh Viên
    String studentClass;
    String major;
    String course;
    String educationType;
    String block; // [MỚI] Thêm trường này để nhận "Kinh tế" hoặc "Kĩ thuật"
    
    // Thông tin bổ sung cho Nhân Viên
    String position;
    String department;
}

@WebServlet(name = "AddUserServlet", urlPatterns = {"/api/add-user"})
public class AddUserServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        // Đọc dữ liệu JSON
        StringBuilder sb = new StringBuilder();
        try (BufferedReader reader = request.getReader()) {
            String line;
            while ((line = reader.readLine()) != null) {
                sb.append(line);
            }
        }
        
        Gson gson = new Gson();
        AddUserRequest req = gson.fromJson(sb.toString(), AddUserRequest.class);
        
        Connection conn = null;
        PreparedStatement psUser = null;
        PreparedStatement psRole = null;
        
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false); // Bật Transaction
            
            // 1. KIỂM TRA USERNAME ĐÃ TỒN TẠI CHƯA
            String checkSql = "SELECT COUNT(*) FROM NguoiDung WHERE TenDangNhap = ?";
            PreparedStatement psCheck = conn.prepareStatement(checkSql);
            psCheck.setString(1, req.username);
            ResultSet rsCheck = psCheck.executeQuery();
            if (rsCheck.next() && rsCheck.getInt(1) > 0) {
                out.print("{\"status\": \"fail\", \"message\": \"Tên đăng nhập đã tồn tại!\"}");
                out.flush();
                return;
            }
            
            // 2. THÊM VÀO BẢNG NGUOIDUNG
            String sqlUser = "INSERT INTO NguoiDung (TenDangNhap, MatKhau, HoTen, Email, SDT, DiaChi, VaiTro, TrangThai) " +
                           "VALUES (?, ?, ?, ?, ?, ?, ?, 1)";
            
            psUser = conn.prepareStatement(sqlUser, Statement.RETURN_GENERATED_KEYS);
            psUser.setString(1, req.username);
            psUser.setString(2, req.password);
            psUser.setString(3, req.fullName);
            psUser.setString(4, req.email);
            psUser.setString(5, req.phone);
            psUser.setString(6, req.address);
            psUser.setString(7, req.role);
            
            int rowsAffected = psUser.executeUpdate();
            if (rowsAffected == 0) {
                throw new Exception("Thêm người dùng thất bại!");
            }
            
            // Lấy MaND vừa tạo
            ResultSet generatedKeys = psUser.getGeneratedKeys();
            int newUserId = 0;
            if (generatedKeys.next()) {
                newUserId = generatedKeys.getInt(1);
            } else {
                throw new Exception("Không lấy được ID người dùng mới!");
            }
            
            // 3. THÊM VÀO BẢNG PHỤ TÙY THEO VAI TRÒ
            if ("QuanTriVien".equals(req.role)) {
                String sqlAdmin = "INSERT INTO QuanTriVien (MaND) VALUES (?)";
                psRole = conn.prepareStatement(sqlAdmin);
                psRole.setInt(1, newUserId);
                psRole.executeUpdate();
                
            } else if ("NhanVienTaiVu".equals(req.role)) {
                String sqlStaff = "INSERT INTO NhanVienTaiVu (MaND, ChucVu, PhongBan) VALUES (?, ?, ?)";
                psRole = conn.prepareStatement(sqlStaff);
                psRole.setInt(1, newUserId);
                psRole.setString(2, req.position != null ? req.position : "Nhân viên");
                psRole.setString(3, req.department != null ? req.department : "Phòng Tài vụ");
                psRole.executeUpdate();
                
            } else if ("SinhVien".equals(req.role)) {
                // [CẬP NHẬT] Thêm cột KhoiNganh vào câu lệnh INSERT
                String sqlStudent = "INSERT INTO SinhVien (MaND, Lop, NganhHoc, KhoaHoc, HeDaoTao, KhoiNganh) VALUES (?, ?, ?, ?, ?, ?)";
                psRole = conn.prepareStatement(sqlStudent);
                psRole.setInt(1, newUserId);
                psRole.setString(2, req.studentClass != null ? req.studentClass : "");
                psRole.setString(3, req.major != null ? req.major : "");
                psRole.setString(4, req.course != null ? req.course : "");
                psRole.setString(5, req.educationType != null ? req.educationType : "ChinhQuy");
                
                // [MỚI] Lưu khối ngành ("Kinh tế" hoặc "Kĩ thuật")
                // Nếu null thì mặc định là "Kinh tế" để tránh lỗi
                psRole.setString(6, req.block != null ? req.block : "Kinh tế");
                
                psRole.executeUpdate();
            }
            
            // 4. GHI NHẬT KÝ
            String logSql = "INSERT INTO NhatKyHeThong (NguoiThucHien, NoiDung) VALUES (?, ?)";
            PreparedStatement psLog = conn.prepareStatement(logSql);
            psLog.setString(1, "admin"); // Hoặc lấy từ session
            psLog.setString(2, "Thêm người dùng mới: " + req.username + " (" + req.role + ")");
            psLog.executeUpdate();
            
            // 5. COMMIT TRANSACTION
            conn.commit();
            
            out.print("{\"status\": \"success\", \"message\": \"Thêm người dùng thành công!\"}");
            
        } catch (Exception e) {
            // ROLLBACK nếu có lỗi
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (Exception ex) {
                    ex.printStackTrace();
                }
            }
            e.printStackTrace();
            out.print("{\"status\": \"error\", \"message\": \"Lỗi hệ thống: " + e.getMessage() + "\"}");
            
        } finally {
            // Đóng kết nối
            try { if (psRole != null) psRole.close(); } catch (Exception e) {}
            try { if (psUser != null) psUser.close(); } catch (Exception e) {}
            try { 
                if (conn != null) {
                    conn.setAutoCommit(true);
                    conn.close();
                }
            } catch (Exception e) {}
        }
        
        out.flush();
    }
}