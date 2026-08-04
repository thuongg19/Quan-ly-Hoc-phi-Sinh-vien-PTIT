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
        // Lấy tất cả, không lọc TrangThai vì ta dùng DELETE cứng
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
          <div class="table-container">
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
          <div class="table-container">
            <table class="data-table" id="policyTable">
              <thead><tr><th>Mã</th><th>Đơn giá (đ)</th><th>Khối ngành</th><th>Khóa học</th><th>Mô tả</th><th style="width:160px">Thao tác</th></tr></thead>
              <tbody id="policyBody">
                  <% for(Policy p : policyList) { %>
                  <tr>
                      <td>HP_<%= "Kinh tế".equals(p.block)?"KT":"CN" %>_<%= p.course %></td>
                      <td class="amount-cell" style="color:#b73438;font-weight:bold"><%= df.format(p.price) %> đ</td>
                      <td><%= p.block %></td><td><%= p.course %></td><td><%= p.desc %></td>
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
              <td><input id="p-course" placeholder="Nhập khóa (VD: D26)"></td>
              <td><select id="p-block"><option>Kinh tế</option><option>Kĩ thuật</option></select></td>
              <td><input id="p-price" inputmode="numeric" placeholder="VD: 500000"></td>
              <td><button class="btn btn-success" onclick="savePolicy()">Lưu</button><button class="btn btn-outline" onclick="closePolicyModal()">Hủy</button></td>
            </tr>
          </tbody>
        </table>
        <div class="muted" style="margin-top:8px">* Dữ liệu sẽ được lưu trực tiếp vào Database.</div>
      </div>
    </div>
  </div>

  <div id="changePwdModal" class="modal"><div class="modal-content" style="max-width:480px"><div class="modal-header"><h3>Đổi mật khẩu</h3><button class="modal-close" onclick="closeChangePwdModal()">&times;</button></div><div class="modal-body"><div class="form-group"><label>Tài khoản</label><input id="cp-username" disabled value="<%= user.getUsername() %>"></div><div class="form-group"><label>Mật khẩu hiện tại</label><input id="cp-old" type="password"></div><div class="form-group"><label>Mật khẩu mới</label><input id="cp-new" type="password"></div><div class="form-group"><label>Nhập lại mật khẩu</label><input id="cp-re" type="password"></div><button class="btn btn-success" onclick="submitChangePwd()">Cập nhật</button></div></div></div>
  <!-- ============================================ -->
<!-- MODAL THÊM NGƯỜI DÙNG MỚI - BẮT ĐẦU -->
<!-- ============================================ -->
<div id="addUserModal" class="modal">
  <div class="modal-content" style="max-width:700px">
    <div class="modal-header">
      <h3>Thêm người dùng mới</h3>
      <button class="modal-close" onclick="closeAddUser()">&times;</button>
    </div>
    <div class="modal-body">
      
      <!-- Thông tin cơ bản -->
      <div class="form-group">
        <label>Tên đăng nhập <span style="color:red">*</span></label>
        <input id="add-username" placeholder="VD: B21DCCN004, admin2, taivu2..." oninput="autoFillCourse()">
      </div>
      
      <div style="display:grid; grid-template-columns: 1fr 1fr; gap:12px">
        <div class="form-group">
  <label>Mật khẩu mặc định <span style="color:red">*</span></label>
  <input id="add-password" type="text" value="123456" disabled 
         style="background-color: #e5e7eb; color: #6b7280; cursor: not-allowed; font-weight: bold;">
</div>
        <div class="form-group">
          <label>Họ và tên <span style="color:red">*</span></label>
          <input id="add-fullname" placeholder="VD: Nguyễn Văn D">
        </div>
      </div>
      
      <!-- Vai trò -->
      <div class="form-group">
        <label>Vai trò <span style="color:red">*</span></label>
        <select id="add-role" onchange="toggleRoleFields()">
          <option value="">-- Chọn vai trò --</option>
          <option value="SinhVien">Sinh viên</option>
          <option value="NhanVienTaiVu">Cán bộ Tài vụ</option>
          <option value="QuanTriVien">Quản trị viên</option>
        </select>
      </div>
      
      <!-- Thông tin liên hệ -->
      <div style="display:grid; grid-template-columns: 1fr 1fr; gap:12px">
        <div class="form-group">
          <label>Email</label>
          <input id="add-email" type="email" placeholder="email@ptit.edu.vn">
        </div>
        <div class="form-group">
          <label>Số điện thoại</label>
          <input id="add-phone" placeholder="0987654321">
        </div>
      </div>
      
      <div class="form-group">
        <label>Địa chỉ</label>
        <textarea id="add-address" rows="2" placeholder="Địa chỉ liên hệ"></textarea>
      </div>
      
      <!-- Thông tin bổ sung cho SINH VIÊN -->
      <div id="student-fields" style="display:none">
        <hr style="margin: 20px 0; border: none; border-top: 2px solid #e5e7eb">
        <h4 style="color: #4b5563; margin-bottom: 12px">📚 Thông tin sinh viên</h4>
        
        <div style="display:grid; grid-template-columns: 1fr 1fr; gap:12px">
          <div class="form-group">
            <label>Lớp</label>
            <input id="add-class" placeholder="VD: D21CQCN01-B">
          </div>
          <div class="form-group">
            <label>Ngành học</label>
            <input id="add-major" placeholder="VD: CNTT, Kinh tế" oninput="autoDetectBlock()">
          </div>
        </div>
        <div class="form-group">
    <label>Khối ngành (Tự động gợi ý)</label>
    <select id="add-block">
        <option value="Kinh tế">Kinh tế</option>
        <option value="Kĩ thuật">Kĩ thuật</option>
    </select>
</div>
        
        <div style="display:grid; grid-template-columns: 1fr 1fr; gap:12px">
          <div class="form-group">
            <label>Khóa học</label>
            <input id="add-course" placeholder="VD: D21, D22">
          </div>
          <div class="form-group">
            <label>Hệ đào tạo</label>
            <select id="add-edu-type">
              <option value="ChinhQuy">Chính quy</option>
              <option value="LienThong">Liên thông</option>
              <option value="VanBang2">Văn bằng 2</option>
            </select>
          </div>
        </div>
      </div>
      
      <!-- Thông tin bổ sung cho NHÂN VIÊN -->
      <div id="staff-fields" style="display:none">
        <hr style="margin: 20px 0; border: none; border-top: 2px solid #e5e7eb">
        <h4 style="color: #4b5563; margin-bottom: 12px">💼 Thông tin nhân viên</h4>
        
        <div style="display:grid; grid-template-columns: 1fr 1fr; gap:12px">
          <div class="form-group">
            <label>Chức vụ</label>
            <input id="add-position" placeholder="VD: Nhân viên, Trưởng phòng">
          </div>
          <div class="form-group">
            <label>Phòng ban</label>
            <input id="add-department" placeholder="VD: Phòng Tài vụ">
          </div>
        </div>
      </div>
      
      <!-- Nút hành động -->
      <div style="margin-top: 20px; display:flex; gap:10px; justify-content: flex-end">
        <button class="btn btn-outline" onclick="closeAddUser()">Hủy</button>
        <button class="btn btn-success" onclick="submitAddUser()">✓ Tạo tài khoản</button>
      </div>
      
    </div>
  </div>
  </div>
  <div id="editUserModal" class="modal">
  <div class="modal-content" style="max-width:700px">
    <div class="modal-header">
      <h3>Sửa thông tin người dùng</h3>
      <button class="modal-close" onclick="closeEditUser()">&times;</button>
    </div>
    <div class="modal-body">
      <input type="hidden" id="edit-username">
      <!-- Ẩn vai trò để JS biết đây có phải Sinh viên không -->
      <input type="hidden" id="edit-role-hidden">

      <div class="form-group">
        <label>Tên đăng nhập</label>
        <input id="edit-username-display" disabled>
      </div>
      
      <div class="form-group">
        <label>Họ tên</label>
        <input id="edit-fullname">
      </div>
      
      <div class="form-group">
        <label>Email</label>
        <input id="edit-email" type="email">
      </div>
      
      <div class="form-group">
        <label>Số điện thoại</label>
        <input id="edit-phone">
      </div>
      
      <div class="form-group">
        <label>Địa chỉ</label>
        <textarea id="edit-address" rows="2"></textarea>
      </div>

      <!-- 🔥 PHẦN THÔNG TIN SINH VIÊN – chỉ hiện nếu là Sinh viên -->
      <div id="edit-student-fields" style="display:none; margin-top:16px;">
        <hr style="margin: 16px 0; border: none; border-top: 2px solid #e5e7eb">
        <h4 style="color:#4b5563; margin-bottom: 12px;">📚 Thông tin sinh viên</h4>
        
        <div style="display:grid; grid-template-columns: 1fr 1fr; gap:12px">
          <div class="form-group">
            <label>Lớp</label>
            <input id="edit-class" placeholder="VD: D21CQCN01-B">
          </div>
          <div class="form-group">
            <label>Ngành học</label>
            <input id="edit-major" placeholder="VD: CNTT, Kinh tế">
          </div>
        </div>

        <div style="display:grid; grid-template-columns: 1fr 1fr; gap:12px; margin-top:8px">
          <div class="form-group">
            <label>Khối ngành</label>
            <select id="edit-block">
              <option value="Kinh tế">Kinh tế</option>
              <option value="Kĩ thuật">Kĩ thuật</option>
            </select>
          </div>
          <div class="form-group">
            <label>Khóa học</label>
            <input id="edit-course" placeholder="VD: D21, D22">
          </div>
        </div>

        <div class="form-group" style="margin-top:8px">
          <label>Hệ đào tạo</label>
          <select id="edit-edu-type">
            <option value="ChinhQuy">Chính quy</option>
            <option value="LienThong">Liên thông</option>
            <option value="VanBang2">Văn bằng 2</option>
          </select>
        </div>
      </div>
      <!-- hết phần sinh viên -->

      <div class="form-group" style="margin-top:16px">
        <label>Mật khẩu mới (để trống nếu không đổi)</label>
        <input id="edit-password" type="password" placeholder="Tối thiểu 6 ký tự">
      </div>
      
      <div style="display:flex; gap:10px; justify-content:flex-end; margin-top:15px">
        <button class="btn btn-outline" onclick="closeEditUser()">Hủy</button>
        <button class="btn btn-success" onclick="submitEditUser()">✓ Lưu thay đổi</button>
      </div>
    </div>
  </div>
</div>
  <div id="restoreModal" class="modal"><div class="modal-content" style="max-width:620px"><div class="modal-header"><h3>Khôi phục</h3><button class="modal-close" onclick="closeRestoreModal()">&times;</button></div><div class="modal-body"><p>Cần API Backend.</p></div></div></div>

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

    // POLICY FUNCTIONS
    function openAddPolicy(){ 
        $('policyModal').dataset.mode = 'add';
        $('policyModalTitle').textContent = 'Thêm chính sách học phí';
        $('p-id').value = ''; 
        $('p-course').value = ''; // Reset ô nhập khóa
        $('p-block').value = 'Kinh tế'; $('p-price').value = '';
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
    
    // ... (từ dòng ~399)

    // Thay thế hàm savePolicy() hiện tại
// Thay thế hàm savePolicy() hiện tại (khoảng dòng 400)
// Thay thế hàm savePolicy() hiện tại (khoảng dòng 400)
function savePolicy(){
    const mode = $('policyModal').dataset.mode;
    const id = $('p-id').value;
    const course = $('p-course').value.trim();
    const block = $('p-block').value;
    const priceInput = $('p-price').value.trim(); 
    
    // --- 1. KIỂM TRA RÀNG BUỘC (VALIDATION) ---
    
    // Kiểm tra Khóa học
    if (!course) { 
        alert('Vui lòng nhập đủ thông tin!'); 
        return; 
    }
    if (!/^[a-zA-Z0-9]+$/.test(course)) {
        alert('Vui lòng nhập thông tin hợp lệ!');
        return;
    }

    // Kiểm tra Đơn giá
    if (!priceInput) { 
        alert('Vui lòng nhập đủ thông tin!'); 
        return; 
    }
    
    if (!/^\d+$/.test(priceInput)) {
        alert('Vui lòng nhập thông tin hợp lệ!');
        return;
    }
    
    const price = parseFloat(priceInput); 
    // 1. Kiểm tra phải là số
    if (isNaN(price)) {
        alert('Vui lòng nhập giá tiền là số!');
        return;
    }
    
    // 2. Kiểm tra giá trị tối thiểu (Ví dụ: 100.000đ)
    if (price < 100000) {
        // Cho phép nhập > 100k. Nếu nhập 1đ sẽ báo lỗi ngay.
        alert('⚠️ Đơn giá tín chỉ quá thấp! Vui lòng nhập tối thiểu 100.000đ'); 
        return;
    }
    
    // 3. (Tuỳ chọn) Kiểm tra giá trị tối đa (Ví dụ: 5.000.000đ để tránh nhập nhầm thêm số 0)
    if (price > 5000000) {
        if(!confirm('⚠️ CẢNH BÁO: Đơn giá lên tới ' + price.toLocaleString('vi-VN') + 'đ.\nBạn có chắc chắn con số này đúng không?')){
            return;
        }
    }

    // --- 2. GỌI API ---
    fetch('api/policy', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                action: mode, // 'add' hoặc 'edit'
                id: id ? parseInt(id) : 0,
                course: course,
                block: block,
                price: price
            })
        })
        .then(res => res.json())
        .then(data => {
            if(data.status === 'success'){
                alert('✅ ' + data.message);
                
                closePolicyModal(); 
                
                // --- ĐOẠN FIX QUAN TRỌNG ---
                // 1. Gán hash để khi load lại trang nó tự nhảy vào tab Policy
                window.location.hash = 'policy'; 
                // 2. Bắt buộc tải lại trang để code Java cập nhật dữ liệu mới từ Database
                window.location.reload(); 
            } else {
                alert('❌ ' + data.message);
            }
        })
        .catch(err => {
            console.error(err);
            alert('❌ Có lỗi xảy ra khi kết nối server.');
        });
    }

    // Thay thế hàm deletePolicy(id) hiện tại
