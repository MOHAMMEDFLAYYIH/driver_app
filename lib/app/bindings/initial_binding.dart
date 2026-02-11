import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/ride_controller.dart';
import '../../controllers/navigation_controller.dart';
import '../../controllers/profile_controller.dart';
import '../../services/location_service.dart';
import '../../services/ride_request_service.dart';
import '../../services/navigation_service.dart';
import '../../services/firebase_service.dart';

/// Initial dependency injection binding.
/// Registers all services (permanent) and global controllers.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // ==================== SERVICES (permanent) ====================
    Get.put(LocationService(), permanent: true);
    Get.put(FirebaseService(), permanent: true);
    Get.put(RideRequestService(), permanent: true);
    Get.put(NavigationService(), permanent: true);

    // ==================== CONTROLLERS ====================
    Get.put(AuthController(), permanent: true);
    Get.lazyPut(() => HomeController());
    Get.lazyPut(() => RideController());
    Get.lazyPut(() => NavigationController());
    Get.lazyPut(() => ProfileController());
  }
}
