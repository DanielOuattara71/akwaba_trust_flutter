import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

import '../models/profile_model.dart';

// ─────────────────────────────────────────────
// ProfileScreen
// ─────────────────────────────────────────────
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const _badges = [
    BadgeModel(
        id: 'linguist',
        label: 'Linguist',
        icon: Icons.menu_book_outlined,
        isUnlocked: true),
    BadgeModel(
        id: 'pathfinder',
        label: 'Pathfinder',
        icon: Icons.explore_outlined,
        isUnlocked: true),
    BadgeModel(
        id: 'scribe',
        label: 'Scribe',
        icon: Icons.draw_outlined,
        isUnlocked: true),
    BadgeModel(
        id: 'elder',
        label: 'Elder',
        icon: Icons.lock_outline_rounded,
        isUnlocked: false),
  ];

  static const _favorites = [
    FavoriteStoryModel(
      id: 'anansi',
      title: 'The Legend of Anansi',
      subtitle: 'West African Folklore',
      thumbnailUrl: '',
    ),
    FavoriteStoryModel(
      id: 'kente',
      title: 'Origins of the Kente',
      subtitle: 'Bonwire, Ghana',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1547036967-23d11aacaee0?w=200',
    ),
  ];

  static const _milestones = [
    JourneyMilestoneModel(
      date: 'JANUARY 2024',
      title: "Reached 'Heritage Guardian' Status",
      description: 'Awarded for 100+ verified story verifications.',
      icon: Icons.verified_outlined,
    ),
    JourneyMilestoneModel(
      date: 'DECEMBER 2023',
      title: 'Explored Ashanti Kingdom Roots',
      description: 'Discovered 12 oral records from Kumasi region.',
      icon: Icons.location_on_outlined,
    ),
    JourneyMilestoneModel(
      date: 'OCTOBER 2023',
      title: 'Joined the Akwaba Movement',
      description: 'Started the journey to preserve oral traditions.',
      icon: Icons.history_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _ProfileAppBar(),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── User header ──
            _UserHeader(),

            const SizedBox(height: 20),

            // ── Contributions card ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _ContributionsCard(
                count: 1248,
                monthlyGrowth: 12,
              ),
            ),

            const SizedBox(height: 24),

            // ── Badges ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  const Icon(Icons.workspace_premium_outlined,
                      color: AppColors.textPrimary, size: 22),
                  const SizedBox(width: 8),
                  Text('Badges Earned',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      )),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: _badges
                    .map((b) => _BadgeChip(badge: b))
                    .toList(),
              ),
            ),

            const SizedBox(height: 28),

            // ── Favorite stories ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Favorite Stories',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      )),
                  GestureDetector(
                    onTap: () {},
                    child: Text('View all',
                        style: GoogleFonts.dmSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accent,
                        )),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2))
                  ],
                ),
                child: Column(
                  children: _favorites
                      .asMap()
                      .entries
                      .map((e) => Column(
                            children: [
                              _FavoriteStoryTile(story: e.value),
                              if (e.key < _favorites.length - 1)
                                Divider(
                                    height: 1,
                                    color: AppColors.background,
                                    indent: 16,
                                    endIndent: 16),
                            ],
                          ))
                      .toList(),
                ),
              ),
            ),

            const SizedBox(height: 28),

            // ── Cultural journey timeline ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text('My Cultural Journey',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  )),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _CulturalJourneyTimeline(milestones: _milestones),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: _ProfileBottomNav(currentIndex: 3),
    );
  }
}

// ─────────────────────────────────────────────
// AppBar
// ─────────────────────────────────────────────
class _ProfileAppBar extends StatelessWidget implements PreferredSizeWidget {
  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.menu, color: AppColors.textPrimary),
        onPressed: () {},
      ),
      title: Text('Profile',
          style: GoogleFonts.dmSans(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          )),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.settings_outlined, color: AppColors.accent),
          onPressed: () {},
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// User header section
// ─────────────────────────────────────────────
class _UserHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 20),
          // Avatar with gold ring
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.accent, width: 3),
              boxShadow: [
                BoxShadow(
                    color: AppColors.accent.withOpacity(0.2),
                    blurRadius: 16,
                    spreadRadius: 2)
              ],
            ),
            child: ClipOval(
              child: Image.network(
                'https://images.unsplash.com/photo-1531123897727-8f129e1688ce?w=300',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: const Color(0xFF5C3A1E),
                  child: const Icon(Icons.person,
                      size: 50, color: Colors.white54),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text('Akwaba Explorer',
              style: GoogleFonts.playfairDisplay(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              )),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.verified_rounded,
                  color: AppColors.accent, size: 16),
              const SizedBox(width: 5),
              Text('Heritage Guardian',
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accent,
                  )),
            ],
          ),
          const SizedBox(height: 5),
          Text('Preserving stories since Oct 2023',
              style: GoogleFonts.dmSans(
                fontSize: 13,
                color: AppColors.textMuted,
              )),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Contributions card
