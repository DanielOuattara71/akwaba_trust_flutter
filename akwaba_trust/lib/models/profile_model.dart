import 'package:flutter/material.dart';

class BadgeModel {
  final String id;
  final String label;
  final IconData icon;
  final bool isUnlocked;
  const BadgeModel(
      {required this.id,
      required this.label,
      required this.icon,
      this.isUnlocked = true});
}

class FavoriteStoryModel {
  final String id;
  final String title;
  final String subtitle;
  final String thumbnailUrl;
  const FavoriteStoryModel(
      {required this.id,
      required this.title,
      required this.subtitle,
      required this.thumbnailUrl});
}

class JourneyMilestoneModel {
  final String date;
  final String title;
  final String description;
  final IconData icon;
  const JourneyMilestoneModel(
      {required this.date,
      required this.title,
      required this.description,
      required this.icon});
}
