import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

// ─────────────────────────────────────────────
// Model
// ─────────────────────────────────────────────
class ArtifactModel {
  final String id;
  final String category;
  final String name;
  final String localName;
  final String imageUrl;
  final String artisan;
  final String created;
  final String origin;
  final String regionMapLabel;
  final List<String> significanceParagraphs;

  const ArtifactModel({
    required this.id,
    required this.category,
    required this.name,
    required this.localName,
    required this.imageUrl,
    required this.artisan,
    required this.created,
    required this.origin,
    required this.regionMapLabel,
    required this.significanceParagraphs,
  });
}

// ─────────────────────────────────────────────
// Mock data
// ─────────────────────────────────────────────
class ArtifactMockData {
  static const talkingDrum = ArtifactModel(
    id: 'talking_drum_djembe',
    category: 'CULTURAL HERITAGE',
    name: 'Talking Drum\n(Djembe)',
    localName: 'Tam-tam parleur',
    imageUrl:
        'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=600',
    artisan: 'Master Carver of Korhogo',
    created: 'Circa 1920',
    origin: "Korhogo, Côte d'Ivoire",
    regionMapLabel: 'REGION MAP: SAVANNAH DISTRICT',
    significanceParagraphs: [
      'The Talking Drum is one of the oldest instruments used by West African griots. Its unique hourglass shape and tension cords allow the player to modulate pitch, mimicking the nuances, tone, and rhythm of human speech.',
      'Historically, it served as a vital communication tool across distances, conveying news of births, deaths, and ceremonies between villages. In the Senufo culture of Korhogo, this drum is more than an instrument; it is a sacred vessel that connects the physical world with the ancestral realm during harvest festivals and initiation rites.',
    ],
  );
}

// ─────────────────────────────────────────────
// ArtifactDetailsScreen
// ─────────────────────────────────────────────
class ArtifactDetailsScreen extends StatelessWidget {
  final ArtifactModel artifact;

  const ArtifactDetailsScreen({
    super.key,
    this.artifact = ArtifactMockData.talkingDrum,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _ArtifactAppBar(),
      body: Stack(
        children: [
          // Scrollable content
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Hero image ──
                _HeroImage(imageUrl: artifact.imageUrl),

                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Category badge ──
                      _CategoryBadge(label: artifact.category),

                      const SizedBox(height: 10),

                      // ── Name ──
                      Text(
                        artifact.name,
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF1A2332),
                          height: 1.15,
                        ),
                      ),

                      const SizedBox(height: 4),

                      // ── Local name ──
                      Text(
                        artifact.localName,
                        style: GoogleFonts.dmSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ── Metadata rows ──
                      _MetaRow(
                        label: 'ARTISAN',
                        value: artifact.artisan,
                        icon: Icons.person_outline_rounded,
                      ),
                      _MetaDivider(),
                      _MetaRow(
                        label: 'CREATED',
                        value: artifact.created,
                        icon: Icons.calendar_today_outlined,
                      ),
                      _MetaDivider(),
                      _MetaRow(
                        label: 'ORIGIN',
                        value: artifact.origin,
                        icon: Icons.location_on_outlined,
                      ),

                      const SizedBox(height: 28),

                      // ── Cultural significance section ──
                      Text(
                        'CULTURAL SIGNIFICANCE',
                        style: GoogleFonts.dmSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                          letterSpacing: 1.4,
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Paragraphs
                      ...artifact.significanceParagraphs.map((para) =>
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Text(
                              para,
                              style: GoogleFonts.dmSans(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                                height: 1.7,
                              ),
                            ),
                          )),

                      const SizedBox(height: 8),

                      // ── Region map card ──
                      _RegionMapCard(label: artifact.regionMapLabel),

                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Sticky bottom CTA ──
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _ListenSoundscapeButton(onTap: () {
              Navigator.pushNamed(context, '/oral_story');
            }),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// AppBar
// ─────────────────────────────────────────────
class _ArtifactAppBar extends StatelessWidget implements PreferredSizeWidget {
  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back,
            color: AppColors.primary, size: 22),
        onPressed: () => Navigator.maybePop(context),
      ),
      title: Text(
        'Artifact Details',
        style: GoogleFonts.dmSans(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      centerTitle: true,
    );
  }
}

// ─────────────────────────────────────────────
// Hero image with rounded corners
// ─────────────────────────────────────────────
class _HeroImage extends StatelessWidget {
  final String imageUrl;
  const _HeroImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          width: double.infinity,
          height: 280,
          child: Image.network(
            imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              height: 280,
              color: const Color(0xFFF5ECD8),
              child: const Center(
                child: Icon(Icons.image_outlined,
                    size: 60, color: Colors.brown),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Category badge pill
// ─────────────────────────────────────────────
class _CategoryBadge extends StatelessWidget {
  final String label;
  const _CategoryBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.accent.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: AppColors.accent.withOpacity(0.3), width: 1),
      ),
      child: Text(
        label,
        style: GoogleFonts.dmSans(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.accent,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Metadata row: label + value + icon
// ─────────────────────────────────────────────
class _MetaRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _MetaRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.dmSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: GoogleFonts.dmSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          Icon(icon,
              size: 20,
              color: AppColors.accent.withOpacity(0.5)),
        ],
      ),
    );
  }
}

class _MetaDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      color: AppColors.accent.withOpacity(0.1),
    );
  }
}

// ─────────────────────────────────────────────
// Region map placeholder card
// ─────────────────────────────────────────────
class _RegionMapCard extends StatelessWidget {
  final String label;
  const _RegionMapCard({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 130,
      decoration: BoxDecoration(
        color: const Color(0xFFEEEBE4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          // Subtle map grid lines
          CustomPaint(
            size: const Size(double.infinity, 130),
            painter: _MinimalMapPainter(),
          ),
          // Center icon + label
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.map_outlined,
                      color: AppColors.primary, size: 20),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: GoogleFonts.dmSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MinimalMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFCCC8BE).withOpacity(0.5)
      ..strokeWidth = 1;

    for (double y = 20; y < size.height; y += 22) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y + 8), paint);
    }
    for (double x = 30; x < size.width; x += 40) {
      canvas.drawLine(Offset(x, 0), Offset(x + 5, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────
// Sticky "Listen to the Soundscape" CTA
// ─────────────────────────────────────────────
class _ListenSoundscapeButton extends StatelessWidget {
  final VoidCallback onTap;
  const _ListenSoundscapeButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.35),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Sound wave icon
              _SoundWaveIcon(),
              const SizedBox(width: 12),
              Text(
                'LISTEN TO THE SOUNDSCAPE',
                style: GoogleFonts.dmSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Animated sound wave bars
class _SoundWaveIcon extends StatefulWidget {
  @override
  State<_SoundWaveIcon> createState() => _SoundWaveIconState();
}

class _SoundWaveIconState extends State<_SoundWaveIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        return SizedBox(
          width: 22,
          height: 20,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _Bar(height: 8 + _ctrl.value * 4),
              _Bar(height: 14 + _ctrl.value * 6),
              _Bar(height: 10 + _ctrl.value * 8),
              _Bar(height: 6 + _ctrl.value * 10),
            ],
          ),
        );
      },
    );
  }
}

class _Bar extends StatelessWidget {
  final double height;
  const _Bar({required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 3,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
