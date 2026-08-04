<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>Hệ thống Quản lý Học phí – Đăng nhập</title>
  <link rel="icon" href="data:;base64,iVBORw0KGgo=">
  <style>
    :root{
      --bg1:#8b1d1d; --bg2:#b12a2a;
      --card:#ffffff; --text:#0f172a; --muted:#6b7280;
      --primary:#b91c1c; --primary-hover:#9f1818;
      --shadow:0 20px 60px rgba(0,0,0,.25);
      --radius:18px;
    }
    *{box-sizing:border-box}
    /* --- SỬA ĐOẠN NÀY --- */
    html, body {
      height: 100%;
      margin: 0; 
      padding: 0;
    }
    
    body {
      font-family: system-ui, -apple-system, Segoe UI, Roboto, Helvetica, Arial;
      background: radial-gradient(1200px 800px at 50% -200px, #c24141 0%, var(--bg2) 35%, var(--bg1) 100%);
      color: var(--text);
      
      /* CẤU HÌNH FLEXBOX ĐỂ CĂN GIỮA */
      display: flex;
      flex-direction: column;
      align-items: center;     /* Căn giữa theo chiều ngang */
      justify-content: center; /* Căn giữa theo chiều dọc */
      
      /* Quan trọng: Đảm bảo body luôn cao bằng màn hình */
      min-height: 100vh; 
      padding-top: 5vh; 
    }
    .card{
      width:100%; max-width:540px; background:var(--card); border-radius:var(--radius);
      box-shadow:var(--shadow); padding:34px 38px 32px; position:relative;
    }
    .logo-wrap{
      width:92px; height:92px; border-radius:999px; background:#c53030; color:#fff;
      display:flex; align-items:center; justify-content:center; font-weight:800; font-size:28px;
      box-shadow:0 10px 30px rgba(197,48,48,.45); position:absolute; left:50%; transform:translateX(-50%); top:-46px;
    }
    h1{margin:48px 0 6px; text-align:center; font-size:22px}
    .sub{margin:0 0 24px; text-align:center; color:var(--muted); font-size:14px}
    .form-group{margin-bottom:12px}
    label{display:block; font-size:13px; color:#334155; margin-bottom:6px}
    input[type="text"], input[type="password"]{
      width:100%; padding:12px 14px; border:1px solid #e5e7eb; border-radius:12px; outline:none;
      font-size:15px; background:#fff;
    }
    input:focus{border-color:#ef4444; box-shadow:0 0 0 4px rgba(239,68,68,.12)}
    .btn{
      width:100%; border:none; padding:12px 16px; border-radius:12px; cursor:pointer;
      background:var(--primary); color:#fff; font-weight:700; font-size:15px;
    }
    .btn:hover{background:var(--primary-hover)}
    .hint{margin-top:10px; font-size:12px; color:var(--muted); text-align:center}
    .row{display:flex; align-items:center; justify-content:space-between; gap:10px}
    .remember{display:flex; align-items:center; gap:8px; color:#374151; font-size:14px}
    .error{margin:8px 0 0; color:#b91c1c; font-size:13px; min-height:18px; text-align: center;}
    .footer{margin-top:14px; text-align:center; font-size:12px; color:#9ca3af}
    /* CSS Modal Quên Mật Khẩu */
.modal-overlay {
    display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%;
    background: rgba(0,0,0,0.5); z-index: 1000; align-items: center; justify-content: center;
}
.modal-overlay.active { display: flex; }
.modal-box {
    background: #fff; padding: 24px; border-radius: 12px; width: 90%; max-width: 400px;
    box-shadow: 0 10px 25px rgba(0,0,0,0.2); position: relative;
}
.modal-title { font-size: 18px; font-weight: bold; margin-bottom: 16px; color: #b91c1c; text-align: center; }
.close-btn { position: absolute; top: 10px; right: 15px; cursor: pointer; font-size: 24px; color: #999; }
.form-input { width: 100%; padding: 10px; margin-bottom: 12px; border: 1px solid #ddd; border-radius: 8px; box-sizing: border-box; }
/* ============================================================
   MOBILE RESPONSIVE (Dán đoạn này vào cuối thẻ style)
   ============================================================ */
@media (max-width: 600px) {
    
    /* 1. Căn chỉnh khung nền */
    body {
        padding: 16px; 
        display: flex;       /* Dùng flex để căn giữa */
        flex-direction: column;
        justify-content: center;
        min-height: 100vh;   /* Đảm bảo full chiều cao */
    }

    /* 2. Thẻ Card (Hộp đăng nhập) */
    .card {
        margin-top: 50px;    /* Đẩy xuống dưới 1 chút để Logo không bị cắt cụt */
        padding: 40px 24px 24px; /* Giảm padding trái phải cho rộng chỗ nhập */
        width: 100%;         /* Chiếm hết chiều ngang điện thoại */
        border-radius: 16px; /* Bo góc ít hơn xíu cho hợp mobile */
    }

    /* 3. Logo (Thu nhỏ lại cho cân đối) */
    .logo-wrap {
        width: 72px;         /* Nhỏ hơn PC (92px) */
        height: 72px;
        top: -36px;          /* Một nửa của height để nằm chính giữa viền */
        font-size: 20px;     /* Chữ PTIT nhỏ lại */
        border: 4px solid #fff; /* Thêm viền trắng mỏng cho nổi trên nền đỏ */
    }

    /* 4. Tiêu đề */
    h1 {
        margin-top: 25px;    /* Kéo gần lại logo hơn */
        font-size: 19px;     /* Chữ bé lại chút để không bị xuống dòng */
    }
    .sub {
        margin-bottom: 20px;
    }

    /* 5. Ô nhập liệu (Input) */
    input[type="text"], input[type="password"] {
        padding: 14px 16px;  /* Cao hơn để ngón tay dễ chạm */
        font-size: 16px;     /* Chữ to rõ ràng */
    }

    /* 6. Nút bấm (Quan trọng nhất trên Mobile) */
    .btn {
        padding: 15px;       /* Nút to ra */
        font-size: 16px;
        margin-top: 10px;
    }

    /* 7. Modal Quên mật khẩu (Tràn màn hình cho dễ nhập) */
    .modal-box {
        width: 95%;          /* Chiếm 95% màn hình */
        padding: 20px;
    }
    
    /* 8. Footer */
    .footer {
        font-size: 11px;
        opacity: 0.8;
    }
}
  </style>
</head>
<body>
  <%
      String action = request.getParameter("action");
      if ("logout".equals(action)) {
          session.invalidate(); // Xóa session server
          // Redirect lại chính trang này để xóa tham số ?action=logout trên URL cho đẹp
          response.sendRedirect("index.jsp"); 
          return;
      }
  %>

  <div class="card">
    <div class="logo-wrap">PTIT</div>
    <h1>HỆ THỐNG QUẢN LÝ HỌC PHÍ</h1>
    <p class="sub">Đăng nhập</p>

    <div class="form-group">
      <label for="username">Tên đăng nhập</label>
      <input id="username" type="text" placeholder="" autocomplete="username">
    </div>
    <div class="form-group">
      <label for="password">Mật khẩu</label>
      <input id="password" type="password" placeholder="" autocomplete="current-password">
    </div>

    <div class="row" style="margin:8px 0 14px">
      <label class="remember"><input id="remember" type="checkbox"> Ghi nhớ</label>
      <a href="#" onclick="openForgotModal(); return false;" 
   style="font-size:13px;color:#ef4444;text-decoration:none">Quên mật khẩu?</a>
    </div>

    <button class="btn" onclick="login()">Đăng nhập</button>
    
    <div id="err" class="error"></div>
    
    <div class="footer">© PTIT – Demo nội bộ môn Lập trình Web</div>
  </div>

  <script>
  /* <![CDATA[ */
    // Hàm hiển thị lỗi (Giữ nguyên style thông báo)
    function showError(msg){ 
        const el = document.getElementById('err'); 
        el.textContent = msg||''; 
        el.style.color = '#b91c1c'; // Màu đỏ của giao diện cũ
    }

    // Kiểm tra thông báo từ trang khác (ví dụ sau khi đổi mật khẩu thành công)
    window.onload = function() {
        const msg = localStorage.getItem('FLASH_LOGIN_MSG');
        if(msg) {
            const el = document.getElementById('err');
            el.textContent = msg;
            el.style.color = 'green'; // Màu xanh báo thành công
            localStorage.removeItem('FLASH_LOGIN_MSG');
        }
        
        // Giữ logic nhớ tài khoản cũ (nếu muốn)
        try{
            const last = JSON.parse(localStorage.getItem('LAST_LOGIN')||'null');
            if(last && last.remember){ 
                document.getElementById('username').value = last.username||''; 
                document.getElementById('remember').checked = true; 
            }
        }catch(e){}
    };

    // Hỗ trợ nhấn Enter
    document.getElementById('password').addEventListener('keydown', function(e) { if(e.key==='Enter') login(); });
    document.getElementById('username').addEventListener('keydown', function(e) { if(e.key==='Enter') login(); });

    function login(){
      showError(''); // Xóa lỗi cũ
      const u = (document.getElementById('username').value||'').trim();
      const p = document.getElementById('password').value||'';
      const remember = document.getElementById('remember').checked;

      if(!u || !p){ showError('Vui lòng nhập đầy đủ tài khoản và mật khẩu.'); return; }

      // GỌI API LOGIN (BACKEND JAVA)
      fetch('api/login', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ username: u, password: p })
      })
      .then(function(response) {
          if (!response.ok) throw new Error('Lỗi kết nối Server');
          return response.json();
      })
      .then(function(data) {
          if (data.status === 'success') {
              // Lưu trạng thái "Ghi nhớ" nếu user chọn
              if(remember) {
                  localStorage.setItem('LAST_LOGIN', JSON.stringify({username:u, remember:true}));
              } else {
                  localStorage.removeItem('LAST_LOGIN');
              }

              // Đăng nhập thành công -> Chuyển trang theo role server trả về
              window.location.href = data.redirect;
          } else {
              // Đăng nhập thất bại -> Hiện lỗi
              showError(data.message);
          }
      })
      .catch(function(error) {
          console.error('Lỗi:', error);
          showError('Không thể kết nối đến máy chủ. Vui lòng thử lại.');
      });
    }
    // Hàm mở Modal
function openForgotModal() {
    document.getElementById('forgotModal').classList.add('active');
}

// Hàm đóng Modal
function closeForgotModal() {
    document.getElementById('forgotModal').classList.remove('active');
}

// Hàm gửi dữ liệu đi xử lý
function submitForgotPassword() {
    const u = document.getElementById('f-username').value.trim();
    const e = document.getElementById('f-email').value.trim();
    
    if(!u || !e) {
        alert("Vui lòng nhập đầy đủ Mã SV và Email!");
        return;
    }
    
    // Gọi API Java
    fetch('api/forgot-password', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ username: u, email: e }) 
    })
    .then(res => res.json())
    .then(data => {
        if(data.status === 'success') {
            alert("✅ " + data.message);
            closeForgotModal();
        } else {
            alert("❌ " + data.message);
        }
    })
    .catch(err => {
        console.error(err);
        alert("Lỗi kết nối Server!");
    });
}
  /* ]]> */
  </script>
  <div id="forgotModal" class="modal-overlay">
    <div class="modal-box">
        <span class="close-btn" onclick="closeForgotModal()">&times;</span>
        <div class="modal-title">Khôi phục mật khẩu</div>
        <p style="font-size: 13px; color: #666; margin-bottom: 15px;">
            Nhập <b>Mã sinh viên</b> và <b>Email</b> đã đăng ký để xác minh.
        </p>
        
        <label style="font-size:13px; font-weight:bold">Tên đăng nhập (Mã SV)</label>
        <input id="f-username" class="form-input" placeholder="Ví dụ: B21DCCN001">
        
        <label style="font-size:13px; font-weight:bold">Email đăng ký</label>
        <input id="f-email" class="form-input" placeholder="Ví dụ: sv@ptit.edu.vn">
        
        <button class="btn" onclick="submitForgotPassword()">Xác minh & Đặt lại mật khẩu</button>
    </div>
</div>
</body>
</html>