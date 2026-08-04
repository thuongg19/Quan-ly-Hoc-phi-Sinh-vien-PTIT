/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.mycompany.qlhpptit.controller;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.mycompany.qlhpptit.dao.UserDAO;
import com.mycompany.qlhpptit.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.PrintWriter;

// Class phụ để hứng dữ liệu JSON gửi lên từ giao diện
class LoginRequest {
    String username;
    String password;
}

@WebServlet(name = "LoginServlet", urlPatterns = {"/api/login"})
public class LoginServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // 1. Cấu hình phản hồi dạng JSON
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        Gson gson = new Gson();

        // 2. Đọc dữ liệu JSON từ request của người dùng
        StringBuilder sb = new StringBuilder();
        try (BufferedReader reader = request.getReader()) {
            String line;
            while ((line = reader.readLine()) != null) {
                sb.append(line);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        
        // Chuyển chuỗi JSON thành đối tượng Java
        LoginRequest loginReq = gson.fromJson(sb.toString(), LoginRequest.class);

        // 3. Gọi DAO để kiểm tra trong Database
        User user = userDAO.checkLogin(loginReq.username, loginReq.password);

        JsonObject jsonResponse = new JsonObject();

        if (user != null) {
            // --- ĐĂNG NHẬP THÀNH CÔNG ---
            
            // Lưu thông tin user vào Session (để các trang khác biết ai đang đăng nhập)
            HttpSession session = request.getSession();
            session.setAttribute("CURRENT_USER", user);

            // Xác định trang đích dựa trên Vai trò (Role)
            String targetUrl = "index.jsp"; // Mặc định
            
            // So sánh chuỗi Role với Enum trong Database
            if ("NhanVienTaiVu".equalsIgnoreCase(user.getRole())) {
                targetUrl = "staff.jsp";
            } else if ("SinhVien".equalsIgnoreCase(user.getRole())) {
                targetUrl = "app.jsp"; // Hoặc app.jsp nếu bạn đổi tên sau này
            } else if ("QuanTriVien".equalsIgnoreCase(user.getRole())) {
                targetUrl = "admin.jsp";
            }
        


com.mycompany.qlhpptit.dao.LogDAO.addLog(user.getUsername(), "Đăng nhập thành công (" + user.getUsername() + " - " + user.getRole() + ")");

// ... Sau đó mới response.sendRedirect(...) ...

            jsonResponse.addProperty("status", "success");
            jsonResponse.addProperty("redirect", targetUrl);
            jsonResponse.addProperty("message", "Đăng nhập thành công!");
        } else {
            // --- ĐĂNG NHẬP THẤT BẠI ---
            jsonResponse.addProperty("status", "fail");
            jsonResponse.addProperty("message", "Tên đăng nhập hoặc mật khẩu không đúng!");
        }

        // 4. Trả kết quả về cho giao diện
        out.print(gson.toJson(jsonResponse));
        out.flush();
    }
}