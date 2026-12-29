import 'package:flutter/material.dart';
import 'package:plant_care_app/core/theme/app_colors.dart';

class StatCardData {
  const StatCardData({
    required this.value,
    required this.label,
    required this.icon,
    required this.tone,
    required this.description,
    required this.details,
  });

  final String value;
  final String label;
  final IconData icon;
  final Tone tone;
  final String description;
  final List<String> details;
}
