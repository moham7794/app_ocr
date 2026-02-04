import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/template_controller.dart';
import '../widgets/interactive_box_drawer.dart';
import '../widgets/custom_button.dart';
import '../helpers/app_constants.dart';

class TemplateEditorView extends GetView<TemplateController> {
  const TemplateEditorView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(
          () =>
              Text(controller.category.value?.name ?? 'templateEditorTitle'.tr),
        ),
        centerTitle: true,
        actions: [
          Obx(
            () =>
                controller.fields.isNotEmpty
                    ? IconButton(
                      icon: const Icon(Icons.save),
                      onPressed: () async {
                        final success = await controller.saveTemplate();
                        if (success) Get.back();
                      },
                    )
                    : const SizedBox.shrink(),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            color: AppConstants.primaryColor.withOpacity(0.1),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  color: AppConstants.primaryColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'templateInfo'.tr,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.templateImage.value == null) {
                return _buildImagePlaceholder();
              }
              return _buildTemplateEditor();
            }),
          ),
          _buildBottomActions(),
        ],
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_photo_alternate_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text('selectTemplateImage'.tr),
          const SizedBox(height: 16),
          CustomButton(
            text: 'scanTemplate'.tr,
            icon: Icons.document_scanner,
            onPressed: controller.scanTemplateImage,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomButton(
                text: 'camera'.tr,
                icon: Icons.camera_alt,
                onPressed: () => controller.pickTemplateImage(fromCamera: true),
                isOutlined: true,
              ),
              const SizedBox(width: 16),
              CustomButton(
                text: 'gallery'.tr,
                icon: Icons.photo_library,
                onPressed:
                    () => controller.pickTemplateImage(fromCamera: false),
                isOutlined: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTemplateEditor() {
    if (controller.templateImage.value == null) return const SizedBox.shrink();

    return InteractiveBoxDrawer(
      imageFile: controller.templateImage.value!,
      fields: controller.fields.toList(),
      selectedFieldIndex: controller.selectedFieldIndex.value,
      onFieldAdded: (field) => controller.addField(field),
      onFieldSelected: (index) => controller.selectField(index),
      onFieldDeleted: (index) {
        controller.selectField(index);
        controller.deleteSelectedField();
      },
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Obx(
            () =>
                controller.fields.isNotEmpty
                    ? SizedBox(
                      height: 50,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: controller.fields.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final field = controller.fields[index];
                          final isSelected =
                              controller.selectedFieldIndex.value == index;
                          return Chip(
                            label: Text(field.label),
                            backgroundColor:
                                isSelected
                                    ? AppConstants.primaryColor
                                    : Colors.grey[200],
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : Colors.black,
                            ),
                            deleteIcon: Icon(
                              Icons.close,
                              size: 18,
                              color: isSelected ? Colors.white : Colors.grey,
                            ),
                            onDeleted: () {
                              controller.selectField(index);
                              controller.deleteSelectedField();
                            },
                          );
                        },
                      ),
                    )
                    : const SizedBox.shrink(),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: 'changeImage'.tr,
                  icon: Icons.image,
                  onPressed:
                      () => controller.pickTemplateImage(fromCamera: false),
                  isOutlined: true,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Obx(
                  () => CustomButton(
                    text: 'saveTemplate'.tr,
                    icon: Icons.save,
                    onPressed:
                        controller.fields.isEmpty
                            ? null
                            : () async {
                              final success = await controller.saveTemplate();
                              if (success) Get.back();
                            },
                    isLoading: controller.isLoading.value,
                  ),
                ),
              ),
            ],
          ),
          Obx(
            () =>
                controller.errorMessage.value.isNotEmpty
                    ? Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        controller.errorMessage.value,
                        style: const TextStyle(color: AppConstants.errorColor),
                      ),
                    )
                    : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
