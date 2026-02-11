import 'dart:async';
import 'dart:ui';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geolocator/geolocator.dart';

/// Background service that keeps GPS tracking alive even when the app is minimized.
/// Sends periodic location updates via the service communication channel.
class BackgroundLocationService {
  static final FlutterBackgroundService _service = FlutterBackgroundService();

  /// Initialize the background service (call once in main())
  static Future<void> initialize() async {
    await _service.configure(
      iosConfiguration: IosConfiguration(
        autoStart: false,
        onForeground: _onStart,
        onBackground: _onIosBackground,
      ),
      androidConfiguration: AndroidConfiguration(
        onStart: _onStart,
        autoStart: false,
        isForegroundMode: true,
        notificationChannelId: 'driver_location_channel',
        initialNotificationTitle: 'Driver App',
        initialNotificationContent: 'Tracking your location...',
        foregroundServiceNotificationId: 888,
      ),
    );
  }

  /// Start background location tracking
  static Future<void> startService() async {
    await _service.startService();
  }

  /// Stop background location tracking
  static Future<void> stopService() async {
    _service.invoke('stopService');
  }

  /// Check if the service is running
  static Future<bool> isRunning() async {
    return await _service.isRunning();
  }

  /// iOS background handler
  @pragma('vm:entry-point')
  static Future<bool> _onIosBackground(ServiceInstance service) async {
    DartPluginRegistrant.ensureInitialized();
    return true;
  }

  /// Main service entry point — runs in background isolate
  @pragma('vm:entry-point')
  static void _onStart(ServiceInstance service) async {
    DartPluginRegistrant.ensureInitialized();

    StreamSubscription<Position>? positionSub;

    // Listen for stop command
    service.on('stopService').listen((event) {
      positionSub?.cancel();
      service.stopSelf();
    });

    // Start streaming GPS
    positionSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen((Position position) {
      // Send location data back to the main isolate
      service.invoke('locationUpdate', {
        'latitude': position.latitude,
        'longitude': position.longitude,
        'timestamp': DateTime.now().toIso8601String(),
      });
    });
  }

  /// Listen for location updates from the background isolate
  static Stream<Map<String, dynamic>?> get locationUpdates {
    return _service.on('locationUpdate');
  }
}
