import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../backend/models/recipe.dart';
import '../../../backend/providers/app_providers.dart';
import '../../core_ui/theme/app_theme.dart';
import '../../core_ui/widgets/app_background.dart';
import '../../core_ui/widgets/zen_buttons.dart';
import '../../core_ui/utils/app_toast.dart';

class AddRecipeScreen extends ConsumerStatefulWidget {
  final Recipe? recipeToEdit;
  
  const AddRecipeScreen({Key? key, this.recipeToEdit}) : super(key: key);

  @override
  ConsumerState<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends ConsumerState<AddRecipeScreen> {
  int _selectedCategoryIndex = 0;
  
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ingredientsController = TextEditingController();
  final TextEditingController _instructionsController = TextEditingController();
  String? _imagePath;
  bool _isSaving = false;

  void _onIngredientsChanged(String text) {
    if (text.isEmpty) {
      _ingredientsController.value = const TextEditingValue(
        text: '• ',
        selection: TextSelection.collapsed(offset: 2),
      );
      return;
    }
    if (text.endsWith('\n')) {
      final newText = '$text• ';
      _ingredientsController.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: newText.length),
      );
    }
  }

  void _onInstructionsChanged(String text) {
    if (text.isEmpty) {
      _instructionsController.value = const TextEditingValue(
        text: '1. ',
        selection: TextSelection.collapsed(offset: 3),
      );
      return;
    }
    if (text.endsWith('\n')) {
      int count = '\n'.allMatches(text).length;
      final newText = '$text${count + 1}. ';
      _instructionsController.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: newText.length),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.recipeToEdit != null) {
      final recipe = widget.recipeToEdit!;
      _nameController.text = recipe.name;
      _ingredientsController.text = recipe.ingredients.map((e) => '• $e').join('\n');
      
      List<String> inst = [];
      for (int i = 0; i < recipe.instructions.length; i++) {
        inst.add('${i + 1}. ${recipe.instructions[i]}');
      }
      _instructionsController.text = inst.join('\n');
      _imagePath = recipe.imagePath;
      
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final categories = ref.read(categoriesProvider);
        final index = categories.indexWhere((c) => c.id == recipe.categoryId);
        if (index >= 0) {
          setState(() {
            _selectedCategoryIndex = index;
          });
        }
      });
    } else {
      _ingredientsController.text = '• ';
      _instructionsController.text = '1. ';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ingredientsController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      backgroundColor: Colors.transparent, 
      body: AppBackground(
        isActive: true,
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
                child: Row(
                  children: [
                    IconBtn(
                      icon: Symbols.arrow_back,
                      onTap: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          widget.recipeToEdit != null ? "Sửa Công Thức" : "Thêm Công Thức",
                          style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 20),
                        ),
                      ),
                    ),
                    const SizedBox(width: 40), 
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10).copyWith(bottom: 40),
                  children: [
                    // Upload Area
                    GestureDetector(
                      onTap: () async {
                        final imageService = ref.read(imageServiceProvider);
                        final path = await imageService.pickAndCropImage(context);
                        if (path != null) {
                          setState(() {
                            _imagePath = path;
                          });
                        }
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        height: 240,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceSoft,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(26),
                            topRight: Radius.circular(26),
                            bottomRight: Radius.circular(40),
                            bottomLeft: Radius.circular(26),
                          ),
                          border: _imagePath == null ? Border.all(
                            color: AppTheme.pebbleLight,
                            style: BorderStyle.solid, 
                            width: 2,
                          ) : null,
                          image: _imagePath != null 
                              ? DecorationImage(image: FileImage(File(_imagePath!)), fit: BoxFit.cover)
                              : null,
                        ),
                        child: _imagePath == null ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Symbols.photo_camera, size: 38, color: AppTheme.terracottaSoft),
                            const SizedBox(height: 12),
                            const Text("Tải ảnh món ăn lên", style: TextStyle(color: AppTheme.oak, fontWeight: FontWeight.w600, fontSize: 16)),
                            const SizedBox(height: 4),
                            Text("Chạm để chụp hoặc chọn ảnh", style: TextStyle(color: AppTheme.pebble, fontSize: 13)),
                          ],
                        ) : const SizedBox(),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // Tên món ăn
                    _buildLabel("Tên món ăn 🍲"),
                    _buildTextField(
                      controller: _nameController,
                      hint: "VD: Trứng rán bóng đêm...",
                    ),

                    const SizedBox(height: 22),
                    
                    // Nguyên liệu
                    _buildLabel("Nguyên liệu 🥬 (Mỗi món 1 dòng)"),
                    _buildTextField(
                      controller: _ingredientsController,
                      hint: "VD:\n• 2 quả trứng\n• 1 muỗng mắm...",
                      maxLines: 4,
                      onChanged: _onIngredientsChanged,
                    ),

                    const SizedBox(height: 22),

                    // Cách chế biến
                    _buildLabel("Cách chế biến 🍳 (Mỗi bước 1 dòng)"),
                    _buildTextField(
                      controller: _instructionsController,
                      hint: "VD:\n1. Đập trứng ra bát\n2. Đánh đều...",
                      maxLines: 6,
                      onChanged: _onInstructionsChanged,
                    ),

                    const SizedBox(height: 22),
                    
                    // Phân loại
                    _buildLabel("Phân loại ✦"),
                    categories.isEmpty 
                      ? const Text("Chưa có phân loại nào. Hãy thêm ở trang Hồ Sơ.")
                      : Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: List.generate(categories.length, (index) {
                            final cat = categories[index];
                            final isSelected = index == _selectedCategoryIndex;
                            return GestureDetector(
                              onTap: () => setState(() => _selectedCategoryIndex = index),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 260),
                                padding: EdgeInsets.symmetric(horizontal: isSelected ? 20 : 15, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isSelected ? AppTheme.terracottaSoft : AppTheme.surface,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: isSelected ? Colors.transparent : AppTheme.oak.withValues(alpha: 0.14), 
                                    width: 1.5
                                  ),
                                  boxShadow: isSelected ? [
                                    BoxShadow(color: AppTheme.oak.withValues(alpha: 0.08), blurRadius: 10, offset: const Offset(0, 2))
                                  ] : [],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(cat.icon, style: const TextStyle(fontSize: 15)),
                                    if (isSelected) const SizedBox(width: 6),
                                    if (isSelected) 
                                      Text(
                                        cat.name,
                                        style: const TextStyle(
                                          color: AppTheme.ink,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),

                    const SizedBox(height: 35),

                    // Save Button
                    BtnPrimaryZen(
                      text: widget.recipeToEdit != null ? "✨ Cập Nhật Công Thức ✨" : "✨ Lưu Công Thức ✨",
                      isLoading: _isSaving,
                      onPressed: () async {
                        if (_nameController.text.isEmpty) {
                          AppToast.show(context, "Vui lòng điền tên món ăn!", isError: true);
                          return;
                        }
                        
                        if (categories.isEmpty) return;

                        setState(() => _isSaving = true);
                        
                        final newRecipe = widget.recipeToEdit ?? Recipe();
                        newRecipe
                          ..name = _nameController.text
                          ..categoryId = categories[_selectedCategoryIndex].id
                          ..imagePath = _imagePath ?? ""
                          ..ingredients = _ingredientsController.text
                              .split('\n')
                              .map((s) => s.replaceFirst(RegExp(r'^•\s*'), '').trim())
                              .where((s) => s.isNotEmpty)
                              .toList()
                          ..instructions = _instructionsController.text
                              .split('\n')
                              .map((s) => s.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim())
                              .where((s) => s.isNotEmpty)
                              .toList();
                          
                        if (widget.recipeToEdit == null) {
                          newRecipe.rating = 0;
                          newRecipe.cookCount = 0;
                        }
                          
                        await ref.read(recipesProvider.notifier).addRecipe(newRecipe);
                        
                        if (!mounted) return;
                        setState(() => _isSaving = false);
                        AppToast.show(context, "Đã lưu công thức thành công! 🎉");
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: AppTheme.oak,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller, 
    required String hint, 
    int maxLines = 1,
    Function(String)? onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.oak.withValues(alpha: 0.14)),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        onChanged: onChanged,
        style: const TextStyle(fontSize: 14, color: AppTheme.ink),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: AppTheme.pebble),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        ),
      ),
    );
  }
}
