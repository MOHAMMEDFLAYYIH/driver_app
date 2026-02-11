import 'package:get/get.dart';
import 'app_routes.dart';
import '../../screens/splash/splash_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/otp_screen.dart';
import '../../screens/home/home_map_screen.dart';
import '../../screens/ride/active_ride_screen.dart';
import '../../screens/earnings/earnings_summary_screen.dart';
import '../../screens/trips/trips_history_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/settings/settings_screen.dart';

/// Central route definitions with GetX pages.
class AppPages {
  AppPages._();

  static const initial = AppRoutes.splash;

  static final pages = <GetPage>[
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
    ),
    GetPage(
      name: AppRoutes.otp,
      page: () => const OtpScreen(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeMapScreen(),
    ),
    GetPage(
      name: AppRoutes.activeRide,
      page: () => const ActiveRideScreen(),
    ),
    GetPage(
      name: AppRoutes.earnings,
      page: () => const EarningsScreen(),
    ),
    GetPage(
      name: AppRoutes.trips,
      page: () => const TripsHistoryScreen(),
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfileScreen(),
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsScreen(),
    ),
  ];
}