// ─────────────────────────────────────────────
class _ContributionsCard extends StatelessWidget {
  final int count;
  final int monthlyGrowth;

  const _ContributionsCard(
      {required this.count, required this.monthlyGrowth});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('ORAL HERITAGE CONTRIBUTIONS',
                  style: GoogleFonts.dmSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                    letterSpacing: 1.2,
                  )),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.account_balance_wallet_outlined,
                    color: AppColors.accent, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                _formatCount(count),
                style: GoogleFonts.playfairDisplay(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text('+$monthlyGrowth% this month',
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.green.shade700,
                    )),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text('Micro-royalties directly supporting storytellers',
              style: GoogleFonts.dmSans(
                fontSize: 12,
                color: AppColors.textMuted,
                fontStyle: FontStyle.italic,
              )),
        ],
      ),
    );
  }

  String _formatCount(int n) {
    if (n >= 1000) {
      return '${(n ~/ 1000)},${(n % 1000).toString().padLeft(3, '0')}';
    }
    return n.toString();
  }
}

// ─────────────────────────────────────────────
// Badge chip
// ─────────────────────────────────────────────
class _BadgeChip extends StatelessWidget {
  final BadgeModel badge;
  const _BadgeChip({required this.badge});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: badge.isUnlocked
                ? (badge.id == 'scribe'
                    ? const Color(0xFFD6E8F5)
                    : const Color(0xFFF0E8D8))
                : const Color(0xFFE8E8E8),
            shape: BoxShape.circle,
          ),
          child: Icon(
            badge.icon,
            size: 28,
            color: badge.isUnlocked
                ? (badge.id == 'scribe'
                    ? const Color(0xFF4A7FA5)
                    : AppColors.accent)
                : const Color(0xFFAAAAAA),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          badge.label,
          style: GoogleFonts.dmSans(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: badge.isUnlocked
                ? AppColors.textPrimary
                : AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// Favorite story tile
// ─────────────────────────────────────────────
class _FavoriteStoryTile extends StatelessWidget {
  final FavoriteStoryModel story;
  const _FavoriteStoryTile({required this.story});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: story.thumbnailUrl.isEmpty
                ? Container(
                    width: 56,
                    height: 56,
                    color: const Color(0xFF3A2A10),
                    child: const Icon(Icons.auto_stories,
                        color: Colors.white54, size: 24),
                  )
                : Image.network(
                    story.thumbnailUrl,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 56,
                      height: 56,
                      color: const Color(0xFF8B6914),
                    ),
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(story.title,
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    )),
                const SizedBox(height: 3),
                Text(story.subtitle,
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    )),
              ],
            ),
          ),
          const Icon(Icons.favorite_rounded, color: AppColors.accent, size: 22),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Cultural journey timeline
// ─────────────────────────────────────────────
class _CulturalJourneyTimeline extends StatelessWidget {
  final List<JourneyMilestoneModel> milestones;
  const _CulturalJourneyTimeline({required this.milestones});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: milestones.asMap().entries.map((e) {
        final isLast = e.key == milestones.length - 1;
        return _TimelineItem(
          milestone: e.value,
          isLast: isLast,
        );
      }).toList(),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final JourneyMilestoneModel milestone;
  final bool isLast;
  const _TimelineItem({required this.milestone, required this.isLast});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline indicator
          Column(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.accent, width: 2),
                ),
                child: Icon(milestone.icon,
                    size: 16, color: AppColors.accent),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: AppColors.accent.withOpacity(0.25),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          // Content
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 6),
                  Text(milestone.date,
                      style: GoogleFonts.dmSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accent,
                        letterSpacing: 1.2,
                      )),
                  const SizedBox(height: 3),
                  Text(milestone.title,
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      )),
                  const SizedBox(height: 3),
                  Text(milestone.description,
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Bottom Nav
// ─────────────────────────────────────────────
class _ProfileBottomNav extends StatelessWidget {
  final int currentIndex;
  const _ProfileBottomNav({required this.currentIndex});

  static const _items = [
    _NavEntry(icon: Icons.home_outlined, label: 'Home'),
    _NavEntry(icon: Icons.explore_outlined, label: 'Explore'),
    _NavEntry(icon: Icons.verified_user_outlined, label: 'Trust'),
    _NavEntry(icon: Icons.person_rounded, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 16,
              offset: const Offset(0, -4))
        ],
      ),
      child: Row(
        children: List.generate(_items.length, (i) {
          final isActive = i == currentIndex;
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(_items[i].icon,
                    size: 24,
                    color: isActive
                        ? AppColors.accent
                        : AppColors.navInactive),
                const SizedBox(height: 3),
                Text(_items[i].label,
                    style: GoogleFonts.dmSans(
                      fontSize: 10,
                      fontWeight: isActive
                          ? FontWeight.w700
                          : FontWeight.w400,
                      color: isActive
                          ? AppColors.accent
                          : AppColors.navInactive,
                    )),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _NavEntry {
  final IconData icon;
  final String label;
  const _NavEntry({required this.icon, required this.label});
}
