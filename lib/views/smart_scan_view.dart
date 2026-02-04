import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/scan_controller.dart';
import '../widgets/custom_button.dart';
import '../helpers/app_constants.dart';

class SmartScanView extends GetView<ScanController> {
  const SmartScanView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('smartScanTitle'.tr), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildStepHeader('1', 'step1'.tr),
            const SizedBox(height: 8),
            Obx(() => _buildCategorySelector()),
            const SizedBox(height: AppConstants.paddingLarge),
            _buildStepHeader('2', 'step2'.tr),
            const SizedBox(height: 8),
            Obx(() => _buildImageSection()),
            const SizedBox(height: AppConstants.paddingMedium),
            CustomButton(
              text: 'smartScanCamera'.tr,
              icon: Icons.document_scanner,
              onPressed: controller.scanSmartDocument,
            ),
            const SizedBox(height: AppConstants.paddingMedium),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'camera'.tr,
                    icon: Icons.camera_alt,
                    onPressed: controller.pickFromCamera,
                    isOutlined: true,
                  ),
                ),
                const SizedBox(width: AppConstants.paddingMedium),
                Expanded(
                  child: CustomButton(
                    text: 'gallery'.tr,
                    icon: Icons.photo_library,
                    onPressed: controller.pickFromGallery,
                    isOutlined: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.paddingLarge),
            _buildStepHeader('3', 'step3'.tr),
            const SizedBox(height: 8),
            Obx(
              () => CustomButton(
                text: 'extractSmartData'.tr,
                icon: Icons.auto_awesome,
                onPressed:
                    controller.selectedImage.value != null &&
                            controller.selectedCategory.value != null &&
                            controller.selectedCategory.value!.hasTemplate &&
                            !controller.isProcessing.value
                        ? controller.runSmartOcr
                        : null,
                isLoading: controller.isProcessing.value,
              ),
            ),
            const SizedBox(height: AppConstants.paddingMedium),
            Obx(
              () =>
                  controller.errorMessage.value.isNotEmpty
                      ? Container(
                        padding: const EdgeInsets.all(
                          AppConstants.paddingMedium,
                        ),
                        decoration: BoxDecoration(
                          color: AppConstants.errorColor.withValues(
                            alpha: AppConstants.opacityLight,
                          ),
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusSmall,
                          ),
                        ),
                        child: Text(
                          controller.errorMessage.value,
                          style: const TextStyle(
                            color: AppConstants.errorColor,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      )
                      : const SizedBox.shrink(),
            ),
            const SizedBox(height: AppConstants.paddingLarge),
            Obx(
              () =>
                  controller.extractedFields.isNotEmpty
                      ? _buildExtractedDataSection()
                      : const SizedBox.shrink(),
            ),
            const SizedBox(height: AppConstants.paddingMedium),
            TextField(
              controller: controller.titleController,
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(
                labelText: 'labelDocTitle'.tr,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                ),
                prefixIcon: const Icon(Icons.title),
              ),
            ),
            const SizedBox(height: AppConstants.paddingMedium),
            TextField(
              controller: controller.notesController,
              textDirection: TextDirection.rtl,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'labelNotesOptional'.tr,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                ),
              ),
            ),
            const SizedBox(height: AppConstants.paddingLarge),
            Obx(
              () => CustomButton(
                text: 'saveDoc'.tr,
                icon: Icons.save,
                onPressed:
                    controller.extractedFields.isNotEmpty &&
                            !controller.isProcessing.value
                        ? () async {
                          final success = await controller.saveSmartDocument();
                          if (success) {
                            controller.reset();
                            Get.back();
                          }
                        }
                        : null,
                isLoading: controller.isProcessing.value,
              ),
            ),
            const SizedBox(height: AppConstants.paddingLarge),
          ],
        ),
      ),
    );
  }

  Widget _buildStepHeader(String number, String title) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(
            color: AppConstants.primaryColor,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: AppConstants.textWhite,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppConstants.paddingSmall),
        Text(title, style: AppConstants.subtitleStyle),
      ],
    );
  }

  Widget _buildCategorySelector() {
    if (controller.categories.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        decoration: BoxDecoration(
          color: AppConstants.warningColor.withValues(
            alpha: AppConstants.opacityLight,
          ),
          borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
        ),
        child: Row(
          children: [
            const Icon(Icons.warning_amber, color: AppConstants.warningColor),
            const SizedBox(width: AppConstants.paddingSmall),
            Expanded(child: Text('noCategoriesWarning'.tr)),
          ],
        ),
      );
    }

    final categoriesWithTemplate =
        controller.categories.where((c) => c.hasTemplate).toList();

    if (categoriesWithTemplate.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        decoration: BoxDecoration(
          color: AppConstants.warningColor.withValues(
            alpha: AppConstants.opacityLight,
          ),
          borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
        ),
        child: Row(
          children: [
            const Icon(Icons.warning_amber, color: AppConstants.warningColor),
            const SizedBox(width: AppConstants.paddingSmall),
            Expanded(child: Text('noTemplatesWarning'.tr)),
          ],
        ),
      );
    }

    return DropdownButtonFormField<String>(
      value: controller.selectedCategory.value?.id,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
        ),
        prefixIcon: const Icon(Icons.category),
      ),
      hint: Text('selectCategoryHint'.tr),
      items:
          categoriesWithTemplate
              .map(
                (cat) => DropdownMenuItem(
                  value: cat.id,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.auto_awesome,
                        size: 16,
                        color: AppConstants.successColor,
                      ),
                      const SizedBox(width: AppConstants.paddingSmall),
                      Text(cat.name),
                      Text(
                        ' (${cat.fields.length} حقول)',
                        style: AppConstants.captionStyle.copyWith(
                          color: AppConstants.grey600,
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
      onChanged: (id) {
        if (id != null) {
          final category = controller.categories.firstWhere((c) => c.id == id);
          controller.selectCategory(category);
        }
      },
    );
  }

  Widget _buildImageSection() {
    if (controller.selectedImage.value == null) {
      return Container(
        height: AppConstants.imageHeightSmall,
        decoration: BoxDecoration(
          color: AppConstants.grey200,
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          border: Border.all(color: AppConstants.grey300),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.image_outlined,
                size: AppConstants.iconXLarge,
                color: AppConstants.textHint,
              ),
              const SizedBox(height: AppConstants.paddingSmall),
              Text(
                'selectImageHint'.tr,
                style: const TextStyle(color: AppConstants.textHint),
              ),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        Get.dialog(
          Dialog(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 4.0,
              child: Image.file(controller.selectedImage.value!),
            ),
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        child: Image.file(
          controller.selectedImage.value!,
          height: AppConstants.imageHeightMedium,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildExtractedDataSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader('4', 'step4'.tr),
        const SizedBox(height: AppConstants.paddingSmall),
        Container(
          padding: const EdgeInsets.all(AppConstants.paddingMedium),
          decoration: BoxDecoration(
            color: AppConstants.successColor.withValues(
              alpha: AppConstants.opacityLight,
            ),
            borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
            border: Border.all(
              color: AppConstants.successColor.withValues(
                alpha: AppConstants.opacityMedium,
              ),
            ),
          ),
          child: Column(
            children:
                controller.fieldControllers.entries.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: TextField(
                      controller: entry.value,
                      textDirection: TextDirection.rtl,
                      decoration: InputDecoration(
                        labelText: entry.key,
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: (value) {
                        controller.updateFieldValue(entry.key, value);
                      },
                    ),
                  );
                }).toList(),
          ),
        ),
      ],
    );
  }
}
