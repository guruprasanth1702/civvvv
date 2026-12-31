import 'package:flutter/material.dart';

class OnboardingPageData {
  const OnboardingPageData({
    required this.badge,
    required this.title,
    required this.description,
    required this.icon,
    required this.highlights,
    required this.accentLight,
    required this.accentDark,
    required this.containerLight,
    required this.containerDark,
  });

  final String badge;
  final String title;
  final String description;
  final IconData icon;
  final List<String> highlights;
  final Color accentLight;
  final Color accentDark;
  final Color containerLight;
  final Color containerDark;
}
