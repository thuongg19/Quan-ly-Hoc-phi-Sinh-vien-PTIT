<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.mycompany.qlhpptit.model.User" %>
<%@ page import="com.mycompany.qlhpptit.util.DBUtil" %>
<%@ page import="com.mycompany.qlhpptit.dao.LogDAO" %> 
<%@ page import="java.sql.*" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>

<%
    // --- 1. BẢO MẬT ---
    User user = (User) session.getAttribute("CURRENT_USER");
    if (user == null || !"QuanTriVien".equals(user.getRole())) {
        response.sendRedirect("index.jsp");
        return;
    }

    // --- 2. LẤY DỮ LIỆU NGƯỜI DÙNG ---
    int totalUsers = 0, numAdmin = 0, numStaff = 0, numStudent = 0;
    List<User> userList = new ArrayList<>();
    try (Connection conn = DBUtil.getConnection()) {
        String sqlUsers = "SELECT * FROM NguoiDung ORDER BY FIELD(VaiTro, 'SinhVien', 'NhanVienTaiVu', 'QuanTriVien'), TenDangNhap";
        PreparedStatement ps = conn.prepareStatement(sqlUsers);
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            String role = rs.getString("VaiTro");
            totalUsers++;
            if ("QuanTriVien".equals(role)) numAdmin++;
            else if ("NhanVienTaiVu".equals(role)) numStaff++;
            else if ("SinhVien".equals(role)) numStudent++;
            
            User u = new User();
            u.setUsername(rs.getString("TenDangNhap"));
            u.setFullName(rs.getString("HoTen"));
            u.setEmail(rs.getString("Email"));
            u.setPhone(rs.getString("SDT"));
            u.setAddress(rs.getString("DiaChi"));
            u.setRole(role);
            u.setPassword(rs.getString("MatKhau")); 
            userList.add(u);
        }
    } catch (Exception e) { e.printStackTrace(); }
    
    // --- 3. LẤY DỮ LIỆU CHÍNH SÁCH ---
    class Policy {
        public int id; public String course; public String block; public double price; public String desc;
        public Policy(int id, String c, String b, double p, String d){ this.id=id; this.course=c; this.block=b; this.price=p; this.desc=d; }
    }
    List<Policy> policyList = new ArrayList<>();
    try (Connection conn = DBUtil.getConnection()) {
        String sqlPolicy = "SELECT * FROM ChinhSachHocPhi ORDER BY KhoaApDung DESC";
        PreparedStatement ps = conn.prepareStatement(sqlPolicy);
        ResultSet rs = ps.executeQuery();
        while(rs.next()){
            policyList.add(new Policy(rs.getInt("ID"), rs.getString("KhoaApDung"), rs.getString("KhoiNganh"), rs.getDouble("DonGiaTinChi"), rs.getString("MoTa")));
        }
    } catch (Exception e) { e.printStackTrace(); }
    
    // --- 4. NHẬT KÝ ---
    LogDAO logDAO = new LogDAO();
    List<LogDAO.SystemLog> logs = logDAO.getAllLogs();

    DecimalFormat df = new DecimalFormat("###,###");
    SimpleDateFormat sdf = new SimpleDateFormat("HH:mm:ss dd/MM/yyyy");
%>

