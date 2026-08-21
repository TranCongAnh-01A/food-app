// ===== LOAD DATA =====
const recipe = JSON.parse(sessionStorage.getItem('currentRecipe'));

if (!recipe) {
  window.location.href = '../home/index.html';
}

const DIFFICULTIES = ['🌱 Dễ', '🌿 Trung bình', '🌳 Khó'];

let tempRating = recipe ? recipe.rating : 0;
let tempDiff = recipe ? (recipe.difficulty === 'Chưa rõ' ? '🌱 Dễ' : recipe.difficulty) : '🌱 Dễ';

// ===== RENDER =====
function init() {
  if (!recipe) return;

  // Hero image
  document.getElementById('heroImage').style.backgroundImage = `url('${recipe.image}')`;

  // Title
  document.getElementById('recipeTitle').textContent = recipe.name;

  // Stats
  document.getElementById('statsRow').innerHTML = `
    <div class="stat-item">
      <span class="material-symbols-outlined">eco</span>
      <div class="stat-label">Độ khó</div>
      <div class="stat-value">${recipe.difficulty}</div>
    </div>
    <div class="stat-item">
      <span class="material-symbols-outlined">landscape</span>
      <div class="stat-label">Đánh giá</div>
      <div class="stat-value">${HuongVi.stoneRow(recipe.rating)}</div>
    </div>
    <div class="stat-item">
      <span class="material-symbols-outlined">restaurant</span>
      <div class="stat-label">Đã nấu</div>
      <div class="stat-value">${recipe.cookCount || 0} lần</div>
    </div>
  `;

  // Ingredients
  if (recipe.ingredients && recipe.ingredients.length > 0) {
    document.getElementById('ingredientsSection').innerHTML = `
      <div class="detail-section-title">🥬 Nguyên liệu</div>
      ${recipe.ingredients.map(item => `
        <div class="ingredient-item">
          <span class="ingredient-bullet">• </span>
          <span class="ingredient-text">${item}</span>
        </div>
      `).join('')}
    `;
  }

  // Instructions
  if (recipe.instructions && recipe.instructions.length > 0) {
    document.getElementById('instructionsSection').innerHTML = `
      <div class="detail-section-title">🍳 Cách chế biến</div>
      ${recipe.instructions.map((step, i) => `
        <div class="instruction-item">
          <div class="instruction-num">${i + 1}</div>
          <div class="instruction-text">${step}</div>
        </div>
      `).join('')}
    `;
  }

  // Notes
  if (recipe.notes && recipe.notes.trim()) {
    document.getElementById('notesSection').innerHTML = `
      <div class="detail-section-title">📝 Ghi chú rút kinh nghiệm</div>
      <div class="notes-box">${recipe.notes}</div>
    `;
  }

  // Delete message
  document.getElementById('deleteMsg').textContent =
    `Bạn có chắc chắn muốn xóa '${recipe.name}' không? Hành động này không thể hoàn tác.`;

  // Review notes
  document.getElementById('reviewNotes').value = recipe.notes || '';

  renderStars();
  renderDifficulty();
}

// ===== REVIEW SHEET =====
function openReviewSheet() {
  document.getElementById('sheetOverlay').classList.add('active');
  document.getElementById('reviewSheet').classList.add('active');
}

function closeReviewSheet() {
  document.getElementById('sheetOverlay').classList.remove('active');
  document.getElementById('reviewSheet').classList.remove('active');
}

function renderStars() {
  document.getElementById('starsRow').innerHTML = HuongVi.stonePicker(tempRating, 5, 'setRating');
}

function setRating(r) {
  tempRating = r;
  renderStars();
}

function renderDifficulty() {
  document.getElementById('diffRow').innerHTML = DIFFICULTIES.map(d => `
    <div class="diff-chip ${tempDiff === d ? 'active' : ''}" onclick="setDiff('${d}')">${d}</div>
  `).join('');
}

function setDiff(d) {
  tempDiff = d;
  renderDifficulty();
}

function submitReview() {
  closeReviewSheet();
  showToast("Đã lưu đánh giá! Chúc mừng bạn đã hoàn thành món ăn!", false);
}

// ===== ACTIONS =====
function editRecipe() {
  sessionStorage.setItem('editRecipe', JSON.stringify(recipe));
  window.location.href = '../add_recipe/index.html';
}

function deleteRecipe() {
  new bootstrap.Modal(document.getElementById('deleteModal')).show();
}

function confirmDelete() {
  bootstrap.Modal.getInstance(document.getElementById('deleteModal')).hide();
  showToast("Đã xóa công thức", true);
  setTimeout(() => { window.location.href = '../home/index.html'; }, 1500);
}

init();
