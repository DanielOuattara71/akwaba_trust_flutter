import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;
import '../theme/app_theme.dart';

import '../models/cultural_explorer_model.dart';

// ─────────────────────────────────────────────
// Mock data
// ─────────────────────────────────────────────
class CulturalExplorerData {
  static List<FilterChipModel> get filters => [
        FilterChipModel(
            id: 'masks',
            label: 'Traditional Masks',
            icon: Icons.theater_comedy_outlined,
            isActive: true),
        FilterChipModel(
            id: 'gold',
            label: 'Gold Heritage',
            icon: Icons.monetization_on_outlined,
            isActive: false),
        FilterChipModel(
            id: 'fort',
            label: 'Colonial Forts',
            icon: Icons.fort_outlined,
            isActive: false),
      ];

  // Map pin positions expressed as fractional offsets on the fake map
  // (x, y) in 0.0–1.0 range relative to the map container
  static List<_MapPin> get pins => [
        _MapPin(
            siteId: 'grand_bassam',
            fx: 0.47,
            fy: 0.22,
            category: 'masks',
            isSelected: true),
        _MapPin(
            siteId: 'gold_museum',
            fx: 0.65,
            fy: 0.56,
            category: 'gold',
            isSelected: false),
        _MapPin(
            siteId: 'fort_bouet',
            fx: 0.30,
            fy: 0.70,
            category: 'fort',
            isSelected: false),
      ];

  static final CulturalSiteModel selectedSite = CulturalSiteModel(
    id: 'grand_bassam',
    name: 'Grand-Bassam Colonial District',
    category: 'masks',
    categoryLabel: 'Traditional Masks',
    lat: 5.2027,
    lng: -3.7399,
    rating: 4.9,
    imageUrl:
        'https://images.unsplash.com/photo-1580502304784-8985b7eb7260?w=300',
    tag: 'UNESCO World Heritage Site',
    distanceKm: 2.4,
    isSelected: true,
  );
}

class _MapPin {
  final String siteId;
  final double fx; // fractional x
  final double fy; // fractional y
  final String category;
  final bool isSelected;
  const _MapPin(
      {required this.siteId,
      required this.fx,
      required this.fy,
      required this.category,
      required this.isSelected});
}

// ─────────────────────────────────────────────
// CulturalExplorerMapScreen
// ─────────────────────────────────────────────
class CulturalExplorerMapScreen extends StatefulWidget {
  const CulturalExplorerMapScreen({super.key});

  @override
  State<CulturalExplorerMapScreen> createState() =>
      _CulturalExplorerMapScreenState();
}

class _CulturalExplorerMapScreenState
    extends State<CulturalExplorerMapScreen> {
  late List<FilterChipModel> _filters;
  late CulturalSiteModel _selectedSite;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filters = CulturalExplorerData.filters;
    _selectedSite = CulturalExplorerData.selectedSite;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  IconData _iconForCategory(String cat) {
    switch (cat) {
      case 'gold':
        return Icons.monetization_on_outlined;
      case 'fort':
        return Icons.fort_outlined;
      default:
        return Icons.theater_comedy_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _ExplorerAppBar(),
      body: Stack(
        children: [
          // ── Full-screen map area ──
          Positioned.fill(
            child: _FakeMapCanvas(
              pins: CulturalExplorerData.pins,
              iconForCategory: _iconForCategory,
            ),
          ),

          // ── Search bar + filter chips overlay (top) ──
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: _SearchBar(controller: _searchController),
                ),
                const SizedBox(height: 10),
                // Filter chips horizontal list
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filters.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _FilterChipWidget(
                          chip: _filters[index],
                          onTap: () {
                            setState(() {
                              _filters[index].isActive =
                                  !_filters[index].isActive;
                            });
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // ── Zoom controls ──
          Positioned(
            right: 16,
            bottom: 280,
            child: _ZoomControls(),
          ),

          // ── Location button ──
          Positioned(
            right: 16,
            bottom: 200,
            child: _LocationButton(),
          ),

          // ── Bottom site card ──
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _SelectedSiteCard(
              site: _selectedSite,
              onStartRoute: () {},
              onDetails: () {},
            ),
          ),
        ],
      ),
      bottomNavigationBar: _ExplorerBottomNav(currentIndex: 1),
    );
  }
}

