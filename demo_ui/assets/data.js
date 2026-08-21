// ===== HƯƠNG VỊ APP — nguồn dữ liệu dùng chung cho cả 6 màn hình =====
// Thay cho việc mỗi trang tự khai báo lại CATEGORIES/RECIPES.
// Vẫn dùng sessionStorage làm bộ nhớ tạm (giữ nguyên vòng đời dữ liệu cũ):
// đọc nếu đã có, không thì dùng dữ liệu mẫu (seed).
(function (global) {
  const SEED_CATEGORIES = [
    { id: 1, name: "Nước uống", icon: "🍹", isFixed: true },
    { id: 2, name: "Đồ ngọt", icon: "🧁", isFixed: true },
    { id: 3, name: "Đồ mặn", icon: "🍲", isFixed: true },
    { id: 4, name: "Đồ chay", icon: "🥗", isFixed: false },
  ];

  const SEED_RECIPES = [
    {
      id: 1,
      name: "Trà đào cam sả",
      categoryId: 1,
      image: "https://images.unsplash.com/photo-1556679343-c7306c1976bc?w=600&h=400&fit=crop",
      rating: 5,
      cookCount: 3,
      difficulty: "🌱 Dễ",
      notes: "Lần sau cho thêm nhiều đào hơn",
      ingredients: ["2 túi trà", "1 quả cam", "2 cây sả", "Đường phèn", "Đá viên"],
      instructions: ["Đun nước sôi, ngâm trà 5 phút", "Cắt cam lát, đập dập sả", "Pha trà với đường phèn", "Cho cam sả và đá vào"]
    },
    {
      id: 2,
      name: "Bánh tiramisu",
      categoryId: 2,
      image: "https://images.unsplash.com/photo-1571877227200-a0d98ea607e9?w=600&h=400&fit=crop",
      rating: 4,
      cookCount: 1,
      difficulty: "🌿 Trung bình",
      notes: "",
      ingredients: ["200g mascarpone", "3 quả trứng", "Bánh ladyfinger", "Cà phê espresso", "Bột cacao"],
      instructions: ["Đánh trứng với đường", "Trộn mascarpone vào hỗn hợp trứng", "Nhúng ladyfinger vào cà phê", "Xếp lớp bánh và kem", "Rắc cacao lên trên"]
    },
    {
      id: 3,
      name: "Phở bò Hà Nội",
      categoryId: 3,
      image: "https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?w=600&h=400&fit=crop",
      rating: 5,
      cookCount: 7,
      difficulty: "🌳 Khó",
      notes: "Ninh xương 8 tiếng mới đủ ngọt nước",
      ingredients: ["1kg xương bò", "500g thịt bò", "Bánh phở", "Hành, gừng nướng", "Hoa hồi, quế, thảo quả", "Rau thơm, giá đỗ"],
      instructions: ["Ninh xương bò 8 tiếng", "Nướng hành gừng, cho vào nồi", "Thêm gia vị: hồi, quế, thảo quả", "Thái thịt bò mỏng", "Trụng bánh phở, xếp thịt lên", "Chan nước dùng nóng"]
    },
    {
      id: 4,
      name: "Matcha latte",
      categoryId: 1,
      image: "https://images.unsplash.com/photo-1536256263959-770b48d82b0a?w=600&h=400&fit=crop",
      rating: 3,
      cookCount: 5,
      difficulty: "🌱 Dễ",
      notes: "Dùng bột matcha loại tốt sẽ không bị đắng",
      ingredients: ["2g bột matcha", "200ml sữa tươi", "Đường", "Đá viên"],
      instructions: ["Rây bột matcha vào bát", "Thêm 30ml nước nóng 80°C", "Đánh đều bằng chasen", "Đổ sữa và đá vào ly", "Pour matcha lên trên"]
    },
    {
      id: 5,
      name: "Gỏi cuốn tôm thịt",
      categoryId: 3,
      image: "https://images.unsplash.com/photo-1562967916-eb82221dfb44?w=600&h=400&fit=crop",
      rating: 0,
      cookCount: 0,
      difficulty: "Chưa rõ",
      notes: "",
      ingredients: ["Bánh tráng", "Tôm luộc", "Thịt ba chỉ luộc", "Bún", "Rau sống, húng quế"],
      instructions: ["Luộc tôm và thịt", "Nhúng bánh tráng vào nước", "Xếp rau, bún, thịt, tôm lên", "Cuốn chặt tay", "Chấm với tương đậu phộng"]
    },
  ];

  function loadCategories() {
    const stored = sessionStorage.getItem('allCategories');
    return stored ? JSON.parse(stored) : SEED_CATEGORIES.map(c => ({ ...c }));
  }
  function loadRecipes() {
    const stored = sessionStorage.getItem('allRecipes');
    return stored ? JSON.parse(stored) : SEED_RECIPES.map(r => ({ ...r }));
  }
  function saveCategories(categories) {
    sessionStorage.setItem('allCategories', JSON.stringify(categories));
  }
  function saveRecipes(recipes) {
    sessionStorage.setItem('allRecipes', JSON.stringify(recipes));
  }

  global.HuongVi = Object.assign(global.HuongVi || {}, {
    loadCategories, loadRecipes, saveCategories, saveRecipes,
  });
})(window);
