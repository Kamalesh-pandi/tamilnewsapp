import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controllers/theme_controller.dart';
import 'controllers/bookmark_controller.dart';
import 'controllers/news_controller.dart';
import 'utils/app_theme.dart';
import 'views/splash_screen.dart';
import 'utils/responsive.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize Controllers
    Get.put(ThemeController());
    Get.put(BookmarkController());
    Get.put(NewsController());

    final ThemeController themeController = Get.find();

    return LayoutBuilder(builder: (context, constraints) {
      Responsive().init(constraints);
      return Obx(() {
        return GetMaterialApp(
          title: 'செந்தமிழ் செய்திகள்',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeController.theme,
          home: const SplashScreen(),
        );
      });
    });
  }
}
