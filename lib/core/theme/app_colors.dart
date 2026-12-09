import 'package:flutter/material.dart';

/// The Clinic Translator colour system.
class AppColors {
  AppColors._();

  // Brand
  static const Color brandBlue = Color(0xFF1D5FD1);
  static const Color brandTeal = Color(0xFF0FA3A3);
  static const Color brandNavy = Color(0xFF0B1F3A);

  // Neutrals
  static const Color ink = Color(0xFF0F172A);
  static const Color slate = Color(0xFF64748B);
  static const Color mist = Color(0xFFF4F7FB);
  static const Color line = Color(0xFFE2E8F0);

  // Semantic
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);
  static const Color danger = Color(0xFFDC2626);

  /// Each side of the conversation keeps a fixed colour so people learn
  /// "my side is blue" / "my side is green" regardless of the theme accent.
  static const Color staffSide = Color(0xFF1D5FD1);
  static const Color patientSide = Color(0xFF0E9384);

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [brandBlue, brandTeal],
  );

  /// Accent colours offered in Settings > Appearance.
  static const List<AccentOption> accents = [
    AccentOption('Clinic Blue', Color(0xFF1D5FD1)),
    AccentOption('Care Teal', Color(0xFF0F9D9A)),
    AccentOption('Calm Indigo', Color(0xFF4F46E5)),
    AccentOption('Healing Green', Color(0xFF15803D)),
    AccentOption('Ocean', Color(0xFF0369A1)),
  ];
}

class AccentOption {
  const AccentOption(this.name, this.color);
  final String name;
  final Color color;
}
