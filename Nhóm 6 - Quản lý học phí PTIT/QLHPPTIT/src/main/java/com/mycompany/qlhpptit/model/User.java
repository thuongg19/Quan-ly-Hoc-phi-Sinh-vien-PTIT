/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.mycompany.qlhpptit.model;

public class User {
    private int id;
    private String username;
    private String password;    // Mới thêm
    private String fullName;
    private String email;       // Mới thêm (để sửa lỗi setEmail)
    private String phone;       // Mới thêm (SĐT)
    private String address;     // Mới thêm (Địa chỉ)
    private String role;        // SinhVien, NhanVienTaiVu, QuanTriVien

    public User() {
    }

    // Constructor đầy đủ (Dùng khi lấy full thông tin từ DB)
    public User(int id, String username, String password, String fullName, String email, String phone, String address, String role) {
        this.id = id;
        this.username = username;
        this.password = password;
        this.fullName = fullName;
        this.email = email;
        this.phone = phone;
        this.address = address;
        this.role = role;
    }

    // Constructor rút gọn (Để tương thích với code cũ của bạn nếu có chỗ nào gọi)
    public User(int id, String username, String fullName, String role) {
        this.id = id;
        this.username = username;
        this.fullName = fullName;
        this.role = role;
    }
    
    // Constructor cho Login (Thường dùng lúc đăng nhập xong)
    public User(String username, String password, String fullName, String role) {
        this.username = username;
        this.password = password;
        this.fullName = fullName;
        this.role = role;
    }

    // --- GETTERS AND SETTERS (QUAN TRỌNG) ---

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public String getFullName() {
        return fullName;
    }

    public void setFullName(String fullName) {
        this.fullName = fullName;
    }

    public String getRole() {
        return role;
    }

    public void setRole(String role) {
        this.role = role;
    }

    // --- CÁC HÀM MỚI BẮT BUỘC PHẢI CÓ ĐỂ HẾT LỖI ---
    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getPhone() {
        return phone;
    }

    public void setPhone(String phone) {
        this.phone = phone;
    }

    public String getAddress() {
        return address;
    }

    public void setAddress(String address) {
        this.address = address;
    }
}