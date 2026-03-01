import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/destination_models.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final ApiService _api = ApiService();
  bool _loading = true;
  bool _saving = false;
  List<Destination> _favorites = [];
  List<Destination> _discover = [];

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    try {
      final favResponse = await _api.getMyFavoriteDestinations(limit: 100);
      final favItems = List<Map<String, dynamic>>.from(favResponse.data ?? []);
      _favorites = favItems.map(Destination.fromJson).toList();

      final allResponse = await _api.getDestinations(limit: 20, featured: true);
      final allItems = List<Map<String, dynamic>>.from(allResponse.data['items'] ?? []);
      _discover = allItems.map(Destination.fromJson).toList();
    } catch (_) {
      _favorites = [];
      _discover = [];
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _toggleFavorite(Destination destination, bool shouldFavorite) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      if (shouldFavorite) {
        await _api.addDestinationToFavorites(destination.id);
      } else {
        await _api.removeDestinationFromFavorites(destination.id);
      }
      await _refresh();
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
    final favoriteIds = _favorites.map((e) => e.id).toSet();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          'Favoris',
          style: GoogleFonts.montserrat(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _loading ? null : _refresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Mes favoris (${_favorites.length})',
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (_favorites.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Aucun favori pour le moment. Ajoute des lieux ci-dessous.',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    )
                  else
                    ..._favorites.map(
                      (item) => _DestinationTile(
                        destination: item,
                        isFavorite: true,
                        loading: _saving,
                        onFavoriteTap: () => _toggleFavorite(item, false),
                      ),
                    ),
                  const SizedBox(height: 24),
                  Text(
                    'Découvrir et ajouter',
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ..._discover.map(
                    (item) => _DestinationTile(
                      destination: item,
                      isFavorite: favoriteIds.contains(item.id),
                      loading: _saving,
                      onFavoriteTap: () =>
                          _toggleFavorite(item, !favoriteIds.contains(item.id)),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _DestinationTile extends StatelessWidget {
  final Destination destination;
  final bool isFavorite;
  final bool loading;
  final VoidCallback onFavoriteTap;

  const _DestinationTile({
    required this.destination,
    required this.isFavorite,
    required this.loading,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        title: Text(destination.title),
        subtitle: Text(destination.region),
        trailing: IconButton(
          onPressed: loading ? null : onFavoriteTap,
          icon: Icon(
            isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            color: isFavorite ? AppColors.primary : AppColors.textMuted,
          ),
        ),
        onTap: () => Navigator.pushNamed(
          context,
          '/artifact_detail',
          arguments: {'destinationId': destination.id},
        ),
      ),
    );
  }
}
