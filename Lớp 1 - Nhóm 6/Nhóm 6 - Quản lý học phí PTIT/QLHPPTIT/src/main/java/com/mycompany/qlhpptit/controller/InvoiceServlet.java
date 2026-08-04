/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.mycompany.qlhpptit.controller;

import com.google.gson.Gson;
import com.google.gson.reflect.TypeToken;
import com.mycompany.qlhpptit.dao.InvoiceDAO;
// QUAN TRỌNG: Import các thư viện Jakarta EE (Tomcat 10)
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.PrintWriter;
import java.lang.reflect.Type;
import java.util.List;

// ----------------------------------------------------
// 1. Lớp hỗ trợ hứng dữ liệu từ JSON (Cấu trúc tương ứng với JS gửi lên)
// ----------------------------------------------------
class InvoiceItem {
    // Tên biến phải khớp với tên key bạn gửi trong object JSON từ JS
    String mssv;
    String name;
    int tc;         // Tín chỉ
    double amount;  // Số tiền đã tính
    String term;    // Học kỳ áp dụng
}

// ----------------------------------------------------
// 2. Servlet chính để nhận request POST
// ----------------------------------------------------
// Đăng ký đường dẫn URL: http://localhost:8080/QLHPPTIT/api/create-invoice
@WebServlet(name = "InvoiceServlet", urlPatterns = {"/api/create-invoice"})
public class InvoiceServlet extends HttpServlet {

    private final InvoiceDAO invoiceDAO = new InvoiceDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // 1. Cấu hình Response để trả về JSON
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        // 2. Đọc nội dung JSON từ Body của Request
        StringBuilder sb = new StringBuilder();
        try (BufferedReader reader = request.getReader()) {
            String line;
            while ((line = reader.readLine()) != null) {
                sb.append(line);
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST); // 400
            out.print("{\"status\":\"error\", \"message\":\"Không đọc được dữ liệu JSON.\"}");
            out.flush();
            return;
        }

        // 3. Parse JSON thành List<InvoiceItem>
        Gson gson = new Gson();
        Type listType = new TypeToken<List<InvoiceItem>>(){}.getType();
        List<InvoiceItem> invoiceList;
        
        try {
            invoiceList = gson.fromJson(sb.toString(), listType);
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST); // 400
            out.print("{\"status\":\"error\", \"message\":\"Cấu trúc JSON không hợp lệ.\"}");
            out.flush();
            return;
        }

        // 4. Xử lý lưu từng hóa đơn vào DB
        int successCount = 0;
        int failCount = 0;
        
        if (invoiceList != null) {
            for (InvoiceItem item : invoiceList) {
                System.out.println("Dang xu ly hoa don cho: " + item.mssv); // Log debug
                
                // Gọi DAO để lưu (đã bao gồm Transaction)
                boolean result = invoiceDAO.saveInvoice(
                    item.mssv, 
                    item.term, 
                    item.tc, 
                    item.amount
                );
                
                if (result) {
                    successCount++;
                    System.out.println("-> THANH CONG: " + item.mssv);
                } else {
                    failCount++;
                    System.out.println("-> THAT BAI: " + item.mssv + " (Kiem tra lai MaSV trong DB)");
                }
            }
        }
        
        // 5. Trả kết quả cuối cùng về cho Frontend
        // Logic: Nếu lưu được ít nhất 1 cái -> Coi là success để hiện Modal
        // Nếu không lưu được cái nào -> Fail
        String status = (successCount > 0) ? "success" : "fail";
        
        String jsonResponse = String.format(
                "{\"status\":\"%s\", \"saved\": %d, \"failed\": %d, \"total\": %d, \"message\":\"Xử lý hoàn tất\"}", 
                status,
                successCount, 
                failCount,
                (invoiceList != null ? invoiceList.size() : 0)
        );
        
        out.print(jsonResponse);
        out.flush();
    }
}