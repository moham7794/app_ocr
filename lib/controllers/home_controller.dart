import 'package:get/get.dart';
import '../services/hive_service.dart';

class HomeController extends GetxController {
  final HiveService _hiveService = HiveService();

  final RxInt documentsCount = 0.obs;
  final RxInt categoriesCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    loadStats();
  }

  @override
  void onReady() {
    super.onReady();
    ever(Get.routing.obs, (_) => loadStats());
  }

  void loadStats() {
    documentsCount.value = _hiveService.getDocumentsCount();
    categoriesCount.value = _hiveService.getCategoriesCount();
  }

  void refreshStats() => loadStats();
}
