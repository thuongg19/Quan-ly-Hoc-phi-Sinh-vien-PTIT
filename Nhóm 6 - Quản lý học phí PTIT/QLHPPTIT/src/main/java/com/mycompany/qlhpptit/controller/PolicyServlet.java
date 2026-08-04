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

class PolicyReq {
    String action; // "add", "edit", "delete"
    int id;
    String course;
    String block;
    double price;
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
                // Thêm mới (Cho phép khóa mới tùy ý)
                String sql = "INSERT INTO ChinhSachHocPhi (KhoaApDung, KhoiNganh, DonGiaTinChi, MoTa, TrangThai) VALUES (?, ?, ?, ?, 1)";
                PreparedStatement ps = conn.prepareStatement(sql);
                ps.setString(1, req.course);
                ps.setString(2, req.block);
                ps.setDouble(3, req.price);
                ps.setString(4, "Học phí " + req.course + " - " + req.block);
                ps.executeUpdate();
                out.print("{\"status\": \"success\", \"message\": \"Thêm chính sách thành công!\"}");
                
            } else if ("edit".equals(req.action)) {
                // Sửa thông tin
                String sql = "UPDATE ChinhSachHocPhi SET KhoaApDung=?, KhoiNganh=?, DonGiaTinChi=? WHERE ID=?";
                PreparedStatement ps = conn.prepareStatement(sql);
                ps.setString(1, req.course);
                ps.setString(2, req.block);
                ps.setDouble(3, req.price);
                ps.setInt(4, req.id);
                
                int row = ps.executeUpdate();
                if(row > 0) {
                    out.print("{\"status\": \"success\", \"message\": \"Cập nhật thành công!\"}");
                } else {
                    out.print("{\"status\": \"fail\", \"message\": \"Không tìm thấy bản ghi để sửa.\"}");
                }
                
            } else if ("delete".equals(req.action)) {
                // XÓA CỨNG (DELETE FROM) - Theo yêu cầu mới
                String sql = "DELETE FROM ChinhSachHocPhi WHERE ID = ?";
                PreparedStatement ps = conn.prepareStatement(sql);
                ps.setInt(1, req.id);
                int row = ps.executeUpdate();
                
                if(row > 0) {
                    out.print("{\"status\": \"success\", \"message\": \"Đã xóa hoàn toàn khỏi Database!\"}");
                } else {
                    out.print("{\"status\": \"fail\", \"message\": \"Lỗi xóa: Không tìm thấy ID.\"}");
                }
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            out.print("{\"status\": \"error\", \"message\": \"Lỗi hệ thống: " + e.getMessage() + "\"}");
        }
    }
}