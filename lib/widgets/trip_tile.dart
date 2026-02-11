import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/app_colors.dart';
import '../models/trip_model.dart';

/// Single trip row for the trips history/earnings list.
class TripTile extends StatelessWidget {
  final TripModel trip;
  final VoidCallback? onTap;

  const TripTile({super.key, required this.trip, this.onTap});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('hh:mm a');
    final timeString = dateFormat.format(trip.startTime);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            // Trip icon
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                trip.status == TripStatus.completed
                    ? Icons.check_circle_outline
                    : Icons.cancel_outlined,
                color: _statusColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),

            // Trip details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    trip.dropoffAddress.isNotEmpty
                        ? trip.dropoffAddress
                        : 'Trip #${trip.id.substring(0, 6)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$timeString • ${trip.distance.toStringAsFixed(1)} km • ${trip.duration} min',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Fare
            Text(
              '\$${trip.fare.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _statusColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color get _statusColor {
    switch (trip.status) {
      case TripStatus.completed:
        return AppColors.online;
      case TripStatus.cancelled:
        return AppColors.error;
      default:
        return AppColors.warning;
    }
  }
}
