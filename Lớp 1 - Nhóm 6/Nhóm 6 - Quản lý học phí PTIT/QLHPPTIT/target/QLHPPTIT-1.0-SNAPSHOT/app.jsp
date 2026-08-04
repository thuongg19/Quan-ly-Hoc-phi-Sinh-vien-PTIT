<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.mycompany.qlhpptit.model.User" %>
<%@ page import="com.mycompany.qlhpptit.dao.InvoiceDAO" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.mycompany.qlhpptit.util.DBUtil" %>

<%
    // --- 1. KIỂM TRA ĐĂNG NHẬP ---
    User user = (User) session.getAttribute("CURRENT_USER");
    if (user == null || !"SinhVien".equals(user.getRole())) {
        response.sendRedirect("index.jsp");
        return;
    }
    
    String fullName = user.getFullName();
    String username = user.getUsername(); 
    String displayId = "sinhvien".equals(username) ? "B21DCCN001" : username;

    // --- 2. LẤY THÔNG TIN CHI TIẾT TỪ DB (BAO GỒM CẢ LỚP, NGÀNH) ---
    String dbPhone = "", dbEmail = "", dbAddress = "";
    String dbClass = "", dbMajor = "", dbCourse = ""; // Thêm biến lưu Lớp, Ngành, Khóa

    try (Connection conn = DBUtil.getConnection()) {
        // SQL MỚI: JOIN giữa NguoiDung và SinhVien để lấy đầy đủ thông tin
        String sql = "SELECT nd.SDT, nd.Email, nd.DiaChi, sv.Lop, sv.NganhHoc, sv.KhoaHoc " +
                     "FROM NguoiDung nd " +
                     "LEFT JOIN SinhVien sv ON nd.MaND = sv.MaND " +
                     "WHERE nd.TenDangNhap = ?";
                     
        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setString(1, username);
        ResultSet rs = ps.executeQuery();
        
        if (rs.next()) {
            dbPhone = rs.getString("SDT");
            dbEmail = rs.getString("Email");
            dbAddress = rs.getString("DiaChi");
            
            // Lấy thông tin sinh viên
            dbClass = rs.getString("Lop");
            dbMajor = rs.getString("NganhHoc");
            dbCourse = rs.getString("KhoaHoc");
        }
        // Xử lý null để không bị lỗi hiển thị
        if(dbPhone == null) dbPhone = "";
        if(dbEmail == null) dbEmail = "";
        if(dbAddress == null) dbAddress = "";
        if(dbClass == null) dbClass = "Chưa cập nhật";
        if(dbMajor == null) dbMajor = "Chưa cập nhật";
        if(dbCourse == null) dbCourse = "";
        
    } catch(Exception e) { e.printStackTrace(); }

    // --- 3. LẤY HÓA ĐƠN ---
    InvoiceDAO dao = new InvoiceDAO();
    int studentId = dao.getStudentIdByCode(username);
    List<InvoiceDAO.PendingInvoice> invoices = dao.getUnpaidInvoices(studentId);
    
    double totalDebt = 0;
    for (InvoiceDAO.PendingInvoice inv : invoices) totalDebt += inv.amount;
    
    double initialPaid = 15500000; 
    double totalTuition = totalDebt + initialPaid; 
    int initialTxCount = 3; 

    // Tính phần trăm đã thanh toán
    double percentagePaid = totalTuition > 0 ? (initialPaid / totalTuition) * 100 : 0;
    int roundedPercentage = (int) Math.round(percentagePaid);

    DecimalFormat df = new DecimalFormat("###,###");
    SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy");
%>

<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>PTIT - Sinh viên</title>
  <link rel="stylesheet" href="stylesapp.css"/>
