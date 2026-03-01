import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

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
  
  late Future<List<ArtisanLocation>> _artisansFuture;

  @override
  void initState() {
    super.initState();
    _artisansFuture = _loadArtisans();
  }

  Future<List<ArtisanLocation>> _loadArtisans() async {
    try {
      final response = await ApiService().getExploreArtisans();
      final items = List<Map<String, dynamic>>.from(response.data['items'] ?? []);
      return items
          .map(
            (item) => ArtisanLocation(
              id: item['id'].toString(),
              name: item['name'] ?? 'Artisan',
              position: LatLng(
                (item['lat'] as num).toDouble(),
                (item['lng'] as num).toDouble(),
              ),
              category: item['category'] ?? 'Craft',
              rating: ((item['rating'] ?? 4.5) as num).toDouble(),
              image: item['image'] ?? '',
            ),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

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
          child: FutureBuilder<List<ArtisanLocation>>(
            future: _artisansFuture,
            builder: (context, snapshot) {
              final artisans = snapshot.data ?? [];
              return ClipRRect(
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
                      markers: artisans.map((artisan) => _buildMarker(artisan)).toList(),
                    ),
                  ],
                ),
              );
            },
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
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _api = ApiService();
  final _picker = ImagePicker();
  final _nameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  bool _showPhoneField = false;
  String _email = '';
  String? _avatarUrl;
  Uint8List? _avatarBytes;
  String? _avatarFilename;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() => _loading = true);
    try {
      final me = await ApiService().getCurrentUser();
      final data = Map<String, dynamic>.from(me.data);
      _nameCtrl.text = (data['full_name'] ?? '').toString();
      _usernameCtrl.text = (data['username'] ?? '').toString();
      _email = (data['email'] ?? '').toString();
      _emailCtrl.text = _email;
      final phone = (data['phone'] ?? '').toString();
      _phoneCtrl.text = phone;
      _showPhoneField = phone.trim().isNotEmpty;
      _avatarUrl = ApiService.resolvePublicUrl(data['avatar_url']?.toString());
    } catch (_) {
      final user = AuthService().currentUser;
      if (user != null) {
        _nameCtrl.text = user.full_name;
        _usernameCtrl.text = user.username;
        _email = user.email;
        _emailCtrl.text = _email;
        final phone = user.phone ?? '';
        _phoneCtrl.text = phone;
        _showPhoneField = phone.trim().isNotEmpty;
        _avatarUrl = ApiService.resolvePublicUrl(user.avatar_url);
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _pickAvatar() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 88,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _avatarBytes = bytes;
      _avatarFilename = file.name;
    });
  }

  Future<void> _saveProfile() async {
    if (_nameCtrl.text.trim().isEmpty || _usernameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nom et username sont obligatoires.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final response = await _api.updateProfile(
        fullName: _nameCtrl.text.trim(),
        username: _usernameCtrl.text.trim(),
        phone: (_showPhoneField && _phoneCtrl.text.trim().isNotEmpty) ? _phoneCtrl.text.trim() : null,
        avatarBytes: _avatarBytes,
        avatarFilename: _avatarFilename,
      );
      final data = Map<String, dynamic>.from(response.data ?? {});
      _avatarUrl = ApiService.resolvePublicUrl(data['avatar_url']?.toString());
      _avatarBytes = null;
      _avatarFilename = null;
      await AuthService().refreshCurrentUser();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil mis à jour avec succès.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final role = (AuthService().currentUser?.role ?? 'member').toUpperCase();
    ImageProvider<Object>? avatarProvider;
    if (_avatarBytes != null) {
      avatarProvider = MemoryImage(_avatarBytes!);
    } else if (_avatarUrl != null && _avatarUrl!.isNotEmpty) {
      avatarProvider = NetworkImage(_avatarUrl!);
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 52,
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  backgroundImage: avatarProvider,
                  child: (_avatarBytes == null && (_avatarUrl == null || _avatarUrl!.isEmpty))
                      ? const Icon(Icons.person_outline_rounded, size: 48, color: AppColors.primary)
                      : null,
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: InkWell(
                    onTap: _pickAvatar,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(8),
                      child: const Icon(Icons.photo_camera_outlined, color: Colors.white, size: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              'Rôle: $role',
              style: const TextStyle(color: AppColors.textMuted),
            ),
          ),
          const SizedBox(height: 20),
          _ProfileField(
            label: 'Nom complet',
            controller: _nameCtrl,
            icon: Icons.badge_outlined,
          ),
          const SizedBox(height: 12),
          _ProfileField(
            label: 'Username',
            controller: _usernameCtrl,
            icon: Icons.alternate_email,
          ),
          const SizedBox(height: 12),
          _ProfileField(
            label: 'Email',
            controller: _emailCtrl,
            icon: Icons.email_outlined,
            enabled: false,
          ),
          const SizedBox(height: 12),
          if (_showPhoneField)
            _ProfileField(
              label: 'Téléphone',
              controller: _phoneCtrl,
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            )
          else
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () {
                  setState(() => _showPhoneField = true);
                },
                icon: const Icon(Icons.add_call, size: 18),
                label: const Text('Ajouter un téléphone'),
              ),
            ),
          if (_showPhoneField)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _phoneCtrl.clear();
                    _showPhoneField = false;
                  });
                },
                child: const Text('Retirer téléphone'),
              ),
            ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Email et username viennent de ton inscription.',
              style: GoogleFonts.montserrat(
                fontSize: 11,
                color: AppColors.textMuted,
              ),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _saving ? null : _saveProfile,
              icon: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(
                _saving ? 'Enregistrement...' : 'Enregistrer les modifications',
                style: GoogleFonts.montserrat(fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final TextInputType? keyboardType;
  final bool enabled;

  const _ProfileField({
    required this.label,
    required this.controller,
    required this.icon,
    this.keyboardType,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.textMuted),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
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
