import 'dart:async';
import 'package:get/get.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ride_request_model.dart';
import '../config/firebase_config.dart';

/// Service that listens for incoming ride requests from Firebase Realtime Database
/// and provides accept/reject/complete operations.
class RideRequestService extends GetxService {
  DatabaseReference get _requestsRef =>
      FirebaseDatabase.instance.ref().child(FirebaseConfig.rideRequestsNode);

  StreamSubscription<DatabaseEvent>? _requestSubscription;

  /// Current incoming ride request (null if none)
  final Rx<RideRequestModel?> incomingRequest = Rx<RideRequestModel?>(null);

  /// Whether we are actively listening for requests
  final RxBool isListening = false.obs;

  /// Start listening for ride requests targeted at this driver
  void startListening(String driverId) {
    if (isListening.value) return;

    isListening.value = true;
    _requestSubscription = _requestsRef
        .orderByChild('targetDriverId')
        .equalTo(driverId)
        .onChildAdded
        .listen((DatabaseEvent event) {
      if (event.snapshot.value != null) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        final request = RideRequestModel.fromJson(
          data,
          docId: event.snapshot.key,
        );

        // Only process pending requests
        if (request.status == RideRequestStatus.pending) {
          incomingRequest.value = request;
        }
      }
    }, onError: (error) {
      print('RideRequestService: Error listening for requests: $error');
    });
  }

  /// Stop listening for ride requests
  void stopListening() {
    _requestSubscription?.cancel();
    _requestSubscription = null;
    isListening.value = false;
    incomingRequest.value = null;
  }

  /// Accept a ride request
  Future<bool> acceptRide(String requestId, String driverId) async {
    try {
      // Update in Realtime Database
      await _requestsRef.child(requestId).update({
        'status': 'accepted',
        'driverId': driverId,
        'acceptedAt': ServerValue.timestamp,
      });

      // Also create a record in Firestore active_rides for persistence
      await FirebaseFirestore.instance
          .collection(FirebaseConfig.activeRidesNode)
          .doc(requestId)
          .set({
        'requestId': requestId,
        'driverId': driverId,
        'status': 'accepted',
        'acceptedAt': FieldValue.serverTimestamp(),
      });

      incomingRequest.value = null;
      return true;
    } catch (e) {
      print('RideRequestService: Error accepting ride: $e');
      return false;
    }
  }

  /// Reject a ride request
  Future<bool> rejectRide(String requestId, String driverId) async {
    try {
      await _requestsRef.child(requestId).update({
        'status': 'rejected',
        'rejectedBy': driverId,
        'rejectedAt': ServerValue.timestamp,
      });
      incomingRequest.value = null;
      return true;
    } catch (e) {
      print('RideRequestService: Error rejecting ride: $e');
      return false;
    }
  }

  /// Mark ride as driver arrived at pickup
  Future<void> markArrived(String requestId) async {
    await _requestsRef.child(requestId).update({
      'status': 'arrived',
      'arrivedAt': ServerValue.timestamp,
    });
  }

  /// Start the trip (passenger picked up)
  Future<void> startTrip(String requestId) async {
    await _requestsRef.child(requestId).update({
      'status': 'in_progress',
      'startedAt': ServerValue.timestamp,
    });
  }

  /// Complete the trip
  Future<void> completeTrip(String requestId, {double? fare}) async {
    await _requestsRef.child(requestId).update({
      'status': 'completed',
      'completedAt': ServerValue.timestamp,
      if (fare != null) 'finalFare': fare,
    });
  }

  @override
  void onClose() {
    stopListening();
    super.onClose();
  }
}
