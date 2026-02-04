import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'services/hive_service.dart';
import 'routes/app_routes.dart';
import 'helpers/translations.dart';
import 'controllers/locale_controller.dart';
import 'controllers/theme_controller.dart';
import 'helpers/app_themes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await HiveService().init();

  runApp(const SmartArchiveApp());
}

class SmartArchiveApp extends StatelessWidget {
  const SmartArchiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    final LocaleController localeController = Get.put(LocaleController());
    final ThemeController themeController = Get.put(ThemeController());

    return GetMaterialApp( 
      title: 'appName'.tr,
      debugShowCheckedModeBanner: false,
      translations: AppTranslations(),
      locale: localeController.locale.value,
      fallbackLocale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      theme: AppThemes.light,
      darkTheme: AppThemes.dark,
      themeMode: themeController.themeMode,
      initialRoute: AppRoutes.home,
      getPages: AppRoutes.pages,
    );
  }
}
