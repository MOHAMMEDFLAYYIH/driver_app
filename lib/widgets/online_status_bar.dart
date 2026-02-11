import 'package:flutter/material.dart';
import '../config/app_colors.dart';

/// Reusable top status bar showing online/offline status with animated toggle.
class OnlineStatusBar extends StatelessWidget {
  final bool isOnline;
  final VoidCallback onToggle;

  const OnlineStatusBar({
    super.key,
    required this.isOnline,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          // Status indicator dot
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: isOnline ? AppColors.online : AppColors.offline,
              shape: BoxShape.circle,
              boxShadow: isOnline
                  ? [
                      BoxShadow(
                        color: AppColors.online.withOpacity(0.5),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ]
                  : [],
            ),
          ),
          const SizedBox(width: 12),

          // Status text
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Text(
                isOnline ? 'You are Online' : 'You are Offline',
                key: ValueKey(isOnline),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: isOnline ? AppColors.online : AppColors.textSecondary,
                ),
              ),
            ),
          ),

          // Toggle switch
          Switch.adaptive(
            value: isOnline,
            onChanged: (_) => onToggle(),
            activeColor: AppColors.online,
            activeTrackColor: AppColors.online.withOpacity(0.3),
          ),
        ],
      ),
    );
  }
}
