import 'package:hive_flutter/hive_flutter.dart';
import '../models/document_model.dart';
import '../models/category_model.dart';
import '../models/template_field_model.dart';
import '../helpers/app_constants.dart';

class HiveService {
  static const String _documentsBox = 'documents';
  static const String _categoriesBox = 'categories';

  Box<DocumentModel>? _documentsBoxInstance;
  Box<CategoryModel>? _categoriesBoxInstance;

  static final HiveService _instance = HiveService._internal();
  factory HiveService() => _instance;
  HiveService._internal();

  Future<void> init() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TemplateFieldModelAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(CategoryModelAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(DocumentModelAdapter());
    }

    _documentsBoxInstance = await Hive.openBox<DocumentModel>(_documentsBox);
    _categoriesBoxInstance = await Hive.openBox<CategoryModel>(_categoriesBox);
    await Hive.openBox(AppConstants.boxSettings);
  }

  Box<DocumentModel> get _documents {
    if (_documentsBoxInstance == null || !_documentsBoxInstance!.isOpen) {
      throw Exception('Documents box not initialized');
    }
    return _documentsBoxInstance!;
  }

  List<DocumentModel> getAllDocuments() {
    return _documents.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  DocumentModel? getDocument(String id) {
    try {
      return _documents.values.firstWhere((doc) => doc.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveDocument(DocumentModel document) async {
    await _documents.put(document.id, document);
  }

  Future<void> deleteDocument(String id) async {
    await _documents.delete(id);
  }

  int getDocumentsCount() => _documents.length;

  Box<CategoryModel> get _categories {
    if (_categoriesBoxInstance == null || !_categoriesBoxInstance!.isOpen) {
      throw Exception('Categories box not initialized');
    }
    return _categoriesBoxInstance!;
  }

  List<CategoryModel> getAllCategories() {
    return _categories.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  CategoryModel? getCategory(String id) {
    try {
      return _categories.values.firstWhere((cat) => cat.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveCategory(CategoryModel category) async {
    await _categories.put(category.id, category);
  }

  Future<void> updateCategory(CategoryModel category) async {
    await _categories.put(category.id, category);
  }

  Future<void> deleteCategory(String id) async {
    await _categories.delete(id);
  }

  int getCategoriesCount() => _categories.length;

  int getDocumentsCountForCategory(String categoryId) {
    return _documents.values
        .where((doc) => doc.categoryId == categoryId)
        .length;
  }
}
