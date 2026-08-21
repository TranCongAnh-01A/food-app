// ===== HƯƠNG VỊ APP — bottom navigation dùng chung =====
// Mỗi trang chỉ cần: <div id="bottomNav" data-active="home"></div>
// rồi <script src="../assets/nav.js"></script> ngay sau đó.
(function () {
  const active = document.currentScript.dataset.active || '';

  const leftItems = [
    { key: 'home', href: '../home/index.html', icon: 'home' },
    { key: 'randomizer', href: '../randomizer/index.html', icon: 'casino' },
  ];
  const rightItems = [
    { key: 'favorites', href: '../favorites/index.html', icon: 'favorite' },
    { key: 'profile', href: '../profile/index.html', icon: 'person' },
  ];

  function renderItem(item) {
    const isActive = item.key === active;
    return `<a href="${isActive ? '#' : item.href}" class="nav-item${isActive ? ' active' : ''}">
      <span class="material-symbols-outlined">${item.icon}</span>
    </a>`;
  }

  const html = `
    <div class="bottom-nav-wrapper">
      <div class="bottom-nav">
        <div class="nav-half">${leftItems.map(renderItem).join('')}</div>
        <a href="../add_recipe/index.html" class="nav-add-btn">
          <span class="material-symbols-outlined">add</span>
        </a>
        <div class="nav-half">${rightItems.map(renderItem).join('')}</div>
      </div>
    </div>
  `;

  const mount = document.getElementById('bottomNav');
  if (mount) mount.outerHTML = html;
})();
