import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/category_controller.dart';
import '../widgets/category_card.dart';
import '../helpers/app_constants.dart';
import '../routes/app_routes.dart';

class CategoryManagementView extends GetView<CategoryController> {
  const CategoryManagementView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('catsTitle'.tr), centerTitle: true),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateCategoryDialog(context),
        icon: const Icon(Icons.add),
        label: Text('newCategory'.tr),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.categories.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.category_outlined,
                  size: 80,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'noCategories'.tr,
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  'createCatHint'.tr,
                  style: TextStyle(color: Colors.grey[500]),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(AppConstants.paddingMedium),
          itemCount: controller.categories.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final category = controller.categories[index];
            return CategoryCard(
              category: category,
              documentsCount: controller.getDocumentsCount(category.id),
              onTap:
                  () => Get.toNamed(
                    AppRoutes.templateEditor,
                    arguments: category,
                  ),
              onEdit: () => _showEditCategoryDialog(context, category),
              onDelete: () => _confirmDelete(context, category),
            );
          },
        );
      }),
    );
  }

  void _showCreateCategoryDialog(BuildContext context) {
    final nameController = TextEditingController();
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('catDialogTitle'.tr),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  textDirection: TextDirection.rtl,
                  decoration: InputDecoration(
                    labelText: 'labelCatName'.tr,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descController,
                  textDirection: TextDirection.rtl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'labelCatDesc'.tr,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('cancel'.tr),
              ),
              ElevatedButton(
                onPressed: () {
                  final name = nameController.text.trim();
                  if (name.isNotEmpty) {
                    controller.createCategory(
                      name,
                      description:
                          descController.text.trim().isEmpty
                              ? null
                              : descController.text.trim(),
                    );
                    Navigator.pop(context);
                  }
                },
                child: Text('create'.tr),
              ),
            ],
          ),
    );
  }

  void _showEditCategoryDialog(BuildContext context, dynamic category) {
    final nameController = TextEditingController(text: category.name);
    final descController = TextEditingController(
      text: category.description ?? '',
    );

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('catEditTitle'.tr),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  textDirection: TextDirection.rtl,
                  decoration: InputDecoration(
                    labelText: 'labelCatName'.tr,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descController,
                  textDirection: TextDirection.rtl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'labelCatDesc'.tr,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('cancel'.tr),
              ),
              ElevatedButton(
                onPressed: () {
                  final name = nameController.text.trim();
                  if (name.isNotEmpty) {
                    controller.updateCategory(
                      category.copyWith(
                        name: name,
                        description:
                            descController.text.trim().isEmpty
                                ? null
                                : descController.text.trim(),
                      ),
                    );
                    Navigator.pop(context);
                  }
                },
                child: Text('save'.tr),
              ),
            ],
          ),
    );
  }

  void _confirmDelete(BuildContext context, dynamic category) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('catDeleteTitle'.tr),
            content: Text(
              'catDeleteConfirm'.trParams({'catName': category.name}),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('cancel'.tr),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  controller.deleteCategory(category.id);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.errorColor,
                ),
                child: Text('delete'.tr),
              ),
            ],
          ),
    );
  }
}
