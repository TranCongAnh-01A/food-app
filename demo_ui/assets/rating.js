// ===== HƯƠNG VỊ APP — "cụm đá xếp chồng" thay cho ngôi sao =====
(function (global) {
  const STONE_PATH = 'M1 8 C1 3 5 1 8 1 C11 1 15 3 15 8 C15 12 11 13 8 13 C5 13 1 12 1 8 Z';

  function stoneSVG(filled) {
    return `<svg class="stone ${filled ? 'filled' : 'empty'}" viewBox="0 0 16 14" xmlns="http://www.w3.org/2000/svg"><path d="${STONE_PATH}"></path></svg>`;
  }

  // Hiển thị đọc-only, dùng ở recipe card / mặt lá bài / stats.
  function stoneRow(rating, max) {
    max = max || 5;
    if (!rating || rating <= 0) {
      return `<span class="rating-empty-label">Chưa có</span>`;
    }
    let html = `<span class="stone-rating">`;
    for (let i = 1; i <= max; i++) html += stoneSVG(i <= rating);
    html += `</span>`;
    return html;
  }

  // Bộ chọn tương tác, dùng trong Bottom Sheet đánh giá.
  // onClickFn: tên hàm global sẽ được gọi với đối số (i) khi tap 1 viên đá.
  function stonePicker(rating, max, onClickFn) {
    max = max || 5;
    onClickFn = onClickFn || 'setRating';
    let html = `<span class="stone-rating interactive lg">`;
    for (let i = 1; i <= max; i++) {
      html += `<button class="stone-btn" style="background:none;border:none;padding:2px;line-height:0" onclick="${onClickFn}(${i})">${stoneSVG(i <= rating)}</button>`;
    }
    html += `</span>`;
    return html;
  }

  global.HuongVi = Object.assign(global.HuongVi || {}, {
    stoneRow, stonePicker,
  });
})(window);