<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <title>Quản trị viên – Trung tâm học phí</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <link rel="stylesheet" href="styles.css">
  <style>
    .card-header h3{margin:0}
    .muted{color:var(--gray-600)}
    .pill{display:inline-block;padding:4px 10px;border-radius:999px;font-size:12px}
    .pill-ok{background:#dcfce7;color:#166534}
    .table-min td,.table-min th{vertical-align:middle}
    .notif-item{padding:12px 16px;border:1px solid var(--gray-200);border-radius:10px;margin-bottom:10px;background:#fff;box-shadow:0 1px 2px rgba(0,0,0,0.05);}
    .notif-time{color:var(--gray-600);font-size:12px;margin-top:4px;}
    .inline-actions{display:flex;gap:10px;flex-wrap:wrap}
    .right{margin-left:auto}
    .searchbar{display:flex;gap:8px;flex-wrap:wrap;margin-bottom:10px}
    .searchbar input,.searchbar select{min-width:200px}
    .reveal{cursor:pointer;font-size:12px;color:#2563eb;margin-left:6px}
    .btn-danger-light{background:#fee2e2;color:#991b1b}
    .btn-danger-light:hover{background:#fecaca}
    .table-like-input th,.table-like-input td{padding:10px;border-bottom:1px solid var(--gray-200)}
    .table-like-input input,.table-like-input select{width:100%}
    #toast{position:fixed;right:16px;bottom:16px;z-index:9999;display:none;background:#0ea5e9;color:#fff;padding:10px 14px;border-radius:10px;box-shadow:0 6px 24px rgba(0,0,0,.15)}
    .btn-sm{padding:6px 10px;font-size:13px}
    /* --- CODE XỬ LÝ CUỘN BẢNG --- */

/* Mặc định trên Desktop: Hiện đầy đủ, không cuộn, không viền */
.mobile-scroll-box {
    width: 100%;
    /* Không set max-height ở đây để desktop tự giãn ra */
}

/* Chỉ áp dụng trên Mobile (Màn hình nhỏ hơn 768px) */
@media (max-width: 768px) {
    .mobile-scroll-box {
        /* Lúc này mới ép chiều cao và tạo thanh cuộn */
        display: block;
        max-height: 250px;       /* Chỉ hiện tầm 3 dòng */
        overflow-y: auto;        /* Cuộn dọc */
        overflow-x: auto;        /* Cuộn ngang */
        border: 1px solid #ccc;  /* Viền khung */
        box-shadow: 0 2px 5px rgba(0,0,0,0.05);
    }

    /* Giữ tiêu đề dính chặt ở trên khi cuộn (Chỉ mobile) */
    .mobile-scroll-box thead th {
        position: sticky;
        top: 0;
        z-index: 5;
        background-color: #f8f9fa; /* Màu nền tiêu đề */
    }
    
    /* Ép bảng rộng ra để chữ không bị xuống dòng (Chỉ mobile) */
    .mobile-scroll-box table {
        min-width: 800px; 
    }
}
  </style>
</head>
<body>
  <nav class="navbar"><div class="nav-left"><div class="hamburger" onclick="toggleSidebar()"><span></span></div><div class="nav-brand"><div class="logo-small">PTIT</div><span>Quản trị viên</span></div></div></nav>

  <aside class="sidebar" id="sidebar">
    <div class="sidebar-header"><div class="logo-small">PTIT</div><strong id="roleLabel">Quản trị viên</strong></div>
    <nav class="sidebar-nav">
      <a href="#" class="active" data-target="dashboard" onclick="gotoTab(event)">Dashboard</a>
      <a href="#" data-target="users" onclick="gotoTab(event)">Người dùng &amp; Phân quyền</a>
      <a href="#" data-target="policy" onclick="gotoTab(event)">Cấu hình chính sách học phí</a>
      <a href="#" data-target="notifications" onclick="gotoTab(event)">Nhật ký hệ thống</a>
    </nav>
    <div class="sidebar-account">
      <div class="sidebar-user"><div class="avatar">🛡️</div><div class="meta"><div class="name" id="sidebarUser"><%= user.getUsername() %></div><div class="email" id="sidebarEmail"><%= (user.getEmail() != null) ? user.getEmail() : "admin@ptit.edu.vn" %></div></div></div>
      <div class="sidebar-actions"><a href="#" onclick="openChangePwdModal()">Thay đổi mật khẩu</a><a href="#" class="logout" onclick="logout()">Đăng xuất</a></div>
    </div>
  </aside>
  <div class="nav-overlay" id="navOverlay" onclick="closeSidebar()"></div>

  <div class="container">
    <section id="dashboard" class="page active">
      <div class="page-header"><h2>Dashboard quản trị</h2><p>Quản lý hệ thống, theo dõi các cập nhật quan trọng.</p></div>
      <div class="grid-3" style="display:grid;grid-template-columns:repeat(auto-fit,minmax(260px,1fr));gap:12px">
        <div class="card"><div class="card-header"><h3>Tổng số người dùng</h3></div><div class="card-body"><div style="font-size:28px;font-weight:700" id="totalUsers"><%= totalUsers %></div></div></div>
        <div class="card"><div class="card-header"><h3>Vai trò</h3></div><div class="card-body"><div>Admin: <b><%= numAdmin %></b></div><div>Tài vụ: <b><%= numStaff %></b></div><div>Sinh viên: <b><%= numStudent %></b></div></div></div>
        <div class="card"><div class="card-header"><h3>Dữ liệu hệ thống</h3></div><div class="card-body"><div>Trạng thái DB: <b style="color:green">Đã kết nối</b></div><div>Chính sách: <b><%= policyList.size() %></b></div><div>Logs mới: <b><%= logs.size() %></b></div><div class="inline-actions" style="margin-top:10px"><button class="btn btn-outline" onclick="gotoTabById('notifications')">Xem thông báo</button></div></div></div>
      </div>
    </section>

    <section id="users" class="page">
      <div class="page-header"><h2>Người dùng &amp; Phân quyền</h2></div>
      <div class="card"><div class="card-body">
          <div class="searchbar">
            <input id="userKw" placeholder="Tìm theo tên / mã / email">
            <select id="roleFilter"><option value="*">Tất cả vai trò</option><option value="QuanTriVien">Quản trị</option><option value="NhanVienTaiVu">Tài vụ</option><option value="SinhVien">Sinh viên</option></select>
            <button class="btn btn-danger" onclick="filterUsers()">Tìm</button>
            <div class="right inline-actions"><button class="btn btn-primary" onclick="openAddUser()">Thêm người dùng</button></div>
          </div>
          <div class="table-container mobile-scroll-box">
            <table class="data-table table-min" id="usersTable">
              <thead><tr><th style="width:140px">Tài khoản</th><th>Họ tên</th><th>Email</th><th style="width:110px">Vai trò</th><th style="width:120px">Trạng thái</th><th style="width:160px">Mật khẩu</th><th style="width:160px">Thao tác</th></tr></thead>
              <tbody id="usersBody">
                <% for(User u : userList) { %>
                <tr>
                    <td><b><%= u.getUsername().toUpperCase() %></b></td>
                    <td><%= u.getFullName() %></td>
                    <td><%= u.getEmail() %></td>
                    <td><% if("QuanTriVien".equals(u.getRole())) { %> <span class="pill" style="background:#dbeafe;color:#1e40af">Quản trị</span> 
                        <% } else if("NhanVienTaiVu".equals(u.getRole())) { %> <span class="pill" style="background:#fef3c7;color:#92400e">Tài vụ</span> 
                        <% } else { %> <span class="pill" style="background:#f3f4f6;color:#374151">Sinh viên</span> <% } %></td>
                    <td><span class="pill pill-ok">Hoạt động</span></td>
                    <td><span id="pw-<%= u.getUsername() %>" data-real="<%= u.getPassword() %>" data-mask="••••••">••••••</span><span class="reveal" onclick="toggleReveal(event,'pw-<%= u.getUsername() %>')">Hiện/Ẩn</span></td>
                    <td><div class="inline-actions"><button class="btn btn-outline btn-sm"
        onclick="openEditUser(
            '<%= u.getUsername() %>',
            '<%= u.getFullName() %>',
            '<%= u.getEmail() != null ? u.getEmail() : "" %>',
            '<%= u.getPhone() != null ? u.getPhone() : "" %>',
            '<%= u.getAddress() != null ? u.getAddress() : "" %>',
            '<%= u.getRole() %>'
        )">
    Sửa
</button>
<button class="btn btn-danger-light btn-sm" onclick="deleteUser('<%= u.getUsername() %>')">Xóa</button></div></td>
                </tr>
                <% } %>
              </tbody>
            </table>
          </div>
      </div></div>
    </section>

    <section id="policy" class="page">
      <div class="page-header"><h2>Danh mục chính sách học phí</h2></div>
      <div class="card">
        <div class="card-header"><h3>Chính sách học phí</h3><div class="inline-actions right"><button class="btn btn-primary" onclick="openAddPolicy()">Thêm chính sách</button></div></div>
        <div class="card-body">
          <div class="table-container mobile-scroll-box">
            <table class="data-table" id="policyTable">
              <thead><tr><th>Mã</th><th>Đơn giá (đ)</th><th>Khối ngành</th><th>Khóa học</th><th>Mô tả</th><th style="width:160px">Thao tác</th></tr></thead>
              <tbody id="policyBody">
                  <% for(Policy p : policyList) { %>
                  <tr>
                      <td>HP_<%= "Kinh tế".equals(p.block)?"KT":"CN" %>_<%= p.course %></td>
                      <td class="amount-cell" style="color:#b73438;font-weight:bold"><%= df.format(p.price) %> đ</td>
                      <td><%= p.block %></td><td><%= p.course %></td>
                      
                      <td><%= (p.desc != null && !p.desc.equals("null")) ? p.desc : "" %></td>
                      
                      <td>
                        <div class="inline-actions">
                            <button class="btn btn-outline btn-sm" onclick="openEditPolicy(<%= p.id %>, '<%= p.course %>', '<%= p.block %>', <%= (long)p.price %>)">Sửa</button>
                            <button class="btn btn-danger-light btn-sm" onclick="deletePolicy(<%= p.id %>)">Xóa</button>
                        </div>
                      </td>
                  </tr>
                  <% } %>
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </section>

    <section id="notifications" class="page">
      <div class="card">
        <div class="card-header"><h3>Nhật ký hệ thống</h3><div class="inline-actions"><button class="btn btn-outline" onclick="location.reload()">Làm mới</button></div></div>
        <div class="card-body">
          <div id="notifList">
              <% if (logs.isEmpty()) { %> <div id="notifEmpty" class="muted">Chưa có nhật ký nào.</div> <% } else {
                   for (LogDAO.SystemLog log : logs) { %>
                <div class="notif-item"><div><b><%= log.content %></b></div><div class="notif-time">#LOG<%= log.id %> • <%= sdf.format(log.time) %> • bởi <u><%= log.actor %></u></div></div>
              <% } } %>
          </div>
        </div>
      </div>
    </section>
  </div>

  <div id="policyModal" class="modal" data-mode="add">
    <div class="modal-content" style="max-width:640px">
      <div class="modal-header"><h3 id="policyModalTitle">Thêm chính sách</h3><button class="modal-close" onclick="closePolicyModal()">&times;</button></div>
      <div class="modal-body">
        <input type="hidden" id="p-id"> 
        <table class="table-like-input" style="width:100%">
          <thead><tr><th>Khóa học</th><th>Khối ngành</th><th>Đơn giá (đ)</th><th>Thao tác</th></tr></thead>
          <tbody>
            <tr>
              <td><input id="p-course" placeholder="VD: D24..." oninput="autoFormatCoursePolicy(this)" maxlength="6"></td>
              <td><select id="p-block"><option value="Kinh tế">Kinh tế</option><option value="Kĩ thuật">Kĩ thuật</option></select></td>
              <td><input id="p-price" inputmode="numeric" placeholder="VD: 500000"></td>
              <td style="vertical-align: middle; min-width: 150px;">
                <div style="display: flex; gap: 8px; align-items: center;">
                    <button class="btn btn-success" onclick="savePolicy()" style="flex: 1; justify-content: center; padding: 8px 0;">Lưu</button>
                    <button class="btn btn-outline" onclick="closePolicyModal()" style="flex: 1; justify-content: center; padding: 8px 0;">Hủy</button>
                </div>
              </td>
            </tr>
          </tbody>
        </table>
        <div class="muted" style="margin-top:8px">* Dữ liệu sẽ được lưu trực tiếp vào Database.</div>
      </div>
    </div>
  </div>

  <div id="changePwdModal" class="modal"><div class="modal-content" style="max-width:480px"><div class="modal-header"><h3>Đổi mật khẩu</h3><button class="modal-close" onclick="closeChangePwdModal()">&times;</button></div><div class="modal-body"><div class="form-group"><label>Tài khoản</label><input id="cp-username" disabled value="<%= user.getUsername() %>"></div><div class="form-group"><label>Mật khẩu hiện tại</label><input id="cp-old" type="password"></div><div class="form-group"><label>Mật khẩu mới</label><input id="cp-new" type="password"></div><div class="form-group"><label>Nhập lại mật khẩu</label><input id="cp-re" type="password"></div><button class="btn btn-success" onclick="submitChangePwd()">Cập nhật</button></div></div></div>
  
  <div id="addUserModal" class="modal">
    <div class="modal-content" style="max-width:700px">
      <div class="modal-header"><h3>Thêm người dùng mới</h3><button class="modal-close" onclick="closeAddUser()">&times;</button></div>
      <div class="modal-body">
        <div class="form-group"><label>Tên đăng nhập <span style="color:red">*</span></label><input id="add-username" placeholder="VD: B21DCCN004..." oninput="autoFillCourse()"></div>
        <div style="display:grid; grid-template-columns: 1fr 1fr; gap:12px">
          <div class="form-group"><label>Mật khẩu mặc định <span style="color:red">*</span></label><input id="add-password" type="text" value="123456" disabled style="background:#e5e7eb;color:#6b7280;font-weight:bold;"></div>
          <div class="form-group"><label>Họ và tên <span style="color:red">*</span></label><input id="add-fullname" placeholder="VD: Nguyễn Văn D"></div>
        </div>
        <div class="form-group"><label>Vai trò <span style="color:red">*</span></label><select id="add-role" onchange="toggleRoleFields()"><option value="">-- Chọn vai trò --</option><option value="SinhVien">Sinh viên</option><option value="NhanVienTaiVu">Cán bộ Tài vụ</option><option value="QuanTriVien">Quản trị viên</option></select></div>
        <div style="display:grid; grid-template-columns: 1fr 1fr; gap:12px">
          <div class="form-group"><label>Email</label><input id="add-email" type="email"></div>
          <div class="form-group"><label>Số điện thoại</label><input id="add-phone"></div>
        </div>
        <div class="form-group"><label>Địa chỉ</label><textarea id="add-address" rows="2"></textarea></div>
        <div id="student-fields" style="display:none">
          <hr style="margin:20px 0;border-top:2px solid #e5e7eb"><h4 style="color:#4b5563;margin-bottom:12px">📚 Thông tin sinh viên</h4>
          <div style="display:grid; grid-template-columns: 1fr 1fr; gap:12px">
            <div class="form-group"><label>Lớp</label><input id="add-class"></div>
            <div class="form-group"><label>Ngành học</label><input id="add-major" oninput="autoDetectBlock()"></div>
          </div>
          <div class="form-group"><label>Khối ngành (Tự động gợi ý)</label><select id="add-block"><option value="Kinh tế">Kinh tế</option><option value="Kĩ thuật">Kĩ thuật</option></select></div>
          <div style="display:grid; grid-template-columns: 1fr 1fr; gap:12px">
            <div class="form-group"><label>Khóa học</label><input id="add-course"></div>
            <div class="form-group"><label>Hệ đào tạo</label><select id="add-edu-type"><option value="ChinhQuy">Chính quy</option><option value="LienThong">Liên thông</option><option value="VanBang2">Văn bằng 2</option></select></div>
          </div>
        </div>
        <div id="staff-fields" style="display:none">
          <hr style="margin:20px 0;border-top:2px solid #e5e7eb"><h4 style="color:#4b5563;margin-bottom:12px">💼 Thông tin nhân viên</h4>
          <div style="display:grid; grid-template-columns: 1fr 1fr; gap:12px"><div class="form-group"><label>Chức vụ</label><input id="add-position"></div><div class="form-group"><label>Phòng ban</label><input id="add-department"></div></div>
        </div>
        <div style="margin-top:20px;display:flex;gap:10px;justify-content:flex-end"><button class="btn btn-outline" onclick="closeAddUser()">Hủy</button><button class="btn btn-success" onclick="submitAddUser()">✓ Tạo tài khoản</button></div>
      </div>
    </div>
  </div>

  <div id="editUserModal" class="modal">
    <div class="modal-content" style="max-width:700px">
      <div class="modal-header"><h3>Sửa thông tin người dùng</h3><button class="modal-close" onclick="closeEditUser()">&times;</button></div>
      <div class="modal-body">
        <input type="hidden" id="edit-username"><input type="hidden" id="edit-role-hidden">
        <div class="form-group"><label>Tên đăng nhập</label><input id="edit-username-display" disabled></div>
        <div class="form-group"><label>Họ tên</label><input id="edit-fullname"></div>
        <div class="form-group"><label>Email</label><input id="edit-email" type="email"></div>
        <div class="form-group"><label>Số điện thoại</label><input id="edit-phone"></div>
        <div class="form-group"><label>Địa chỉ</label><textarea id="edit-address" rows="2"></textarea></div>
        <div id="edit-student-fields" style="display:none;margin-top:16px"><hr style="margin:16px 0;border-top:2px solid #e5e7eb"><h4 style="color:#4b5563;margin-bottom:12px;">📚 Thông tin sinh viên</h4>
          <div style="display:grid; grid-template-columns: 1fr 1fr; gap:12px"><div class="form-group"><label>Lớp</label><input id="edit-class"></div><div class="form-group"><label>Ngành học</label><input id="edit-major"></div></div>
          <div style="display:grid; grid-template-columns: 1fr 1fr; gap:12px; margin-top:8px"><div class="form-group"><label>Khối ngành</label><select id="edit-block"><option value="Kinh tế">Kinh tế</option><option value="Kĩ thuật">Kĩ thuật</option></select></div><div class="form-group"><label>Khóa học</label><input id="edit-course"></div></div>
          <div class="form-group" style="margin-top:8px"><label>Hệ đào tạo</label><select id="edit-edu-type"><option value="ChinhQuy">Chính quy</option><option value="LienThong">Liên thông</option><option value="VanBang2">Văn bằng 2</option></select></div>
        </div>
        <div class="form-group" style="margin-top:16px"><label>Mật khẩu mới (để trống nếu không đổi)</label><input id="edit-password" type="password" placeholder="Tối thiểu 6 ký tự"></div>
        <div style="display:flex;gap:10px;justify-content:flex-end;margin-top:15px"><button class="btn btn-outline" onclick="closeEditUser()">Hủy</button><button class="btn btn-success" onclick="submitEditUser()">✓ Lưu thay đổi</button></div>
      </div>
    </div>
  </div>

  <div id="restoreModal" class="modal"><div class="modal-content" style="max-width:620px"><div class="modal-header"><h3>Khôi phục</h3><button class="modal-close" onclick="closeRestoreModal()">&times;</button></div><div class="modal-body"><p>Chức năng đang phát triển.</p></div></div></div>
  <div id="toast"></div>

  <script>
    const $ = (id)=>document.getElementById(id);
    function toggleSidebar(){const s=$('sidebar');const o=$('navOverlay');s.classList.toggle('open');o.classList.toggle('show');}
    function closeSidebar(){ $('sidebar').classList.remove('open'); $('navOverlay').classList.remove('show'); }
    function gotoTab(e){e.preventDefault(); gotoTabById(e.currentTarget.dataset.target);}
    function gotoTabById(id){
      document.querySelectorAll('.page').forEach(p=>p.classList.remove('active'));
      $(id).classList.add('active');
      document.querySelectorAll('.sidebar-nav a').forEach(a=>a.classList.remove('active'));
      document.querySelector(`.sidebar-nav a[data-target="${id}"]`)?.classList.add('active');
      closeSidebar();
    }
    function logout(){ if(confirm('Đăng xuất khỏi tài khoản?')){ window.location.href='index.jsp?action=logout'; } }
    function toggleReveal(ev,id){ ev.stopPropagation(); const el=$(id); const m=el.textContent===el.dataset.mask; el.textContent=m?el.dataset.real:el.dataset.mask; }
    
    function filterUsers() {
        const kw = $('userKw').value.toLowerCase();
        const role = $('roleFilter').value;
        const rows = document.querySelectorAll('#usersBody tr');
        rows.forEach(row => {
            const text = row.innerText.toLowerCase();
            const rowRole = row.querySelector('td:nth-child(4)').innerText.trim(); 
            let roleMatch = true;
            if (role === 'QuanTriVien' && !rowRole.includes('Quản trị')) roleMatch = false;
            if (role === 'NhanVienTaiVu' && !rowRole.includes('Tài vụ')) roleMatch = false;
            if (role === 'SinhVien' && !rowRole.includes('Sinh viên')) roleMatch = false;
            if (text.includes(kw) && (role === '*' || roleMatch)) row.style.display = ''; else row.style.display = 'none';
        });
    }

    // --- POLICY FUNCTIONS ---
    
    // Hàm tự động định dạng khóa học: D + Số
    function autoFormatCoursePolicy(input) {
        let val = input.value.toUpperCase();
        if (/^\d/.test(val)) val = 'D' + val; 
        if (val.length > 0) {
            if (val.charAt(0) !== 'D') val = 'D'; 
            let suffix = val.slice(1).replace(/[^0-9]/g, ''); 
            val = 'D' + suffix;
        }
        input.value = val;
    }

    function openAddPolicy(){ 
        $('policyModal').dataset.mode = 'add';
        $('policyModalTitle').textContent = 'Thêm chính sách học phí';
        $('p-id').value = ''; 
        $('p-course').value = ''; 
        $('p-block').value = 'Kinh tế'; 
        $('p-price').value = '';
        $('policyModal').classList.add('active'); 
    }
    
    function openEditPolicy(id, course, block, price){ 
        $('policyModal').dataset.mode = 'edit';
        $('policyModalTitle').textContent = 'Sửa chính sách';
        $('p-id').value = id; 
        $('p-course').value = course; 
        $('p-block').value = block; 
        $('p-price').value = price;
        $('policyModal').classList.add('active'); 
    }
    
    function closePolicyModal(){ $('policyModal').classList.remove('active'); }
    
    function savePolicy(){
        const mode = $('policyModal').dataset.mode;
        const id = $('p-id').value;
        const course = $('p-course').value.trim();
        const block = $('p-block').value;
        const priceInput = $('p-price').value.trim(); 
        
        if (!course) { alert('Vui lòng nhập Khóa học!'); return; }
        if (!/^D\d+$/.test(course)) { 
            alert('⚠️ Khóa học không hợp lệ!\nPhải có dạng: Chữ D in hoa + Số.\nVí dụ: D21, D22, D23...'); 
            return; 
        }

        if (!priceInput) { alert('Vui lòng nhập Đơn giá!'); return; }
        if (!/^\d+$/.test(priceInput)) { alert('Đơn giá phải là số!'); return; }
        
        const price = parseFloat(priceInput); 
        if (price < 100000) { alert('⚠️ Đơn giá quá thấp! Tối thiểu 100.000đ'); return; }
        if (price > 5000000) { if(!confirm('⚠️ CẢNH BÁO: Đơn giá ' + price.toLocaleString() + 'đ. Chắc chắn không?')) return; }

        // SỬA LỖI 2: TỰ ĐỘNG TẠO MÔ TẢ ĐỂ KHÔNG BỊ NULL
        const autoDesc = "Học phí " + course + " - Khối " + block;

        fetch('api/policy', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            // Gửi kèm 'desc' tự động sinh
            body: JSON.stringify({ action: mode, id: id ? parseInt(id) : 0, course: course, block: block, price: price, desc: autoDesc })
        })
        .then(res => res.json())
        .then(data => {
            if(data.status === 'success'){
                alert('✅ ' + data.message);
                closePolicyModal(); 
                window.location.hash = 'policy'; 
                window.location.reload(); 
            } else {
                alert('❌ ' + data.message);
            }
        });
    }

    function deletePolicy(id){ 
        if(confirm("CẢNH BÁO: Bạn có chắc chắn muốn XÓA VĨNH VIỄN chính sách này?")){
            fetch('api/policy', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ action: 'delete', id: id })
            })
            .then(res => res.json())
            .then(data => {
                if(data.status === 'success'){
                    alert('✅ ' + data.message);
                    window.location.hash = 'policy';
                    window.location.reload();
                } else {
                    alert('❌ ' + data.message);
                }
            });
        }
    }

    function toggleRoleFields() {
        const role = document.getElementById('add-role').value;
        const studentFields = document.getElementById('student-fields');
        const staffFields = document.getElementById('staff-fields');
        studentFields.style.display = 'none';
        staffFields.style.display = 'none';
        if (role === 'SinhVien') studentFields.style.display = 'block';
        else if (role === 'NhanVienTaiVu') staffFields.style.display = 'block';
    }

    function openAddUser() {
        $('add-username').value = ''; $('add-password').value = '123456'; $('add-fullname').value = '';
        $('add-role').value = ''; $('add-email').value = ''; $('add-phone').value = ''; $('add-address').value = '';
        $('add-class').value = ''; $('add-major').value = ''; $('add-course').value = ''; $('add-edu-type').value = 'ChinhQuy';
        $('add-position').value = ''; $('add-department').value = '';
        toggleRoleFields();
        $('addUserModal').classList.add('active');
    }

    function closeAddUser() { $('addUserModal').classList.remove('active'); }

    function submitAddUser() {
        const username = $('add-username').value.trim();
        const fullName = $('add-fullname').value.trim();
        const role = $('add-role').value;
        const email = $('add-email').value.trim();
        const phone = $('add-phone').value.trim();
        const address = $('add-address').value.trim();
        
        if (!username || !fullName || !role) { alert('⚠️ Vui lòng điền đủ trường bắt buộc!'); return; }
        if (!/^[a-zA-Z0-9]+$/.test(username)) { alert('⚠️ Tên đăng nhập không dấu, không khoảng trắng!'); return; }

        const data = { username: username, password: "123456", fullName: fullName, role: role, email: email, phone: phone, address: address };
        
        if (role === 'SinhVien') {
            const course = $('add-course').value.trim();
            if (course && !/^D\d{2}$/.test(course)) { alert('⚠️ Khóa học định dạng Dxx (VD: D21)'); return; }
            
            data.studentClass = $('add-class').value.trim();
            data.major = $('add-major').value.trim();
            data.course = course;
            data.educationType = $('add-edu-type').value;
            data.block = $('add-block').value; 
        } else if (role === 'NhanVienTaiVu') {
            data.position = $('add-position').value.trim();
            data.department = $('add-department').value.trim();
        }
        
        fetch('api/add-user', {
            method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data)
        })
        .then(res => res.json())
        .then(result => {
            if (result.status === 'success') {
                alert('✅ ' + result.message); closeAddUser(); window.location.hash = 'users'; window.location.reload();
            } else { alert('❌ ' + result.message); }
        });
    }

    function openEditUser(username, fullName, email, phone, address, role) {
        $('edit-username').value = username;
        $('edit-username-display').value = username;
        $('edit-fullname').value = fullName || '';
        $('edit-email').value = email || '';
        $('edit-phone').value = phone || '';
        $('edit-address').value = address || '';
        $('edit-password').value = '';
        $('edit-role-hidden').value = role || '';

        const svBlock = $('edit-student-fields');
        svBlock.style.display = 'none';

        if (role === 'SinhVien') {
            svBlock.style.display = 'block';
            fetch('api/get-student-info?mssv=' + encodeURIComponent(username))
              .then(res => res.json())
              .then(data => {
                if (data.status === 'success') {
                    if (data.class)  $('edit-class').value  = data.class;
                    if (data.major)  $('edit-major').value  = data.major;
                    if (data.course) $('edit-course').value = data.course;
                    if (data.block)  $('edit-block').value = data.block.trim();
                    if (data.educationType) $('edit-edu-type').value = data.educationType;
                }
              });
        }
        $('editUserModal').classList.add('active');
    }

    function closeEditUser() { $('editUserModal').classList.remove('active'); }

    function submitEditUser() {
        const username = $('edit-username').value;
        const fullName = $('edit-fullname').value.trim();
        const role = $('edit-role-hidden').value;
        const password = $('edit-password').value;
        
        const data = { username: username, fullName: fullName, email: $('edit-email').value, phone: $('edit-phone').value, address: $('edit-address').value, role: role };
        if (password) data.password = password;

        if (role === 'SinhVien') {
            data.studentClass = $('edit-class').value;
            data.major = $('edit-major').value;
            data.course = $('edit-course').value;
            data.block = $('edit-block').value;
            data.educationType = $('edit-edu-type').value;
        }

        fetch('api/edit-user', {
            method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data)
        })
        .then(res => res.json())
        .then(result => {
            if (result.status === 'success') {
                alert('✅ ' + result.message); closeEditUser(); window.location.hash = 'users'; window.location.reload();
            } else { alert('❌ ' + result.message); }
        });
    }

    function deleteUser(username) {
        if (!confirm('⚠️ Xóa người dùng ' + username + '?\nKHÔNG THỂ HOÀN TÁC!')) return;
        fetch('api/delete-user', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ username: username }) })
        .then(res => res.json())
        .then(result => {
            if (result.status === 'success') {
                alert('✅ ' + result.message); window.location.hash = 'users'; window.location.reload();
            } else { alert('❌ ' + result.message); }
        });
    }

    function openRestoreModal(){ alert("Chức năng đang phát triển."); }
    function closeRestoreModal(){ $('restoreModal').classList.remove('active'); }
    function openChangePwdModal(){ $('changePwdModal').classList.add('active'); }
    function closeChangePwdModal(){ $('changePwdModal').classList.remove('active'); }

    function submitChangePwd(){
        const username = $('cp-username').value;
        const oldPwd = $('cp-old').value;
        const newPwd = $('cp-new').value;
        const rePwd  = $('cp-re').value;
        if(!oldPwd || !newPwd || !rePwd){ alert('Nhập đủ thông tin!'); return; }
        if(newPwd !== rePwd){ alert('Mật khẩu không khớp!'); return; }

        fetch('api/change-password', {
            method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ username: username, oldPassword: oldPwd, newPassword: newPwd })
        })
        .then(res => res.json())
        .then(data => {
            if (data.status === 'success') { alert("✅ Đổi mật khẩu thành công. Đăng nhập lại."); window.location.href = 'index.jsp?action=logout'; }
            else { alert("❌ " + data.message); }
        });
    }
    
    document.addEventListener('DOMContentLoaded', () => {
        const hash = window.location.hash.substring(1);
        if (hash && $(hash)) gotoTabById(hash);
    });

    function autoFillCourse() {
        const username = $('add-username').value.trim().toUpperCase();
        if (/^B\d{2}/.test(username)) {
            $('add-course').value = "D" + username.substring(1, 3);
        }
    }

    function autoDetectBlock() {
        const majorName = $('add-major').value.toLowerCase().trim();
        const blockSelect = $('add-block');
        if (!majorName) return;

        const economicExceptions = ['tài chính', 'marketing', 'thương mại', 'kế toán', 'quản trị'];
        if (economicExceptions.some(key => majorName.includes(key))) {
            blockSelect.value = "Kinh tế";
            return;
        }
        
        const techKeywords = ['công nghệ', 'kỹ thuật', 'kĩ thuật', 'điện', 'viễn thông', 'cơ khí', 'xây dựng', 'cntt', 'it', 'iot', 'dữ liệu', 'phần mềm', 'mạng', 'an toàn', 'đa phương tiện'];
        if (techKeywords.some(key => majorName.includes(key))) {
            blockSelect.value = "Kĩ thuật";
        } else {
            blockSelect.value = "Kinh tế";
        }
    }
  </script>
</body>
</html>