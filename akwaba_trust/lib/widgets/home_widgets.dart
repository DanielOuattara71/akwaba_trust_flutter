import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// ─────────────────────────────────────────────
// APP BAR
// ─────────────────────────────────────────────
class AkwabaAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AkwabaAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            // User avatar
            Stack(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primary,
                      width: 2,
                    ),
                  ),
                  child: ClipOval(
                    child: Image.network(
                      'https://i.pravatar.cc/100?img=12',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.background, width: 2),
                    ),
                    child: const Center(
                      child: Text(
                        'AI',
                        style: TextStyle(
                          fontSize: 5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            // Greeting
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('AKWABA TRUST', style: AppTextStyles.appBarSubtitle),
                  Text('Bonjour, Alex', style: AppTextStyles.appBarTitle),
                ],
              ),
            ),
            // Action icons
            IconButton(
              icon: Icon(Icons.search_rounded,
                  color: AppColors.textPrimary, size: 24),
              onPressed: () {},
            ),
            const SizedBox(width: 4),
            Stack(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.notifications_none_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                Positioned(
                  top: 6,
                  right: 8,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFF3300),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// SECTION HEADER
// ─────────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;
  final IconData? icon;
  final bool showSeeAll;
  final VoidCallback? onSeeAll;

  const SectionHeader({
    super.key,
    required this.title,
    this.icon,
    this.showSeeAll = true,
    this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: AppColors.accent, size: 22),
            const SizedBox(width: 8),
          ],
          Text(title, style: AppTextStyles.sectionTitle),
          const Spacer(),
          if (showSeeAll)
            GestureDetector(
              onTap: onSeeAll,
              child: Text('See All', style: AppTextStyles.seeAll),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// AI RECOMMENDED HORIZONTAL CARD
// ─────────────────────────────────────────────
class AiRecommendedCard extends StatelessWidget {
  final dynamic destination; // Changer en dynamic pour accepter les deux types
  final VoidCallback? onTap;

  const AiRecommendedCard({
    super.key,
    required this.destination,
    this.onTap,
  });

  Color get _categoryColor {
    switch (destination['category']) {
      case 'historical_gem':
        return AppColors.historicalGem;
      case 'natural_wonder':
        return AppColors.naturalWonder;
      default:
        return AppColors.culturalHeritage;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 300,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              // Background image
              SizedBox(
                width: double.infinity,
                height: double.infinity,
                child: Image.network(
                  destination['image_url'] ?? 'assets/images/placeholder.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.accent.withValues(alpha: 0.3),
                  ),
                ),
              ),
              // Gradient overlay
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.transparent,
                      Color(0xCC000000),
                    ],
                    stops: [0.0, 0.4, 1.0],
                  ),
                ),
              ),
              // Loved badge
              if (destination.lovedPercent > 0)
                Positioned(
                  top: 16,
                  right: 16,
                  child: _LovedBadge(percent: destination.lovedPercent),
                ),
              // Bottom content
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category tag
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _categoryColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          destination.categoryLabel,
                          style: AppTextStyles.cardSubtitle,
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Destination name
                      Text(destination.name, style: AppTextStyles.cardTitle),
                      const SizedBox(height: 8),
                      // Meta info row
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined,
                              color: Colors.white70, size: 13),
                          const SizedBox(width: 3),
                          Text(destination.country,
                              style: AppTextStyles.cardMeta),
                          const SizedBox(width: 12),
                          const Icon(Icons.access_time_rounded,
                              color: Colors.white70, size: 13),
                          const SizedBox(width: 3),
                          Text(destination.travelTime,
                              style: AppTextStyles.cardMeta),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LovedBadge extends StatelessWidget {
  final int percent;
  const _LovedBadge({required this.percent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: AppColors.accent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            'LOVED BY $percent%',
            style: AppTextStyles.lovedBadge,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// TRENDING GEM LIST TILE
// ─────────────────────────────────────────────
class TrendingGemListTile extends StatelessWidget {
  final dynamic destination; // Changer en dynamic pour accepter les deux types
  final VoidCallback? onTap;

  const TrendingGemListTile({
    super.key,
    required this.destination,
    this.onTap,
  });

  Color get _categoryColor {
    switch (destination['category']) {
      case 'cultural_heritage':
        return AppColors.culturalHeritage;
      case 'artisan_experience':
        return AppColors.artisanExperience;
      default:
        return AppColors.historicalGem;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Image thumbnail
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 80,
                height: 80,
                child: Image.network(
                  destination['image_url'] ?? 'assets/images/placeholder.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.accent.withValues(alpha: 0.2),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(destination.name, style: AppTextStyles.listTileTitle),
                  const SizedBox(height: 3),
                  Text(destination.categoryLabel,
                      style: AppTextStyles.listTileCategory.copyWith(
                        color: _categoryColor,
                      )),
                  const SizedBox(height: 6),
                  Text(destination.description,
                      style: AppTextStyles.listTileDescription),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Right side: online dot + rating
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.star_rounded,
                        color: AppColors.star, size: 15),
                    const SizedBox(width: 2),
                    Text(destination.rating.toStringAsFixed(1),
                        style: AppTextStyles.ratingText),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// LIVE VISITOR PULSE CARD
// ─────────────────────────────────────────────
class LiveVisitorPulseCard extends StatelessWidget {
  final int activeExplorers;
  final List<String> avatarUrls;

  const LiveVisitorPulseCard({
    super.key,
    required this.activeExplorers,
    required this.avatarUrls,
  });

  String get _formattedCount {
    if (activeExplorers >= 1000) {
      final thousands = activeExplorers / 1000.0;
      return '${thousands.toStringAsFixed(thousands == thousands.truncateToDouble() ? 0 : 1)},${(activeExplorers % 1000).toString().padLeft(3, '0')}';
    }
    return activeExplorers.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        children: [
          // Map background placeholder
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 180,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFE8EFE8),
                image: const DecorationImage(
                  image: NetworkImage(
                    'https://maps.googleapis.com/maps/api/staticmap?center=12.3547,1.5584&zoom=7&size=300x200&maptype=roadmap&key=DEMO',
                  ),
                  fit: BoxFit.cover,
                  opacity: 0.4,
                ),
              ),
              child: CustomPaint(
                painter: _MapLinePainter(),
              ),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('LIVE VISITOR PULSE', style: AppTextStyles.pulseLabel),
                const SizedBox(height: 8),
                Text(
                  '$_formattedCount people exploring\nlocal sites right now',
                  style: AppTextStyles.pulseTitle,
                ),
                const SizedBox(height: 16),
                // Avatar stack
                _AvatarStack(avatarUrls: avatarUrls, extraCount: 1000),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarStack extends StatelessWidget {
  final List<String> avatarUrls;
  final int extraCount;

  const _AvatarStack({required this.avatarUrls, required this.extraCount});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ...List.generate(avatarUrls.length, (i) {
            return Positioned(
              left: i * 22.0,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surface, width: 2),
                ),
                child: ClipOval(
                  child: Image.network(
                    avatarUrls[i],
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.accent.withValues(alpha: 0.3),
                    ),
                  ),
                ),
              ),
            );
          }),
          Positioned(
            left: avatarUrls.length * 22.0,
            child: Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '+${(extraCount / 1000).toStringAsFixed(0)}k',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFBBCCBB)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Draw simple fake map lines
    canvas.drawLine(
        Offset(20, size.height * 0.3), Offset(size.width * 0.8, size.height * 0.4), paint);
    canvas.drawLine(
        Offset(size.width * 0.3, 10), Offset(size.width * 0.5, size.height * 0.9), paint);
    canvas.drawLine(
        Offset(0, size.height * 0.6), Offset(size.width, size.height * 0.55), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
