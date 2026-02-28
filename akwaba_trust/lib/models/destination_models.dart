import 'package:json_annotation/json_annotation.dart';

part 'destination_models.g.dart';

@JsonSerializable()
class Destination {
  final int id;
  final String title;
  final String description;
  final String category;
  final double location_lat;
  final double location_lng;
  final String address;
  final String region;
  final String country;
  final String? image_url;
  final double rating;
  final String? visit_duration;
  final double? entry_fee;
  final bool is_featured;
  final bool is_active;
  final int? owner_id;
  final DateTime created_at;

  Destination({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location_lat,
    required this.location_lng,
    required this.address,
    required this.region,
    required this.country,
    this.image_url,
    required this.rating,
    this.visit_duration,
    this.entry_fee,
    required this.is_featured,
    required this.is_active,
    this.owner_id,
    required this.created_at,
  });

  factory Destination.fromJson(Map<String, dynamic> json) => _$DestinationFromJson(json);
  Map<String, dynamic> toJson() => _$DestinationToJson(this);
}

@JsonSerializable()
class Review {
  final int id;
  final int rating;
  final String? comment;
  final int user_id;
  final int destination_id;
  final DateTime created_at;

  Review({
    required this.id,
    required this.rating,
    this.comment,
    required this.user_id,
    required this.destination_id,
    required this.created_at,
  });

  factory Review.fromJson(Map<String, dynamic> json) => _$ReviewFromJson(json);
  Map<String, dynamic> toJson() => _$ReviewToJson(this);
}

@JsonSerializable()
class PaginatedDestinations {
  final List<Destination> items;
  final int total;
  final int page;
  final int size;
  final int pages;

  PaginatedDestinations({
    required this.items,
    required this.total,
    required this.page,
    required this.size,
    required this.pages,
  });

  factory PaginatedDestinations.fromJson(Map<String, dynamic> json) => _$PaginatedDestinationsFromJson(json);
  Map<String, dynamic> toJson() => _$PaginatedDestinationsToJson(this);
}

@JsonSerializable()
class CreateReviewRequest {
  final int rating;
  final String? comment;

  CreateReviewRequest({required this.rating, this.comment});

  factory CreateReviewRequest.fromJson(Map<String, dynamic> json) => _$CreateReviewRequestFromJson(json);
  Map<String, dynamic> toJson() => _$CreateReviewRequestToJson(this);
}
