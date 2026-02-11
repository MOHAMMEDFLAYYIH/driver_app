import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_service.dart';
import '../models/driver_model.dart';

/// Handles Firebase Phone Authentication and auto-login.
class AuthController extends GetxController {
  FirebaseAuth get _auth => FirebaseAuth.instance;
  final Rx<User?> firebaseUser = Rx<User?>(null);

  // Phone auth state
  final RxBool isLoading = false.obs;
  final RxString verificationId = ''.obs;
  final RxInt resendToken = 0.obs;

  // Driver profile (loaded after auth)
  final Rx<DriverModel?> driverProfile = Rx<DriverModel?>(null);

  User? get user => firebaseUser.value;
  bool get isLoggedIn => firebaseUser.value != null;
  String get driverId => firebaseUser.value?.uid ?? '';

  @override
  void onReady() {
    super.onReady();
    firebaseUser.bindStream(_auth.authStateChanges());

    // React to auth changes
    ever(firebaseUser, _handleAuthChange);
  }

  void _handleAuthChange(User? user) {
    if (user != null) {
      _loadDriverProfile(user.uid);
      Get.offAllNamed('/home');
    } else {
      driverProfile.value = null;
      Get.offAllNamed('/login');
    }
  }

  Future<void> _loadDriverProfile(String uid) async {
    try {
      final firebaseService = Get.find<FirebaseService>();
      driverProfile.value = await firebaseService.getDriverProfile(uid);
    } catch (e) {
      print('AuthController: Error loading driver profile: $e');
    }
  }

  /// Step 1: Send OTP to phone number
  Future<void> sendOTP(String phoneNumber) async {
    isLoading.value = true;
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-verification (Android only)
          await _signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          isLoading.value = false;
          Get.snackbar('Error', e.message ?? 'Verification failed');
        },
        codeSent: (String verId, int? resend) {
          verificationId.value = verId;
          resendToken.value = resend ?? 0;
          isLoading.value = false;
          Get.toNamed('/otp');
        },
        codeAutoRetrievalTimeout: (String verId) {
          verificationId.value = verId;
        },
        forceResendingToken: resendToken.value != 0 ? resendToken.value : null,
      );
    } catch (e) {
      isLoading.value = false;
      Get.snackbar('Error', 'Failed to send OTP: $e');
    }
  }

  /// Step 2: Verify OTP code
  Future<void> verifyOTP(String smsCode) async {
    isLoading.value = true;
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId.value,
        smsCode: smsCode,
      );
      await _signInWithCredential(credential);
    } catch (e) {
      isLoading.value = false;
      Get.snackbar('Error', 'Invalid OTP code');
    }
  }

  Future<void> _signInWithCredential(PhoneAuthCredential credential) async {
    try {
      await _auth.signInWithCredential(credential);
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      Get.snackbar('Error', 'Sign in failed: $e');
    }
  }

  /// Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
