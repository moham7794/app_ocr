import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import '../widgets/stats_card.dart';
import '../helpers/app_constants.dart';
import '../routes/app_routes.dart';
import '../controllers/locale_controller.dart';
import '../controllers/theme_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('appName'.tr),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.language),
            onPressed: () => _showLanguageDialog(context),
          ),
          IconButton(
            icon: Obx(() {
              final ThemeController themeController = Get.find();
              return Icon(
                themeController.isDark.value
                    ? Icons.light_mode
                    : Icons.dark_mode,
              );
            }),
            onPressed: () {
              final ThemeController themeController = Get.find();
              themeController.toggleTheme();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => controller.refreshStats(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppConstants.paddingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(AppConstants.paddingLarge),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppConstants.primaryColor,
                      AppConstants.primaryColor.withOpacity(0.8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.archive_rounded,
                      color: Colors.white,
                      size: 48,
                    ),
                    const SizedBox(height: AppConstants.paddingMedium),
                    Text(
                      'homeWelcome'.tr,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'homeSubtitle'.tr,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.paddingLarge),
              Obx(
                () => Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 145,
                        child: StatsCard(
                          title: 'statsDocuments'.tr,
                          value: controller.documentsCount.value.toString(),
                          icon: Icons.description_outlined,
                          color: AppConstants.primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppConstants.paddingMedium),
                    Expanded(
                      child: SizedBox(
                        height: 145,
                        child: StatsCard(
                          title: 'statsCategories'.tr,
                          value: controller.categoriesCount.value.toString(),
                          icon: Icons.folder_outlined,
                          color: AppConstants.accentColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.paddingLarge),
              Text('quickActions'.tr, style: AppConstants.titleStyle),
              const SizedBox(height: AppConstants.paddingMedium),
              _buildActionCard(
                icon: Icons.auto_awesome,
                title: 'actionSmartScan'.tr,
                subtitle: 'actionSmartScanSub'.tr,
                color: AppConstants.primaryColor,
                onTap: () => Get.toNamed(AppRoutes.smartScan),
              ),
              const SizedBox(height: AppConstants.paddingMedium),
              _buildActionCard(
                icon: Icons.archive_outlined,
                title: 'actionViewArchive'.tr,
                subtitle: 'actionViewArchiveSub'.tr,
                color: Colors.teal,
                onTap: () => Get.toNamed(AppRoutes.archive),
              ),
              const SizedBox(height: AppConstants.paddingMedium),
              _buildActionCard(
                icon: Icons.category_outlined,
                title: 'actionManageCats'.tr,
                subtitle: 'actionManageCatsSub'.tr,
                color: Colors.purple,
                onTap: () => Get.toNamed(AppRoutes.categories),
              ),
              const SizedBox(height: AppConstants.paddingLarge),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingMedium),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: AppConstants.paddingMedium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppConstants.titleStyle.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: AppConstants.bodyStyle.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    final LocaleController localeController = Get.find();
    Get.dialog(
      AlertDialog(
        title: Text('selectLanguage'.tr),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('العربية'),
              trailing:
                  localeController.isArabic
                      ? const Icon(
                        Icons.check,
                        color: AppConstants.primaryColor,
                      )
                      : null,
              onTap: () {
                localeController.changeToArabic();
                Get.back();
              },
            ),
            ListTile(
              title: const Text('English'),
              trailing:
                  !localeController.isArabic
                      ? const Icon(
                        Icons.check,
                        color: AppConstants.primaryColor,
                      )
                      : null,
              onTap: () {
                localeController.changeToEnglish();
                Get.back();
              },
            ),
          ],
        ),
      ),
    );
  }
}
