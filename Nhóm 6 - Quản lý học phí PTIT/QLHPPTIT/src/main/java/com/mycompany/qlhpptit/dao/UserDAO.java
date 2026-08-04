/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.mycompany.qlhpptit.dao;

import com.mycompany.qlhpptit.model.User;
import com.mycompany.qlhpptit.util.DBUtil;
import java.sql.*;

public class UserDAO {

    /**
     * Hàm kiểm tra đăng nhập
     * @param username Tên đăng nhập người dùng nhập
     * @param password Mật khẩu người dùng nhập
     * @return Trả về đối tượng User nếu đúng, trả về null nếu sai
     */
    public User checkLogin(String username, String password) {
        User user = null;
        // Câu lệnh SQL tìm kiếm người dùng khớp cả Tên đăng nhập và Mật khẩu
        String sql = "SELECT MaND, HoTen, VaiTro FROM NguoiDung WHERE TenDangNhap = ? AND MatKhau = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, username);
            ps.setString(2, password);
            
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    // Nếu tìm thấy dữ liệu -> Tạo đối tượng User để hứng kết quả
                    user = new User(
                        rs.getInt("MaND"),
                        username, // Lưu lại username để dùng sau này
                        rs.getString("HoTen"),
                        rs.getString("VaiTro")
                    );
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return user; // Nếu không tìm thấy hoặc lỗi, user sẽ là null
    }
}