import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

// ─────────────────────────────────────────────
// Explore Screen with Interactive Map
// ─────────────────────────────────────────────
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  // Position initiale (Abidjan, Côte d'Ivoire)
  final LatLng _initialPosition = const LatLng(5.3600, -4.0083);
  final MapController _mapController = MapController();
  
  // Liste des artisans avec leurs positions
  final List<ArtisanLocation> _artisans = [
    ArtisanLocation(
      id: '1',
      name: 'Atelier de Poterie Traditionnelle',
      position: const LatLng(5.3600, -4.0083),
      category: 'Pottery',
      rating: 4.8,
      image: 'https://picsum.photos/seed/pottery/100/100.jpg',
    ),
    ArtisanLocation(
      id: '2',
      name: 'Sculpteur sur Bois',
      position: const LatLng(5.3700, -4.0200),
      category: 'Woodworking',
      rating: 4.9,
      image: 'https://picsum.photos/seed/wood/100/100.jpg',
    ),
    ArtisanLocation(
      id: '3',
      name: 'Tisserand de Kente',
      position: const LatLng(5.3500, -4.0100),
      category: 'Textile',
      rating: 4.7,
      image: 'https://picsum.photos/seed/textile/100/100.jpg',
    ),
    ArtisanLocation(
      id: '4',
      name: 'Artisan Bijoutier',
      position: const LatLng(5.3650, -4.0150),
      category: 'Jewelry',
      rating: 4.6,
      image: 'https://picsum.photos/seed/jewelry/100/100.jpg',
    ),
    ArtisanLocation(
      id: '5',
      name: 'Peintre Traditionnel',
      position: const LatLng(5.3550, -4.0050),
      category: 'Painting',
      rating: 4.9,
      image: 'https://picsum.photos/seed/painting/100/100.jpg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Barre de recherche
        Container(
          margin: const EdgeInsets.all(16),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Rechercher un artisan...',
              prefixIcon: const Icon(Icons.search, color: AppColors.culturalHeritage),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            ),
            style: GoogleFonts.montserrat(
              fontSize: 14,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        
        // Catégories
        Container(
          height: 50,
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildCategoryChip('Tous', true),
              _buildCategoryChip('Pottery', false),
              _buildCategoryChip('Woodworking', false),
              _buildCategoryChip('Textile', false),
              _buildCategoryChip('Jewelry', false),
              _buildCategoryChip('Painting', false),
            ],
          ),
        ),
        
        // Carte
        Expanded(
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _initialPosition,
                initialZoom: 13.0,
                minZoom: 10.0,
                maxZoom: 18.0,
                onTap: (tapPosition, point) {
                  _showLocationDetails(point);
                },
              ),
              children: [
                // Tile layer (OpenStreetMap)
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.akwaba_trust',
                  maxZoom: 19,
                ),
                
                // Markers layer
                MarkerLayer(
                  markers: _artisans.map((artisan) => _buildMarker(artisan)).toList(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryChip(String label, bool isSelected) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (value) {},
        backgroundColor: Colors.grey[200],
        selectedColor: AppColors.culturalHeritage.withValues(alpha: 0.2),
        checkmarkColor: AppColors.culturalHeritage,
        labelStyle: GoogleFonts.montserrat(
          color: isSelected ? AppColors.culturalHeritage : AppColors.textPrimary,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }

  Marker _buildMarker(ArtisanLocation artisan) {
    return Marker(
      point: artisan.position,
      width: 60,
      height: 80,
      child: GestureDetector(
        onTap: () => _showArtisanDetails(artisan),
        child: Column(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.culturalHeritage,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Image.network(
                  artisan.image,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      Icons.person,
                      color: Colors.white,
                      size: 24,
                    );
                  },
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 12),
                  const SizedBox(width: 2),
                  Text(
                    artisan.rating.toString(),
                    style: GoogleFonts.montserrat(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showArtisanDetails(ArtisanLocation artisan) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.4,
        maxChildSize: 0.8,
        minChildSize: 0.3,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.textMuted,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              
              // Artisan info
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      artisan.image,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 80,
                          height: 80,
                          color: AppColors.culturalHeritage.withValues(alpha: 0.1),
                          child: const Icon(
                            Icons.person,
                            color: AppColors.culturalHeritage,
                            size: 40,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          artisan.name,
                          style: GoogleFonts.montserrat(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          artisan.category,
                          style: GoogleFonts.montserrat(
                            fontSize: 14,
                            color: AppColors.culturalHeritage,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              '${artisan.rating} (124 avis)',
                              style: GoogleFonts.montserrat(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              
              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _mapController.move(artisan.position, 16.0);
                      },
                      icon: const Icon(Icons.map, size: 18),
                      label: Text(
                        'Voir sur la carte',
                        style: GoogleFonts.montserrat(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.culturalHeritage,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        // Navigation vers les détails
                      },
                      icon: const Icon(Icons.info_outline, size: 18),
                      label: Text(
                        'Plus d\'infos',
                        style: GoogleFonts.montserrat(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.culturalHeritage,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.culturalHeritage),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLocationDetails(LatLng point) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Position: ${point.latitude.toStringAsFixed(4)}, ${point.longitude.toStringAsFixed(4)}',
          style: GoogleFonts.montserrat(),
        ),
        backgroundColor: AppColors.culturalHeritage,
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Saved Screen (placeholder)
// ─────────────────────────────────────────────
class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.favorite_border_rounded,
              size: 64, color: AppColors.textMuted),
          const SizedBox(height: 16),
          Text(
            'Saved',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your saved destinations',
            style: TextStyle(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Profile Screen (placeholder)
// ─────────────────────────────────────────────
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 48,
            backgroundColor: AppColors.primary.withOpacity(0.1),
            child: Icon(Icons.person_outline_rounded,
                size: 48, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          Text(
            'Alex',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Akwaba Trust Member',
            style: TextStyle(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Empty Screen
// ─────────────────────────────────────────────
class EmptyScreen extends StatelessWidget {
  const EmptyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Text(
          '',
          style: TextStyle(
            color: AppColors.textMuted,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Artisan Location Model
// ─────────────────────────────────────────────
class ArtisanLocation {
  final String id;
  final String name;
  final LatLng position;
  final String category;
  final double rating;
  final String image;

  ArtisanLocation({
    required this.id,
    required this.name,
    required this.position,
    required this.category,
    required this.rating,
    required this.image,
  });
}
