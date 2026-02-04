import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/document_model.dart';
import '../models/category_model.dart';
import '../services/hive_service.dart';
import '../services/ocr_service.dart';
import '../services/image_service.dart';

class ScanController extends GetxController {
  final HiveService _hiveService = HiveService();
  final OcrService _ocrService = OcrService();
  final ImageService _imageService = ImageService();

  final Rx<File?> selectedImage = Rx<File?>(null);
  final RxBool isProcessing = false.obs;
  final RxString extractedText = ''.obs;
  final RxString errorMessage = ''.obs;

  final titleController = TextEditingController();
  final notesController = TextEditingController();
  final textController = TextEditingController();

  final Rx<CategoryModel?> selectedCategory = Rx<CategoryModel?>(null);
  final RxMap<String, String> extractedFields = <String, String>{}.obs;
  final RxMap<String, TextEditingController> fieldControllers =
      <String, TextEditingController>{}.obs;
  final RxList<CategoryModel> categories = <CategoryModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadCategories();
  }

  @override
  void onClose() {
    titleController.dispose();
    notesController.dispose();
    textController.dispose();

    for (var controller in fieldControllers.values) {
      controller.dispose();
    }
    super.onClose();
  }

  void loadCategories() {
    categories.value = _hiveService.getAllCategories();
  }

  Future<void> pickFromCamera() async {
    final result = await _imageService.pickFromCamera();
    if (result.success && result.file != null) {
      selectedImage.value = result.file;
      errorMessage.value = '';
    } else {
      errorMessage.value = result.error ?? 'حدث خطأ';
    }
  }

  Future<void> pickFromGallery() async {
    final result = await _imageService.pickFromGallery();
    if (result.success && result.file != null) {
      selectedImage.value = result.file;
      errorMessage.value = '';
    } else {
      errorMessage.value = result.error ?? 'حدث خطأ';
    }
  }

  Future<void> runSmartOcr() async {
    if (selectedImage.value == null) {
      errorMessage.value = 'يرجى اختيار صورة أولاً';
      return;
    }

    if (selectedCategory.value == null) {
      errorMessage.value = 'يرجى اختيار الفئة';
      return;
    }

    final category = selectedCategory.value!;
    if (!category.hasTemplate) {
      errorMessage.value = 'هذه الفئة لا تحتوي على قالب';
      return;
    }

    isProcessing.value = true;
    errorMessage.value = '';
    extractedFields.clear();

    try {
      final results = await _ocrService.extractFieldsFromTemplate(
        selectedImage.value!,
        category.fields,
      );

      final fieldsMap = _ocrService.resultsToMap(results);

      if (fieldsMap.isEmpty || fieldsMap.values.every((v) => v.isEmpty)) {
        errorMessage.value =
            'لم يتم استخراج أي نص. تأكد من وضوح الصورة وصحة تحديد المناطق.';
        isProcessing.value = false;
        return;
      }

      extractedFields.value = fieldsMap;

      fieldsMap.forEach((key, value) {
        if (fieldControllers.containsKey(key)) {
          fieldControllers[key]!.text = value;
        } else {
          fieldControllers[key] = TextEditingController(text: value);
        }
      });

      extractedText.value = fieldsMap.values.join('\n');
    } catch (e) {
      errorMessage.value = 'حدث خطأ في المسح الذكي: ${e.toString()}';
    } finally {
      isProcessing.value = false;
    }
  }

  void updateFieldValue(String label, String value) {
    extractedFields[label] = value;
  }

  Future<bool> saveSmartDocument() async {
    if (selectedImage.value == null) {
      errorMessage.value = 'يرجى اختيار صورة';
      return false;
    }

    if (titleController.text.trim().isEmpty) {
      errorMessage.value = 'يرجى إدخال عنوان المستند';
      return false;
    }

    if (selectedCategory.value == null) {
      errorMessage.value = 'يرجى اختيار الفئة';
      return false;
    }

    isProcessing.value = true;

    try {
      final savedPath = await _imageService.saveImagePermanently(
        selectedImage.value!,
        prefix: 'smart',
      );

      if (savedPath == null) {
        errorMessage.value = 'فشل في حفظ الصورة';
        return false;
      }

      final document = DocumentModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: titleController.text.trim(),
        imagePath: savedPath,
        fullText: extractedText.value,
        extractedData: Map<String, String>.from(extractedFields),
        categoryId: selectedCategory.value!.id,
        notes:
            notesController.text.trim().isEmpty
                ? null
                : notesController.text.trim(),
      );

      await _hiveService.saveDocument(document);

      Get.snackbar(
        'تم الحفظ',
        'تم حفظ المستند بنجاح',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      return true;
    } catch (e) {
      errorMessage.value = 'فشل في حفظ المستند: ${e.toString()}';
      return false;
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> scanSmartDocument() async {
    final result = await _imageService.scanDocument();
    if (result.success && result.file != null) {
      selectedImage.value = result.file;
      errorMessage.value = '';

      if (selectedCategory.value != null) {
        runSmartOcr();
      }
    } else {
      errorMessage.value = result.error ?? 'حدث خطأ';
    }
  }

  void selectCategory(CategoryModel category) {
    selectedCategory.value = category;
    extractedFields.clear();

    for (var controller in fieldControllers.values) {
      controller.dispose();
    }
    fieldControllers.clear();
  }

  void reset() {
    selectedImage.value = null;
    extractedText.value = '';
    errorMessage.value = '';
    titleController.clear();
    notesController.clear();
    textController.clear();
    selectedCategory.value = null;
    extractedFields.clear();
    for (var controller in fieldControllers.values) {
      controller.dispose();
    }
    fieldControllers.clear();
  }
}