function deletePolicy(id){ 
    if(confirm("CẢNH BÁO: Bạn có chắc chắn muốn XÓA VĨNH VIỄN chính sách này khỏi Database?")){
        fetch('api/policy', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ action: 'delete', id: id })
        })
        // ... đoạn fetch ở trên giữ nguyên ...
        .then(res => res.json())
        .then(data => {
            if(data.status === 'success'){
                alert('✅ ' + data.message);
                
                // SỬA LỖI: Reload trang để cập nhật bảng danh sách ngay lập tức
                window.location.hash = 'policy';
                window.location.reload();
            } else {
                alert('❌ ' + data.message);
            }
        });
    }
}

    // OTHER MODALS
    // ========================================
// HÀM XỬ LÝ MODAL THÊM NGƯỜI DÙNG
// ========================================

// Hàm toggle hiển thị fields theo vai trò
function toggleRoleFields() {
  const role = document.getElementById('add-role').value;
  const studentFields = document.getElementById('student-fields');
  const staffFields = document.getElementById('staff-fields');
  
  // Ẩn tất cả
  studentFields.style.display = 'none';
  staffFields.style.display = 'none';
  
  // Hiện theo vai trò
  if (role === 'SinhVien') {
    studentFields.style.display = 'block';
  } else if (role === 'NhanVienTaiVu') {
    staffFields.style.display = 'block';
  }
  // QuanTriVien không cần thông tin bổ sung
}

