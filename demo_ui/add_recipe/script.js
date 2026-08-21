const CATEGORIES = HuongVi.loadCategories();

let selectedCategoryIndex = 0;
let selectedImage = null;

// Auto-format ingredients
document.getElementById('ingredients').addEventListener('input', function(e) {
  const val = this.value;
  if (val === '') {
    this.value = '• ';
    this.selectionStart = this.selectionEnd = 2;
    return;
  }
  if (val.endsWith('\n')) {
    this.value = val + '• ';
  }
});

// Auto-format instructions
document.getElementById('instructions').addEventListener('input', function(e) {
  const val = this.value;
  if (val === '') {
    this.value = '1. ';
    this.selectionStart = this.selectionEnd = 3;
    return;
  }
  if (val.endsWith('\n')) {
    const count = (val.match(/\n/g) || []).length;
    this.value = val + (count + 1) + '. ';
  }
});

// Init ingredients/instructions with prefix
document.getElementById('ingredients').value = '• ';
document.getElementById('instructions').value = '1. ';

// Render categories
function renderCategories() {
  const wrap = document.getElementById('categoryWrap');
  if (CATEGORIES.length === 0) {
    wrap.innerHTML = '<p>Chưa có phân loại nào. Hãy thêm ở trang Hồ Sơ.</p>';
    return;
  }
  wrap.innerHTML = CATEGORIES.map((cat, i) => `
    <div class="cat-chip ${i === selectedCategoryIndex ? 'active' : ''}" onclick="selectCat(${i})">
      ${cat.icon} ${cat.name}
    </div>
  `).join('');
}

function selectCat(index) {
  selectedCategoryIndex = index;
  renderCategories();
}

// Image picker simulation
function pickImage() {
  // In a real scenario this would open a file picker
  // For demo, use a sample image
  const sampleImages = [
    'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=600&h=400&fit=crop',
    'https://images.unsplash.com/photo-1476224203421-9ac39bcb3327?w=600&h=400&fit=crop',
    'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=600&h=400&fit=crop',
  ];
  selectedImage = sampleImages[Math.floor(Math.random() * sampleImages.length)];

  const preview = document.getElementById('uploadPreview');
  const placeholder = document.getElementById('uploadPlaceholder');
  preview.src = selectedImage;
  preview.style.display = 'block';
  placeholder.style.display = 'none';
}

// Save
function saveRecipe() {
  const name = document.getElementById('recipeName').value.trim();
  if (!name) {
    showToast("Vui lòng điền tên món ăn!", true);
    return;
  }
  if (!selectedImage) {
    showToast("Vui lòng chọn ảnh món ăn!", true);
    return;
  }

  // Simulate saving
  const btn = document.getElementById('saveBtn');
  const btnText = document.getElementById('saveBtnText');
  btnText.textContent = '⏳ Đang lưu...';
  btn.disabled = true;

  setTimeout(() => {
    showToast("Đã lưu công thức thành công! 🎉", false);
    setTimeout(() => {
      window.location.href = '../home/index.html';
    }, 1500);
  }, 800);
}

renderCategories();
