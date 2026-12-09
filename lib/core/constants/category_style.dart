import 'package:flutter/material.dart';

/// Icon and colour for each phrasebook category.
class CategoryStyle {
  const CategoryStyle(this.icon, this.color);
  final IconData icon;
  final Color color;

  static const Map<String, CategoryStyle> _styles = {
    'greetings': CategoryStyle(Icons.waving_hand_rounded, Color(0xFF2563EB)),
    'registration': CategoryStyle(Icons.badge_rounded, Color(0xFF7C3AED)),
    'symptoms': CategoryStyle(Icons.sick_rounded, Color(0xFFDB2777)),
    'pain': CategoryStyle(Icons.personal_injury_rounded, Color(0xFFEA580C)),
    'emergencies': CategoryStyle(Icons.emergency_rounded, Color(0xFFDC2626)),
    'allergies': CategoryStyle(Icons.warning_amber_rounded, Color(0xFFD97706)),
    'medication': CategoryStyle(Icons.medication_rounded, Color(0xFF0D9488)),
    'history': CategoryStyle(Icons.history_edu_rounded, Color(0xFF4F46E5)),
    'directions': CategoryStyle(Icons.signpost_rounded, Color(0xFF0284C7)),
    'appointments': CategoryStyle(Icons.event_available_rounded, Color(0xFF16A34A)),
    'instructions': CategoryStyle(Icons.checklist_rounded, Color(0xFF0891B2)),
    'general': CategoryStyle(Icons.forum_rounded, Color(0xFF64748B)),
  };

  static CategoryStyle of(String id) =>
      _styles[id] ?? const CategoryStyle(Icons.translate_rounded, Color(0xFF64748B));
}
