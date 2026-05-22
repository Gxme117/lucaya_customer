import 'package:flutter/material.dart';

class AppColors {
  // Brand
  static const Color primary      = Color(0xFFFF6B35);  // LUCAYA orange
  static const Color primaryDark  = Color(0xFFE55A24);
  static const Color primaryLight = Color(0xFFFF8C5A);
  static const Color accent       = Color(0xFF2EC4B6);  // teal accent

  // Neutrals
  static const Color background   = Color(0xFFF8F8F8);
  static const Color surface      = Color(0xFFFFFFFF);
  static const Color divider      = Color(0xFFEEEEEE);

  // Text
  static const Color textPrimary   = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textHint      = Color(0xFFB0B7C3);

  // Status
  static const Color success  = Color(0xFF22C55E);
  static const Color warning  = Color(0xFFF59E0B);
  static const Color error    = Color(0xFFEF4444);
  static const Color info     = Color(0xFF3B82F6);

  // Order status colours
  static const Color statusPending    = Color(0xFFF59E0B);
  static const Color statusConfirmed  = Color(0xFF3B82F6);
  static const Color statusPreparing  = Color(0xFF8B5CF6);
  static const Color statusPickedUp   = Color(0xFF06B6D4);
  static const Color statusDelivered  = Color(0xFF22C55E);
  static const Color statusCancelled  = Color(0xFFEF4444);

  static Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
      case 'payment_pending': return statusPending;
      case 'confirmed':       return statusConfirmed;
      case 'preparing':       return statusPreparing;
      case 'ready_for_pickup':
      case 'picked_up':
      case 'on_the_way':      return statusPickedUp;
      case 'delivered':       return statusDelivered;
      case 'cancelled':
      case 'refunded':        return statusCancelled;
      default:                return textSecondary;
    }
  }
}
