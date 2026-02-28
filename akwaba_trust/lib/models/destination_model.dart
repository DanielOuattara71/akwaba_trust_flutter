// ─────────────────────────────────────────────
// Models for Akwaba Trust App
// ─────────────────────────────────────────────

class DestinationModel {
  final String id;
  final String name;
  final String country;
  final String category;
  final String categoryLabel;
  final String imageUrl;
  final String travelTime;
  final double rating;
  final int lovedPercent;
  final bool isTrending;
  final String description;

  const DestinationModel({
    required this.id,
    required this.name,
    required this.country,
    required this.category,
    required this.categoryLabel,
    required this.imageUrl,
    required this.travelTime,
    required this.rating,
    this.lovedPercent = 0,
    this.isTrending = false,
    this.description = '',
  });
}

class LivePulseModel {
  final int activeExplorers;
  final List<String> recentUserAvatars;

  const LivePulseModel({
    required this.activeExplorers,
    required this.recentUserAvatars,
  });
}

// ─────────────────────────────────────────────
// Mock data
// ─────────────────────────────────────────────
class AppData {
  static const List<DestinationModel> aiRecommended = [
    DestinationModel(
      id: 'grand_bassam',
      name: 'Grand Bassam Heritage',
      country: "Côte d'Ivoire",
      category: 'historical_gem',
      categoryLabel: 'HISTORICAL GEM',
      imageUrl:
          'https://images.unsplash.com/photo-1580502304784-8985b7eb7260?w=600',
      travelTime: '2h 30m',
      rating: 4.8,
      lovedPercent: 98,
    ),
    DestinationModel(
      id: 'karfiguela',
      name: 'Karfiguela Falls',
      country: 'Burkina Faso',
      category: 'natural_wonder',
      categoryLabel: 'NATURAL WONDER',
      imageUrl:
          'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=600',
      travelTime: '4h 00m',
      rating: 4.6,
      lovedPercent: 94,
    ),
  ];

  static const List<DestinationModel> trendingHiddenGems = [
    DestinationModel(
      id: 'tiebele',
      name: 'Tiébélé Royal Court',
      country: 'Burkina Faso',
      category: 'cultural_heritage',
      categoryLabel: 'Cultural Heritage',
      imageUrl:
          'https://images.unsplash.com/photo-1571996514820-9b6b09f76e98?w=300',
      travelTime: '6h 00m',
      rating: 4.9,
      isTrending: true,
      description: 'Discover unique architecture',
    ),
    DestinationModel(
      id: 'dantokpa',
      name: 'Dantokpa Market',
      country: 'Benin',
      category: 'artisan_experience',
      categoryLabel: 'Artisan Experience',
      imageUrl:
          'https://images.unsplash.com/photo-1558769132-cb1aea458c5e?w=300',
      travelTime: '3h 00m',
      rating: 4.7,
      isTrending: true,
      description: "Benin's largest open market",
    ),
  ];

  static const LivePulseModel livePulse = LivePulseModel(
    activeExplorers: 1240,
    recentUserAvatars: [
      'https://i.pravatar.cc/40?img=1',
      'https://i.pravatar.cc/40?img=2',
      'https://i.pravatar.cc/40?img=3',
    ],
  );
}
