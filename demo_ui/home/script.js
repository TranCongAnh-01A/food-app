// ===== DATA (dùng chung từ ../assets/data.js) =====
const CATEGORIES = HuongVi.loadCategories();
const RECIPES = HuongVi.loadRecipes();

// ===== STATE =====
let selectedCategoryIndex = 0;
let searchQuery = "";

// ===== RENDER FUNCTIONS =====
function getCategoryName(categoryId) {
  const cat = CATEGORIES.find(c => c.id === categoryId);
  return cat ? cat.name : "Khác";
}

function renderCategories() {
  const container = document.getElementById("categoryScroll");
  const allChip = `
    <div class="category-chip ${selectedCategoryIndex === 0 ? 'active' : ''}" onclick="selectCategory(0)">
      <span class="chip-emoji">✨</span>
      <span class="chip-label">Tất cả</span>
    </div>
  `;
  const chips = CATEGORIES.map((cat, i) => `
    <div class="category-chip ${selectedCategoryIndex === i + 1 ? 'active' : ''}" onclick="selectCategory(${i + 1})">
      <span class="chip-emoji">${cat.icon}</span>
      <span class="chip-label">${cat.name}</span>
    </div>
  `).join("");
  container.innerHTML = allChip + chips;
}

function renderRecipes() {
  const container = document.getElementById("recipeList");
  let filtered = [...RECIPES];

  // Filter by category
  if (selectedCategoryIndex > 0) {
    const selectedCat = CATEGORIES[selectedCategoryIndex - 1];
    filtered = filtered.filter(r => r.categoryId === selectedCat.id);
  }

  // Filter by search
  if (searchQuery) {
    filtered = filtered.filter(r => r.name.toLowerCase().includes(searchQuery.toLowerCase()));
  }

  if (filtered.length === 0) {
    container.innerHTML = `
      <div class="empty-state">
        <span class="material-symbols-outlined">restaurant_menu</span>
        <p>Chưa có công thức nào.\nHãy thêm món mới nhé! 🍳</p>
      </div>
    `;
    return;
  }

  container.innerHTML = filtered.map((recipe, i) => `
    <div class="ceramic-card zen-rise-in" style="animation-delay:${i * 0.08}s" onclick="openRecipe(${recipe.id})">
      <div class="recipe-img-wrapper">
        <img src="${recipe.image}" alt="${recipe.name}" class="recipe-img" onerror="this.parentElement.innerHTML='<div class=recipe-img-placeholder><span class=material-symbols-outlined>broken_image</span></div>'">
        <div class="bookmark-badge">
          <span class="material-symbols-outlined">bookmark</span>
        </div>
      </div>
      <div class="recipe-name">${recipe.name}</div>
      <div class="recipe-info">
        <div class="recipe-info-item">
          <span class="material-symbols-outlined icon-accent">local_offer</span>
          ${getCategoryName(recipe.categoryId)}
        </div>
        <div class="recipe-info-separator"></div>
        <div class="recipe-info-item">${recipe.difficulty}</div>
        <div class="recipe-info-separator"></div>
        <div class="recipe-info-item">${HuongVi.stoneRow(recipe.rating)}</div>
      </div>
    </div>
  `).join("");
}

// ===== EVENT HANDLERS =====
function selectCategory(index) {
  selectedCategoryIndex = index;
  renderCategories();
  renderRecipes();
}

function openRecipe(id) {
  const recipe = RECIPES.find(r => r.id === id);
  if (recipe) {
    sessionStorage.setItem('currentRecipe', JSON.stringify(recipe));
    window.location.href = '../recipe_detail/index.html';
  }
}

// ===== INIT =====
document.getElementById("searchInput").addEventListener("input", (e) => {
  searchQuery = e.target.value;
  renderRecipes();
});

renderCategories();
renderRecipes();
