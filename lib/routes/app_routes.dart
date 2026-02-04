import 'package:get/get.dart';
import '../views/home_view.dart';
import '../views/archive_view.dart';
import '../views/category_management_view.dart';
import '../views/template_editor_view.dart';
import '../views/smart_scan_view.dart';
import '../controllers/home_controller.dart';
import '../controllers/scan_controller.dart';
import '../controllers/archive_controller.dart';
import '../controllers/category_controller.dart';
import '../controllers/template_controller.dart';

class AppRoutes {
  static const String home = '/';
  static const String archive = '/archive';
  static const String categories = '/categories';
  static const String templateEditor = '/template-editor';
  static const String smartScan = '/smart-scan';

  static final List<GetPage> pages = [
    GetPage(
      name: home,
      page: () => const HomeView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => HomeController());
      }),
    ),
    GetPage(
      name: archive,
      page: () => const ArchiveView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => ArchiveController());
      }),
    ),
    GetPage(
      name: categories,
      page: () => const CategoryManagementView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => CategoryController());
      }),
    ),
    GetPage(
      name: templateEditor,
      page: () => const TemplateEditorView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => TemplateController());
      }),
    ),
    GetPage(
      name: smartScan,
      page: () => const SmartScanView(),
      binding: BindingsBuilder(() {
        Get.put(ScanController());
      }),
    ),
  ];
}
