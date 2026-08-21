// ===== STATE & DATA =====
let isLoggedIn = false;
const userEmail = "nangtho@gmail.com";

let categories = HuongVi.loadCategories();

// ===== RENDER =====
function renderSyncSection() {
  const card = document.getElementById('syncCard');
  if (!isLoggedIn) {
    card.innerHTML = `
      <div class="d-flex gap-3 align-items-center">
        <div class="sync-status-icon">
          <span class="material-symbols-outlined" style="color:var(--terracotta)">cloud_off</span>
        </div>
        <div>
          <div class="sync-title">Chưa kết nối Google Drive</div>
          <div class="sync-desc mt-1">Liên kết để sao lưu dữ liệu an toàn</div>
        </div>
      </div>
      <div class="btn-outline-profile mt-3" onclick="toggleLogin()">
        <span class="material-symbols-outlined" style="font-size:18px">link</span>
        Liên Kết Tài Khoản Google
      </div>
    `;
  } else {
    card.innerHTML = `
      <div class="d-flex gap-3 align-items-center">
        <div class="sync-status-icon">
          <span class="material-symbols-outlined" style="color:var(--terracotta)">cloud_done</span>
        </div>
        <div>
          <div class="sync-title">Google Drive Đã Kết Nối</div>
          <div class="sync-desc mt-1">${userEmail}</div>
        </div>
      </div>
      <div class="d-flex gap-2 mt-3">
        <div class="btn-accent-profile flex-grow-1" id="backupBtn" onclick="doBackup()">
          Tải Lên (Backup)
        </div>
        <div class="btn-outline-profile flex-grow-1" onclick="showRestoreModal()">
          Khôi Phục (Restore)
        </div>
      </div>
    `;
  }
}

function renderCategories() {
  const list = document.getElementById('categoryList');
  list.innerHTML = categories.map((cat, i) => `
    <div class="cat-item">
      <div class="d-flex align-items-center">
        <span style="font-size:22px">${cat.icon}</span>
        <span class="cat-name">${cat.name}</span>
      </div>
      ${cat.isFixed
        ? `<div class="cat-badge">Mặc định</div>`
        : `<div class="cat-delete" onclick="deleteCategory(${cat.id})"><span class="material-symbols-outlined">close</span></div>`
      }
    </div>
  `).join('');

  HuongVi.saveCategories(categories);
}

// ===== ACTIONS =====
function toggleLogin() {
  isLoggedIn = true;
  renderSyncSection();
  showToast("Đã liên kết tài khoản Google!", false);
}

function doBackup() {
  const btn = document.getElementById('backupBtn');
  btn.innerHTML = `<span class="spinner-border spinner-border-sm" role="status" aria-hidden="true"></span> Đang tải...`;

  setTimeout(() => {
    btn.innerHTML = `Tải Lên (Backup)`;
    showToast("Đã sao lưu dữ liệu thành công! ☁️", false);
  }, 1500);
}

function showRestoreModal() {
  new bootstrap.Modal(document.getElementById('restoreModal')).show();
}

function confirmRestore() {
  bootstrap.Modal.getInstance(document.getElementById('restoreModal')).hide();

  // Fake restoring
  const oldBody = document.body.innerHTML;
  document.body.innerHTML = `
    <div class="d-flex flex-column align-items-center justify-content-center" style="height:100vh">
      <div class="spinner-border" style="color:var(--terracotta);width:3rem;height:3rem"></div>
      <div class="mt-3" style="color:var(--oak);font-weight:700">Đang khôi phục dữ liệu...</div>
    </div>
  `;

  setTimeout(() => {
    document.body.innerHTML = oldBody;
    isLoggedIn = true;
    renderSyncSection();
    renderCategories();
    showToast("Khôi phục dữ liệu thành công! 🎉", false);
  }, 2000);
}

function deleteCategory(id) {
  categories = categories.filter(c => c.id !== id);
  renderCategories();
  showToast("Đã xóa phân loại", true);
}

// ===== ADD DIALOG =====
function showAddDialog() {
  document.getElementById('emojiInput').value = '';
  document.getElementById('catNameInput').value = '';
  document.getElementById('dialogOverlay').classList.add('active');
  document.getElementById('addDialog').classList.add('active');
}

function hideAddDialog() {
  document.getElementById('dialogOverlay').classList.remove('active');
  document.getElementById('addDialog').classList.remove('active');
}

function addCategory() {
  const emoji = document.getElementById('emojiInput').value.trim();
  const name = document.getElementById('catNameInput').value.trim();

  if (!emoji || !name) {
    showToast("Vui lòng nhập đủ thông tin!", true);
    return;
  }

  const newId = Math.max(...categories.map(c => c.id)) + 1;
  categories.push({ id: newId, name: name, icon: emoji, isFixed: false });

  hideAddDialog();
  renderCategories();
  showToast("Thêm phân loại thành công! ✨", false);
}

// INIT
renderSyncSection();
renderCategories();
