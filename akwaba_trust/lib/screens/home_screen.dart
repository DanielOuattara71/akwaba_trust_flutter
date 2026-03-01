import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/home_widgets.dart';
import '../services/api_service.dart';
import '../models/destination_models.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<List<Destination>> _getAiRecommendations() async {
    try {
      final response = await ApiService().getAiRecommendations(limit: 10);
      if (response.statusCode == 200) {
        final paginatedResponse = PaginatedDestinations.fromJson(response.data);
        return paginatedResponse.items;
      }
      return [];
    } catch (e) {
      print('Error loading destinations: $e');
      return [];
    }
  }

  Future<List<Destination>> _getTrendingHiddenGems() async {
    try {
      final response = await ApiService().getTrendingHiddenGems(limit: 10);
      if (response.statusCode == 200) {
        final items = List<Map<String, dynamic>>.from(response.data['items'] ?? []);
        return items.map((json) => Destination.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error loading trending gems: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> _getLivePulseData() async {
    try {
      final response = await ApiService().getLivePulse();
      if (response.statusCode == 200) {
        return response.data;
      }
      return {
        'activeExplorers': 0,
        'recentUserAvatars': <String>[],
      };
    } catch (e) {
      print('Error loading live pulse: $e');
      return {
        'activeExplorers': 0,
        'recentUserAvatars': <String>[],
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),

          // ── AI Recommended Section ──
          SectionHeader(
            title: 'AI Recommended for You',
            icon: Icons.auto_awesome,
            showSeeAll: true,
            onSeeAll: () {},
          ),
          const SizedBox(height: 16),

          // Horizontal scroll of AI recommended cards
          SizedBox(
            height: 340,
            child: FutureBuilder<List<Destination>>(
              future: _getAiRecommendations(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Text(
                      'Aucune destination disponible',
                      style: GoogleFonts.dmSans(
                        fontSize: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(left: 20),
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    return AiRecommendedCard(
                      destination: snapshot.data![index],
                      onTap: () {
                        ApiService().trackAiEvent(
                          entityType: 'destination',
                          entityId: snapshot.data![index].id,
                          eventType: 'click',
                        );
                        // Navigate to artifact detail
                        Navigator.pushNamed(
                          context,
                          '/artifact_detail',
                          arguments: {
                            'destinationId': snapshot.data![index].id,
                            'destination': snapshot.data![index].toJson(),
                          },
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),

          const SizedBox(height: 28),

          // ── Trending Hidden Gems Section ──
          SectionHeader(
            title: 'Trending Hidden Gems',
            icon: Icons.explore_rounded,
            showSeeAll: false,
          ),
          const SizedBox(height: 12),

          // List of trending gems
          FutureBuilder<List<Destination>>(
            future: _getTrendingHiddenGems(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(
                  child: Text(
                    'Aucune destination tendance',
                    style: GoogleFonts.dmSans(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                );
              }

              return Column(
                children: snapshot.data!.take(3).map(
                  (destination) => TrendingGemListTile(
                    destination: destination,
                    onTap: () {
                      ApiService().trackAiEvent(
                        entityType: 'destination',
                        entityId: destination.id,
                        eventType: 'click',
                      );
                      Navigator.pushNamed(
                        context,
                        '/artifact_detail',
                        arguments: {
                          'destinationId': destination.id,
                          'destination': destination.toJson(),
                        },
                      );
                    },
                  ),
                ).toList(),
              );
            },
          ),

          const SizedBox(height: 20),

          // ── Live Visitor Pulse Card ──
          FutureBuilder(
            future: _getLivePulseData(),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                return LiveVisitorPulseCard(
                  activeExplorers: snapshot.data?['activeExplorers'] ?? 1240,
                  avatarUrls: List<String>.from(snapshot.data?['recentUserAvatars'] ?? []),
                );
              }
              return const Center(child: CircularProgressIndicator());
            },
          ),

          const SizedBox(height: 32),

          // ── Oral Heritage Section ──
          SectionHeader(
            title: 'Oral Heritage Stories',
            icon: Icons.history_edu,
            showSeeAll: true,
            onSeeAll: () {
              Navigator.pushNamed(context, '/oral_story');
            },
          ),
          const SizedBox(height: 16),

          // Featured oral story card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GestureDetector(
              onTap: () {
                Navigator.pushNamed(context, '/oral_story');
              },
              child: Container(
                height: 120,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.culturalHeritage,
                      AppColors.culturalHeritage.withValues(alpha: 0.8)
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'The Weaver\'s Prophecy',
                              style: AppTextStyles.cardTitle.copyWith(
                                color: Colors.white,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Listen to ancient stories',
                              style: AppTextStyles.cardMeta.copyWith(
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.play_arrow,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
