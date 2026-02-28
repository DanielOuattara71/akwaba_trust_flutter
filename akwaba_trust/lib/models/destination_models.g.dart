// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'destination_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Destination _$DestinationFromJson(Map<String, dynamic> json) => Destination(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      location_lat: (json['location_lat'] as num).toDouble(),
      location_lng: (json['location_lng'] as num).toDouble(),
      address: json['address'] as String,
      region: json['region'] as String,
      country: json['country'] as String,
      image_url: json['image_url'] as String?,
      rating: (json['rating'] as num).toDouble(),
      visit_duration: json['visit_duration'] as String?,
      entry_fee: (json['entry_fee'] as num?)?.toDouble(),
      is_featured: json['is_featured'] as bool,
      is_active: json['is_active'] as bool,
      owner_id: (json['owner_id'] as num?)?.toInt(),
      created_at: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$DestinationToJson(Destination instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'category': instance.category,
      'location_lat': instance.location_lat,
      'location_lng': instance.location_lng,
      'address': instance.address,
      'region': instance.region,
      'country': instance.country,
      'image_url': instance.image_url,
      'rating': instance.rating,
      'visit_duration': instance.visit_duration,
      'entry_fee': instance.entry_fee,
      'is_featured': instance.is_featured,
      'is_active': instance.is_active,
      'owner_id': instance.owner_id,
      'created_at': instance.created_at.toIso8601String(),
    };

Review _$ReviewFromJson(Map<String, dynamic> json) => Review(
      id: (json['id'] as num).toInt(),
      rating: (json['rating'] as num).toInt(),
      comment: json['comment'] as String?,
      user_id: (json['user_id'] as num).toInt(),
      destination_id: (json['destination_id'] as num).toInt(),
      created_at: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$ReviewToJson(Review instance) => <String, dynamic>{
      'id': instance.id,
      'rating': instance.rating,
      'comment': instance.comment,
      'user_id': instance.user_id,
      'destination_id': instance.destination_id,
      'created_at': instance.created_at.toIso8601String(),
    };

PaginatedDestinations _$PaginatedDestinationsFromJson(
        Map<String, dynamic> json) =>
    PaginatedDestinations(
      items: (json['items'] as List<dynamic>)
          .map((e) => Destination.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: (json['total'] as num).toInt(),
      page: (json['page'] as num).toInt(),
      size: (json['size'] as num).toInt(),
      pages: (json['pages'] as num).toInt(),
    );

Map<String, dynamic> _$PaginatedDestinationsToJson(
        PaginatedDestinations instance) =>
    <String, dynamic>{
      'items': instance.items,
      'total': instance.total,
      'page': instance.page,
      'size': instance.size,
      'pages': instance.pages,
    };

CreateReviewRequest _$CreateReviewRequestFromJson(Map<String, dynamic> json) =>
    CreateReviewRequest(
      rating: (json['rating'] as num).toInt(),
      comment: json['comment'] as String?,
    );

Map<String, dynamic> _$CreateReviewRequestToJson(
        CreateReviewRequest instance) =>
    <String, dynamic>{
      'rating': instance.rating,
      'comment': instance.comment,
    };
