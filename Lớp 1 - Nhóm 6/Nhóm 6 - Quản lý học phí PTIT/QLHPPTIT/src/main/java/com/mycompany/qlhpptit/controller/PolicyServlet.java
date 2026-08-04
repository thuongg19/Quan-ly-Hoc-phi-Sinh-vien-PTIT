/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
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

class PolicyReq {
    String action; // "add", "edit", "delete"
    int id;
    String course;
    String block;
    double price;
    String desc; // <--- ĐÃ THÊM BIẾN NÀY ĐỂ HỨNG MÔ TẢ
}

@WebServlet(name = "PolicyServlet", urlPatterns = {"/api/policy"})
public class PolicyServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        StringBuilder sb = new StringBuilder();
        try (BufferedReader reader = request.getReader()) {
            String line;
            while ((line = reader.readLine()) != null) sb.append(line);
        }
        
        Gson gson = new Gson();
        PolicyReq req = gson.fromJson(sb.toString(), PolicyReq.class);
        
        try (Connection conn = DBUtil.getConnection()) {
            
            if ("add".equals(req.action)) {
                // --- KIỂM TRA TRÙNG LẶP TRƯỚC KHI THÊM ---
                String checkSql = "SELECT ID FROM ChinhSachHocPhi WHERE KhoaApDung = ? AND KhoiNganh = ?";
                PreparedStatement psCheck = conn.prepareStatement(checkSql);
                psCheck.setString(1, req.course);
                psCheck.setString(2, req.block);
                ResultSet rsCheck = psCheck.executeQuery();
                
                if (rsCheck.next()) {
                    out.print("{\"status\": \"fail\", \"message\": \"Chính sách cho khóa " + req.course + " - " + req.block + " đã tồn tại! Vui lòng chọn Sửa.\"}");
                    return; 
                }
                
                // --- THÊM MỚI (ĐÃ BỔ SUNG CỘT MoTa) ---
                String sql = "INSERT INTO ChinhSachHocPhi (KhoaApDung, KhoiNganh, DonGiaTinChi, MoTa) VALUES (?, ?, ?, ?)";
                PreparedStatement ps = conn.prepareStatement(sql);
                ps.setString(1, req.course);
                ps.setString(2, req.block);
                ps.setDouble(3, req.price);
                ps.setString(4, req.desc); // <--- LƯU MÔ TẢ
                
                int row = ps.executeUpdate();
                if(row > 0) {
                    out.print("{\"status\": \"success\", \"message\": \"Thêm mới thành công!\"}");
                } else {
                    out.print("{\"status\": \"fail\", \"message\": \"Lỗi thêm mới.\"}");
                }
                
            } else if ("edit".equals(req.action)) {
                // --- CẬP NHẬT (ĐÃ BỔ SUNG CỘT MoTa) ---
                String sql = "UPDATE ChinhSachHocPhi SET KhoaApDung=?, KhoiNganh=?, DonGiaTinChi=?, MoTa=? WHERE ID=?";
                PreparedStatement ps = conn.prepareStatement(sql);
                ps.setString(1, req.course);
                ps.setString(2, req.block);
                ps.setDouble(3, req.price);
                ps.setString(4, req.desc); // <--- LƯU MÔ TẢ
                ps.setInt(5, req.id);
                
                int row = ps.executeUpdate();
                if(row > 0) {
                    out.print("{\"status\": \"success\", \"message\": \"Cập nhật thành công!\"}");
                } else {
                    out.print("{\"status\": \"fail\", \"message\": \"Không tìm thấy bản ghi để sửa.\"}");
                }
                
            } else if ("delete".equals(req.action)) {
                // XÓA
                String sql = "DELETE FROM ChinhSachHocPhi WHERE ID = ?";
                PreparedStatement ps = conn.prepareStatement(sql);
                ps.setInt(1, req.id);
                int row = ps.executeUpdate();
                
                if(row > 0) {
                    out.print("{\"status\": \"success\", \"message\": \"Đã xóa thành công!\"}");
                } else {
                    out.print("{\"status\": \"fail\", \"message\": \"Lỗi xóa: Không tìm thấy ID.\"}");
                }
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            if (e.getMessage().contains("Duplicate entry")) {
                out.print("{\"status\": \"fail\", \"message\": \"Lỗi: Chính sách này đã tồn tại trong hệ thống!\"}");
            } else {
                out.print("{\"status\": \"error\", \"message\": \"Lỗi hệ thống: " + e.getMessage() + "\"}");
            }
        }
        out.flush();
    }
}