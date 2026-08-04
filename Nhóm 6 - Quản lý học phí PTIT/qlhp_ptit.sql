DROP DATABASE IF EXISTS QLHP;
CREATE DATABASE QLHP CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE QLHP;

-- ================================================================
-- PHẦN 1: TẠO BẢNG (SCHEMA)
-- ================================================================

-- 1. Bảng NGUOIDUNG
CREATE TABLE NguoiDung (
    MaND INT AUTO_INCREMENT PRIMARY KEY,
    TenDangNhap VARCHAR(50) NOT NULL UNIQUE,
    MatKhau VARCHAR(100) NOT NULL,
    HoTen VARCHAR(100),
    Email VARCHAR(100),
    SDT VARCHAR(15),
    DiaChi VARCHAR(255),
    VaiTro ENUM('SinhVien', 'NhanVienTaiVu', 'QuanTriVien') NOT NULL,
    TrangThai TINYINT DEFAULT 1
);

-- 2. Bảng SINHVIEN (ĐÃ CẬP NHẬT: THÊM CỘT KHOINGANH)
CREATE TABLE SinhVien (
    MaSV INT AUTO_INCREMENT PRIMARY KEY,
    MaND INT,
    Lop VARCHAR(50),
    NganhHoc VARCHAR(100),
    KhoiNganh VARCHAR(50), -- <== MỚI THÊM: Lưu trữ Kinh tế hoặc Kĩ thuật
    KhoaHoc VARCHAR(20),
    HeDaoTao VARCHAR(50),
    FOREIGN KEY (MaND) REFERENCES NguoiDung(MaND) ON DELETE CASCADE
);

-- 3. Bảng NHANVIENTAIVU
CREATE TABLE NhanVienTaiVu (
    MaNV INT AUTO_INCREMENT PRIMARY KEY,
    MaND INT,
    ChucVu VARCHAR(50),
    PhongBan VARCHAR(50),
    FOREIGN KEY (MaND) REFERENCES NguoiDung(MaND) ON DELETE CASCADE
);

-- 4. Bảng QUANTRIVIEN
CREATE TABLE QuanTriVien (
    MaQTV INT AUTO_INCREMENT PRIMARY KEY,
    MaND INT,
    FOREIGN KEY (MaND) REFERENCES NguoiDung(MaND) ON DELETE CASCADE
);

-- 5. Bảng HOCKY
CREATE TABLE HocKy (
    ID INT AUTO_INCREMENT PRIMARY KEY,
    TenHocKy VARCHAR(50),
    NgayBatDau DATE,
    NgayKetThuc DATE
);

-- 6. Bảng CHINHSACHHOCPHI
CREATE TABLE ChinhSachHocPhi (
    ID INT AUTO_INCREMENT PRIMARY KEY,
    DonGiaTinChi FLOAT NOT NULL,
    KhoaApDung VARCHAR(20), -- VD: D21
    KhoiNganh VARCHAR(100), -- VD: Kinh tế
    MoTa TEXT,
    TrangThai TINYINT DEFAULT 1
);

-- 7. Bảng HOADON
CREATE TABLE HoaDon (
    MaHoaDon INT AUTO_INCREMENT PRIMARY KEY,
    MaSV INT,
    NgayTao DATE,
    TongTien FLOAT,
    TrangThai ENUM('ChuaThanhToan', 'DaThanhToan', 'DaHuy') DEFAULT 'ChuaThanhToan',
    FOREIGN KEY (MaSV) REFERENCES SinhVien(MaSV) ON DELETE CASCADE
);

-- 8. Bảng CHITIETHOADON
CREATE TABLE ChiTietHoaDon (
    MaCT INT AUTO_INCREMENT PRIMARY KEY,
    MaHoaDon INT,
    NoiDung VARCHAR(255),
    SoLuong INT,
    DonGia FLOAT,
    ThanhTien FLOAT,
    FOREIGN KEY (MaHoaDon) REFERENCES HoaDon(MaHoaDon) ON DELETE CASCADE
);

-- 9. Bảng GIAODICH
CREATE TABLE GiaoDich (
    MaGD INT AUTO_INCREMENT PRIMARY KEY,
    MaHoaDon INT,
    PhuongThuc VARCHAR(50),
    TrangThai ENUM('ThanhCong', 'ThatBai') DEFAULT 'ThanhCong',
    NgayGD DATETIME,
    FOREIGN KEY (MaHoaDon) REFERENCES HoaDon(MaHoaDon) ON DELETE CASCADE
);

-- 10. Bảng BIENLAI
CREATE TABLE BienLai (
    MaBienLai INT AUTO_INCREMENT PRIMARY KEY,
    MaGD INT,
    NgayPhatHanh DATETIME,
    TrangThai VARCHAR(50),
    FOREIGN KEY (MaGD) REFERENCES GiaoDich(MaGD) ON DELETE CASCADE
);

-- 11. Bảng NHATKYHETHONG
CREATE TABLE NhatKyHeThong (
    ID INT AUTO_INCREMENT PRIMARY KEY,
    NoiDung VARCHAR(255),
    ThoiGian DATETIME DEFAULT CURRENT_TIMESTAMP,
    NguoiThucHien VARCHAR(50) 
);

-- ================================================================
-- PHẦN 2: DỮ LIỆU MẪU (DATA SEEDING)
-- ================================================================

-- 1. TÀI KHOẢN QUẢN TRỊ VIÊN
INSERT INTO NguoiDung (TenDangNhap, MatKhau, HoTen, Email, SDT, DiaChi, VaiTro) 
VALUES ('admin', 'admin123', 'Quản Trị Viên Hệ Thống', 'admin@ptit.edu.vn', '0900000000', 'Hà Nội', 'QuanTriVien');
INSERT INTO QuanTriVien (MaND) VALUES (LAST_INSERT_ID());

