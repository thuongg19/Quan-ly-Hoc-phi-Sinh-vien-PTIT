package com.mycompany.qlhppit.resources;

import com.mycompany.qlhpptit.util.DBUtil;
import java.io.IOException;
import java.sql.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/staff")
public class StaffServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try (Connection conn = DBUtil.getConnection()) {
            // Lấy tổng thu và tổng nợ từ bảng HoaDon
            String sql = "SELECT SUM(TongTien) AS tongThu, " +
                         "SUM(CASE WHEN TrangThai='ChuaThanhToan' THEN TongTien ELSE 0 END) AS tongNo " +
                         "FROM HoaDon";
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                request.setAttribute("tongThu", rs.getDouble("tongThu"));
                request.setAttribute("tongNo", rs.getDouble("tongNo"));
            }

            // Lấy số SV đã hoàn thành và chưa nộp
            String sql2 = "SELECT " +
                          "SUM(CASE WHEN TrangThai='DaThanhToan' THEN 1 ELSE 0 END) AS soSVHoanThanh, " +
                          "SUM(CASE WHEN TrangThai='ChuaThanhToan' THEN 1 ELSE 0 END) AS soSVChuaNop " +
                          "FROM HoaDon";
            PreparedStatement ps2 = conn.prepareStatement(sql2);
            ResultSet rs2 = ps2.executeQuery();
            if (rs2.next()) {
                request.setAttribute("soSVHoanThanh", rs2.getInt("soSVHoanThanh"));
                request.setAttribute("soSVChuaNop", rs2.getInt("soSVChuaNop"));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        // Forward sang staff.jsp để hiển thị
        request.getRequestDispatcher("staff.jsp").forward(request, response);
    }
}
