import 'trip_model.dart';

class EarningsModel {
  final DateTime date;
  final double totalEarnings;
  final int totalTrips;
  final double totalDistance; // in km
  final int totalDuration;   // in minutes
  final List<TripModel> trips;

  EarningsModel({
    required this.date,
    this.totalEarnings = 0.0,
    this.totalTrips = 0,
    this.totalDistance = 0.0,
    this.totalDuration = 0,
    this.trips = const [],
  });

  factory EarningsModel.fromTrips(DateTime date, List<TripModel> trips) {
    double earnings = 0.0;
    double distance = 0.0;
    int duration = 0;

    for (final trip in trips) {
      earnings += trip.fare;
      distance += trip.distance;
      duration += trip.duration;
    }

    return EarningsModel(
      date: date,
      totalEarnings: earnings,
      totalTrips: trips.length,
      totalDistance: distance,
      totalDuration: duration,
      trips: trips,
    );
  }

  factory EarningsModel.fromJson(Map<String, dynamic> json) {
    return EarningsModel(
      date: DateTime.parse(json['date']),
      totalEarnings: (json['totalEarnings'] ?? 0.0).toDouble(),
      totalTrips: json['totalTrips'] ?? 0,
      totalDistance: (json['totalDistance'] ?? 0.0).toDouble(),
      totalDuration: json['totalDuration'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'totalEarnings': totalEarnings,
      'totalTrips': totalTrips,
      'totalDistance': totalDistance,
      'totalDuration': totalDuration,
    };
  }

  /// Formatted earnings string
  String get formattedEarnings => '\$${totalEarnings.toStringAsFixed(2)}';

  /// Formatted distance string
  String get formattedDistance => '${totalDistance.toStringAsFixed(1)} km';

  /// Formatted duration string
  String get formattedDuration {
    final hours = totalDuration ~/ 60;
    final minutes = totalDuration % 60;
    if (hours > 0) return '${hours}h ${minutes}m';
    return '${minutes}m';
  }
}