-- 2. TÀI KHOẢN CÁN BỘ TÀI VỤ
INSERT INTO NguoiDung (TenDangNhap, MatKhau, HoTen, Email, SDT, DiaChi, VaiTro) 
VALUES ('taivu', 'taivu123', 'Cán bộ Tài vụ', 'taivu@ptit.edu.vn', '0911111111', 'Hà Nội', 'NhanVienTaiVu');
INSERT INTO NhanVienTaiVu (MaND, ChucVu, PhongBan) 
VALUES (LAST_INSERT_ID(), 'Nhân viên', 'Phòng Kế Hoạch - Tài Chính');

-- 3. TÀI KHOẢN SINH VIÊN CHÍNH (Nguyễn Văn A - CNTT - Kĩ thuật)
INSERT INTO NguoiDung (TenDangNhap, MatKhau, HoTen, Email, SDT, DiaChi, VaiTro) 
VALUES ('sinhvien', 'sinhvien123', 'Nguyễn Văn A', 'nva@stu.ptit.edu.vn', '0987654321', 'Số 122 Hoàng Quốc Việt, Nghĩa Tân, Cầu Giấy, Hà Nội', 'SinhVien');

-- (Cập nhật: Thêm 'Kĩ thuật')
INSERT INTO SinhVien (MaND, Lop, NganhHoc, KhoiNganh, KhoaHoc, HeDaoTao) 
VALUES (LAST_INSERT_ID(), 'D21CQCN01-B', 'CNTT', 'Kĩ thuật', 'D21', 'ChinhQuy');

-- 4. TÀI KHOẢN SINH VIÊN KHÁC (Trần Thị B - Kinh tế)
INSERT INTO NguoiDung (TenDangNhap, MatKhau, HoTen, Email, SDT, DiaChi, VaiTro) 
VALUES ('B21DCCN002', '123456', 'Trần Thị B', 'ttb@stu.ptit.edu.vn', '0988888888', 'Hà Đông, Hà Nội', 'SinhVien');

-- (Cập nhật: Thêm 'Kinh tế')
INSERT INTO SinhVien (MaND, Lop, NganhHoc, KhoiNganh, KhoaHoc, HeDaoTao) 
VALUES (LAST_INSERT_ID(), 'D21CQKT01-A', 'Kinh tế', 'Kinh tế', 'D21', 'ChinhQuy');

-- 5. TÀI KHOẢN SINH VIÊN KHÁC (Phạm Văn C - CNTT - Kĩ thuật)
INSERT INTO NguoiDung (TenDangNhap, MatKhau, HoTen, Email, SDT, DiaChi, VaiTro) 
VALUES ('B21DCCN003', '123456', 'Phạm Văn C', 'pvc@stu.ptit.edu.vn', '0977777777', 'Thanh Xuân, Hà Nội', 'SinhVien');

-- (Cập nhật: Thêm 'Kĩ thuật')
INSERT INTO SinhVien (MaND, Lop, NganhHoc, KhoiNganh, KhoaHoc, HeDaoTao) 
VALUES (LAST_INSERT_ID(), 'D21CQQCN02-A', 'CNTT', 'Kĩ thuật', 'D21', 'ChinhQuy');

-- Nhật ký mẫu
INSERT INTO NhatKyHeThong (NoiDung, NguoiThucHien, ThoiGian) VALUES 
('Đăng nhập thành công (admin - QuanTriVien)', 'admin', NOW()),
('Cập nhật thông tin người dùng "taivu"', 'admin', DATE_SUB(NOW(), INTERVAL 1 HOUR)),
('Đăng nhập thành công (taivu - NhanVienTaiVu)', 'taivu', DATE_SUB(NOW(), INTERVAL 2 HOUR)),
('Phát hành hóa đơn cho sinh viên B21DCCN001', 'taivu', DATE_SUB(NOW(), INTERVAL 2 HOUR));

-- ================================================================
-- 5. DỮ LIỆU CHÍNH SÁCH HỌC PHÍ
-- ================================================================
INSERT INTO ChinhSachHocPhi (KhoaApDung, KhoiNganh, DonGiaTinChi, MoTa) VALUES 
-- KHÓA D21
('D21', 'Kinh tế', 420000, 'Học phí D21 - Khối Kinh tế'),
('D21', 'Kĩ thuật', 450000, 'Học phí D21 - Khối Kĩ thuật'),

-- KHÓA D22
('D22', 'Kinh tế', 450000, 'Học phí D22 - Khối Kinh tế'),
('D22', 'Kĩ thuật', 500000, 'Học phí D22 - Khối Kĩ thuật'),

-- KHÓA D23
('D23', 'Kinh tế', 550000, 'Học phí D23 - Khối Kinh tế'),
('D23', 'Kĩ thuật', 600000, 'Học phí D23 - Khối Kĩ thuật'),

-- KHÓA D24
('D24', 'Kinh tế', 650000, 'Học phí D24 - Khối Kinh tế'),
('D24', 'Kĩ thuật', 700000, 'Học phí D24 - Khối Kĩ thuật'),

-- KHÓA D25
('D25', 'Kinh tế', 750000, 'Học phí D25 - Khối Kinh tế'),
('D25', 'Kĩ thuật', 800000, 'Học phí D25 - Khối Kĩ thuật');

-- ================================================================
-- KIỂM TRA LẠI
-- ================================================================
SELECT * FROM NguoiDung;
SELECT * FROM SinhVien;
SELECT * FROM ChinhSachHocPhi;