// Hàm mở modal
function openAddUser() {
  // Reset form
  document.getElementById('add-username').value = '';
  document.getElementById('add-password').value = '123456';
  document.getElementById('add-fullname').value = '';
  document.getElementById('add-role').value = '';
  document.getElementById('add-email').value = '';
  document.getElementById('add-phone').value = '';
  document.getElementById('add-address').value = '';
  
  document.getElementById('add-class').value = '';
  document.getElementById('add-major').value = '';
  document.getElementById('add-course').value = '';
  document.getElementById('add-edu-type').value = 'ChinhQuy';
  
  document.getElementById('add-position').value = '';
  document.getElementById('add-department').value = '';
  
  toggleRoleFields();
  document.getElementById('addUserModal').classList.add('active');
}

// Hàm đóng modal
function closeAddUser() {
  document.getElementById('addUserModal').classList.remove('active');
}

// Hàm submit thêm người dùng
// Hàm submit thêm người dùng
function submitAddUser() {
  const username = document.getElementById('add-username').value.trim();
  const password = "123456";
  const fullName = document.getElementById('add-fullname').value.trim();
  const role = document.getElementById('add-role').value;
  const email = document.getElementById('add-email').value.trim();
  const phone = document.getElementById('add-phone').value.trim();
  const address = document.getElementById('add-address').value.trim();
  
  // === VALIDATION CƠ BẢN ===
  if (!username || !password || !fullName || !role) {
    alert('⚠️ Vui lòng điền đầy đủ các trường bắt buộc (*)!');
    return;
  }
  if (!/^[a-zA-Z0-9]+$/.test(username)) {
    alert('⚠️ Tên đăng nhập chỉ được chứa chữ cái và số, không có dấu cách!');
    return;
  }
  if (password.length < 6) {
    alert('⚠️ Mật khẩu phải có ít nhất 6 ký tự!');
    return;
  }
  if (!/^[a-zA-ZÀ-ỹ\s]+$/.test(fullName)) {
    alert('⚠️ Họ tên chỉ được chứa chữ cái và khoảng trắng!');
    return;
  }
  
  // Thu thập dữ liệu chung
  const data = {
    username: username,
    password: password,
    fullName: fullName,
    role: role,
    email: email,
    phone: phone,
    address: address
  };
  
  // === THEO VAI TRÒ ===
  if (role === 'SinhVien') {
    const studentClass = document.getElementById('add-class').value.trim();
    const major = document.getElementById('add-major').value.trim();
    const course = document.getElementById('add-course').value.trim();
    const block = document.getElementById('add-block').value;   // 👈 LẤY KHỐI NGÀNH
    
    // Kiểm tra khóa học dạng D21, D22,...
    if (course && !/^D\d{2}$/.test(course)) {
      alert('⚠️ Khóa học phải có định dạng D + 2 số\nVí dụ: D21, D22, D23');
      return;
    }
    
    data.studentClass = studentClass;
    data.major = major;
    data.course = course;
    data.educationType = document.getElementById('add-edu-type').value;
    data.block = block;                                          // 👈 GỬI LÊN BACKEND
    
  } else if (role === 'NhanVienTaiVu') {
    data.position = document.getElementById('add-position').value.trim();
    data.department = document.getElementById('add-department').value.trim();
  }
  
  // Gọi API
  fetch('api/add-user', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(data)
  })
  .then(response => response.json())
  .then(result => {
    if (result.status === 'success') {
      alert('✅ ' + result.message);
      closeAddUser();
      window.location.hash = 'users';
      window.location.reload();
    } else {
      alert('❌ ' + result.message);
    }
  })
  .catch(error => {
    console.error('Lỗi:', error);
    alert('❌ Có lỗi xảy ra khi kết nối server!');
  });
}

    function closeAddUser(){ $('addUserModal').classList.remove('active'); }
    // Hàm mở modal sửa
