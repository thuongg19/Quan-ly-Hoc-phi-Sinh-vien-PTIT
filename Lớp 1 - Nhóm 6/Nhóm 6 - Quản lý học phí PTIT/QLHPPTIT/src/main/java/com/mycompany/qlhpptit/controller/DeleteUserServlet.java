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

class DeleteUserRequest {
    String username;
}

@WebServlet(name = "DeleteUserServlet", urlPatterns = {"/api/delete-user"})
public class DeleteUserServlet extends HttpServlet {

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
        DeleteUserRequest req = gson.fromJson(sb.toString(), DeleteUserRequest.class);
        
        Connection conn = null;
        
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);
            
            // 1. Lấy MaND và VaiTro
            String getSql = "SELECT MaND, VaiTro FROM NguoiDung WHERE TenDangNhap = ?";
            PreparedStatement psGet = conn.prepareStatement(getSql);
            psGet.setString(1, req.username);
            ResultSet rs = psGet.executeQuery();
            
            if (!rs.next()) {
                out.print("{\"status\": \"fail\", \"message\": \"Không tìm thấy người dùng!\"}");
                out.flush();
                return;
            }
            
            int maND = rs.getInt("MaND");
            String vaiTro = rs.getString("VaiTro");
            
            // 2. Xóa từ bảng phụ theo vai trò
            if ("QuanTriVien".equals(vaiTro)) {
                PreparedStatement psDel = conn.prepareStatement("DELETE FROM QuanTriVien WHERE MaND = ?");
                psDel.setInt(1, maND);
                psDel.executeUpdate();
                
            } else if ("NhanVienTaiVu".equals(vaiTro)) {
                PreparedStatement psDel = conn.prepareStatement("DELETE FROM NhanVienTaiVu WHERE MaND = ?");
                psDel.setInt(1, maND);
                psDel.executeUpdate();
                
            } else if ("SinhVien".equals(vaiTro)) {
                // Kiểm tra xem sinh viên có hóa đơn chưa
                String checkInvoice = "SELECT COUNT(*) FROM HoaDon hd " +
                                     "JOIN SinhVien sv ON hd.MaSV = sv.MaSV " +
                                     "WHERE sv.MaND = ?";
                PreparedStatement psCheck = conn.prepareStatement(checkInvoice);
                psCheck.setInt(1, maND);
                ResultSet rsCheck = psCheck.executeQuery();
                
                if (rsCheck.next() && rsCheck.getInt(1) > 0) {
                    out.print("{\"status\": \"fail\", \"message\": \"Không thể xóa sinh viên đã có hóa đơn!\"}");
                    out.flush();
                    return;
                }
                
                PreparedStatement psDel = conn.prepareStatement("DELETE FROM SinhVien WHERE MaND = ?");
                psDel.setInt(1, maND);
                psDel.executeUpdate();
            }
            
            // 3. Xóa từ bảng NguoiDung
            String delUser = "DELETE FROM NguoiDung WHERE MaND = ?";
            PreparedStatement psDel = conn.prepareStatement(delUser);
            psDel.setInt(1, maND);
            psDel.executeUpdate();
            
            // 4. Ghi nhật ký
            String logSql = "INSERT INTO NhatKyHeThong (NguoiThucHien, NoiDung) VALUES (?, ?)";
            PreparedStatement psLog = conn.prepareStatement(logSql);
            psLog.setString(1, "admin");
            psLog.setString(2, "Xóa người dùng: " + req.username + " (" + vaiTro + ")");
            psLog.executeUpdate();
            
            conn.commit();
            out.print("{\"status\": \"success\", \"message\": \"Xóa người dùng thành công!\"}");
            
        } catch (Exception e) {
            if (conn != null) {
                try { conn.rollback(); } catch (Exception ex) {}
            }
            e.printStackTrace();
            out.print("{\"status\": \"error\", \"message\": \"Lỗi: " + e.getMessage() + "\"}");
            
        } finally {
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