</head>
<body>

  <div id="dashboard-screen" class="screen active">
    <nav class="navbar">
      <div class="nav-left">
        <button class="hamburger"><span class="bar"></span></button>
        <div class="nav-brand"><div class="logo-small">PTIT</div><span>Quản lý Học phí</span></div>
      </div>
      <div class="nav-menu">
        <div class="nav-logo-mobile"><div class="logo-box">PTIT</div><span class="logo-text">Sinh viên</span></div>
        <hr class="logo-divider">
        <a href="#" class="nav-link active" onclick="showScreen(event,'dashboard-screen'); closeMenu()">Trang chủ</a>
        <a href="#" class="nav-link" onclick="showScreen(event,'payment-screen'); closeMenu()">Thanh toán</a>
        <a href="#" class="nav-link" onclick="showScreen(event,'history-screen'); closeMenu()">Lịch sử GD</a>
        <div class="nav-dropdown">
          <a href="#" class="nav-link dropdown-toggle" onclick="toggleDropdown(event)">Thông tin <span class="dropdown-arrow">▾</span></a>
          <div class="dropdown-menu">
            <a href="#" class="dropdown-link" onclick="showScreen(event,'profile-info-screen'); closeMenu()">Cập nhật thông tin</a>
            <a href="#" class="dropdown-link" onclick="showScreen(event,'profile-password-screen'); closeMenu()">Đổi mật khẩu</a>
          </div>
        </div>
        <div class="nav-user-mobile">
          <div class="user-info"><span class="user-icon" aria-hidden="true">👤</span><span class="user-name"><%= fullName %></span></div>
          <div class="user-email"><%= dbEmail %></div>
          <button class="btn-logout" onclick="logout()">Đăng xuất</button>
        </div>
      </div>
      <div class="nav-user">
        <span class="user-name"><%= fullName %></span>
        <button class="btn-logout" onclick="logout()">Đăng xuất</button>
      </div>
    </nav>

    <div class="container">
      <div class="welcome-banner">
        <h2>Xin chào, <%= fullName %></h2>
        <p>Mã sinh viên: <%= displayId %> | Lớp: <%= dbClass %></p>
      </div>

      <div class="dashboard-grid">
        <div class="card debt-card">
          <div class="card-header"><h3>Tổng công nợ hiện tại</h3><span class="badge badge-warning">Cần thanh toán</span></div>
          <div class="card-body">
            <div class="debt-amount" id="dashboard-total-debt"><%= df.format(totalDebt) %> đ</div>
            <div class="debt-details" id="dashboard-debt-list">
              <% if(invoices.isEmpty()) { %>
                  <div class="detail-item"><span>Không có khoản nợ nào.</span></div>
              <% } else { 
                   int count = 0;
                   for(InvoiceDAO.PendingInvoice inv : invoices) {
                       if(count++ >= 2) break;
              %>
                  <div class="detail-item"><span><%= inv.content %></span><span class="amount"><%= df.format(inv.amount) %> đ</span></div>
              <%   } } %>
            </div>
            <button class="btn btn-primary btn-large" onclick="goToPayment()">Thanh toán ngay</button>
          </div>
        </div>
        <div class="card notification-card">
          <div class="card-header"><h3>Thông báo quan trọng</h3></div>
          <div class="card-body">
            <div class="notification-item urgent"><div class="notification-icon">!</div><div class="notification-content"><h4>Hạn nộp học phí kì 1/2024-2025</h4><p>Thời hạn: 31/12/2024</p><span class="time-left">Còn 15 ngày</span></div></div>
            <div class="notification-item"><div class="notification-icon">i</div><div class="notification-content"><h4>Thông báo về học phí kì 2</h4><p>Học phí kì 2 đã được cập nhật. Vui lòng kiểm tra.</p></div></div>
          </div>
        </div>
        <div class="card chart-card">
          <div class="card-header"><h3>Tình trạng thanh toán</h3></div>
          <div class="card-body">
            <div class="chart-container">
              <svg class="pie-chart" viewBox="0 0 200 200">
                <circle cx="100" cy="100" r="80" fill="none" stroke="#e8bebf" stroke-width="40" 
                        stroke-dasharray="502.4 502.4" transform="rotate(-90 100 100)"></circle>
                <circle cx="100" cy="100" r="80" fill="none" stroke="#b73438" stroke-width="40" 
                        stroke-dasharray="<%= (percentagePaid / 100) * 502.4 %> 502.4" transform="rotate(-90 100 100)" id="chart-paid"></circle>
                <text x="100" y="95" text-anchor="middle" class="chart-label"><%= roundedPercentage %>%</text>
                <text x="100" y="115" text-anchor="middle" class="chart-sublabel">Đã nộp</text>
              </svg>
            </div>
            <div class="chart-legend"><div class="legend-item"><span class="legend-color" style="background:#b73438;"></span><span id="legend-paid">Đã nộp: <%= df.format(initialPaid) %> đ</span></div><div class="legend-item"><span class="legend-color" style="background:#e8bebf;"></span><span id="legend-debt">Còn nợ: <%= df.format(totalDebt) %> đ</span></div></div>
          </div>
        </div>
        <div class="card quick-stats">
          <div class="card-header"><h3>Thống kê nhanh</h3></div>
          <div class="card-body"><div class="stat-item"><div class="stat-label">Tổng học phí năm học</div><div class="stat-value" id="stat-total"><%= df.format(totalTuition) %> đ</div></div><div class="stat-item"><div class="stat-label">Đã thanh toán</div><div class="stat-value success" id="stat-paid"><%= df.format(initialPaid) %> đ</div></div><div class="stat-item"><div class="stat-label">Số giao dịch thành công</div><div class="stat-value" id="stat-tx-count"><%= initialTxCount %> giao dịch</div></div></div>
        </div>
      </div>
    </div>
  </div>

  <div id="payment-screen" class="screen">
    <nav class="navbar"><div class="nav-left"><button class="hamburger"><span class="bar"></span></button><div class="nav-brand"><div class="logo-small">PTIT</div><span>Quản lý Học phí</span></div></div><div class="nav-menu"><div class="nav-logo-mobile"><div class="logo-box">PTIT</div><span class="logo-text">Sinh viên</span></div><hr class="logo-divider"><a href="#" class="nav-link" onclick="showScreen(event,'dashboard-screen'); closeMenu()">Trang chủ</a><a href="#" class="nav-link active" onclick="showScreen(event,'payment-screen'); closeMenu()">Thanh toán</a><a href="#" class="nav-link" onclick="showScreen(event,'history-screen'); closeMenu()">Lịch sử GD</a><div class="nav-dropdown"><a href="#" class="nav-link dropdown-toggle" onclick="toggleDropdown(event)">Thông tin <span class="dropdown-arrow">▾</span></a><div class="dropdown-menu"><a href="#" class="dropdown-link" onclick="showScreen(event,'profile-info-screen'); closeMenu()">Cập nhật thông tin</a><a href="#" class="dropdown-link" onclick="showScreen(event,'profile-password-screen'); closeMenu()">Đổi mật khẩu</a></div></div><div class="nav-user-mobile"><div class="user-info"><span class="user-icon" aria-hidden="true">👤</span><span class="user-name"><%= fullName %></span></div><div class="user-email"><%= dbEmail %></div><button class="btn-logout" onclick="logout()">Đăng xuất</button></div></div><div class="nav-user"><span class="user-name"><%= fullName %></span><button class="btn-logout" onclick="logout()">Đăng xuất</button></div></nav>
    <div class="container">
      <div class="page-header"><h2>Thanh toán học phí</h2><p>Chọn các khoản học phí cần thanh toán</p></div>
      <div class="payment-grid">
        <div class="payment-list">
          <div class="card">
            <div class="card-header"><h3>Danh sách khoản phí</h3></div>
            <div class="card-body">

    <style>
        .mobile-list-scroll { width: 100%; }
        
        @media (max-width: 768px) {
            .mobile-list-scroll {
                display: block;
                max-height: 320px !important; /* Chiều cao cố định */
                overflow-y: auto !important;  /* Bắt buộc hiện thanh cuộn dọc */
                overflow-x: hidden;           /* Ẩn thanh cuộn ngang */
                
                /* Trang trí khung */
                border: 1px solid #e5e7eb;
                border-radius: 8px;
                padding: 5px;
                background-color: #fff;
                margin-bottom: 10px;
            }
        }
    </style>

    <div class="mobile-list-scroll">

        <% if(invoices.isEmpty()) { %>
             <div style="padding:20px;text-align:center;color:#10b981">
                 <h3>🎉 Tuyệt vời! Bạn không có khoản phí nào cần thanh toán.</h3>
             </div>
        <% } else { 
             for(InvoiceDAO.PendingInvoice inv : invoices) { 
        %>
             <div class="fee-item">
                <label class="checkbox-label">
                  <input type="checkbox" class="fee-checkbox" data-amount="<%= (long)inv.amount %>" checked>
                  <div class="fee-info">
                      <h4><%= inv.content %></h4>
                      <p>Ngày tạo: <%= sdf.format(inv.createdDate) %></p>
                      <span class="badge badge-warning">Chưa thanh toán</span>
                  </div>
                  <div class="fee-amount"><%= df.format(inv.amount) %> đ</div>
                </label>
             </div>
        <%   } } %>

        <div class="fee-item disabled">
            <label class="checkbox-label">
                <input type="checkbox" disabled>
                <div class="fee-info">
                    <h4>Học phí kì 2/2023-2024</h4>
                    <p>Đã thanh toán: 15/06/2024</p>
                    <span class="badge badge-success">Đã thanh toán</span>
                </div>
                <div class="fee-amount">7.500.000 đ</div>
            </label>
        </div>

    </div>
    </div> </div> </div>
        <div class="payment-summary">
          <div class="card sticky-card">
            <div class="card-header"><h3>Tổng thanh toán</h3></div>
            <div class="card-body">
              <div class="summary-item"><span>Số khoản đã chọn:</span><span id="selected-count">0</span></div>
              <div class="summary-item"><span>Tạm tính:</span><span id="subtotal">0 đ</span></div>
              <div class="summary-divider"></div>
              <div class="summary-total"><span>Tổng cộng:</span><span id="total-amount">0 đ</span></div>
              <div class="payment-actions"><button class="btn btn-primary btn-large" onclick="showQRCode()">Thanh toán</button></div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>

  <div id="history-screen" class="screen">
    <nav class="navbar"><div class="nav-left"><button class="hamburger"><span class="bar"></span></button><div class="nav-brand"><div class="logo-small">PTIT</div><span>Quản lý Học phí</span></div></div><div class="nav-menu"><div class="nav-logo-mobile"><div class="logo-box">PTIT</div><span class="logo-text">Sinh viên</span></div><hr class="logo-divider"><a href="#" class="nav-link" onclick="showScreen(event,'dashboard-screen'); closeMenu()">Trang chủ</a><a href="#" class="nav-link" onclick="showScreen(event,'payment-screen'); closeMenu()">Thanh toán</a><a href="#" class="nav-link active" onclick="showScreen(event,'history-screen'); closeMenu()">Lịch sử GD</a><div class="nav-dropdown"><a href="#" class="nav-link dropdown-toggle" onclick="toggleDropdown(event)">Thông tin <span class="dropdown-arrow">▾</span></a><div class="dropdown-menu"><a href="#" class="dropdown-link" onclick="showScreen(event,'profile-info-screen'); closeMenu()">Cập nhật thông tin</a><a href="#" class="dropdown-link" onclick="showScreen(event,'profile-password-screen'); closeMenu()">Đổi mật khẩu</a></div></div><div class="nav-user-mobile"><div class="user-info"><span class="user-icon" aria-hidden="true">👤</span><span class="user-name"><%= fullName %></span></div><div class="user-email"><%= dbEmail %></div><button class="btn-logout" onclick="logout()">Đăng xuất</button></div></div><div class="nav-user"><span class="user-name"><%= fullName %></span><button class="btn-logout" onclick="logout()">Đăng xuất</button></div></nav>
    <div class="container">
      <div class="page-header"><h2>Lịch sử giao dịch</h2><p>Danh sách các giao dịch thanh toán học phí</p></div>
      <div class="card"><div class="card-body">
        <div class="table-container">
          <table class="data-table">
            <thead><tr><th>Mã giao dịch</th><th>Ngày giao dịch</th><th>Nội dung</th><th>Số tiền</th><th>Trạng thái</th><th>Thao tác</th></tr></thead>
            <tbody id="history-body">
              <tr><td><strong>GD202410001</strong></td><td>15/10/2024 14:30</td><td>Học phí kì 2/2023-2024</td><td class="amount-cell">7.500.000 đ</td><td><span class="badge badge-success">Thành công</span></td><td><button class="btn btn-sm btn-outline" onclick="viewReceipt('GD202410001', '15/10/2024 14:30', 'Học phí kì 2/2023-2024', '7.500.000 đ')">Xem biên lai</button></td></tr>
            </tbody>
          </table>
        </div>
      </div></div>
    </div>
  </div>

  <div id="profile-info-screen" class="screen">
    <nav class="navbar"><div class="nav-left"><button class="hamburger"><span class="bar"></span></button><div class="nav-brand"><div class="logo-small">PTIT</div><span>Quản lý Học phí</span></div></div><div class="nav-menu"><div class="nav-logo-mobile"><div class="logo-box">PTIT</div><span class="logo-text">Sinh viên</span></div><hr class="logo-divider"><a href="#" class="nav-link" onclick="showScreen(event,'dashboard-screen'); closeMenu()">Trang chủ</a><a href="#" class="nav-link" onclick="showScreen(event,'payment-screen'); closeMenu()">Thanh toán</a><a href="#" class="nav-link" onclick="showScreen(event,'history-screen'); closeMenu()">Lịch sử GD</a><div class="nav-dropdown active"><a href="#" class="nav-link dropdown-toggle active" onclick="toggleDropdown(event)">Thông tin <span class="dropdown-arrow">▾</span></a><div class="dropdown-menu"><a href="#" class="dropdown-link active" onclick="showScreen(event,'profile-info-screen'); closeMenu()">Cập nhật thông tin</a><a href="#" class="dropdown-link" onclick="showScreen(event,'profile-password-screen'); closeMenu()">Đổi mật khẩu</a></div></div><div class="nav-user-mobile"><div class="user-info"><span class="user-icon" aria-hidden="true">👤</span><span class="user-name"><%= fullName %></span></div><div class="user-email"><%= dbEmail %></div><button class="btn-logout" onclick="logout()">Đăng xuất</button></div></div><div class="nav-user"><span class="user-name"><%= fullName %></span><button class="btn-logout" onclick="logout()">Đăng xuất</button></div></nav>
    <div class="container">
      <div class="page-header"><h2>Cập nhật thông tin liên hệ</h2><p>Quản lý thông tin liên hệ của bạn</p></div>
      <div class="profile-grid">
        <div class="card"><div class="card-header"><h3>Thông tin sinh viên</h3><span class="badge badge-info">Chỉ xem</span></div><div class="card-body">
            <div class="form-group"><label>Mã sinh viên</label><input type="text" value="<%= displayId %>" disabled></div>
            <div class="form-group"><label>Họ và tên</label><input type="text" value="<%= fullName %>" disabled></div>
            <div class="form-group"><label>Lớp</label><input type="text" value="<%= dbClass %>" disabled></div>
            <div class="form-group"><label>Ngành</label><input type="text" value="<%= dbMajor %>" disabled></div>
            <div class="form-group"><label>Khóa học</label><input type="text" value="<%= dbCourse %>" disabled></div>
        </div></div>
        
        <div class="card"><div class="card-header"><h3>Thông tin liên hệ</h3><span class="badge badge-success">Có thể chỉnh sửa</span></div>
        <div class="card-body">
          <form id="contact-form">
            <div class="form-group"><label for="phone">Số điện thoại</label><input type="tel" id="phone" value="<%= dbPhone %>"></div>
            <div class="form-group"><label for="email">Email</label><input type="email" id="email" value="<%= dbEmail %>"></div>
            <div class="form-group"><label for="address">Địa chỉ liên hệ</label><textarea id="address" rows="3"><%= dbAddress %></textarea></div>
            <button type="button" class="btn btn-primary" onclick="updateContact()">Cập nhật thông tin</button>
          </form>
        </div></div>
      </div>
    </div>
  </div>
  
  <div id="profile-password-screen" class="screen"><nav class="navbar"><div class="nav-left"><button class="hamburger"><span class="bar"></span></button><div class="nav-brand"><div class="logo-small">PTIT</div><span>Quản lý Học phí</span></div></div><div class="nav-menu"><div class="nav-logo-mobile"><div class="logo-box">PTIT</div><span class="logo-text">Sinh viên</span></div><hr class="logo-divider"><a href="#" class="nav-link" onclick="showScreen(event,'dashboard-screen'); closeMenu()">Trang chủ</a><a href="#" class="nav-link" onclick="showScreen(event,'payment-screen'); closeMenu()">Thanh toán</a><a href="#" class="nav-link" onclick="showScreen(event,'history-screen'); closeMenu()">Lịch sử GD</a><div class="nav-dropdown active"><a href="#" class="nav-link dropdown-toggle active" onclick="toggleDropdown(event)">Thông tin <span class="dropdown-arrow">▾</span></a><div class="dropdown-menu"><a href="#" class="dropdown-link" onclick="showScreen(event,'profile-info-screen'); closeMenu()">Cập nhật thông tin</a><a href="#" class="dropdown-link active" onclick="showScreen(event,'profile-password-screen'); closeMenu()">Đổi mật khẩu</a></div></div><div class="nav-user-mobile"><div class="user-info"><span class="user-icon" aria-hidden="true">👤</span><span class="user-name"><%= fullName %></span></div><div class="user-email"><%= dbEmail %></div><button class="btn-logout" onclick="logout()">Đăng xuất</button></div></div><div class="nav-user"><span class="user-name"><%= fullName %></span><button class="btn-logout" onclick="logout()">Đăng xuất</button></div></nav><div class="container"><div class="page-header"><h2>Đổi mật khẩu</h2><p>Cập nhật mật khẩu đăng nhập của bạn</p></div><div class="profile-grid"><div class="card"><div class="card-header"><h3>Đổi mật khẩu</h3></div><div class="card-body"><form id="password-form"><div class="form-group"><label for="current-password-2">Mật khẩu hiện tại</label><input type="password" id="current-password-2" placeholder="Nhập mật khẩu hiện tại" required></div><div class="form-group"><label for="new-password-2">Mật khẩu mới</label><input type="password" id="new-password-2" placeholder="Tối thiểu 6 ký tự" required></div><div class="form-group"><label for="confirm-password-2">Nhập lại mật khẩu mới</label><input type="password" id="confirm-password-2" placeholder="Nhập lại mật khẩu mới" required></div><button type="button" class="btn btn-primary" onclick="submitChangePwd()">Cập nhật</button><button type="button" class="btn btn-outline" onclick="resetPasswordToDefault()" style="margin-top:10px">🔄 Khôi phục mật khẩu mặc định</button></form></div></div></div></div></div>

  <div id="receipt-modal" class="modal"><div class="modal-content"><div class="modal-header"><h3>Biên lai thanh toán</h3><button class="modal-close" onclick="closeModal()">&times;</button></div><div class="modal-body"><div class="receipt"><div class="receipt-header"><div class="logo-circle large">PTIT</div><h2>HỌC VIỆN CÔNG NGHỆ BƯU CHÍNH VIỄN THÔNG</h2><p>Số 122 Hoàng Quốc Việt, Nghĩa Tân, Cầu Giấy, Hà Nội</p></div><h3 class="receipt-title">BIÊN LAI THANH TOÁN HỌC PHÍ</h3><div class="receipt-info"><div class="info-row"><span>Mã giao dịch:</span><strong id="receipt-id"></strong></div><div class="info-row"><span>Ngày giao dịch:</span><strong id="receipt-date"></strong></div><div class="info-row"><span>Sinh viên:</span><strong><%= fullName %></strong></div><div class="info-row"><span>Mã sinh viên:</span><strong><%= displayId %></strong></div>
  <div class="info-row"><span>Lớp:</span><strong><%= dbClass %></strong></div>
  <div class="info-row"><span>Nội dung:</span><strong id="receipt-content"></strong></div><div class="info-row total"><span>Số tiền:</span><strong id="receipt-amount"></strong></div></div><div class="receipt-footer"><p>Biên lai được tạo tự động bởi hệ thống</p><button class="btn btn-primary" onclick="printReceipt()">In biên lai</button></div></div></div></div></div>

  <div id="paymentQrModal" class="payment-qr-modal">
    <div class="payment-qr-content">
      <div class="payment-qr-header"><h3>Thanh toán qua VietQR</h3><p>Quét mã VietQR để hoàn tất thanh toán</p></div>
      <div class="payment-qr-body">
        <div class="qr-code-container vietqr"><img id="qrCodeImage" class="qr-code-image" src="" alt="Mã QR VietQR"></div>
        <div class="payment-details">
          <div class="payment-detail-item"><span class="detail-label">Ngân hàng:</span><span class="detail-value">Agribank (VBA)</span></div>
          <div class="payment-detail-item"><span class="detail-label">Chủ tài khoản:</span><span class="detail-value" id="qr-beneficiary">HOC VIEN CONG NGHE BUU CHINH VIEN THONG</span></div>
          <div class="payment-detail-item"><span class="detail-label">Số tài khoản:</span><span class="detail-value" id="qr-account">1500201092540</span></div>
          <div class="payment-detail-item"><span class="detail-label">Số tiền:</span><span class="detail-value amount" id="qr-amount">0 ₫</span></div>
          <div class="payment-detail-item"><span class="detail-label">Nội dung:</span><span class="detail-value" id="qr-content">HOC PHI</span></div>
        </div>
        <div class="payment-instructions"><h4>Hướng dẫn thanh toán:</h4><ol><li>Mở ứng dụng ngân hàng/ví điện tử.</li><li>Chọn chức năng quét mã QR.</li><li>Quét mã và xác nhận thanh toán.</li><li>Giữ lại biên lai để đối chiếu.</li></ol></div>
      </div>
      <div class="demo-buttons" style="text-align:center;margin-top:15px;">
        <button class="btn btn-success" onclick="simulatePayment('success')">Demo: Thành công</button>
        <button class="btn btn-danger" onclick="simulatePayment('fail')">Demo: Thất bại</button>
      </div>
      <div class="payment-qr-actions"><button class="btn-close-qr" onclick="closeQrModal()">Đóng</button><button class="btn-download-qr" onclick="downloadQRCode()"><span>📥</span> Tải mã QR</button></div>
    </div>
  </div>

  <div class="nav-overlay" id="navOverlay" onclick="closeMenu()"></div>

  <script>
    /* <![CDATA[ */
    // Biến toàn cục
    let currentPaidAmount = <%= initialPaid %>;
    let currentDebtAmount = <%= totalDebt %>;
    let currentTxCount = <%= initialTxCount %>;
    const username = "<%= username %>"; 

    // --- HÀM CẬP NHẬT BIỂU ĐỒ ---
    function updateChart() {
        const totalAll = currentPaidAmount + currentDebtAmount;
        const pctPaid = totalAll > 0 ? (currentPaidAmount / totalAll) * 100 : 0;
        const roundedPercentage = Math.round(pctPaid);
        
        const dashArray = 502.4; // 2 * π * 80
        const strokePaid = (pctPaid / 100.0) * dashArray;
        
        const chartPaid = document.getElementById('chart-paid');
        if(chartPaid) {
            chartPaid.setAttribute('stroke-dasharray', strokePaid + ' ' + dashArray);
        }
        
        const chartLabel = document.querySelector('.chart-label');
        if(chartLabel) chartLabel.textContent = roundedPercentage + '%';
        
        return roundedPercentage;
    }

    // --- LOGIC CẬP NHẬT THÔNG TIN (NEW) ---
    function updateContact(){
        const phone = document.getElementById('phone').value;
        const email = document.getElementById('email').value;
        const address = document.getElementById('address').value;
        
        if(!phone || !email){ alert('⚠ Vui lòng điền đầy đủ thông tin!'); return; }

        fetch('api/update-profile', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ username: username, phone: phone, email: email, address: address })
        })
        .then(res => res.json())
        .then(data => {
            if(data.status === 'success'){
                alert('✅ ' + data.message);
                // Update UI
                const mobileEmail = document.querySelector('.nav-user-mobile .user-email');
                if(mobileEmail) mobileEmail.textContent = email;
            } else {
                alert('❌ ' + data.message);
            }
        })
        .catch(err => {
            console.error(err);
            alert('❌ Lỗi kết nối đến Server!');
        });
    }

    // --- LOGIC ĐỔI MẬT KHẨU THẬT ---
    function submitChangePwd() {
        const currentPassword = document.getElementById('current-password-2').value;
        const newPassword = document.getElementById('new-password-2').value;
        const confirmPassword = document.getElementById('confirm-password-2').value;

        if (!currentPassword || !newPassword || !confirmPassword) {
            alert("Vui lòng điền đầy đủ thông tin!");
            return;
        }
        if (newPassword !== confirmPassword) {
            alert("Mật khẩu mới không khớp!");
            return;
        }
        if (newPassword.length < 6) {
            alert("Mật khẩu mới phải có ít nhất 6 ký tự!");
            return;
        }

        fetch('api/change-password', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                username: username,
                oldPassword: currentPassword,
                newPassword: newPassword
            })
        })
        .then(response => response.json())
        .then(data => {
            if (data.status === 'success') {
                alert("✅ " + data.message + "\nVui lòng đăng nhập lại.");
                window.location.href = 'index.jsp?action=logout';
            } else {
                alert("❌ " + data.message);
            }
        })
        .catch(error => {
            console.error('Error:', error);
            alert("Lỗi kết nối Server!");
        });
    }

    // --- CÁC LOGIC KHÁC GIỮ NGUYÊN ---
    function showScreen(evt, id) {
      document.querySelectorAll('.screen').forEach(s => s.classList.remove('active'));
      document.getElementById(id).classList.add('active');
      if(evt && evt.currentTarget) {
          document.querySelectorAll('.nav-link').forEach(l => l.classList.remove('active'));
          evt.currentTarget.classList.add('active');
      }
      closeMenu();
    }
    const overlay = document.getElementById('navOverlay');
    function toggleMenu(menu) { if(menu.classList.contains('open')) closeMenu(); else openMenu(menu); }
    function openMenu(menu) { menu.classList.add('open'); overlay.classList.add('show'); document.body.style.overflow = 'hidden'; }
    function closeMenu() {
        document.querySelectorAll('.nav-menu').forEach(m => m.classList.remove('open'));
        overlay.classList.remove('show'); document.body.style.overflow = '';
    }
    document.querySelectorAll('.hamburger').forEach(btn => {
        btn.addEventListener('click', function() {
            const menu = this.closest('.navbar').querySelector('.nav-menu');
            toggleMenu(menu);
        });
    });

    document.addEventListener('DOMContentLoaded', function(){
        const checkboxes = document.querySelectorAll('.fee-checkbox');
        checkboxes.forEach(checkbox => checkbox.addEventListener('change', updatePaymentSummary));
        updatePaymentSummary();
        
        // Khởi tạo biểu đồ
        updateChart();
        
        const observer = new IntersectionObserver((entries)=>{ 
            entries.forEach(entry=>{ if(entry.isIntersecting){ entry.target.style.opacity='1'; entry.target.style.transform='translateY(0)'; } }); 
        }, { threshold:.1 });
        document.querySelectorAll('.card').forEach(card=>{ 
            card.style.opacity='0'; card.style.transform='translateY(20px)'; card.style.transition='all .5s ease'; observer.observe(card); 
        });
    });

    function updatePaymentSummary() {
        let total = 0;
        document.querySelectorAll('.fee-checkbox:checked').forEach(cb => {
            if(cb.closest('.fee-item').style.display !== 'none') {
                total += parseInt(cb.dataset.amount);
            }
        });
        const text = total.toLocaleString('vi-VN') + ' đ';
        if(document.getElementById('selected-count')) document.getElementById('selected-count').textContent = document.querySelectorAll('.fee-checkbox:checked:not([style*="display: none"])').length;
        if(document.getElementById('subtotal')) document.getElementById('subtotal').textContent = text;
        if(document.getElementById('total-amount')) document.getElementById('total-amount').textContent = text;
        if(document.getElementById('qr-amount')) document.getElementById('qr-amount').textContent = text;
        return total;
    }

    function showQRCode() {
        const total = updatePaymentSummary();
        if(total === 0) { alert("Vui lòng chọn khoản cần thanh toán!"); return; }
        const qrUrl =
  "https://img.vietqr.io/image/AGRIBANK-1500201092540-compact.png"
  + "?amount=" + total
  + "&addInfo=HOC PHI <%= username %>"
  + "&accountName=HOC VIEN CONG NGHE BUU CHINH VIEN THONG";

        document.getElementById('qrCodeImage').src = qrUrl;
        document.getElementById('qr-content').textContent = "<%= username %> thanh toan hoc phi";
        document.getElementById('paymentQrModal').classList.add('active');
    }

    function closeQrModal() { document.getElementById('paymentQrModal').classList.remove('active'); }

    function simulatePayment(result){
        if(result==='success'){
            closeQrModal();
            alert("✅ Thanh toán giả lập thành công!");

            const historyBody = document.getElementById('history-body');
            const now = new Date();
            const dateStr = now.getDate() + '/' + (now.getMonth()+1) + '/' + now.getFullYear() + ' ' + now.getHours() + ':' + now.getMinutes();
            const randId = 'GD' + Math.floor(Math.random() * 1000000);
            let paidNow = 0;

            document.querySelectorAll('.fee-checkbox:checked').forEach(cb => {
                const feeItem = cb.closest('.fee-item');
                if(!feeItem.classList.contains('disabled')) {
                    const val = parseInt(cb.dataset.amount);
                    paidNow += val;
                    const amountStr = val.toLocaleString('vi-VN') + ' đ';
                    const content = feeItem.querySelector('.fee-info h4').textContent;

                    // 1. THÊM VÀO LỊCH SỬ GIAO DỊCH
                    const row = document.createElement('tr');
                    row.innerHTML = "<td><strong>" + randId + "</strong></td>" +
                                    "<td>" + dateStr + "</td>" +
                                    "<td>" + content + "</td>" +
                                    "<td class='amount-cell'>" + amountStr + "</td>" +
                                    "<td><span class='badge badge-success'>Thành công</span></td>" +
                                    "<td><button class='btn btn-sm btn-outline' onclick=\"viewReceipt('" + randId + "', '" + dateStr + "', '" + content + "', '" + amountStr + "')\">Xem biên lai</button></td>";
                    if(historyBody) historyBody.insertBefore(row, historyBody.firstChild);

                    // 2. CẬP NHẬT TRẠNG THÁI Ở MÀN HÌNH THANH TOÁN - CHUYỂN SANG "ĐÃ THANH TOÁN"
                    feeItem.classList.add('disabled');
                    
                    // Disable checkbox và bỏ chọn
                    cb.disabled = true;
                    cb.checked = false;
                    
                    // Cập nhật thông tin hiển thị thành "Đã thanh toán"
                    const feeInfo = feeItem.querySelector('.fee-info');
                    const today = new Date();
                    const paidDateStr = today.getDate() + '/' + (today.getMonth()+1) + '/' + today.getFullYear();
                    
                    // Giữ nguyên cấu trúc HTML, chỉ thay đổi nội dung
                    const h4Element = feeInfo.querySelector('h4');
                    const pElement = feeInfo.querySelector('p');
                    const badgeElement = feeInfo.querySelector('.badge');
                    
                    // Cập nhật nội dung
                    pElement.textContent = 'Đã thanh toán: ' + paidDateStr;
                    badgeElement.textContent = 'Đã thanh toán';
                    badgeElement.className = 'badge badge-success';
                    
                    // 3. CẬP NHẬT Ở DASHBOARD - ẨN KHOẢN NỢ ĐÃ THANH TOÁN
                    document.querySelectorAll('.debt-details .detail-item').forEach(dItem => {
                        if(dItem.textContent.includes(content)) {
                            dItem.style.display = 'none';
                        }
                    });
                }
            });

            // 4. CẬP NHẬT THỐNG KÊ VÀ BIỂU ĐỒ
            currentPaidAmount += paidNow;
            currentDebtAmount -= paidNow;
            if(currentDebtAmount < 0) currentDebtAmount = 0;
            currentTxCount++;

            const debtDisplay = document.getElementById('dashboard-total-debt');
            if(debtDisplay) debtDisplay.textContent = currentDebtAmount.toLocaleString('vi-VN') + ' đ';

            document.getElementById('stat-paid').textContent = currentPaidAmount.toLocaleString('vi-VN') + ' đ';
            document.getElementById('stat-tx-count').textContent = currentTxCount + ' giao dịch';
            document.getElementById('legend-paid').textContent = 'Đã nộp: ' + currentPaidAmount.toLocaleString('vi-VN') + ' đ';
            document.getElementById('legend-debt').textContent = 'Còn nợ: ' + currentDebtAmount.toLocaleString('vi-VN') + ' đ';

            // Cập nhật biểu đồ
            updateChart();

            updatePaymentSummary();
            showScreen(null, 'history-screen');
            
        } else {
    // 1. Hiện thông báo, người dùng bấm OK mới chạy tiếp dòng dưới
    alert("❌ Thanh toán thất bại! Giao dịch đã bị hủy.");
    
    // 2. Đóng Modal QR để quay về giao diện thanh toán chính
    closeQrModal();
    
    // (Tuỳ chọn) Đảm bảo đang ở màn hình thanh toán
    showScreen(null, 'payment-screen');
}
    }
    
    function goToPayment() { showScreen(null, 'payment-screen'); }
    function logout() { if(confirm('Bạn có chắc muốn đăng xuất?')) { window.location.href = 'index.jsp?action=logout'; } }
    function toggleDropdown(e) { e.preventDefault(); e.currentTarget.parentElement.classList.toggle('active'); }
    
    function viewReceipt(id, date, content, amount){
        document.getElementById('receipt-id').textContent = id; 
        document.getElementById('receipt-date').textContent = date; 
        document.getElementById('receipt-content').textContent = content; 
        document.getElementById('receipt-amount').textContent = amount; 
        document.getElementById('receipt-modal').classList.add('active');
    }
    function closeModal(){ document.getElementById('receipt-modal').classList.remove('active'); }
    function printReceipt(){ window.print(); }
    async function downloadQRCode() {
    const img = document.getElementById('qrCodeImage');
    if (!img || !img.src) {
        alert("Chưa có mã QR để tải. Vui lòng bấm 'Thanh toán' để tạo QR trước.");
        return;
    }

    // Lấy số tiền đang thanh toán (vd: "3.500.000 đ" -> "3500000")
    const amountText = document.getElementById('qr-amount')?.textContent || '0';
    const amountNumber = amountText.replace(/[^\d]/g, '');

    // Tên file: MaSV_SoTien.png
    const fileName = "<%= displayId %>_" + amountNumber + ".png";

    try {
        const res = await fetch(img.src, { mode: 'cors' });
        if (!res.ok) throw new Error("Không tải được ảnh QR");

        const blob = await res.blob();
        const url = URL.createObjectURL(blob);

        const a = document.createElement('a');
        a.href = url;
        a.download = fileName;
        document.body.appendChild(a);
        a.click();
        a.remove();

        URL.revokeObjectURL(url);
    } catch (e) {
        console.error(e);

        // Fallback: mở ảnh QR ở tab mới để người dùng tự lưu
        window.open(img.src, "_blank");
        alert(
            "⚠ Trình duyệt chặn tải tự động.\n" +
            "QR đã được mở ở tab mới.\n" +
            "Bấm chuột phải → Lưu hình ảnh.\n\n" +
            "Tên file gợi ý: " + fileName
        );
    }
}

    window.onclick = function(e){
        if(e.target===document.getElementById('receipt-modal')) closeModal();
        if(e.target===document.getElementById('paymentQrModal')) closeQrModal();
    };
    /* ]]> */
  </script>
</body>
</html>