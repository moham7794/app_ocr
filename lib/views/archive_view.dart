import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/archive_controller.dart';
import '../models/document_model.dart';
import '../widgets/document_card.dart';
import '../helpers/app_constants.dart';

class ArchiveView extends GetView<ArchiveController> {
  const ArchiveView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('archiveTitle'.tr),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.refresh,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'searchHint'.tr,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: Obx(
                  () =>
                      controller.searchQuery.value.isNotEmpty
                          ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              controller.search('');
                            },
                          )
                          : const SizedBox.shrink(),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    AppConstants.radiusMedium,
                  ),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onChanged: controller.search,
            ),
          ),
          Obx(
            () =>
                controller.categories.isNotEmpty
                    ? SizedBox(
                      height: 50,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppConstants.paddingMedium,
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: FilterChip(
                              label: Text('all'.tr),
                              selected:
                                  controller.selectedCategoryId.value.isEmpty,
                              onSelected:
                                  (_) => controller.filterByCategory(null),
                            ),
                          ),
                          ...controller.categories.map(
                            (cat) => Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: FilterChip(
                                label: Text(cat.name),
                                selected:
                                    controller.selectedCategoryId.value ==
                                    cat.id,
                                onSelected:
                                    (_) => controller.filterByCategory(cat.id),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                    : const SizedBox.shrink(),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.filteredDocuments.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.folder_open,
                        size: 80,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        controller.searchQuery.value.isNotEmpty
                            ? 'noSearchResults'.tr
                            : 'noDocumentsFound'.tr,
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.all(AppConstants.paddingMedium),
                itemCount: controller.filteredDocuments.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final doc = controller.filteredDocuments[index];
                  return DocumentCard(
                    document: doc,
                    categoryName: controller.getCategoryName(doc.categoryId),
                    onTap: () => _showDocumentDetails(context, doc),
                    onDelete: () => _confirmDelete(context, doc),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  void _showDocumentDetails(BuildContext context, DocumentModel document) {
    final dateFormat = DateFormat('yyyy/MM/dd - HH:mm');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppConstants.radiusLarge),
        ),
      ),
      builder:
          (context) => DraggableScrollableSheet(
            initialChildSize: 0.7,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            expand: false,
            builder:
                (context, scrollController) => SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(AppConstants.paddingLarge),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppConstants.paddingLarge),
                      Text(
                        document.title,
                        style: AppConstants.titleStyle.copyWith(fontSize: 22),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        dateFormat.format(document.createdAt),
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      const SizedBox(height: AppConstants.paddingMedium),
                      if (File(document.imagePath).existsSync())
                        ClipRRect(
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusMedium,
                          ),
                          child: Image.file(
                            File(document.imagePath),
                            width: double.infinity,
                            fit: BoxFit.contain,
                          ),
                        ),
                      const SizedBox(height: AppConstants.paddingLarge),
                      if (document.extractedData.isNotEmpty) ...[
                        Text(
                          'extractedData'.tr,
                          style: AppConstants.titleStyle,
                        ),
                        const SizedBox(height: 8),
                        ...document.extractedData.entries.map(
                          (entry) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${entry.key}: ',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Expanded(child: Text(entry.value)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppConstants.paddingMedium),
                      ],
                      if (document.fullText.isNotEmpty) ...[
                        Text('fullText'.tr, style: AppConstants.titleStyle),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(
                            AppConstants.paddingMedium,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusSmall,
                            ),
                          ),
                          child: Text(document.fullText),
                        ),
                      ],
                      if (document.notes != null &&
                          document.notes!.isNotEmpty) ...[
                        const SizedBox(height: AppConstants.paddingMedium),
                        Text('notes'.tr, style: AppConstants.titleStyle),
                        const SizedBox(height: 8),
                        Text(document.notes!),
                      ],
                      const SizedBox(height: AppConstants.paddingLarge),
                    ],
                  ),
                ),
          ),
    );
  }

  void _confirmDelete(BuildContext context, DocumentModel document) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('deleteDocTitle'.tr),
            content: Text(
              'deleteDocConfirm'.trParams({'docTitle': document.title}),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('cancel'.tr),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  controller.deleteDocument(document);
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
