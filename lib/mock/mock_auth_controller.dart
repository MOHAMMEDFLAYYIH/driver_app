import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../controllers/auth_controller.dart';
import 'mock_data.dart';

class MockAuthController extends AuthController {
  
  final RxBool _isMockLoggedIn = false.obs;

  @override
  bool get isLoggedIn => _isMockLoggedIn.value;

  @override
  String get driverId => _isMockLoggedIn.value ? MockData.driverId : '';
  
  // Return null for user object as we don't have a real Firebase User
  // Calls to this reference will return null. 
  // Codebases should prefer using 'driverId' or 'isLoggedIn' which are safely overridden.
  @override
  User? get user => null; 

  @override
  void onReady() {
    // Skip super.onReady() to avoid firebase listener
    // Initialize state
    firebaseUser.value = null; 
    driverProfile.value = null;
    _isMockLoggedIn.value = false;
  }

  @override
  Future<void> sendOTP(String phoneNumber) async {
    isLoading.value = true;
    await Future.delayed(const Duration(seconds: 1)); // Simulate network
    isLoading.value = false;
    verificationId.value = 'mock_verification_id';
    Get.toNamed('/otp');
    Get.snackbar('Mock Mode', 'OTP Sent! Use any code to login.');
  }

  @override
  Future<void> verifyOTP(String smsCode) async {
    isLoading.value = true;
    await Future.delayed(const Duration(seconds: 1)); // Simulate network
    
    // Simulate successful login
    _isMockLoggedIn.value = true;
    
    // Load mock profile
    driverProfile.value = MockData.driverProfile;
    
    isLoading.value = false;
    Get.offAllNamed('/home');
  }

  @override
  Future<void> signOut() async {
    _isMockLoggedIn.value = false;
    driverProfile.value = null;
    Get.offAllNamed('/login');
  }
}
