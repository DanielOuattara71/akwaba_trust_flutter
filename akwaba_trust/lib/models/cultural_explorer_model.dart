import 'package:flutter/material.dart';

class CulturalSiteModel {
  final String id;
  final String name;
  final String category;     // e.g. 'masks', 'gold', 'fort'
  final String categoryLabel;
  final double lat;
  final double lng;
  final double rating;
  final String imageUrl;
  final String tag;          // e.g. 'UNESCO World Heritage Site'
  final double distanceKm;
  bool isSelected;

  CulturalSiteModel({
    required this.id,
    required this.name,
    required this.category,
    required this.categoryLabel,
    required this.lat,
    required this.lng,
    required this.rating,
    required this.imageUrl,
    required this.tag,
    required this.distanceKm,
    this.isSelected = false,
  });
}

class FilterChipModel {
  final String id;
  final String label;
  final IconData icon;
  bool isActive;

  FilterChipModel({
    required this.id,
    required this.label,
    required this.icon,
    this.isActive = false,
  });
}