function openEditUser(username, fullName, email, phone, address, role) {
  const modal = document.getElementById('editUserModal');

  document.getElementById('edit-username').value = username;
  document.getElementById('edit-username-display').value = username;
  document.getElementById('edit-fullname').value = fullName || '';
  document.getElementById('edit-email').value = email || '';
  document.getElementById('edit-phone').value = phone || '';
  document.getElementById('edit-address').value = address || '';
  document.getElementById('edit-password').value = '';
  document.getElementById('edit-role-hidden').value = role || '';

  // reset phần sinh viên
  const svBlock = document.getElementById('edit-student-fields');
  document.getElementById('edit-class').value = '';
  document.getElementById('edit-major').value = '';
  document.getElementById('edit-course').value = '';
  document.getElementById('edit-block').value = 'Kinh tế';
  document.getElementById('edit-edu-type').value = 'ChinhQuy';
  svBlock.style.display = 'none';

  // Nếu là Sinh viên thì hiện block + gọi API lấy Lớp/Ngành/Khối/Khóa
  if (role === 'SinhVien') {
    svBlock.style.display = 'block';

    fetch('api/get-student-info?mssv=' + encodeURIComponent(username))
      .then(res => res.json())
      .then(data => {
        if (data.status === 'success') {
          if (data.class)  document.getElementById('edit-class').value  = data.class;
          if (data.major)  document.getElementById('edit-major').value  = data.major;
          if (data.course) document.getElementById('edit-course').value = data.course;
          if (data.block && data.block.trim() !== '') {
            document.getElementById('edit-block').value = data.block;
          }
          if (data.educationType) {
            document.getElementById('edit-edu-type').value = data.educationType;
          }
        }
      })
      .catch(err => console.error('Lỗi load dữ liệu sinh viên:', err));
  }

  modal.classList.add('active');
}

