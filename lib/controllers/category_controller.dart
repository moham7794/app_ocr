import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/category_model.dart';
import '../services/hive_service.dart';
import '../services/image_service.dart';

class CategoryController extends GetxController {
  final HiveService _hiveService = HiveService();
  final ImageService _imageService = ImageService();

  final RxList<CategoryModel> categories = <CategoryModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadCategories();
  }

  void loadCategories() {
    isLoading.value = true;
    categories.value = _hiveService.getAllCategories();
    isLoading.value = false;
  }

  int getDocumentsCount(String categoryId) {
    return _hiveService.getDocumentsCountForCategory(categoryId);
  }

  Future<void> createCategory(String name, {String? description}) async {
    final category = CategoryModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      description: description,
    );

    await _hiveService.saveCategory(category);
    loadCategories();

    Get.snackbar(
      'تم الإنشاء',
      'تم إنشاء الفئة بنجاح',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  Future<void> updateCategory(CategoryModel category) async {
    await _hiveService.updateCategory(category);
    loadCategories();
  }

  Future<void> deleteCategory(String categoryId) async {
    final category = _hiveService.getCategory(categoryId);
    if (category?.templateImagePath != null) {
      await _imageService.deleteImage(category!.templateImagePath!);
    }

    await _hiveService.deleteCategory(categoryId);
    loadCategories();

    Get.snackbar(
      'تم الحذف',
      'تم حذف الفئة',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  void refresh() => loadCategories();
}
