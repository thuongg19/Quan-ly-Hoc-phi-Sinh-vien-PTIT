package com.mycompany.qlhpptit.dao;

import com.mycompany.qlhpptit.util.DBUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class LogDAO {
    
    // Class con để chứa dữ liệu 1 dòng log
    public static class SystemLog {
        public int id;
        public String content;
        public Timestamp time;
        public String actor;

        public SystemLog(int id, String content, Timestamp time, String actor) {
            this.id = id;
            this.content = content;
            this.time = time;
            this.actor = actor;
        }
    }

    // 1. Hàm lấy tất cả nhật ký (Mới nhất lên đầu)
    public List<SystemLog> getAllLogs() {
        List<SystemLog> list = new ArrayList<>();
        String sql = "SELECT * FROM NhatKyHeThong ORDER BY ThoiGian DESC LIMIT 50"; // Lấy 50 dòng mới nhất
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                list.add(new SystemLog(
                    rs.getInt("ID"),
                    rs.getString("NoiDung"),
                    rs.getTimestamp("ThoiGian"),
                    rs.getString("NguoiThucHien")
                ));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // 2. Hàm ghi nhật ký (Gọi hàm này khi Đăng nhập thành công)
    public static void addLog(String actor, String message) {
        String sql = "INSERT INTO NhatKyHeThong (NguoiThucHien, NoiDung) VALUES (?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, actor);
            ps.setString(2, message);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}