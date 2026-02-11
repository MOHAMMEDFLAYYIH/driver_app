import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'app/bindings/initial_binding.dart';
import 'app/routes/app_pages.dart';
import 'config/app_colors.dart';
import 'app/routes/app_pages.dart';
import 'config/app_colors.dart';
import 'services/background_service.dart';
import 'app/bindings/fake_initial_binding.dart';

const bool USE_FAKE_DATA = true;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  try {
    if (!USE_FAKE_DATA) {
      await Firebase.initializeApp();
    } else {
      print("FAKE DATA MODE: Skipping Firebase initialization");
    }
  } catch (e) {
    print("Firebase initialization skipped: $e");
  }

  // Initialize background location service
  try {
    // Background service might need real platform channel, potentially skip in fake mode if crashes
    // await BackgroundLocationService.initialize(); 
  } catch (e) {
    print("Background service initialization skipped: $e");
  }

  runApp(const DriverApp());
}

class DriverApp extends StatelessWidget {
  const DriverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Driver App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          surface: AppColors.surface,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.surface,
          elevation: 0,
          iconTheme: IconThemeData(color: AppColors.textPrimary),
          titleTextStyle: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        useMaterial3: true,
      ),
      initialBinding: USE_FAKE_DATA ? FakeInitialBinding() : InitialBinding(),
      initialRoute: AppPages.initial,
      getPages: AppPages.pages,
    );
  }
}
