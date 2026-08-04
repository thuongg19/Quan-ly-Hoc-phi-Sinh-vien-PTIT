/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.mycompany.qlhpptit.dao;

// QUAN TRỌNG: Import đúng gói .util mà bạn vừa sửa lại
import com.mycompany.qlhpptit.util.DBUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class InvoiceDAO {

    /**
     * Hàm 1: Tìm MaSV (số nguyên) dựa trên Mã sinh viên (chuỗi, ví dụ: B21DCCN001)
     * Logic: Tìm trong bảng NguoiDung (TenDangNhap) -> Lấy MaND -> Tìm MaSV
     */
    public int getStudentIdByCode(String mssvCode) {
        // Câu lệnh SQL kết nối bảng SinhVien và NguoiDung
        String sql = "SELECT sv.MaSV FROM SinhVien sv " +
                     "JOIN NguoiDung nd ON sv.MaND = nd.MaND " +
                     "WHERE nd.TenDangNhap = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, mssvCode); // Gán mã sinh viên vào dấu ?
            
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("MaSV"); // Trả về ID tìm được
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return -1; // Trả về -1 nếu không tìm thấy (để xử lý lỗi sau này)
    }

    /**
     * Hàm 2: Lưu hóa đơn (Transaction)
     * Lưu đồng thời vào bảng HoaDon và ChiTietHoaDon
     */
    public boolean saveInvoice(String mssvCode, String term, int credits, double amount) {
        Connection conn = null;
        PreparedStatement psInvoice = null;
        PreparedStatement psDetail = null;
        
        // Bước 1: Lấy ID sinh viên
        int studentId = getStudentIdByCode(mssvCode);
        if (studentId == -1) {
            System.out.println("Lỗi: Không tìm thấy sinh viên có mã " + mssvCode);
            return false; 
        }

        try {
            conn = DBUtil.getConnection();
            // TẮT chế độ tự động lưu để dùng Transaction (bảo vệ dữ liệu)
            conn.setAutoCommit(false); 

            // --- BƯỚC A: Insert vào bảng HOADON ---
            String sqlInvoice = "INSERT INTO HoaDon (MaSV, NgayTao, TongTien, TrangThai) VALUES (?, NOW(), ?, 'ChuaThanhToan')";
            
            // RETURN_GENERATED_KEYS giúp lấy lại ID của hóa đơn vừa tạo
            psInvoice = conn.prepareStatement(sqlInvoice, Statement.RETURN_GENERATED_KEYS);
            psInvoice.setInt(1, studentId);
            psInvoice.setDouble(2, amount);
            
            int affectedRows = psInvoice.executeUpdate();
            if (affectedRows == 0) {
                throw new SQLException("Tạo hóa đơn thất bại, không có dòng nào được thêm.");
            }

            // Lấy ID hóa đơn mới sinh ra (MaHoaDon)
            int invoiceId = 0;
            try (ResultSet generatedKeys = psInvoice.getGeneratedKeys()) {
                if (generatedKeys.next()) {
                    invoiceId = generatedKeys.getInt(1);
                } else {
                    throw new SQLException("Tạo hóa đơn thất bại, không lấy được ID.");
                }
            }

            // --- BƯỚC B: Insert vào bảng CHITIETHOADON ---
            String sqlDetail = "INSERT INTO ChiTietHoaDon (MaHoaDon, NoiDung, SoLuong, DonGia, ThanhTien) VALUES (?, ?, ?, ?, ?)";
            psDetail = conn.prepareStatement(sqlDetail);
            
            // Tính đơn giá (nếu tín chỉ > 0)
            double unitPrice = (credits > 0) ? (amount / credits) : 0;
            
            psDetail.setInt(1, invoiceId);
            psDetail.setString(2, "Học phí " + term); // Ví dụ: "Học phí HK1/2024-2025"
            psDetail.setInt(3, credits);              // Số tín chỉ
            psDetail.setDouble(4, unitPrice);         // Đơn giá
            psDetail.setDouble(5, amount);            // Thành tiền
            
            psDetail.executeUpdate();

            // --- BƯỚC C: Xác nhận (Commit) ---
            conn.commit(); // Lúc này dữ liệu mới thực sự được lưu xuống DB
            return true;

        } catch (Exception e) {
            // Nếu có bất kỳ lỗi nào, hoàn tác (Rollback) lại mọi thứ
            try { if(conn != null) conn.rollback(); } catch(SQLException ex){} 
            e.printStackTrace();
            return false;
        } finally {
            // Đóng kết nối để giải phóng tài nguyên
            try { if(psDetail!=null) psDetail.close(); } catch(Exception e){}
            try { if(psInvoice!=null) psInvoice.close(); } catch(Exception e){}
            try { if(conn!=null) conn.close(); } catch(Exception e){}
        }
    }

    // =========================================================================
    // CÁC PHẦN MỚI ĐƯỢC THÊM VÀO ĐỂ HIỂN THỊ HÓA ĐƠN TRÊN APP.JSP
    // =========================================================================

    // Class con (DTO) để chứa dữ liệu hóa đơn khi lấy ra
    public static class PendingInvoice {
        public int id;
        public String content;
        public double amount;
        public Date createdDate;
        
        public PendingInvoice(int id, String content, double amount, Date createdDate) {
            this.id = id;
            this.content = content;
            this.amount = amount;
            this.createdDate = createdDate;
        }
    }

    /**
     * Hàm 3: Lấy danh sách hóa đơn chưa thanh toán của một sinh viên
     * Dùng để hiển thị lên trang app.jsp
     */
    public List<PendingInvoice> getUnpaidInvoices(int studentId) {
        List<PendingInvoice> list = new ArrayList<>();
        
        // Query nối bảng HoaDon và ChiTietHoaDon để lấy thông tin chi tiết
        String sql = "SELECT hd.MaHoaDon, cthd.NoiDung, hd.TongTien, hd.NgayTao " +
                     "FROM HoaDon hd " +
                     "JOIN ChiTietHoaDon cthd ON hd.MaHoaDon = cthd.MaHoaDon " +
                     "WHERE hd.MaSV = ? AND hd.TrangThai = 'ChuaThanhToan' " +
                     "ORDER BY hd.NgayTao DESC";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, studentId);
            
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    // Tạo đối tượng PendingInvoice và thêm vào danh sách
                    list.add(new PendingInvoice(
                        rs.getInt("MaHoaDon"),
                        rs.getString("NoiDung"),
                        rs.getDouble("TongTien"),
                        rs.getDate("NgayTao")
                    ));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
}