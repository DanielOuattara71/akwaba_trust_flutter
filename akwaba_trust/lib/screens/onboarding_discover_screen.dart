import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';

// ─────────────────────────────────────────────
// Model for interest categories
// ─────────────────────────────────────────────
class JourneyInterest {
  final String id;
  final String icon;       // Material icon name as string (or emoji)
  final String iconLabel;  // e.g. "palette", "restaurant"
  final String label;      // e.g. "Artisanal Craft"
  bool isSelected;

  JourneyInterest({
    required this.id,
    required this.icon,
    required this.iconLabel,
    required this.label,
    this.isSelected = false,
  });
}

// ─────────────────────────────────────────────
// OnboardingDiscoverScreen
// ─────────────────────────────────────────────
class OnboardingDiscoverScreen extends StatefulWidget {
  final VoidCallback? onBeginJourney;

  const OnboardingDiscoverScreen({super.key, this.onBeginJourney});

  @override
  State<OnboardingDiscoverScreen> createState() =>
      _OnboardingDiscoverScreenState();
}

class _OnboardingDiscoverScreenState extends State<OnboardingDiscoverScreen> {
  final int _currentSlide = 0;
  final int _totalSlides = 3;

  final List<JourneyInterest> _interests = [
    JourneyInterest(
      id: 'artisanal',
      icon: 'palette',
      iconLabel: 'palette',
      label: 'Artisanal Craft',
    ),
    JourneyInterest(
      id: 'gastronomy',
      icon: 'restaurant',
      iconLabel: 'restaurant',
      label: 'Gastronomy',
      isSelected: true,
    ),
    JourneyInterest(
      id: 'festivals',
      icon: 'festival',
      iconLabel: 'festival',
      label: 'Ancestral Festivals',
    ),
    JourneyInterest(
      id: 'history',
      icon: 'history_edu',
      iconLabel: 'history_edu',
      label: 'Hidden History',
    ),
  ];

  void _toggleInterest(String id) {
    setState(() {
      for (final interest in _interests) {
        if (interest.id == id) {
          interest.isSelected = !interest.isSelected;
        }
      }
    });
  }

  Future<void> _handleBeginJourney() async {
    final selected = _interests.where((i) => i.isSelected).map((i) => i.id).toList();
    try {
      await ApiService().saveUserInterests(selected);
    } catch (_) {
      // Ignore here: user can continue even if interests sync fails.
    }
    widget.onBeginJourney?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              const SizedBox(height: 12),

              // ── Top bar ──
              _TopBar(),

              const SizedBox(height: 16),

              // ── Slide indicator ──
              _SlideIndicator(
                current: _currentSlide,
                total: _totalSlides,
              ),

              const SizedBox(height: 20),

              // ── Hero image card ──
              _HeroImageCard(),

              const SizedBox(height: 24),

              // ── Tagline ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 36),
                child: Text(
                  'Akwaba! Embark on an authentic journey through the heart of West Africa.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                    fontSize: 15,
                    color: AppColors.textSecondary,
                    height: 1.6,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Divider
              Container(
                width: 48,
                height: 2,
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              const SizedBox(height: 24),

              // ── Interest section ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'WHAT INSPIRES YOUR JOURNEY?',
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                    letterSpacing: 1.8,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ── Interest grid ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.3,
                  children: _interests
                      .map((interest) => _InterestCard(
                            interest: interest,
                            onTap: () => _toggleInterest(interest.id),
                          ))
                      .toList(),
                ),
              ),

              const SizedBox(height: 28),

              // ── CTA Button ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _BeginJourneyButton(
                  onTap: _handleBeginJourney,
                ),
              ),

              const SizedBox(height: 16),

              // ── Legal ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                    children: [
                      const TextSpan(text: 'By continuing, you agree to our '),
                      TextSpan(
                        text: 'Cultural Respect Policy',
                        style: GoogleFonts.dmSans(
                          fontSize: 11,
                          color: AppColors.accent,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Top Bar: "ATE" + globe icon
// ─────────────────────────────────────────────
class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Spacer(),
          Text(
            'ATE',
            style: GoogleFonts.playfairDisplay(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.accent,
              letterSpacing: 2,
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppColors.accent.withOpacity(0.4),
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.language_rounded,
                  color: AppColors.accent,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Slide indicator dots
// ─────────────────────────────────────────────
class _SlideIndicator extends StatelessWidget {
  final int current;
  final int total;

  const _SlideIndicator({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (index) {
        final isActive = index == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 28 : 8,
          height: 5,
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.accent
                : AppColors.accent.withOpacity(0.25),
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}

// ─────────────────────────────────────────────
// Hero Image Card
// ─────────────────────────────────────────────
class _HeroImageCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 340,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Image
              Image.network(
                'https://images.unsplash.com/photo-1452378174528-3090a4bba7b2?auto=format&fit=crop&w=1200&q=80',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: const Color(0xFF2A6B5E),
                ),
              ),
              // Bottom gradient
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
                    stops: [0.0, 0.45, 1.0],
                  ),
                ),
              ),
              // Text overlay
              Positioned(
                bottom: 28,
                left: 24,
                right: 24,
                child: RichText(
                  text: TextSpan(
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.2,
                    ),
                    children: [
                      const TextSpan(text: 'Discover the\nSoul of '),
                      TextSpan(
                        text: "Côte\nd'Ivoire",
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent,
                          height: 1.2,
                        ),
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

// ─────────────────────────────────────────────
// Interest Card
// ─────────────────────────────────────────────
class _InterestCard extends StatelessWidget {
  final JourneyInterest interest;
  final VoidCallback onTap;

  const _InterestCard({required this.interest, required this.onTap});

  IconData get _iconData {
    switch (interest.iconLabel) {
      case 'palette':
        return Icons.palette_outlined;
      case 'restaurant':
        return Icons.restaurant_outlined;
      case 'festival':
        return Icons.celebration_outlined;
      case 'history_edu':
        return Icons.history_edu_outlined;
      default:
        return Icons.star_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSelected = interest.isSelected;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.accent : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icon bubble
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withOpacity(0.18),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _iconData,
                      size: 18,
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Icon label
                  Text(
                    interest.iconLabel,
                    style: GoogleFonts.dmMono(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  // Category label
                  Text(
                    interest.label,
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            // "Selected" badge
            if (isSelected)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: const BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(14),
                      bottomLeft: Radius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Selected',
                    style: GoogleFonts.dmSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Begin Journey CTA Button
// ─────────────────────────────────────────────
class _BeginJourneyButton extends StatelessWidget {
  final VoidCallback? onTap;

  const _BeginJourneyButton({this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 58,
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.accent.withOpacity(0.35),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Begin Your Journey',
              style: GoogleFonts.dmSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            const Icon(Icons.arrow_forward_rounded,
                color: Colors.white, size: 20),
          ],
        ),
      ),
    );
  }
}
