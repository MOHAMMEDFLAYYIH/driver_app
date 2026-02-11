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
import '../../mock/mock_services.dart';
import '../../mock/mock_auth_controller.dart';

/// Fake dependency injection binding for testing/mock mode.
class FakeInitialBinding extends Bindings {
  @override
  void dependencies() {
    print('FakeInitialBinding: Injecting MOCK services...');
    
    // ==================== MOCK SERVICES (permanent) ====================
    Get.put<LocationService>(MockLocationService(), permanent: true);
    Get.put<FirebaseService>(MockFirebaseService(), permanent: true);
    Get.put<RideRequestService>(MockRideRequestService(), permanent: true);
    Get.put<NavigationService>(NavigationService(), permanent: true); // Keep real for now as it probably just launches maps

    // ==================== MOCK CONTROLLERS ====================
    Get.put<AuthController>(MockAuthController(), permanent: true);
    
    // Regular controllers can remain as is, they will use the injected Mock Services
    Get.lazyPut(() => HomeController());
    Get.lazyPut(() => RideController());
    Get.lazyPut(() => NavigationController());
    Get.lazyPut(() => ProfileController());
  }
}
