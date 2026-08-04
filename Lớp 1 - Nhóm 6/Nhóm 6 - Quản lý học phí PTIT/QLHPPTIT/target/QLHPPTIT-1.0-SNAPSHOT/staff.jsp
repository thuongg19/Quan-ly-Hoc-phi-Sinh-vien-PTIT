<%@ page contentType="text/html;charset=UTF-8" language="java" isELIgnored="true" %>
<%@ page import="com.mycompany.qlhpptit.model.User" %>
<%@ page import="com.mycompany.qlhpptit.util.DBUtil" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="com.google.gson.Gson" %>

<%
    // --- 1. KIỂM TRA ĐĂNG NHẬP ---
    User user = (User) session.getAttribute("CURRENT_USER");
    if (user == null) {
        response.sendRedirect("index.jsp");
        return;
    }

    // --- 2. LẤY BẢNG GIÁ TỪ DATABASE ---
    Map<String, Map<String, Double>> tuitionMap = new HashMap<>();
    
    try (Connection conn = DBUtil.getConnection()) {
        String sql = "SELECT KhoaApDung, KhoiNganh, DonGiaTinChi FROM ChinhSachHocPhi";
        PreparedStatement ps = conn.prepareStatement(sql);
        ResultSet rs = ps.executeQuery();
        while(rs.next()){
            String khoa = rs.getString("KhoaApDung");
            String khoi = rs.getString("KhoiNganh");
            double gia = rs.getDouble("DonGiaTinChi");
            
            if(!tuitionMap.containsKey(khoa)){
                tuitionMap.put(khoa, new HashMap<>());
            }
            tuitionMap.get(khoa).put(khoi, gia);
        }
    } catch(Exception e){
        e.printStackTrace();
    }
    
    Gson gson = new Gson();
    String tuitionJson = gson.toJson(tuitionMap);
%>