// ─────────────────────────────────────────────
// AppBar
// ─────────────────────────────────────────────
class _ExplorerAppBar extends StatelessWidget implements PreferredSizeWidget {
  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        onPressed: () => Navigator.maybePop(context),
      ),
      title: Text(
        'Cultural Explorer',
        style: GoogleFonts.dmSans(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.more_vert, color: AppColors.textPrimary),
          onPressed: () {},
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// Search bar
// ─────────────────────────────────────────────
class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  const _SearchBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),
          Icon(Icons.search_rounded,
              color: AppColors.primary.withOpacity(0.7), size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              style: GoogleFonts.dmSans(
                  fontSize: 14, color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Search cultural sites...',
                hintStyle: GoogleFonts.dmSans(
                    fontSize: 14, color: AppColors.textMuted),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          // Filter button
          Container(
            width: 40,
            height: 40,
            margin: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.tune_rounded,
                color: Colors.white, size: 20),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Filter chip widget
// ─────────────────────────────────────────────
class _FilterChipWidget extends StatelessWidget {
  final FilterChipModel chip;
  final VoidCallback onTap;

  const _FilterChipWidget({required this.chip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: chip.isActive ? AppColors.accent : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.07),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(chip.icon,
                size: 16,
                color: chip.isActive
                    ? Colors.white
                    : AppColors.textSecondary),
            const SizedBox(width: 6),
            Text(
              chip.label,
              style: GoogleFonts.dmSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: chip.isActive ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Fake map canvas with pins + dotted route path
// ─────────────────────────────────────────────
class _FakeMapCanvas extends StatelessWidget {
  final List<_MapPin> pins;
  final IconData Function(String) iconForCategory;

  const _FakeMapCanvas(
      {required this.pins, required this.iconForCategory});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final w = constraints.maxWidth;
      final h = constraints.maxHeight;

      return Container(
        color: const Color(0xFFAFAFA0), // flat map grey-green
        child: Stack(
          children: [
            // Subtle map grid lines
            CustomPaint(
              size: Size(w, h),
              painter: _MapGridPainter(),
            ),

            // Dotted route connecting the pins
            CustomPaint(
              size: Size(w, h),
              painter: _DottedRoutePainter(
                points: pins
                    .map((p) => Offset(p.fx * w, p.fy * h))
                    .toList(),
              ),
            ),

            // Map pins
            ...pins.map((pin) {
              final px = pin.fx * w;
              final py = pin.fy * h;
              return Positioned(
                left: px - 24,
                top: py - (pin.isSelected ? 56 : 24),
                child: _MapPinWidget(
                  icon: iconForCategory(pin.category),
                  isSelected: pin.isSelected,
                ),
              );
            }),
          ],
        ),
      );
    });
  }
}

// ─────────────────────────────────────────────
// Map grid painter (fake roads/blocks)
// ─────────────────────────────────────────────
class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF999990).withOpacity(0.4)
      ..strokeWidth = 1.2;

    // Horizontal roads
    for (double y = 80; y < size.height; y += 90) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y + 20), paint);
    }
    // Vertical roads
    for (double x = 60; x < size.width; x += 80) {
      canvas.drawLine(Offset(x + 10, 0), Offset(x, size.height), paint);
    }

    // Some block fills (lighter)
    final blockPaint = Paint()
      ..color = const Color(0xFFBBBBAA).withOpacity(0.3);
    final rects = [
      Rect.fromLTWH(20, 100, 120, 60),
      Rect.fromLTWH(200, 200, 90, 70),
      Rect.fromLTWH(80, 320, 100, 50),
      Rect.fromLTWH(240, 400, 110, 65),
      Rect.fromLTWH(30, 480, 80, 55),
    ];
    for (final r in rects) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(r, const Radius.circular(4)), blockPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────
