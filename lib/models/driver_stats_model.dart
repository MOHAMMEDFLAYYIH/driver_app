class DriverStatsModel {
  final String driverName;
  final String profileImageUrl;
  final double rating;
  final int totalCompletedTrips;
  final int totalCancelledTrips;
  final double totalKilometers;
  final double totalOnlineHours;

  DriverStatsModel({
    required this.driverName,
    required this.profileImageUrl,
    required this.rating,
    required this.totalCompletedTrips,
    required this.totalCancelledTrips,
    required this.totalKilometers,
    required this.totalOnlineHours,
  });

  factory DriverStatsModel.fromJson(Map<String, dynamic> json) {
    return DriverStatsModel(
      driverName: json['driverName'] ?? '',
      profileImageUrl: json['profileImageUrl'] ?? '',
      rating: (json['rating'] ?? 0.0).toDouble(),
      totalCompletedTrips: json['totalCompletedTrips'] ?? 0,
      totalCancelledTrips: json['totalCancelledTrips'] ?? 0,
      totalKilometers: (json['totalKilometers'] ?? 0.0).toDouble(),
      totalOnlineHours: (json['totalOnlineHours'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'driverName': driverName,
      'profileImageUrl': profileImageUrl,
      'rating': rating,
      'totalCompletedTrips': totalCompletedTrips,
      'totalCancelledTrips': totalCancelledTrips,
      'totalKilometers': totalKilometers,
      'totalOnlineHours': totalOnlineHours,
    };
  }
}
