import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // BRAND COLORS
  static const Color primary = Color(0xFF174D3A);
  static const Color primaryDark = Color(0xFF103B2C);
  static const Color primaryLight = Color(0xFF36745A);
  static const Color lightGreen = Color(0xFFDCEAE1);

  // BACKGROUND AND SURFACE
  static const Color background = Color(0xFFF7F9F6);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSecondary = Color(0xFFF0F4F1);
  static const Color border = Color(0xFFDDE5DF);
  static const Color divider = Color(0xFFE5EBE6);

  // TEXT COLORS
  static const Color textDark = Color(0xFF1C2923);
  static const Color textSecondary = Color(0xFF52665A);
  static const Color textMuted = Color(0xFF78877E);
  static const Color textWhite = Color(0xFFFFFFFF);

  // STATUS COLORS
  static const Color success = Color(0xFF25834D);
  static const Color warning = Color(0xFFB7791F);
  static const Color error = Color(0xFFC62828);
  static const Color info = Color(0xFF2563EB);

  // APPOINTMENT STATUS
  static const Color pending = Color(0xFFB7791F);
  static const Color approved = primary;
  static const Color completed = Color(0xFF2563EB);
  static const Color rejected = Color(0xFFC62828);
  static const Color cancelled = Color(0xFF64748B);

  // STATUS BACKGROUNDS
  static const Color successLight = Color(0xFFE4F3E8);
  static const Color warningLight = Color(0xFFFFF3D6);
  static const Color errorLight = Color(0xFFFCE8E8);
  static const Color infoLight = Color(0xFFE7EFFF);
  static const Color cancelledLight = Color(0xFFECEFF3);

  // APPOINTMENT STATUS COLOR HELPER
  static Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return pending;
      case 'approved':
        return approved;
      case 'completed':
        return completed;
      case 'rejected':
        return rejected;
      case 'cancelled':
        return cancelled;
      default:
        return textSecondary;
    }
  }

  // APPOINTMENT STATUS BACKGROUND HELPER
  static Color statusBackground(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return warningLight;
      case 'approved':
        return lightGreen;
      case 'completed':
        return infoLight;
      case 'rejected':
        return errorLight;
      case 'cancelled':
        return cancelledLight;
      default:
        return surfaceSecondary;
    }
  }
}
