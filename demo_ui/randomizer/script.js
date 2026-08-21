// ===== DATA (dùng chung từ ../assets/data.js) =====
const CATEGORIES = HuongVi.loadCategories();
const RECIPES = HuongVi.loadRecipes();

// ===== STATE =====
let selectedFilterIndex = 0;
let isRevealed = false;
let isBusy = false;
let currentRecipe = null;

// ===== ELEMENTS =====
const cardInner = document.getElementById('cardInner');
const cardFront = document.getElementById('cardFront');
const tarotCard = document.getElementById('tarotCard');
const statusText = document.getElementById('statusText');
const actionButtons = document.getElementById('actionButtons');
const cardShadow = document.getElementById('cardShadow');
const rippleContainer = document.getElementById('rippleContainer');
const leafContainer = document.getElementById('leafContainer');

// ===== CATEGORY FILTER =====
function renderCategories() {
  const container = document.getElementById('categoryScroll');
  const allChip = `<div class="category-chip ${selectedFilterIndex===0?'active':''}" onclick="selectFilter(0)">
    <span class="chip-emoji">✨</span><span class="chip-label">Tất cả</span></div>`;
  const chips = CATEGORIES.map((cat,i) => `<div class="category-chip ${selectedFilterIndex===i+1?'active':''}" onclick="selectFilter(${i+1})">
    <span class="chip-emoji">${cat.icon}</span><span class="chip-label">${cat.name}</span></div>`).join('');
  container.innerHTML = allChip + chips;
}

function selectFilter(index) {
  selectedFilterIndex = index;
  renderCategories();
  if (isRevealed) drawAnother();
}

function getFilteredRecipes() {
  if (selectedFilterIndex === 0) return RECIPES;
  const cat = CATEGORIES[selectedFilterIndex - 1];
  return RECIPES.filter(r => r.categoryId === cat.id);
}

function getCategoryName(catId) {
  const c = CATEGORIES.find(x => x.id === catId);
  return c ? `${c.icon} ${c.name}` : "Khác";
}

// ===== CARD TAP HANDLER =====
async function handleCardTap() {
  if (isBusy || isRevealed) return;

  const validRecipes = getFilteredRecipes();
  if (validRecipes.length === 0) {
    statusText.textContent = "❌ Chưa có món ăn nào trong mục này!";
    return;
  }

  isBusy = true;
  currentRecipe = validRecipes[Math.floor(Math.random() * validRecipes.length)];

  // Build card front
  cardFront.innerHTML = `
    <img src="${currentRecipe.image}" class="card-front-img" onerror="this.style.background='var(--pebble-lightest)'">
    <div class="card-front-gradient"></div>
    <div class="card-front-content">
      <span class="card-front-badge">${getCategoryName(currentRecipe.categoryId)}</span>
      <div class="card-front-name">${currentRecipe.name}</div>
      <div class="card-front-info">
        <span>${currentRecipe.difficulty}</span>
        ${HuongVi.stoneRow(currentRecipe.rating)}
      </div>
    </div>
    <div class="card-front-border"></div>
  `;

  // Phase 1: rung nhẹ như mặt nước gợn sóng
  statusText.textContent = "🍃 Đang lắng nghe...";
  tarotCard.classList.add('shaking');
  await sleep(500);
  tarotCard.classList.remove('shaking');

  // Phase 2: chiếc lá rơi + gợn sóng lan ra
  createLeaf();
  createRipples();
  await sleep(700);

  // Phase 3: lật bài chậm, êm
  tarotCard.classList.add('no-float');
  cardInner.classList.add('flipped');
  await sleep(1100);

  // Phase 4: hiện kết quả
  cardShadow.classList.add('revealed');
  statusText.textContent = "🌸 Vũ trụ đã chọn cho bạn";
  actionButtons.classList.add('visible');
  isRevealed = true;
  isBusy = false;
}

async function drawAnother() {
  if (isBusy || !isRevealed) return;
  isBusy = true;

  actionButtons.classList.remove('visible');
  cardInner.classList.remove('flipped');
  cardShadow.classList.remove('revealed');
  tarotCard.classList.remove('no-float');

  await sleep(1100);
  isRevealed = false;
  isBusy = false;
  currentRecipe = null;
  statusText.textContent = "✦ Chạm vào lá bài ✦";
}

function viewRecipe() {
  if (currentRecipe) {
    sessionStorage.setItem('currentRecipe', JSON.stringify(currentRecipe));
    window.location.href = '../recipe_detail/index.html';
  }
}

// ===== EFFECTS =====
function createRipples() {
  rippleContainer.innerHTML = '';
  for (let i = 0; i < 3; i++) {
    const ring = document.createElement('div');
    ring.className = 'ripple';
    ring.style.cssText = `animation:rippleExpand 1.7s ${i * 0.35}s cubic-bezier(0.4,0,0.2,1) forwards;`;
    rippleContainer.appendChild(ring);
  }
}

function createLeaf() {
  leafContainer.innerHTML = '';
  const drift = (Math.random() * 60 - 30) + 'px';
  const rot = (Math.random() * 140 + 140) + 'deg';

  const leaf = document.createElement('div');
  leaf.className = 'leaf';
  leaf.style.cssText = `--drift:${drift};--rot:${rot};animation:leafFall 2.3s cubic-bezier(0.4,0,0.2,1) forwards;`;
  leafContainer.appendChild(leaf);
}

function sleep(ms) { return new Promise(r => setTimeout(r, ms)); }

// ===== INIT =====
renderCategories();
