import 'package:flutter/material.dart';

enum MilestoneStatus { completed, inProgress, locked }

class ProgressMilestoneModel {
  final String title;
  final String dateLabel;
  final MilestoneStatus status;
  // Only for IN_PROGRESS
  final String? inProgressSubtitle;
  final int? tasksCompleted;
  final int? totalTasks;

  const ProgressMilestoneModel({
    required this.title,
    required this.dateLabel,
    required this.status,
    this.inProgressSubtitle,
    this.tasksCompleted,
    this.totalTasks,
  });
}

class DigitalBadgeModel {
  final String id;
  final String label;
  final IconData icon;
  final bool isUnlocked;
  const DigitalBadgeModel(
      {required this.id,
      required this.label,
      required this.icon,
      this.isUnlocked = true});
}

class UnlockableRewardModel {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isClaimable;
  const UnlockableRewardModel(
      {required this.id,
      required this.title,
      required this.subtitle,
      required this.icon,
      this.isClaimable = false});
}
