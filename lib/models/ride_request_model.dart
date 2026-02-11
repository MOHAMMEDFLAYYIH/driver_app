import 'package:cloud_firestore/cloud_firestore.dart';

enum RideRequestStatus { pending, accepted, rejected, cancelled, expired }

class RideRequestModel {
  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final String userProfileImage;
  final String pickupAddress;
  final String dropoffAddress;
  final double pickupLat;
  final double pickupLng;
  final double dropoffLat;
  final double dropoffLng;
  final double estimatedFare;
  final double estimatedDistance; // in km
  final int estimatedDuration;   // in minutes
  final RideRequestStatus status;
  final DateTime timestamp;

  RideRequestModel({
    required this.id,
    required this.userId,
    this.userName = 'Passenger',
    this.userPhone = '',
    this.userProfileImage = '',
    required this.pickupAddress,
    required this.dropoffAddress,
    required this.pickupLat,
    required this.pickupLng,
    required this.dropoffLat,
    required this.dropoffLng,
    this.estimatedFare = 0.0,
    this.estimatedDistance = 0.0,
    this.estimatedDuration = 0,
    this.status = RideRequestStatus.pending,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  factory RideRequestModel.fromJson(Map<String, dynamic> json, {String? docId}) {
    return RideRequestModel(
      id: docId ?? json['id'] ?? '',
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? 'Passenger',
      userPhone: json['userPhone'] ?? '',
      userProfileImage: json['userProfileImage'] ?? '',
      pickupAddress: json['pickupAddress'] ?? '',
      dropoffAddress: json['dropoffAddress'] ?? '',
      pickupLat: (json['pickupLat'] ?? 0.0).toDouble(),
      pickupLng: (json['pickupLng'] ?? 0.0).toDouble(),
      dropoffLat: (json['dropoffLat'] ?? 0.0).toDouble(),
      dropoffLng: (json['dropoffLng'] ?? 0.0).toDouble(),
      estimatedFare: (json['estimatedFare'] ?? 0.0).toDouble(),
      estimatedDistance: (json['estimatedDistance'] ?? 0.0).toDouble(),
      estimatedDuration: json['estimatedDuration'] ?? 0,
      status: _statusFromString(json['status']),
      timestamp: json['timestamp'] != null
          ? (json['timestamp'] is Timestamp
              ? (json['timestamp'] as Timestamp).toDate()
              : DateTime.parse(json['timestamp'].toString()))
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userPhone': userPhone,
      'userProfileImage': userProfileImage,
      'pickupAddress': pickupAddress,
      'dropoffAddress': dropoffAddress,
      'pickupLat': pickupLat,
      'pickupLng': pickupLng,
      'dropoffLat': dropoffLat,
      'dropoffLng': dropoffLng,
      'estimatedFare': estimatedFare,
      'estimatedDistance': estimatedDistance,
      'estimatedDuration': estimatedDuration,
      'status': status.name,
      'timestamp': FieldValue.serverTimestamp(),
    };
  }

  static RideRequestStatus _statusFromString(String? status) {
    switch (status) {
      case 'accepted':
        return RideRequestStatus.accepted;
      case 'rejected':
        return RideRequestStatus.rejected;
      case 'cancelled':
        return RideRequestStatus.cancelled;
      case 'expired':
        return RideRequestStatus.expired;
      default:
        return RideRequestStatus.pending;
    }
  }
}
