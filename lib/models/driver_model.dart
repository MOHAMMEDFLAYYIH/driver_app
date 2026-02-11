import 'package:cloud_firestore/cloud_firestore.dart';

class DriverModel {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String profileImageUrl;
  final VehicleInfo vehicle;
  final bool isOnline;
  final double rating;
  final int totalTrips;
  final double latitude;
  final double longitude;
  final DateTime? lastUpdated;

  DriverModel({
    required this.id,
    required this.name,
    required this.phone,
    this.email = '',
    this.profileImageUrl = '',
    required this.vehicle,
    this.isOnline = false,
    this.rating = 5.0,
    this.totalTrips = 0,
    this.latitude = 0.0,
    this.longitude = 0.0,
    this.lastUpdated,
  });

  factory DriverModel.fromJson(Map<String, dynamic> json, {String? docId}) {
    return DriverModel(
      id: docId ?? json['id'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      profileImageUrl: json['profileImageUrl'] ?? '',
      vehicle: VehicleInfo.fromJson(json['vehicle'] ?? {}),
      isOnline: json['isOnline'] ?? false,
      rating: (json['rating'] ?? 5.0).toDouble(),
      totalTrips: json['totalTrips'] ?? 0,
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
      lastUpdated: json['lastUpdated'] != null
          ? (json['lastUpdated'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'profileImageUrl': profileImageUrl,
      'vehicle': vehicle.toJson(),
      'isOnline': isOnline,
      'rating': rating,
      'totalTrips': totalTrips,
      'latitude': latitude,
      'longitude': longitude,
      'lastUpdated': FieldValue.serverTimestamp(),
    };
  }

  DriverModel copyWith({
    String? name,
    String? phone,
    String? email,
    String? profileImageUrl,
    VehicleInfo? vehicle,
    bool? isOnline,
    double? rating,
    int? totalTrips,
    double? latitude,
    double? longitude,
  }) {
    return DriverModel(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      vehicle: vehicle ?? this.vehicle,
      isOnline: isOnline ?? this.isOnline,
      rating: rating ?? this.rating,
      totalTrips: totalTrips ?? this.totalTrips,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      lastUpdated: lastUpdated,
    );
  }
}

class VehicleInfo {
  final String plateNumber;
  final String model;
  final String color;
  final String year;

  VehicleInfo({
    required this.plateNumber,
    required this.model,
    required this.color,
    this.year = '',
  });

  factory VehicleInfo.fromJson(Map<String, dynamic> json) {
    return VehicleInfo(
      plateNumber: json['plateNumber'] ?? '',
      model: json['model'] ?? '',
      color: json['color'] ?? '',
      year: json['year'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'plateNumber': plateNumber,
      'model': model,
      'color': color,
      'year': year,
    };
  }
}