function closeEditUser() {
  document.getElementById('editUserModal').classList.remove('active');
}

function submitEditUser() {
  const username = document.getElementById('edit-username').value;
  const fullName = document.getElementById('edit-fullname').value.trim();
  const email = document.getElementById('edit-email').value.trim();
  const phone = document.getElementById('edit-phone').value.trim();
  const address = document.getElementById('edit-address').value.trim();
  const password = document.getElementById('edit-password').value;
  const role = document.getElementById('edit-role-hidden').value;

  if (!fullName) {
    alert('⚠️ Họ tên không được để trống!');
    return;
  }

  if (password && password.length < 6) {
    alert('⚠️ Mật khẩu mới phải có ít nhất 6 ký tự!');
    return;
  }

  const data = {
    username: username,
    fullName: fullName,
    email: email,
    phone: phone,
    address: address,
    role: role
  };

  if (password) {
    data.password = password;
  }

  // Nếu là sinh viên thì gửi thêm thông tin học vụ
  if (role === 'SinhVien') {
    data.studentClass   = document.getElementById('edit-class').value.trim();
    data.major          = document.getElementById('edit-major').value.trim();
    data.course         = document.getElementById('edit-course').value.trim();
    data.block          = document.getElementById('edit-block').value;
    data.educationType  = document.getElementById('edit-edu-type').value;
  }

  fetch('api/edit-user', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(data)
  })
  .then(response => response.json())
  .then(result => {
    if (result.status === 'success') {
      alert('✅ ' + result.message);
      closeEditUser();
      window.location.hash = 'users';
      window.location.reload();
    } else {
      alert('❌ ' + result.message);
    }
  })
  .catch(error => {
    console.error('Lỗi:', error);
    alert('❌ Có lỗi xảy ra khi kết nối server!');
  });
}

