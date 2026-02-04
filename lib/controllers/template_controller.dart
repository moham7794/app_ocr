import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/category_model.dart';
import '../models/template_field_model.dart';
import '../services/hive_service.dart';
import '../services/image_service.dart';

class TemplateController extends GetxController {
  final HiveService _hiveService = HiveService();
  final ImageService _imageService = ImageService();

  final Rx<CategoryModel?> category = Rx<CategoryModel?>(null);
  final Rx<File?> templateImage = Rx<File?>(null);
  final RxList<TemplateFieldModel> fields = <TemplateFieldModel>[].obs;
  final RxnInt selectedFieldIndex = RxnInt();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null && Get.arguments is CategoryModel) {
      loadCategory(Get.arguments as CategoryModel);
    }
  }

  void loadCategory(CategoryModel cat) {
    category.value = cat;
    fields.value = List.from(cat.fields);

    if (cat.templateImagePath != null) {
      final file = File(cat.templateImagePath!);
      if (file.existsSync()) {
        templateImage.value = file;
      }
    }
  }

  Future<void> pickTemplateImage({bool fromCamera = false}) async {
    final result =
        fromCamera
            ? await _imageService.pickFromCamera()
            : await _imageService.pickFromGallery();

    if (result.success && result.file != null) {
      templateImage.value = result.file;
      fields.clear();
      selectedFieldIndex.value = null;
    }
  }

  Future<void> scanTemplateImage() async {
    final result = await _imageService.scanDocument();

    if (result.success && result.file != null) {
      templateImage.value = result.file;
      fields.clear();
      selectedFieldIndex.value = null;
    }
  }

  Future<void> addField(TemplateFieldModel field) async {
    final label = await _showFieldLabelDialog();
    if (label == null || label.isEmpty) return;

    final newField = field.copyWith(label: label);
    fields.add(newField);

    selectedFieldIndex.value = fields.length - 1;
  }

  void selectField(int index) {
    selectedFieldIndex.value = index;
  }

  void deleteSelectedField() {
    if (selectedFieldIndex.value == null) return;

    fields.removeAt(selectedFieldIndex.value!);
    selectedFieldIndex.value = null;
  }

  Future<bool> saveTemplate() async {
    if (category.value == null) {
      errorMessage.value = 'لم يتم تحديد الفئة';
      return false;
    }

    if (templateImage.value == null) {
      errorMessage.value = 'يرجى اختيار صورة القالب';
      return false;
    }

    if (fields.isEmpty) {
      errorMessage.value = 'يرجى إضافة حقل واحد على الأقل';
      return false;
    }

    isLoading.value = true;

    try {
      String? imagePath = category.value!.templateImagePath;

      if (templateImage.value != null &&
          templateImage.value!.path != category.value!.templateImagePath) {
        imagePath = await _imageService.saveImagePermanently(
          templateImage.value!,
          prefix: 'template',
        );
      }

      final updatedCategory = category.value!.copyWith(
        templateImagePath: imagePath,
        fields: fields.toList(),
      );

      await _hiveService.updateCategory(updatedCategory);

      Get.snackbar(
        'تم الحفظ',
        'تم حفظ القالب بنجاح',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      return true;
    } catch (e) {
      errorMessage.value = 'فشل في حفظ القالب: ${e.toString()}';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<String?> _showFieldLabelDialog({String? currentLabel}) async {
    final controller = TextEditingController(text: currentLabel ?? '');

    return Get.dialog<String>(
      AlertDialog(
        title: const Text('اسم الحقل', textAlign: TextAlign.right),
        content: TextField(
          controller: controller,
          textDirection: TextDirection.rtl,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'مثال: رقم الفاتورة',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              final value = controller.text.trim();
              if (value.isNotEmpty) {
                Get.back(result: value);
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}
