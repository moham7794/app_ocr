import 'package:get/get.dart';
import '../models/document_model.dart';
import '../models/category_model.dart';
import '../services/hive_service.dart';
import '../services/image_service.dart';

class ArchiveController extends GetxController {
  final HiveService _hiveService = HiveService();
  final ImageService _imageService = ImageService();

  final RxList<DocumentModel> documents = <DocumentModel>[].obs;
  final RxList<DocumentModel> filteredDocuments = <DocumentModel>[].obs;
  final RxList<CategoryModel> categories = <CategoryModel>[].obs;

  final RxString searchQuery = ''.obs;
  final RxString selectedCategoryId = ''.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  void loadData() {
    isLoading.value = true;
    documents.value = _hiveService.getAllDocuments();
    categories.value = _hiveService.getAllCategories();
    applyFilters();
    isLoading.value = false;
  }

  void applyFilters() {
    var result = documents.toList();

    if (selectedCategoryId.value.isNotEmpty) {
      result =
          result
              .where((d) => d.categoryId == selectedCategoryId.value)
              .toList();
    }

    if (searchQuery.value.isNotEmpty) {
      result = result.where((d) => d.containsText(searchQuery.value)).toList();
    }

    filteredDocuments.value = result;
  }

  void search(String query) {
    searchQuery.value = query;
    applyFilters();
  }

  void filterByCategory(String? categoryId) {
    selectedCategoryId.value = categoryId ?? '';
    applyFilters();
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedCategoryId.value = '';
    applyFilters();
  }

  String? getCategoryName(String? categoryId) {
    if (categoryId == null) return null;
    try {
      return categories.firstWhere((c) => c.id == categoryId).name;
    } catch (_) {
      return null;
    }
  }

  Future<void> deleteDocument(DocumentModel document) async {
    await _imageService.deleteImage(document.imagePath);
    await _hiveService.deleteDocument(document.id);
    loadData();
  }

  @override
  void refresh() => loadData();
}