// Hàm xóa người dùng
function deleteUser(username) {
  if (!confirm('⚠️ BẠN CÓ CHẮC CHẮN MUỐN XÓA NGƯỜI DÙNG: ' + username + '?\n\nHành động này KHÔNG THỂ HOÀN TÁC!')) {
    return;
  }
  
  fetch('api/delete-user', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ username: username })
  })
  .then(response => response.json())
  .then(result => {
    if (result.status === 'success') {
      alert('✅ ' + result.message);
      window.location.hash = 'users';
      window.location.reload();
    } else {
      alert('❌ ' + result.message);
    }
  })
  .catch(error => {
    console.error('Lỗi:', error);
    alert('❌ Có lỗi xảy ra khi kết nối server!');
  });
}    function openRestoreModal(){ alert("Chức năng này cần API riêng."); }
    function closeRestoreModal(){ $('restoreModal').classList.remove('active'); }
    
    function openChangePwdModal(){ $('changePwdModal').classList.add('active'); }
    function closeChangePwdModal(){ $('changePwdModal').classList.remove('active'); }

    function submitChangePwd(){
      const username = $('cp-username').value;
      const oldPwd = $('cp-old').value;
      const newPwd = $('cp-new').value;
      const rePwd  = $('cp-re').value;
      if(!oldPwd || !newPwd || !rePwd){ alert('Vui lòng nhập đầy đủ thông tin.'); return; }
      if(newPwd.length < 6){ alert('Mật khẩu tối thiểu 6 ký tự.'); return; }
      if(newPwd !== rePwd){ alert('Nhập lại mật khẩu không khớp.'); return; }

      fetch('api/change-password', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ username: username, oldPassword: oldPwd, newPassword: newPwd })
      })
      .then(res => res.json())
      .then(data => {
            if (data.status === 'success') {
                alert("✅ Đổi mật khẩu thành công. Vui lòng đăng nhập lại.");
                window.location.href = 'index.jsp?action=logout';
            } else { alert("❌ " + data.message); }
      });
    }
    
    // admin.jsp (Khoảng dòng ~500)
