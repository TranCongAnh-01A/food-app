// ===== HƯƠNG VỊ APP — toast dùng chung =====
// Cần có <div class="toast-container" id="toastContainer"></div> trên trang.
function showToast(message, isError) {
  const container = document.getElementById('toastContainer');
  if (!container) return;
  const icon = isError ? 'error' : 'check_circle';
  const toast = document.createElement('div');
  toast.className = `app-toast ${isError ? 'error' : 'success'}`;
  toast.innerHTML = `<span class="material-symbols-outlined">${icon}</span>${message}`;
  toast.onclick = () => toast.remove();
  container.appendChild(toast);
  setTimeout(() => { if (toast.parentNode) toast.remove(); }, 3000);
}
