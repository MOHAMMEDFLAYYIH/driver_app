import 'package:cloud_firestore/cloud_firestore.dart';

enum TripStatus { ongoing, completed, cancelled }

class TripModel {
  final String id;
  final String rideRequestId;
  final String driverId;
  final String userId;
  final String userName;
  final String pickupAddress;
  final String dropoffAddress;
  final double pickupLat;
  final double pickupLng;
  final double dropoffLat;
  final double dropoffLng;
  final double fare;
  final double distance; // in km
  final int duration;    // in minutes
  final TripStatus status;
  final double? rating;
  final DateTime startTime;
  final DateTime? endTime;

  TripModel({
    required this.id,
    required this.rideRequestId,
    required this.driverId,
    required this.userId,
    this.userName = '',
    required this.pickupAddress,
    required this.dropoffAddress,
    required this.pickupLat,
    required this.pickupLng,
    required this.dropoffLat,
    required this.dropoffLng,
    this.fare = 0.0,
    this.distance = 0.0,
    this.duration = 0,
    this.status = TripStatus.ongoing,
    this.rating,
    DateTime? startTime,
    this.endTime,
  }) : startTime = startTime ?? DateTime.now();

  factory TripModel.fromJson(Map<String, dynamic> json, {String? docId}) {
    return TripModel(
      id: docId ?? json['id'] ?? '',
      rideRequestId: json['rideRequestId'] ?? '',
      driverId: json['driverId'] ?? '',
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      pickupAddress: json['pickupAddress'] ?? '',
      dropoffAddress: json['dropoffAddress'] ?? '',
      pickupLat: (json['pickupLat'] ?? 0.0).toDouble(),
      pickupLng: (json['pickupLng'] ?? 0.0).toDouble(),
      dropoffLat: (json['dropoffLat'] ?? 0.0).toDouble(),
      dropoffLng: (json['dropoffLng'] ?? 0.0).toDouble(),
      fare: (json['fare'] ?? 0.0).toDouble(),
      distance: (json['distance'] ?? 0.0).toDouble(),
      duration: json['duration'] ?? 0,
      status: _statusFromString(json['status']),
      rating: json['rating']?.toDouble(),
      startTime: json['startTime'] != null
          ? (json['startTime'] as Timestamp).toDate()
          : DateTime.now(),
      endTime: json['endTime'] != null
          ? (json['endTime'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rideRequestId': rideRequestId,
      'driverId': driverId,
      'userId': userId,
      'userName': userName,
      'pickupAddress': pickupAddress,
      'dropoffAddress': dropoffAddress,
      'pickupLat': pickupLat,
      'pickupLng': pickupLng,
      'dropoffLat': dropoffLat,
      'dropoffLng': dropoffLng,
      'fare': fare,
      'distance': distance,
      'duration': duration,
      'status': status.name,
      'rating': rating,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': endTime != null ? Timestamp.fromDate(endTime!) : null,
    };
  }

  static TripStatus _statusFromString(String? status) {
    switch (status) {
      case 'completed':
        return TripStatus.completed;
      case 'cancelled':
        return TripStatus.cancelled;
      default:
        return TripStatus.ongoing;
    }
  }
}