// THAY THẾ TOÀN BỘ ĐOẠN XỬ LÝ URL HASH NÀY
    // Xử lý chuyển tab khi trang load (Dùng cho cả F5 và chuyển hướng)
    document.addEventListener('DOMContentLoaded', (event) => {
        const hash = window.location.hash.substring(1); // Lấy phần neo (ví dụ: 'policy')
        
        if (hash && document.getElementById(hash)) {
            // 1. Chuyển sang tab được chỉ định trong URL
            gotoTabById(hash); 
            
            // 2. Giữ nguyên hash trên thanh địa chỉ.
            //    Lần tải lại tiếp theo (do người dùng tự nhấn F5), nó vẫn sẽ về tab này.
        } else {
            // Nếu không có hash trong URL, mặc định hiển thị Dashboard (tab active đầu tiên)
            // Không cần làm gì vì Dashboard đã có class active mặc định.
        }
    });
// --- HÀM TỰ ĐỘNG ĐIỀN KHÓA HỌC TỪ MÃ SINH VIÊN ---
    function autoFillCourse() {
        // 1. Lấy giá trị tên đăng nhập và chuyển thành chữ hoa
        const username = document.getElementById('add-username').value.trim().toUpperCase();
        const courseInput = document.getElementById('add-course');

        // 2. Kiểm tra Logic: Nếu bắt đầu bằng 'B' và theo sau là số (VD: B24...)
        // Regex: ^B nghĩa là bắt đầu bằng B, \d{2} nghĩa là 2 ký tự số tiếp theo
        if (/^B\d{2}/.test(username)) {
            // Lấy 2 số khóa (ký tự thứ 2 và 3). Ví dụ B24 -> lấy '24'
            const year = username.substring(1, 3);
            
            // Điền vào ô khóa học: D + số năm (VD: D24)
            courseInput.value = "D" + year;
        }
    }
    // --- HÀM TỰ ĐỘNG CHỌN KHỐI NGÀNH THEO TÊN NGÀNH ---
function autoDetectBlock() {
    // 1. Lấy giá trị ngành học đang nhập (chuyển về chữ thường để dễ so sánh)
    const majorName = document.getElementById('add-major').value.toLowerCase().trim();
    const blockSelect = document.getElementById('add-block');

    // 2. Định nghĩa bộ từ khóa cho từng khối
    // Mẹo: Chỉ cần những từ đặc trưng nhất
    const techKeywords = ['công nghệ', 'kỹ thuật', 'kĩ thuật', 'điện', 'viễn thông', 'cơ khí', 'xây dựng', 'kiến trúc', 'an toàn', 'đa phương tiện', 'phần mềm', 'mạng', 'cntt', 'it'];
    
    const econKeywords = ['kinh tế', 'quản trị', 'kế toán', 'tài chính', 'marketing', 'thương mại', 'ngân hàng', 'nhân sự', 'luật'];

    // 3. Kiểm tra xem tên ngành có chứa từ khóa nào không
    
    // Ưu tiên check Kỹ thuật trước
    const isTech = techKeywords.some(keyword => majorName.includes(keyword));
    if (isTech) {
        blockSelect.value = "Kĩ thuật";
        return; // Tìm thấy thì dừng luôn
    }

    // Check Kinh tế
    const isEcon = econKeywords.some(keyword => majorName.includes(keyword));
    if (isEcon) {
        blockSelect.value = "Kinh tế";
        return;
    }
    
    // Nếu không khớp từ nào, bạn có thể để mặc định hoặc giữ nguyên
}
   
</script>
</body>
</html>