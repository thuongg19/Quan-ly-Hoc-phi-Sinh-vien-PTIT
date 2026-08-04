package com.mycompany.qlhpptit.controller;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.mycompany.qlhpptit.util.DBUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

@WebServlet(name = "GetStudentInfoServlet", urlPatterns = {"/api/get-student-info"})
public class GetStudentInfoServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Cấu hình response dạng JSON + UTF-8
        response.setContentType("application/json;charset=UTF-8");
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        PrintWriter out = response.getWriter();
        Gson gson = new Gson();
        JsonObject json = new JsonObject();

        // Lấy MSSV (tên đăng nhập) từ staff.jsp gửi lên
        String mssv = request.getParameter("mssv");

        if (mssv == null || mssv.trim().isEmpty()) {
            json.addProperty("status", "fail");
            json.addProperty("message", "Chưa nhập mã sinh viên");
            out.print(gson.toJson(json));
            out.flush();
            return;
        }

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();

            String sql =
                    "SELECT nd.HoTen, sv.Lop, sv.NganhHoc, sv.KhoaHoc, sv.KhoiNganh " +
                    "FROM NguoiDung nd " +
                    "JOIN SinhVien sv ON nd.MaND = sv.MaND " +
                    "WHERE nd.TenDangNhap = ?";

            ps = conn.prepareStatement(sql);
            ps.setString(1, mssv.trim());
            rs = ps.executeQuery();

            if (rs.next()) {
                // ✅ TÌM THẤY SINH VIÊN – TRẢ ĐỦ THÔNG TIN
                json.addProperty("status", "success");
                json.addProperty("fullName", rs.getString("HoTen"));
                json.addProperty("class", rs.getString("Lop"));
                json.addProperty("major", rs.getString("NganhHoc"));
                json.addProperty("course", rs.getString("KhoaHoc"));
                json.addProperty("block", rs.getString("KhoiNganh")); // Khối ngành: Kinh tế / Kĩ thuật
            } else {
                // ❌ KHÔNG TÌM THẤY
                json.addProperty("status", "fail");
                json.addProperty("message", "Sinh viên chưa có trên hệ thống!");
            }

        } catch (Exception e) {
            e.printStackTrace();
            json.addProperty("status", "error");
            json.addProperty("message", "Lỗi Server: " + e.getMessage());
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }

        out.print(gson.toJson(json));
        out.flush();
    }
}