<!DOCTYPE html> 
<html lang="vi">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>Cán bộ Tài vụ – Dashboard</title>
  <link rel="stylesheet" href="styles.css"/>
  <style>
    .action-bar{display:flex;gap:12px;flex-wrap:wrap;margin-bottom:14px}
    .btn-red{background:#c81e1e;color:#fff}.btn-red:hover{background:#991b1b}
    .btn-teal{background:#0f766e;color:#fff}.btn-teal:hover{background:#115e59}
    .btn-purple{background:#6d28d9;color:#fff}.btn-purple:hover{background:#5b21b6}
    .btn i{margin-right:6px}
    .grid-3{display:grid;grid-template-columns:repeat(auto-fit,minmax(220px,1fr));gap:12px}
    .muted{color:var(--gray-600);font-size:13px}
    .filter-wrap{display:grid;grid-template-columns:repeat(4,1fr);gap:12px}
    .filter-top{display:flex;align-items:center;gap:8px;margin-bottom:8px}
    .inline-actions{display:flex;gap:10px;flex-wrap:wrap}
    .student-card{display:grid;grid-template-columns:1fr 1fr;gap:16px}
    @media (max-width:900px){.filter-wrap{grid-template-columns:1fr}.student-card{grid-template-columns:1fr}}
    #tcPrice[readonly]{background:var(--gray-100); cursor:not-allowed; color:var(--gray-700)}
    .btn-sm{padding:6px 10px;font-size:13px}
    .row-click{cursor:pointer}
    #toast{position:fixed;right:16px;bottom:16px;z-index:9999;display:none;background:#0ea5e9;color:#fff;padding:10px 14px;border-radius:10px;box-shadow:0 6px 24px rgba(0,0,0,.15)}
    .chart-container{display:flex;align-items:center;justify-content:center}
    
    /*CSS MODAL BIÊN LAI (Đã sửa lỗi thanh cuộn)*/
    
    .modal-receipt-style { 
        background: #fff; 
        padding: 0; 
        border-radius: 8px; 
        overflow: hidden; 
        /* --- THÊM MỚI: Giới hạn chiều cao và Layout dọc --- */
        max-height: 90vh; /* Chỉ cho cao tối đa 90% màn hình */
        display: flex;    /* Dùng Flexbox để chia vùng */
        flex-direction: column; 
    }

    .receipt-preview-header { 
        text-align: center; 
        padding: 20px 20px 10px; 
        border-bottom: 2px solid #f1f5f9;
        flex-shrink: 0; /* Header luôn cứng, không bị co */
    }
    
    .receipt-preview-header h2 { color: #991b1b; font-size: 16px; margin: 10px 0 4px; text-transform: uppercase; font-weight: 700; }
    .receipt-preview-header p { font-size: 13px; color: #64748b; margin: 0; }

    .receipt-preview-body { 
        padding: 20px 30px; 
        /* --- THÊM MỚI: Tự động cuộn khi nội dung dài --- */
        overflow-y: auto; 
    }

    .receipt-preview-title { color: #c81e1e; text-align: center; text-transform: uppercase; font-weight: 700; margin-bottom: 20px; font-size: 18px; }
    .receipt-row { display: flex; justify-content: space-between; margin-bottom: 12px; font-size: 14px; color: #334155; border-bottom: 1px dashed #e2e8f0; padding-bottom: 8px; }
    .receipt-row:last-child { border-bottom: none; margin-bottom: 0; padding-bottom: 0; }
    .receipt-row strong { font-weight: 600; color: #0f172a; }
    
    .receipt-total { margin-top: 15px; padding-top: 15px; border-top: 2px solid #0f172a; font-size: 16px; }
    .receipt-total strong { color: #c81e1e; font-size: 20px; }

    .receipt-actions { 
        background: #f8fafc; 
        padding: 15px 30px; 
        display: flex; 
        justify-content: flex-end; 
        gap: 12px; 
        border-top: 1px solid #e2e8f0;
        flex-shrink: 0; /* Footer luôn cứng, không bị co */
    }

    /* --- STYLE MỚI CHO DÒNG ĐÃ PHÁT HÀNH (IN MỜ) --- */
    .row-issued {
        background-color: #f3f4f6;
        color: #9ca3af;
    }
    .row-issued td {
        opacity: 0.6;
    }
    .badge-issued {
        display: inline-block;
        background-color: #10b981;
        color: white;
        padding: 2px 6px;
        border-radius: 4px;
        font-size: 11px;
        font-weight: 600;
        margin-left: 6px;
    }
    
    /* Loading overlay khi đồng bộ dữ liệu */
    #sync-loading {
        display: none;
        position: absolute;
        top: 60px;
        right: 20px;
        background: rgba(255, 255, 255, 0.9);
        padding: 5px 15px;
        border-radius: 20px;
        box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        font-size: 13px;
        color: #b91c1c;
        border: 1px solid #fee2e2;
        z-index: 10;
    }
    /* ====================================================
       MOBILE SCROLL BOX (Dán vào cuối thẻ style)
       ==================================================== */
    
    /* Mặc định trên Desktop: Hiện full, không giới hạn chiều cao */
    .mobile-scroll-box {
        width: 100%;
    }

    /* Chỉ kích hoạt trên Mobile */
    @media (max-width: 768px) {
        .mobile-scroll-box {
            display: block;
            max-height: 250px;       /* Chiều cao cố định ~3 dòng */
            overflow-y: auto;        /* Thanh cuộn dọc */
            overflow-x: auto;        /* Thanh cuộn ngang */
            border: 1px solid #e2e8f0;
            box-shadow: inset 0 1px 4px rgba(0,0,0,0.05);
            margin-bottom: 10px;
        }

        /* Giữ tiêu đề dính chặt ở trên khi cuộn (Sticky Header) */
        .mobile-scroll-box thead th {
            position: sticky;
            top: 0;
            z-index: 5;
            background-color: #f8f9fa; /* Màu nền tiêu đề */
            box-shadow: 0 1px 2px rgba(0,0,0,0.05);
        }

        /* Ép bảng rộng ra để không bị vỡ chữ */
        .mobile-scroll-box table {
            min-width: 900px; 
        }
    }
  </style>
</head>
<body>
  <nav class="navbar">
    <div class="nav-left">
      <div class="hamburger" onclick="toggleSidebar()"><span></span></div>
      <div class="nav-brand"><div class="logo-small">PTIT</div><span>Quản lý Học phí</span></div>
    </div>
  </nav>

  <div id="userIndicator" style="display:none;position:fixed;top:12px;right:16px;font-size:14px;font-weight:500;color:#334155;z-index:999">
    👤 <span id="userNameDisplay"></span>
  </div>

  <aside class="sidebar" id="sidebar">
    <div class="sidebar-header"><div class="logo-small">PTIT</div><strong id="roleLabel">CB Tài vụ</strong></div>
    <nav class="sidebar-nav">
      <a href="#" class="active" data-target="dashboard" onclick="gotoTab(event)">Dashboard</a>
      <a href="#" data-target="invoice" onclick="gotoTab(event)">Lập hóa đơn</a>
      <a href="#" data-target="cash" onclick="gotoTab(event)">Thu tại quầy</a>
      <a href="#" data-target="report" onclick="gotoTab(event)">Lập báo cáo</a>
    </nav>
    <div class="sidebar-account">
      <div class="sidebar-user">
        <div class="avatar">👤</div>
        <div class="meta">
          <div class="name" id="sidebarUser"><%= user.getUsername() %></div>
          <div class="email" id="sidebarEmail">taivu@ptit.edu.vn</div>
        </div>
      </div>
      <div class="sidebar-actions">
        <a href="#" onclick="openChangePwdModal()">Thay đổi mật khẩu</a>
        <a href="#" class="logout" onclick="logout()">Đăng xuất</a>
      </div>
    </div>
  </aside>
  <div class="nav-overlay" id="navOverlay" onclick="closeSidebar()"></div>

  <div class="container">
    <section id="dashboard" class="page">
      <div class="page-header"><h2>Dashboard Tài vụ</h2><p>Thống kê nhanh và tình hình học phí toàn hệ thống</p></div>
      <div class="dashboard-grid">
        <div class="card"><div class="card-header"><h3>Tổng thu trong kỳ</h3></div><div class="card-body"><div style="font-weight:700;color:var(--success);font-size:24px">7.200.000.000 đ</div></div></div>
        <div class="card"><div class="card-header"><h3>Tổng nợ còn lại</h3></div><div class="card-body"><div style="font-weight:700;color:var(--danger);font-size:24px">3.420.000.000 đ</div></div></div>
        <div class="card"><div class="card-header"><h3>Số SV đã hoàn thành</h3></div><div class="card-body"><div style="font-weight:700;color:var(--success);font-size:24px">8.912</div></div></div>
        <div class="card"><div class="card-header"><h3>Số SV chưa nộp</h3></div><div class="card-body"><div style="font-weight:700;color:var(--warning);font-size:24px">1.243</div></div></div>
      </div>
      <div class="card" style="margin-top:16px">
        <div class="card-header">
          <h3>Tỷ lệ tình trạng nộp theo học kỳ</h3>
          <div class="inline-actions">
            <label for="termChartSelect" class="muted">Học kỳ:</label>
            <select id="termChartSelect" onchange="renderStatusChart()">
              <option value="HK1/2024-2025">HK1/2024-2025</option>
              <option value="HK2/2024-2025">HK2/2024-2025</option>
            </select>
          </div>
        </div>
        <div class="card-body">
          <div class="chart-container">
            <svg id="statusDonut" class="pie-chart" viewBox="0 0 200 200" width="220" height="220"></svg>
          </div>
          <div class="chart-legend" id="statusLegend"></div>
        </div>
      </div>
    </section>

    <section id="invoice" class="page">
      <div class="page-header"><h2>Danh mục hóa đơn</h2></div>

      <div class="action-bar">
        <button class="btn btn-red" onclick="openCreateModal()"><i>＋</i>TẠO MỚI HOÁ ĐƠN</button>
        <button class="btn btn-purple" onclick="openEditModalFromSelection()"><i>✎</i>SỬA HOÁ ĐƠN</button>
        <button class="btn btn-danger" onclick="deleteSelectedRows()"><i>🗑</i>XÓA</button>
        <button class="btn btn-teal" onclick="showImportPanel()"><i>📥</i>IMPORT TỪ EXCEL</button>
      </div>

      <div id="catalogCard" class="card" style="position: relative;">
        <div id="sync-loading">🔄 Đang đồng bộ dữ liệu với Database...</div>
        
        <div class="card-header">
          <h3>Danh mục hóa đơn</h3>
          <span class="muted">Dữ liệu tự động cập nhật khi thay đổi bộ lọc.</span>
        </div>
        <div class="card-body">
          <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:16px">
            <div style="display:flex; align-items:center; gap:10px">
              <label style="font-weight:600">Chọn học kỳ phát hành:</label>
              <select id="term" style="padding:6px 12px; border-radius:6px; border:1px solid #ccc">
                <option>HK1/2024-2025</option>
                <option>HK2/2024-2025</option>
              </select>
            </div>
          </div>

          <div id="previewArea" style="display:block;">
            <div class="table-container mobile-scroll-box">
              <table class="data-table" id="previewTable">
                <thead>
                  <tr>
                    <th style="width:40px"><input type="checkbox" id="previewSelectAll"></th>
                    <th>Mã Hoá đơn</th>
                    <th>Mã Sinh viên</th>
                    <th>Họ tên</th>
                    <th>Khóa</th>       
                    <th>Khối ngành</th> 
                    <th>Đơn giá</th>    
                    <th>Tín chỉ</th>
                    <th>Thành tiền</th>
                  </tr>
                </thead>
                <tbody id="previewRows"></tbody>
              </table>
            </div>
            <div class="inline-actions" style="margin-top:12px; justify-content: flex-end;">
              <button class="btn btn-success" onclick="openConfirmIssueModal()">Phát hành hóa đơn</button>
            </div>
          </div>
        </div>
      </div>

      <div id="confirmIssueModal" class="modal">
        <div class="modal-content modal-receipt-style" style="max-width:500px">
            <div class="receipt-preview-header">
                <div class="logo-circle" style="margin: 0 auto; width: 60px; height: 60px; font-size: 18px;">PTIT</div>
                <h2>Học viện Công nghệ Bưu chính Viễn thông</h2>
                <p>Số 122 Hoàng Quốc Việt, Nghĩa Tân, Cầu Giấy, Hà Nội</p>
            </div>
            <div class="receipt-preview-body">
                <h3 class="receipt-preview-title">Xác nhận phát hành hóa đơn</h3>
                <p class="muted" style="text-align: center; margin-bottom: 20px; font-style: italic;">
                    Vui lòng kiểm tra kỹ thông tin trước khi lưu vào hệ thống.
                </p>
                <div class="receipt-row"><span>Số lượng sinh viên:</span> <strong id="conf-count">0 sinh viên</strong></div>
                <div class="receipt-row"><span>Học kỳ áp dụng:</span> <strong id="conf-term">...</strong></div>
                <div class="receipt-row"><span>Trạng thái:</span> <strong style="color: var(--warning)">Chờ phát hành</strong></div>
                <div class="receipt-row receipt-total"><span>Tổng tiền dự kiến:</span> <strong id="conf-total">0 đ</strong></div>
            </div>
            <div class="receipt-actions">
                <button class="btn btn-outline" onclick="closeConfirmIssueModal()">Huỷ bỏ</button>
                <button class="btn btn-success" onclick="processSaveToDB()">Xác nhận</button>
            </div>
        </div>
      </div>

      <div id="importPanel" class="card" style="display:none;margin-top:14px">
        <div class="card-header"><h3>Import từ Excel</h3></div>
        <div class="card-body">
          <div style="display:flex;gap:12px;align-items:center;flex-wrap:wrap">
            <button class="btn btn-outline" onclick="downloadTemplate()">Tải file mẫu</button>
            <div id="dropzone" style="flex:1;min-width:260px;border:2px dashed var(--gray-300);border-radius:10px;padding:18px;text-align:center;color:var(--gray-600)">
              Kéo-thả tệp Excel vào đây hoặc <u>nhấp để chọn</u>
              <input type="file" id="fileInput" accept=".xlsx,.xls" style="display:none">
            </div>
            <button class="btn btn-primary" onclick="importExcel()">Import</button>
          </div>
        </div>
      </div>

      <div id="createModal" class="modal">
        <div class="modal-content" style="max-width:540px">
          <div class="modal-header">
            <h3>Tạo mới hoá đơn</h3>
            <button class="modal-close" onclick="closeCreateModal()">&times;</button>
          </div>
          <div class="modal-body">
            <div class="form-group">
                <label>Mã SV <span style="color:red">*</span></label>
                <input id="newMSSV" placeholder="VD: B21DCCN001" onblur="autoFillStudentInfo()">
                <small id="mssv-status" style="font-weight: 600; margin-top: 4px; display: block; min-height: 18px;"></small>
            </div>
            
            <div class="form-group">
                <label>Họ tên <span style="color:red">*</span></label>
                <input id="newName" placeholder="VD: Nguyễn Văn A">
            </div>
            <div class="student-card" style="margin-top:0; margin-bottom: 12px;">
                <div class="form-group">
    <label>Khối ngành (Tự động)</label>
    <input id="newBlock" 
           readonly 
           style="background-color: #f3f4f6; color: #4b5563; cursor: not-allowed; font-weight: 500;" 
           placeholder="Hệ thống tự điền..." />
</div>
                <div class="form-group">
                    <label>Tín chỉ</label>
                    <input id="newTC" type="number" min="0" value="18">
                </div>
            </div>
            <div class="form-group">
                <label>Số tiền tuỳ chỉnh (Nếu muốn ghi đè giá tự động)</label>
                <input id="newAmount" placeholder="Để trống sẽ tự tính theo đơn giá">
            </div>
            <div class="inline-actions" style="justify-content:flex-end; margin-top:10px">
                <button class="btn btn-success" onclick="addNewInvoice()">Thêm vào danh mục</button>
            </div>
          </div>
        </div>
      </div>

      <div id="editModal" class="modal">
        <div class="modal-content" style="max-width:540px">
          <div class="modal-header">
            <h3>Chỉnh sửa hoá đơn</h3>
            <button class="modal-close" onclick="closeEditModal()">&times;</button>
          </div>
          <div class="modal-body">
            <input type="hidden" id="editRowIndex">
            <div class="form-group"><label>Mã SV</label><input id="editMSSV"></div>
            <div class="form-group"><label>Họ tên</label><input id="editName"></div>
            
            <div class="student-card" style="margin-top:0; margin-bottom: 12px;">
                <div class="form-group">
    <label>Khối ngành (Tự động)</label>
    <input id="editBlock" 
           readonly 
           style="background-color: #f3f4f6; color: #4b5563; cursor: not-allowed; font-weight: 500;" />
</div>
                <div class="form-group"><label>Tín chỉ</label><input id="editTC" type="number" min="0"></div>
            </div>

            <div class="form-group"><label>Số tiền (tùy chọn)</label><input id="editAmount" placeholder="Để trống sẽ tự tính theo đơn giá"></div>
            <div class="inline-actions" style="justify-content:flex-end; margin-top:10px">
                <button class="btn btn-success" onclick="applyEdit()">Lưu thay đổi</button>
            </div>
          </div>
        </div>
      </div>

      <div id="invoiceModal" class="modal">
        <div class="modal-content" style="max-width:600px">
          <div class="modal-header"><h3>Hóa đơn học phí</h3><button class="modal-close" onclick="closeInvoiceModal()">&times;</button></div>
          <div class="modal-body">
            <div class="receipt">
              <div class="receipt-header"><div class="logo-circle large">PTIT</div>
                <h2>HỌC VIỆN CÔNG NGHỆ BƯU CHÍNH VIỄN THÔNG</h2><p>Số 122 Hoàng Quốc Việt, Nghĩa Tân, Cầu Giấy, Hà Nội</p>
              </div>
              <h3 class="receipt-title">BIÊN LAI PHÁT HÀNH HÓA ĐƠN</h3>
              <div class="receipt-info">
                <div class="info-row"><span>Mã giao dịch:</span><strong id="inv-code">HD20251031001</strong></div>
                <div class="info-row"><span>Ngày phát hành:</span><strong id="invoice-date"></strong></div>
                <div class="info-row"><span>Người lập hóa đơn:</span><strong>CB. Tài vụ</strong></div>
                <div class="info-row"><span>Học kỳ:</span><strong id="invoice-term"></strong></div>
                <div class="info-row total"><span>Tổng số tiền:</span><strong id="invoice-total">0 đ</strong></div>
              </div>
              <div class="receipt-footer">
                <p>Hóa đơn được phát hành tự động bởi hệ thống quản lý học phí.</p>
                <button class="btn btn-primary" onclick="printAndReload()">In hóa đơn</button>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>

    <section id="cash" class="page">
      <div class="page-header"><h2>Ghi nhận thanh toán tại quầy</h2></div>
      <div class="card">
        <div class="card-body">
          <div class="filter-top"><span style="display:inline-flex;width:26px;height:26px;border-radius:6px;background:var(--info);color:#fff;align-items:center;justify-content:center;font-weight:700">i</span><span class="muted">Nhập thông tin sinh viên</span></div>
          <div class="filter-wrap">
            <div><label>Học kỳ</label><select id="cashTerm"><option value="*">Tất cả</option><option>HK1/2024-2025</option><option>HK2/2024-2025</option></select></div>
            <div><label>Lớp</label><input id="cashClass" placeholder="VD: D21CQQCN01-B"/></div>
            <div><label>Ngành</label><input id="cashMajor" placeholder="VD: CNTT"/></div>
            <div><label>Trạng thái</label><select id="cashStatus"><option value="*">Tất cả</option><option>Chưa nộp</option><option>Đã nộp</option><option>Quá hạn</option></select></div>
          </div>
          <div class="inline-actions" style="margin-top:12px"><input id="cashKeyword" style="min-width:260px" placeholder="Từ khóa: Mã SV / Họ tên"/><button class="btn btn-primary" onclick="findStudent()">Hiển thị</button><button class="btn btn-outline" onclick="exportCashExcel()">Export ra Excel</button></div>
        </div>
      </div>

      <div id="cashSummaryCard" class="card" style="display:none; margin-top:16px;">
        <div class="card-header"><h3>Kết quả tìm kiếm</h3></div>
        <div class="card-body">
          <div class="table-container">
            <table class="data-table">
              <thead><tr><th>Mã SV</th><th>Họ tên</th><th>Lớp</th><th>Ngành</th><th>Kỳ gần nhất</th><th>Trạng thái</th></tr></thead>
            <tbody id="cashSummaryBody"></tbody>
            </table>
          </div>
          <div class="muted" style="margin-top:8px">* Nhấp vào 1 dòng để mở chi tiết và thu tiền.</div>
        </div>
      </div>

      <div id="cashResult" style="display:none;margin-top:16px">
        <div class="card"><div class="card-header"><h3>Thông tin sinh viên</h3></div>
          <div class="card-body student-card">
            <div class="form-group"><label>Mã SV</label><input id="svId" disabled></div>
            <div class="form-group"><label>Họ tên</label><input id="svName" disabled></div>
            <div class="form-group"><label>Lớp</label><input id="svClass" disabled></div>
            <div class="form-group"><label>Ngành</label><input id="svMajor" disabled></div>
          </div>
        </div>

        <div class="card" style="margin-top:14px">
          <div class="card-header"><h3>Công nợ chi tiết</h3></div>
          <div class="card-body">
            <div class="table-container">
              <table class="data-table">
                <thead><tr><th style="width:40px"></th><th>Kỳ</th><th>Nội dung</th><th>Số tiền</th><th>Hạn nộp</th><th>Trạng thái</th></tr></thead>
                <tbody id="cashDebtRows"></tbody>
              </table>
            </div>
            <div class="summary-divider"></div>
            <div class="student-card">
              <div class="form-group"><label>Phương thức thanh toán</label><select id="cashMethod"><option>Tiền mặt</option><option>Chuyển khoản</option></select></div>
              <div class="form-group"><label>Số tiền thu (tự tính theo mục đã chọn)</label><input id="cashAmount" disabled value="0 đ"></div>
            </div>
            <div class="inline-actions" style="margin-top:12px"><button class="btn btn-success" onclick="confirmCash()">Xác nhận & In biên lai</button></div>
          </div>
        </div>
      </div>

      <div id="cashReceiptModal" class="modal">
        <div class="modal-content" style="max-width:600px">
          <div class="modal-header"><h3>Biên lai thanh toán</h3><button class="modal-close" onclick="document.getElementById('cashReceiptModal').classList.remove('active')">&times;</button></div>
          <div class="modal-body">
            <div class="receipt">
              <div class="receipt-header"><div class="logo-circle large">PTIT</div><h2>HỌC VIỆN CÔNG NGHỆ BƯU CHÍNH VIỄN THÔNG</h2><p>Số 122 Hoàng Quốc Việt, Nghĩa Tân, Cầu Giấy, Hà Nội</p></div>
              <h3 class="receipt-title">BIÊN LAI THU TẠI QUẦY</h3>
              <div class="receipt-info">
                <div class="info-row"><span>Mã giao dịch:</span><strong id="cr-id"></strong></div>
                <div class="info-row"><span>Ngày giờ:</span><strong id="cr-time"></strong></div>
                <div class="info-row"><span>Sinh viên:</span><strong id="cr-name"></strong></div>
                <div class="info-row"><span>Mã SV:</span><strong id="cr-mssv"></strong></div>
                <div class="info-row"><span>Nội dung:</span><strong id="cr-content"></strong></div>
                <div class="info-row total"><span>Số tiền:</span><strong id="cr-amount"></strong></div>
                <div class="info-row"><span>Phương thức:</span><strong id="cr-method"></strong></div>
              </div>
              <div class="receipt-footer"><p>Biên lai được tạo tự động bởi hệ thống.</p><button class="btn btn-primary" onclick="window.print()">In biên lai</button></div>
            </div>
          </div>
        </div>
      </div>
    </section>

    <section id="report" class="page">
      <div class="page-header"><h2>Lập báo cáo</h2></div>
      <div class="card">
        <div class="card-body">
          <div class="grid-3" style="grid-template-columns: repeat(4, 1fr); gap:12px">
            <div><label>Học kỳ</label>
              <select id="rpTerm"><option value="*">Tất cả</option><option value="HK1/2024-2025">HK1/2024-2025</option><option value="HK2/2024-2025">HK2/2024-2025</option></select>
            </div>
            <div><label>Lớp</label><input id="rpClass" placeholder="VD: D21CQQCN01-B"></div>
            <div><label>Ngành</label><input id="rpMajor" placeholder="VD: CNTT"></div>
            <div><label>Trạng thái</label>
              <select id="rpStatus"><option value="*">Tất cả</option><option value="Chưa nộp">Chưa nộp</option><option value="Đã nộp">Đã nộp</option><option value="Quá hạn">Quá hạn</option></select>
            </div>
          </div>
          <div class="inline-actions" style="margin-top:12px">
            <button class="btn btn-danger" onclick="filterReports()">Lọc</button>
            <button class="btn btn-outline" onclick="exportReportExcel()">Export ra Excel</button>
          </div>
        </div>
      </div>

      <div class="card" style="margin-top:14px">
        <div class="card-body">
          <div class="table-container">
            <table class="data-table">
              <thead><tr><th>Mã SV</th><th>Họ tên</th><th>Lớp</th><th>Ngành</th><th>Kỳ</th><th>Số tiền</th><th>Trạng thái</th></tr></thead>
              <tbody id="reportBody"></tbody>
            </table>
          </div>
        </div>
      </div>
    </section>
  </div>

  <div id="changePwdModal" class="modal">
    <div class="modal-content" style="max-width:480px">
      <div class="modal-header">
        <h3>Đổi mật khẩu</h3>
        <button class="modal-close" onclick="closeChangePwdModal()">&times;</button>
      </div>
      <div class="modal-body">
        <div class="form-group"><label>Tài khoản</label><input id="cp-username" disabled value="<%= user.getUsername() %>"></div>
        <div class="form-group"><label>Mật khẩu hiện tại</label><input id="cp-old" type="password" placeholder="Nhập mật khẩu hiện tại"></div>
        <div class="form-group"><label>Mật khẩu mới</label><input id="cp-new" type="password" placeholder="Tối thiểu 6 ký tự"></div>
        <div class="form-group"><label>Nhập lại mật khẩu mới</label><input id="cp-re" type="password" placeholder="Nhập lại mật khẩu mới"></div>
        <button class="btn btn-success" onclick="submitChangePwd()">Cập nhật</button>
      </div>
    </div>
  </div>

  <div id="toast"></div>

<script>
    /* <![CDATA[ */
    // ================================================================
    // 1. KHỞI TẠO & CẤU HÌNH CHUNG
    // ================================================================
    (function ensureDemoAccounts(){
      let acc = JSON.parse(localStorage.getItem('ACCOUNTS')||'null');
      if(!acc){
        acc = {
          admin : { password:'admin123', role:'admin', email:'admin@ptit.edu.vn' },
          taivu : { password:'taivu123', role:'staff', email:'taivu@ptit.edu.vn' }
        };
        localStorage.setItem('ACCOUNTS', JSON.stringify(acc));
      }
    })();

    const $ = (id)=>document.getElementById(id);
    const parseCurrency = (s)=> parseInt(String(s||'').replace(/[^\d]/g,'')||'0',10);
    const formatVND = (n)=> Number(n||0).toLocaleString('vi-VN');
    const toast = (msg)=>{ const t=$('toast'); t.textContent=msg; t.style.display='block'; setTimeout(()=>t.style.display='none',2200); };
    
    // --- MENU & SIDEBAR ---
    function toggleSidebar(){const s=$('sidebar');const o=$('navOverlay');s.classList.toggle('open');o.classList.toggle('show');}
    function closeSidebar(){ $('sidebar').classList.remove('open'); $('navOverlay').classList.remove('show'); }
    
    function gotoTab(e){
        e.preventDefault();
        const id = e.currentTarget.dataset.target;
        window.location.hash = id; 
        activateTab(id);
    }

    function activateTab(id){
        document.querySelectorAll('.page').forEach(p => p.classList.remove('active'));
        document.querySelectorAll('.sidebar-nav a').forEach(x => x.classList.remove('active'));

        const targetPage = $(id);
        if(targetPage) {
            targetPage.classList.add('active');
            const navLink = document.querySelector(`.sidebar-nav a[data-target="${id}"]`);
            if(navLink) navLink.classList.add('active');
        }
        closeSidebar();
    }
    
    function logout(){ if(confirm('Đăng xuất khỏi tài khoản?')) location.href='index.jsp?action=logout'; }

    // ================================================================
    // 2. DỮ LIỆU & LOGIC TÍNH TOÁN
    // ================================================================
    const DB_TUITION = <%= tuitionJson %>;
    const DEFAULT_TUITION={D21:{'Kinh tế':450000,'Kĩ thuật':480000}};
    const TUITION_DATA = (DB_TUITION && Object.keys(DB_TUITION).length > 0) ? DB_TUITION : DEFAULT_TUITION;

    let CURRENT_PREVIEW=[];
    
    // Dữ liệu mẫu (chỉ dùng khi chưa có data)
    const DEMO_STUDENTS=[
      { id: 'sinhvien', mssv_display: 'B21DCCN001', name: 'Nguyễn Văn A', major: 'Kĩ thuật', tc: 18 },
      { id: 'B21DCCN002', mssv_display: 'B21DCCN002', name: 'Trần Thị B',  major: 'Kinh tế', tc: 20 },
      { id: 'B21DCCN003', mssv_display: 'B21DCCN003', name: 'Phạm Văn C',  major: 'Kĩ thuật', tc: 17 }
    ];

    function saveDraftToStorage() {
        localStorage.setItem('DRAFT_INVOICE_LIST', JSON.stringify(CURRENT_PREVIEW));
    }

    function validateForm(mssv, name, tcStr) {
        if (!mssv.trim() || !name.trim() || !tcStr.trim()) {
            alert('Vui lòng nhập đủ thông tin!');
            return false;
        }
        const validTextPattern = /^[a-zA-Z0-9\sÀ-ỹ]+$/;
        const validNumberPattern = /^\d+$/;

        if (!validTextPattern.test(mssv) || !validTextPattern.test(name)) {
            alert('Vui lòng nhập thông tin hợp lệ!');
            return false;
        }
        if (!validNumberPattern.test(tcStr)) {
            alert('Vui lòng nhập thông tin hợp lệ!'); 
            return false;
        }
        return true;
    }

    function detectStudentInfo(mssv, majorName) {
        let course = 'D21'; 
        if (mssv && mssv.length >= 3) {
            const prefix = mssv.substring(0, 3).toUpperCase(); 
            if (prefix.startsWith('B')) {
                course = 'D' + prefix.substring(1); 
            }
        }
        let block = 'Kinh tế'; 
        const majorUpper = (majorName || '').toUpperCase();
        if (majorUpper.includes('CNTT') || majorUpper.includes('CÔNG NGHỆ') || majorUpper.includes('KỸ THUẬT') || majorUpper.includes('KĨ THUẬT')) {
            block = 'Kĩ thuật'; 
        }
        let price = 0;
        if (TUITION_DATA[course] && TUITION_DATA[course][block]) {
            price = TUITION_DATA[course][block];
        }
        return { course, block, price };
    }

    // --- HÀM MỚI: TỰ ĐỘNG ĐỒNG BỘ VỚI DB (XÓA NẾU RESET) ---
// --- LOGIC MỚI: TỰ ĐỘNG PHÁT HIỆN DB BỊ RESET ---
// --- LOGIC MỚI: CHUẨN NHẤT (Giữ seq, F5 không mất, Reset DB tự xóa) ---
async function autoLoadStudents(){
      const savedData = localStorage.getItem('DRAFT_INVOICE_LIST');
      
      if (!savedData) {
          CURRENT_PREVIEW = [];
          renderPreview();
          return;
      }

      let drafts = JSON.parse(savedData);
      
      if(drafts.length === 0) {
          CURRENT_PREVIEW = [];
          renderPreview();
          return;
      }

      // Hiện loading
      const loadingElem = document.getElementById('sync-loading');
      if(loadingElem) loadingElem.style.display = 'block';

      let validDrafts = [];
      let isDbResetDetected = false; 

      for (let item of drafts) {
          try {
              let res = await fetch('api/get-student-info?mssv=' + item.mssv);
              let data = await res.json();
              
              if (data.status === 'success') {
                  
                  // 1. CHỈ PHÁT HIỆN RESET NẾU MẤT HÓA ĐƠN "ĐÃ PHÁT HÀNH"
                  // (Trình duyệt nhớ là "Đã phát hành" mà Database bảo "Chưa có gì" -> Reset DB)
                  if (item.isIssued === true && data.invoiceCount === 0) {
                      console.log("!!! PHÁT HIỆN DB RESET (Mất hóa đơn đã phát hành) !!!");
                      isDbResetDetected = true;
                      break; 
                  }

                  // 2. KIỂM TRA LỆCH TÊN
                  // (Reset DB xong tạo user mới trùng mã nhưng khác tên -> Bỏ)
                  let dbName = (data.fullName || "").trim().toLowerCase();
                  let draftName = (item.name || "").trim().toLowerCase();
                  if (draftName && dbName !== draftName) {
                       console.log("Lệch tên -> Bỏ qua: " + item.mssv);
                       continue; 
                  }

                  // 3. QUAN TRỌNG: Giữ nguyên ITEM (bao gồm cả seq)
                  validDrafts.push(item);
                  
              } else {
                  console.log("User không tồn tại -> Bỏ qua: " + item.mssv);
              }
          } catch (e) {
              console.error("Lỗi đồng bộ:", e);
              validDrafts.push(item); 
          }
      }

      // Xử lý kết quả
      if (isDbResetDetected) {
          CURRENT_PREVIEW = [];
          localStorage.removeItem('DRAFT_INVOICE_LIST');
          toast('Phát hiện dữ liệu cũ không khớp DB. Đã làm mới danh sách.');
      } else {
          CURRENT_PREVIEW = validDrafts;
          saveDraftToStorage(); 
      }
      
      if(loadingElem) loadingElem.style.display = 'none';
      renderPreview();
}
    
    function renderPreview(){
    const tbody = $('previewRows');
    if(CURRENT_PREVIEW.length === 0){
        tbody.innerHTML = '<tr><td colspan="9" class="muted" style="text-align:center; padding: 20px;">Không có dữ liệu.</td></tr>';
        return;
    }
    
    const today = new Date();
    const datePrefix = today.getFullYear() + String(today.getMonth() + 1).padStart(2, '0') + String(today.getDate()).padStart(2, '0');

    tbody.innerHTML = CURRENT_PREVIEW.map((r,i)=> {
        const info = detectStudentInfo(r.mssv, r.major);
        let totalMoney = 0;
        if(r.manualAmount != null && !isNaN(r.manualAmount)){
            totalMoney = r.manualAmount;
        } else {
            totalMoney = (r.tc || 0) * info.price;
        }

        // --- SỬA ĐOẠN NÀY ---
        // Nếu bản ghi cũ chưa có seq (do code cũ) thì tạm dùng i+1. 
        // Còn bản ghi mới sẽ luôn có r.seq
        const fixedSeq = r.seq || (i + 1); 
        
        // Tạo chuỗi 001, 002... dựa trên số cố định đó
        const seqStr = String(fixedSeq).padStart(3, '0'); 
        const invCode = `HD${datePrefix}${seqStr}`;
        // --------------------

        const isIssued = r.isIssued === true;
        const rowClass = isIssued ? 'row-issued' : '';
        const checkboxHtml = isIssued 
            ? `<input type="checkbox" disabled>` 
            : `<input type="checkbox" class="pv-sel" data-idx="${i}">`;
        
        const issuedBadge = isIssued ? '<span class="badge-issued">Đã phát hành</span>' : '';

        return `
          <tr class="${rowClass}">
            <td>${checkboxHtml}</td>
            <td><span style="font-family:monospace; font-weight:700; color:#4b5563; background:#f3f4f6; padding:2px 6px; border-radius:4px">${invCode}</span>${issuedBadge}</td>
            <td style="font-weight:500">${r.mssv}</td>
            <td>${r.name}</td>
            <td><span class="badge-gray">${info.course}</span></td>
            <td>${info.block}</td>
            <td>${formatVND(info.price)}</td>
            <td style="text-align:center">${r.tc}</td>
            <td class="amount-cell" style="color:var(--danger); font-weight:bold">${formatVND(totalMoney)} đ</td>
          </tr>`;
    }).join('');
    
    const all=$('previewSelectAll');
    if(all){ 
        all.checked=false; 
        all.onchange=()=>document.querySelectorAll('.pv-sel').forEach(c=>c.checked=all.checked); 
    }
}

    // ================================================================
    // 3. THÊM / SỬA / XÓA (CÓ LƯU STORAGE)
    // ================================================================
    
    function openCreateModal(){
      $('newMSSV').value=''; $('newName').value=''; $('newBlock').value=''; $('newTC').value='18'; $('newAmount').value=''; 
      $('mssv-status').textContent=''; 
      $('createModal').classList.add('active');
    }
    function closeCreateModal(){ $('createModal').classList.remove('active'); }

    function addNewInvoice(){
    const m = $('newMSSV').value; 
    const n = $('newName').value;
    const block = $('newBlock').value;
    const tcStr = $('newTC').value;
    
    if (!validateForm(m, n, tcStr)) return;

    const tc = parseInt(tcStr, 10);
    let manual = null;
    const rawAmt = $('newAmount').value.replace(/[^\d]/g,'');
    if(rawAmt !== '') manual = parseInt(rawAmt);
    
    // --- LOGIC MỚI: TÍNH SỐ THỨ TỰ (SEQ) CỐ ĐỊNH ---
    // 1. Tìm số seq lớn nhất trong danh sách hiện tại (nếu danh sách trống thì là 0)
    const maxSeq = CURRENT_PREVIEW.length > 0 
                   ? Math.max(...CURRENT_PREVIEW.map(item => item.seq || 0)) 
                   : 0;
    
    // 2. Số mới = Số lớn nhất + 1 (Không bao giờ bị trùng hay bị tụt lùi)
    const newSeq = maxSeq + 1;

    // 3. Lưu biến 'seq' vào đối tượng
    CURRENT_PREVIEW.push({
        mssv: m.trim(), 
        name: n.trim(), 
        major: block, 
        tc: tc, 
        manualAmount: manual, 
        isIssued: false,
        seq: newSeq // <--- LƯU LẠI SỐ NÀY
    });

    saveDraftToStorage();
    renderPreview();
    closeCreateModal();
    toast('Đã thêm vào danh mục.');
}

    function openEditModalFromSelection(){
      const sel = document.querySelector('.pv-sel:checked');
      if(!sel){ alert('Vui lòng chọn 1 dòng để sửa.'); return; }
      const idx = parseInt(sel.dataset.idx, 10);
      const item = CURRENT_PREVIEW[idx];
      const info = detectStudentInfo(item.mssv, item.major);

      $('editRowIndex').value = idx;
      $('editMSSV').value = item.mssv;
      $('editName').value = item.name;
      $('editBlock').value = info.block;
      $('editTC').value = item.tc;
      $('editAmount').value = item.manualAmount ? formatVND(item.manualAmount) : '';
      $('editModal').classList.add('active');
    }
    function closeEditModal(){ $('editModal').classList.remove('active'); }

    function applyEdit(){
        const idx = parseInt($('editRowIndex').value);
        if(idx >= 0 && idx < CURRENT_PREVIEW.length){
            const m = $('editMSSV').value;
            const n = $('editName').value;
            const block = $('editBlock').value;
            const tcStr = $('editTC').value;
            
            if (!validateForm(m, n, tcStr)) return;
            
            const tc = parseInt(tcStr, 10);
            let manual = null;
            const rawAmt = $('editAmount').value.replace(/[^\d]/g,'');
            if(rawAmt !== '') manual = parseInt(rawAmt);

            CURRENT_PREVIEW[idx] = {
                ...CURRENT_PREVIEW[idx],
                mssv: m.trim(), name: n.trim(), major: block, tc: tc, manualAmount: manual
            };
            saveDraftToStorage();
            renderPreview();
            closeEditModal();
            toast('Đã cập nhật thông tin.');
        }
    }

    function deleteSelectedRows(){
      const sel=[...document.querySelectorAll('.pv-sel')].filter(c=>c.checked).map(c=>parseInt(c.dataset.idx,10)).sort((a,b)=>b-a);
      if(!sel.length){ alert('Hãy chọn dòng để xóa.'); return; }
      if(confirm('Bạn có chắc muốn xóa các dòng đã chọn?')){
          sel.forEach(idx=>{ if(idx>=0 && idx<CURRENT_PREVIEW.length) CURRENT_PREVIEW.splice(idx,1); });
          saveDraftToStorage();
          renderPreview();
          toast('Đã xóa dòng đã chọn.');
      }
    }

    // ================================================================
    // 4. XÁC NHẬN & PHÁT HÀNH
    // ================================================================
    function openConfirmIssueModal() {
        const sel = [...document.querySelectorAll('.pv-sel')].filter(c => c.checked);
        if (!sel.length) { alert('Vui lòng chọn ít nhất 1 sinh viên để phát hành hóa đơn.'); return; }
        
        let totalMoney = 0;
        sel.forEach(c => {
            const i = parseInt(c.dataset.idx, 10);
            const item = CURRENT_PREVIEW[i];
            const info = detectStudentInfo(item.mssv, item.major);
            let amount = (item.manualAmount != null) ? item.manualAmount : ((item.tc || 0) * info.price);
            totalMoney += amount;
        });

        $('conf-count').textContent = sel.length + ' sinh viên';
        $('conf-term').textContent = $('term').value;
        $('conf-total').textContent = formatVND(totalMoney) + ' đ';
        $('confirmIssueModal').classList.add('active');
    }
    function closeConfirmIssueModal() { $('confirmIssueModal').classList.remove('active'); }

    // === HÀM LƯU HÓA ĐƠN VÀO DB (CẬP NHẬT TRẠNG THÁI IN MỜ) ===
    function processSaveToDB(){
        const checkboxes = document.querySelectorAll('.pv-sel:checked');
        const selectedIndices = [];
        checkboxes.forEach(cb => selectedIndices.push(parseInt(cb.dataset.idx)));

        const term = $('term').value;
        const dataToSend = selectedIndices.map(idx => {
            const item = CURRENT_PREVIEW[idx]; 
            const info = detectStudentInfo(item.mssv, item.major);
            let finalAmount = (item.manualAmount != null) ? item.manualAmount : ((item.tc || 0) * info.price);
            return { mssv: item.realId || item.mssv, name: item.name, tc: item.tc, amount: finalAmount, term: term };
        });

        fetch('api/create-invoice', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(dataToSend)
        })
        .then(response => {
            if (!response.ok && response.status !== 404) throw new Error('HTTP ' + response.status);
            return response.status === 404 ? {status:'success'} : response.json();
        })
        .then(data => {
            closeConfirmIssueModal(); 
            selectedIndices.forEach(idx => {
                if(CURRENT_PREVIEW[idx]) {
                    CURRENT_PREVIEW[idx].isIssued = true;
                }
            });
            saveDraftToStorage();
            renderPreview();
            showInvoiceModal(dataToSend, term);
        })
        .catch((error) => {
            console.error('Lỗi kết nối:', error);
            closeConfirmIssueModal();
            showInvoiceModal(dataToSend, term);
        });
    }

    // ================================================================
    // 5. IN BIÊN LAI & TIỆN ÍCH
    // ================================================================
    function showInvoiceModal(dataList, term){
      const total = dataList.reduce((sum, item) => sum + item.amount, 0);
      $('invoice-total').textContent=formatVND(total)+' đ';
      $('invoice-date').textContent=new Date().toLocaleString('vi-VN');
      $('invoice-term').textContent = term;
      $('inv-code').textContent = 'HD' + Date.now().toString().slice(-8);
      $('invoiceModal').classList.add('active');
    }
    function closeInvoiceModal(){ $('invoiceModal').classList.remove('active'); }
    function printAndReload() { window.print(); }
    
    function showImportPanel(){ const p = $('importPanel'); p.style.display = (p.style.display==='none' || p.style.display==='') ? 'block' : 'none'; }
    function downloadTemplate(){ alert('Đang tải file mẫu...'); }
    function importExcel(){ alert('Chức năng đang phát triển...'); }

    // --- CHART ---
    const STATUS_DATA={"HK1/2024-2025":{paid:70,unpaid:25,overdue:5},"HK2/2024-2025":{paid:62,unpaid:30,overdue:8}};
    function renderStatusChart(){
      const svg = $('statusDonut'); const legend = $('statusLegend');
      if(!svg || !legend) return;
      const d = STATUS_DATA[$('termChartSelect').value];
      const total = d.paid + d.unpaid + d.overdue;
      const pctPaid = Math.round((d.paid / total) * 100);
      const r = 80, full = 2*Math.PI*r;
      const segPaid = full * (d.paid/total);
      const segUn = full * (d.unpaid/total);
      const segOv = full * (d.overdue/total);
      
      svg.innerHTML = `
        <circle cx="100" cy="100" r="${r}" fill="none" stroke="#e5e7eb" stroke-width="40" transform="rotate(-90 100 100)"></circle>
        <circle cx="100" cy="100" r="${r}" fill="none" stroke="#10b981" stroke-width="40" stroke-dasharray="${segPaid} ${full}" transform="rotate(-90 100 100)"></circle>
        <circle cx="100" cy="100" r="${r}" fill="none" stroke="#f59e0b" stroke-width="40" stroke-dasharray="${segUn} ${full}" transform="rotate(${(d.paid/total)*360-90} 100 100)"></circle>
        <circle cx="100" cy="100" r="${r}" fill="none" stroke="#ef4444" stroke-width="40" stroke-dasharray="${segOv} ${full}" transform="rotate(${((d.paid+d.unpaid)/total)*360-90} 100 100)"></circle>
        <text x="100" y="100" text-anchor="middle" dominant-baseline="central" style="font-weight:700;font-size:28px;fill:#0f172a">${pctPaid}%</text>
        <text x="100" y="122" text-anchor="middle" style="font-size:13px;fill:#334155">Đã nộp</text>
      `;
      legend.innerHTML = `<div style="display:flex;gap:8px"><span style="width:12px;height:12px;background:#10b981;border-radius:4px"></span>Đã nộp: ${d.paid}</div><div style="display:flex;gap:8px"><span style="width:12px;height:12px;background:#f59e0b;border-radius:4px"></span>Chưa nộp: ${d.unpaid}</div><div style="display:flex;gap:8px"><span style="width:12px;height:12px;background:#ef4444;border-radius:4px"></span>Quá hạn: ${d.overdue}</div>`;
    }

    // ================================================================
    // 6. MAIN - KHỞI CHẠY
    // ================================================================
    (function main() {
        const hash = window.location.hash.substring(1); 
        if(hash && $(hash)){
            activateTab(hash);
        } else {
            activateTab('dashboard');
        }
        autoLoadStudents(); 
        renderStatusChart();
    })();

    // ================================================================
    // 7. TỰ ĐỘNG LẤY THÔNG TIN SINH VIÊN (TỪ API)
    // ================================================================
    function autoFillStudentInfo() {
    var mssvInput = document.getElementById('newMSSV');
    var mssv = mssvInput.value.trim();
    var statusLabel = document.getElementById('mssv-status');
    var nameInput = document.getElementById('newName');
    var blockSelect = document.getElementById('newBlock');

    if (!mssv) {
        statusLabel.textContent = "";
        return;
    }

    statusLabel.textContent = "⏳ Đang kiểm tra hệ thống...";
    statusLabel.style.color = "#d97706";

    fetch('api/get-student-info?mssv=' + mssv)
        .then(function(response) {
            return response.json();
        })
        .then(function(data) {
            console.log("DEBUG get-student-info:", data); // để m xem thử trên console, không sao

            if (data.status === 'success') {
                // Gán tên sinh viên
                nameInput.value = data.fullName || "";

                // Lấy khối ngành từ API
                var block = (data.block || "").trim();

                // Nếu API chưa có block thì tạm thời gán Kinh tế cho đỡ trống
                if (!block) {
                    block = "Kinh tế";
                }

                // Gán khối ngành lên select
                blockSelect.value = block;

                statusLabel.innerHTML = "✅ Đã tìm thấy: <b>"
                    + (data.fullName || "") + "</b> (" + (data.class || "") + ")";
                statusLabel.style.color = "#16a34a";
            } else {
                statusLabel.innerHTML = "❌ " + (data.message || "Không tìm thấy sinh viên");
                statusLabel.style.color = "#dc2626";
                nameInput.value = "";
            }
        })
        .catch(function(err) {
            console.error(err);
            statusLabel.textContent = "⚠ Lỗi kết nối Server!";
            statusLabel.style.color = "red";
        });
}

</script>
</body>
</html>