// Dotted curved route between pins
// ─────────────────────────────────────────────
class _DottedRoutePainter extends CustomPainter {
  final List<Offset> points;
  _DottedRoutePainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final paint = Paint()
      ..color = AppColors.accent
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Build a smooth path through points
    final path = Path();
    path.moveTo(points.first.dx, points.first.dy);

    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final mid = Offset((p0.dx + p1.dx) / 2, (p0.dy + p1.dy) / 2);
      // Add control point offset for curvature
      final ctrl = Offset(mid.dx + (p1.dy - p0.dy) * 0.3,
          mid.dy - (p1.dx - p0.dx) * 0.3);
      path.quadraticBezierTo(ctrl.dx, ctrl.dy, p1.dx, p1.dy);
    }

    // Draw dotted by measuring path and drawing short segments
    final metrics = path.computeMetrics();
    for (final metric in metrics) {
      double distance = 0;
      const dotLen = 4.0;
      const gapLen = 8.0;
      bool drawing = true;

      while (distance < metric.length) {
        final segLen = drawing ? dotLen : gapLen;
        final end = (distance + segLen).clamp(0.0, metric.length);
        if (drawing) {
          final seg = metric.extractPath(distance, end);
          canvas.drawPath(seg, paint);
        }
        distance = end;
        drawing = !drawing;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// ─────────────────────────────────────────────
// Map pin widget
// ─────────────────────────────────────────────
class _MapPinWidget extends StatelessWidget {
  final IconData icon;
  final bool isSelected;

  const _MapPinWidget({required this.icon, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    if (isSelected) {
      // Teardrop shape: circle + pointer at bottom
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.accent,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                    color: AppColors.accent.withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4))
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          // Pointer
          CustomPaint(
            size: const Size(16, 12),
            painter: _PinPointerPainter(color: AppColors.accent),
          ),
          // Dot at the tip
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.accent,
              shape: BoxShape.circle,
            ),
          ),
        ],
      );
    } else {
      // Small white circle pin
      return Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 8,
                offset: const Offset(0, 3))
          ],
        ),
        child: Icon(icon, color: AppColors.accent, size: 20),
      );
    }
  }
}

class _PinPointerPainter extends CustomPainter {
  final Color color;
  _PinPointerPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────
// Zoom controls
// ─────────────────────────────────────────────
class _ZoomControls extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () {},
            child: const SizedBox(
              width: 44,
              height: 44,
              child: Icon(Icons.add_rounded,
                  color: AppColors.textPrimary, size: 22),
            ),
          ),
          Divider(height: 1, color: AppColors.background),
          GestureDetector(
            onTap: () {},
            child: const SizedBox(
              width: 44,
              height: 44,
              child: Icon(Icons.remove_rounded,
                  color: AppColors.textPrimary, size: 22),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Location button
// ─────────────────────────────────────────────
class _LocationButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 12,
                offset: const Offset(0, 4))
          ],
        ),
        child: const Icon(Icons.near_me_rounded,
            color: AppColors.accent, size: 22),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Selected site bottom card
// ─────────────────────────────────────────────
class _SelectedSiteCard extends StatelessWidget {
  final CulturalSiteModel site;
  final VoidCallback onStartRoute;
  final VoidCallback onDetails;

  const _SelectedSiteCard({
    required this.site,
    required this.onStartRoute,
    required this.onDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 20,
              offset: const Offset(0, -4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top row: badge + rating + image
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // "SELECTED SITE" badge + rating
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('SELECTED SITE',
                              style: GoogleFonts.dmSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.accent,
                                letterSpacing: 0.8,
                              )),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.star_rounded,
                            color: AppColors.accent, size: 14),
                        const SizedBox(width: 3),
                        Text(
                          site.rating.toStringAsFixed(1),
                          style: GoogleFonts.dmSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Site name
                    Text(
                      site.name,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Tag + distance
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 13, color: AppColors.textMuted),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            '${site.tag} • ${site.distanceKm}km',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Site image
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(
                  site.imageUrl,
                  width: 90,
                  height: 90,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 90,
                    height: 90,
                    color: const Color(0xFF8B7355),
                    child: const Icon(Icons.account_balance,
                        color: Colors.white54, size: 32),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Action buttons
          Row(
            children: [
              // Start Route CTA
              Expanded(
                child: GestureDetector(
                  onTap: onStartRoute,
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accent.withOpacity(0.35),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.navigation_rounded,
                            color: Colors.white, size: 18),
                        const SizedBox(width: 8),
                        Text('Start Route',
                            style: GoogleFonts.dmSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            )),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Details button
              GestureDetector(
                onTap: onDetails,
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppColors.textMuted.withOpacity(0.3),
                        width: 1.5),
                  ),
                  child: Center(
                    child: Text('Details',
                        style: GoogleFonts.dmSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        )),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Bottom Nav
// ─────────────────────────────────────────────
class _ExplorerBottomNav extends StatelessWidget {
  final int currentIndex;
  const _ExplorerBottomNav({required this.currentIndex});

  static const _items = [
    _NavEntry(icon: Icons.explore_outlined, label: 'Explore'),
    _NavEntry(icon: Icons.map_outlined, label: 'Map'),
    _NavEntry(icon: Icons.favorite_border_rounded, label: 'Saved'),
    _NavEntry(icon: Icons.person_outline_rounded, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      decoration: BoxDecoration(
        color: Colors.white,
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
