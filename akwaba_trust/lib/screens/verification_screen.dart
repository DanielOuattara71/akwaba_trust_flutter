import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;
import 'dart:typed_data';
import '../theme/app_theme.dart';
import '../services/api_service.dart';

import '../models/verification_result_model.dart';

// ─────────────────────────────────────────────
// VerificationScreen
// ─────────────────────────────────────────────
class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen>
    with TickerProviderStateMixin {
  late AnimationController _scanLineController;
  late AnimationController _pulseController;

  late Future<VerificationResultModel> _resultFuture;
  Uint8List? _scanBytes;
  String _scanFilename = 'scan.jpg';
  bool _argsLoaded = false;

  @override
  void initState() {
    super.initState();
    _resultFuture = Future.value(
      const VerificationResultModel(
        productTitle: 'Artifact',
        verifiedBy: 'Akwaba Trust',
        confidenceScore: 0.0,
        nftCertificateId: '#N/A',
        provenanceLabel: 'PROVENANCE',
        provenanceValue: 'UNKNOWN',
        isVerified: false,
      ),
    );
    _scanLineController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_argsLoaded) return;
    _argsLoaded = true;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic>) {
      final dynamic rawBytes = args['image_bytes'];
      if (rawBytes is Uint8List) {
        _scanBytes = rawBytes;
      }
      final dynamic rawFilename = args['filename'];
      if (rawFilename is String && rawFilename.trim().isNotEmpty) {
        _scanFilename = rawFilename.trim();
      }
    }

    setState(() {
      _resultFuture = _loadVerificationResult();
    });
  }

  Future<VerificationResultModel> _loadVerificationResult() async {
    try {
      final response = _scanBytes != null
          ? await ApiService().scanAndVerifyArtwork(
              imageBytes: _scanBytes!,
              filename: _scanFilename,
            )
          : await ApiService().getVerificationPreview();
      final data = Map<String, dynamic>.from(response.data);
      return VerificationResultModel(
        productTitle: data['productTitle'] ?? 'Objet d’art',
        verifiedBy: data['verifiedBy'] ?? 'Akwaba Trust',
        confidenceScore: ((data['confidenceScore'] ?? 0.8) as num).toDouble(),
        nftCertificateId: data['nftCertificateId'] ?? '#N/A',
        provenanceLabel: data['provenanceLabel'] ?? 'PROVENANCE',
        provenanceValue: data['provenanceValue'] ?? 'UNKNOWN',
        isVerified: data['isVerified'] == true,
      );
    } catch (_) {
      return const VerificationResultModel(
        productTitle: 'Artifact',
        verifiedBy: 'Akwaba Trust',
        confidenceScore: 0.8,
        nftCertificateId: '#N/A',
        provenanceLabel: 'PROVENANCE',
        provenanceValue: 'UNKNOWN',
        isVerified: false,
      );
    }
  }

  @override
  void dispose() {
    _scanLineController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _VerificationAppBar(),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 20),

            // ── Artwork Image ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: _ArtworkImage(scanBytes: _scanBytes),
            ),

            const SizedBox(height: 24),

            // ── Blockchain Information ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: FutureBuilder<VerificationResultModel>(
                future: _resultFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return _BlockchainInfoCard(
                    result: snapshot.data ??
                        const VerificationResultModel(
                          productTitle: 'Artifact',
                          verifiedBy: 'Akwaba Trust',
                          confidenceScore: 0.8,
                          nftCertificateId: '#N/A',
                          provenanceLabel: 'PROVENANCE',
                          provenanceValue: 'UNKNOWN',
                          isVerified: false,
                        ),
                  );
                },
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// AppBar
// ─────────────────────────────────────────────
class _VerificationAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.accent),
        onPressed: () => Navigator.maybePop(context),
      ),
      title: Text('VERIFICATION',
          style: GoogleFonts.dmSans(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            letterSpacing: 2,
          )),
      centerTitle: true,
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 14),
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.accent,
            shape: BoxShape.circle,
          ),
          child: const Center(
            child:
                Icon(Icons.info_outline_rounded, color: Colors.white, size: 18),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// Artwork Image Widget
// ─────────────────────────────────────────────
class _ArtworkImage extends StatelessWidget {
  final Uint8List? scanBytes;

  const _ArtworkImage({this.scanBytes});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 280,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: scanBytes != null
            ? Image.memory(
                scanBytes!,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              )
            : Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.culturalHeritage,
                      AppColors.culturalHeritage.withValues(alpha: 0.8)
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(40),
                            ),
                            child: const Icon(
                              Icons.image,
                              color: Colors.white,
                              size: 40,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Artwork Image',
                            style: GoogleFonts.dmSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Stored on Blockchain',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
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
// Blockchain Information Card
// ─────────────────────────────────────────────
class _BlockchainInfoCard extends StatelessWidget {
  final VerificationResultModel result;

  const _BlockchainInfoCard({required this.result});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.verified,
                  color: AppColors.accent,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.productTitle,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      result.verifiedBy,
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Verification Status
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: result.isVerified 
                  ? Colors.green.withValues(alpha: 0.1)
                  : Colors.red.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  result.isVerified ? Icons.check_circle : Icons.cancel,
                  color: result.isVerified ? Colors.green : Colors.red,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    result.isVerified ? 'Verified Authentic' : 'Verification Failed',
                    style: GoogleFonts.dmSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: result.isVerified ? Colors.green : Colors.red,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Blockchain Details
          Text(
            'BLOCKCHAIN DETAILS',
            style: GoogleFonts.dmSans(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColors.textMuted,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 16),

          // NFT Certificate ID
          _InfoRow(
            label: 'NFT Certificate ID',
            value: result.nftCertificateId,
            icon: Icons.token,
          ),

          const SizedBox(height: 16),

          // Confidence Score
          _InfoRow(
            label: 'Confidence Score',
            value: '${(result.confidenceScore * 100).toInt()}%',
            icon: Icons.analytics,
          ),

          const SizedBox(height: 16),

          // Provenance
          _InfoRow(
            label: result.provenanceLabel,
            value: result.provenanceValue,
            icon: Icons.history,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Info Row Widget
// ─────────────────────────────────────────────
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _InfoRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: AppColors.primary,
            size: 20,
          ),
        ),
        const SizedBox(width: 16),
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
              const SizedBox(height: 4),
              Text(
                value,
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
class _ScannerViewfinder extends StatelessWidget {
  final AnimationController scanLineController;
  final AnimationController pulseController;

  const _ScannerViewfinder({
    required this.scanLineController,
    required this.pulseController,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(20),
        topRight: Radius.circular(20),
      ),
      child: SizedBox(
        height: 320,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Camera feed placeholder (artisan cloth image)
            Image.network(
              'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=600',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: const Color(0xFFD4B896),
                child: const Center(
                  child: Icon(Icons.camera_alt_outlined,
                      size: 60, color: Colors.white38),
                ),
              ),
            ),

            // Dark overlay
            Container(color: Colors.black.withValues(alpha: 0.15)),

            // Scan frame corners
            const Positioned.fill(
              child: _ScanFrameCorners(),
            ),

            // Animated scan line
            AnimatedBuilder(
              animation: scanLineController,
              builder: (context, child) {
                return Positioned(
                  top: 40 + (scanLineController.value * 220),
                  left: 40,
                  right: 40,
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.8),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accent.withValues(alpha: 0.5),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            // "SCANNING..." badge
            Positioned(
              top: 20,
              left: 0,
              right: 0,
              child: Center(
                child: AnimatedBuilder(
                  animation: pulseController,
                  builder: (context, child) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: AppColors.accent.withOpacity(
                                  0.5 + pulseController.value * 0.5),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('SCANNING...',
                              style: GoogleFonts.dmSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 1.5,
                              )),
                        ],
                      ),
                    );
                  },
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
// Scan frame corner brackets
// ─────────────────────────────────────────────
class _ScanFrameCorners extends StatelessWidget {
  const _ScanFrameCorners();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _CornersPainter());
  }
}

class _CornersPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.accent
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const margin = 32.0;
    const lineLen = 24.0;

    // Top-left
    canvas.drawLine(
        Offset(margin, margin + lineLen), Offset(margin, margin), paint);
    canvas.drawLine(
        Offset(margin, margin), Offset(margin + lineLen, margin), paint);

    // Top-right
    canvas.drawLine(Offset(size.width - margin, margin + lineLen),
        Offset(size.width - margin, margin), paint);
    canvas.drawLine(Offset(size.width - margin, margin),
        Offset(size.width - margin - lineLen, margin), paint);

    // Bottom-left
    canvas.drawLine(Offset(margin, size.height - margin - lineLen),
        Offset(margin, size.height - margin), paint);
    canvas.drawLine(Offset(margin, size.height - margin),
        Offset(margin + lineLen, size.height - margin), paint);

    // Bottom-right
    canvas.drawLine(Offset(size.width - margin, size.height - margin - lineLen),
        Offset(size.width - margin, size.height - margin), paint);
    canvas.drawLine(Offset(size.width - margin, size.height - margin),
        Offset(size.width - margin - lineLen, size.height - margin), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────
// Verification result card
// ─────────────────────────────────────────────
class _VerificationResultCard extends StatelessWidget {
  final VerificationResultModel result;
  const _VerificationResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
              color: Color(0x12000000), blurRadius: 16, offset: Offset(0, 6))
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title row + confidence ring
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title + verified badge
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.verified_rounded,
                            color: Colors.green, size: 20),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            result.productTitle,
                            style: GoogleFonts.dmSans(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              height: 1.25,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(result.verifiedBy,
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        )),
                  ],
                ),
              ),
              // Confidence ring
              _ConfidenceRing(score: result.confidenceScore),
            ],
          ),

          const SizedBox(height: 16),

          // NFT cert + Provenance tiles
          Row(
            children: [
              Expanded(
                child: _InfoTile(
                  icon: Icons.workspace_premium_outlined,
                  topLabel: 'NFT CERTIFICATE',
                  bottomLabel: result.nftCertificateId,
                  hasBorder: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _InfoTile(
                  icon: Icons.route_outlined,
                  topLabel: result.provenanceLabel,
                  bottomLabel: result.provenanceValue,
                  hasBorder: false,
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
// Confidence ring arc
// ─────────────────────────────────────────────
class _ConfidenceRing extends StatelessWidget {
  final double score;
  const _ConfidenceRing({required this.score});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 72,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(72, 72),
            painter: _ArcPainter(progress: score),
          ),
          Text(
            '${(score * 100).round()}%',
            style: GoogleFonts.dmSans(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  final double progress;
  _ArcPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const radius = 30.0;
    const strokeWidth = 5.0;

    // Background arc
    canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = AppColors.accent.withOpacity(0.15)
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth);

    // Progress arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..color = AppColors.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────
// Info tile (NFT / Provenance)
// ─────────────────────────────────────────────
class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String topLabel;
  final String bottomLabel;
  final bool hasBorder;

  const _InfoTile({
    required this.icon,
    required this.topLabel,
    required this.bottomLabel,
    required this.hasBorder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: hasBorder ? Colors.white : AppColors.accent.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: hasBorder
            ? Border.all(color: AppColors.accent.withOpacity(0.4), width: 1.5)
            : null,
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.accent, size: 24),
          const SizedBox(height: 6),
          Text(topLabel,
              textAlign: TextAlign.center,
              style: GoogleFonts.dmSans(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.accent,
                letterSpacing: 0.8,
              )),
          const SizedBox(height: 3),
          Text(bottomLabel,
              textAlign: TextAlign.center,
              style: GoogleFonts.dmSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              )),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Camera controls row (Gallery / Scan / Flash)
// ─────────────────────────────────────────────
class _CameraControls extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _CameraControlButton(
            icon: Icons.photo_library_outlined,
            label: 'GALLERY',
            isActive: false,
            onTap: () {},
          ),
          // Main scan FAB
          GestureDetector(
            onTap: () {},
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.crop_free_rounded,
                color: Colors.white,
                size: 32,
              ),
            ),
          ),
          _CameraControlButton(
            icon: Icons.flash_on_outlined,
            label: 'FLASH',
            isActive: false,
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

class _CameraControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _CameraControlButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(
                  color: AppColors.accent.withOpacity(0.2), width: 1.5),
            ),
            child: Icon(icon,
                size: 22,
                color: isActive ? AppColors.accent : AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(label,
              style: GoogleFonts.dmSans(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
                letterSpacing: 0.8,
              )),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Bottom Nav
// ─────────────────────────────────────────────
class _VerificationBottomNav extends StatelessWidget {
  final int currentIndex;
  const _VerificationBottomNav({required this.currentIndex});

  static const _items = [
    _NavEntry(icon: Icons.explore_outlined, label: 'EXPLORE'),
    _NavEntry(icon: Icons.qr_code_scanner_rounded, label: 'SCAN'),
    _NavEntry(icon: Icons.shield_outlined, label: 'VAULT'),
    _NavEntry(icon: Icons.person_outline_rounded, label: 'PROFILE'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68,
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
                    size: 22,
                    color: isActive ? AppColors.accent : AppColors.navInactive),
                const SizedBox(height: 3),
                Text(_items[i].label,
                    style: GoogleFonts.dmSans(
                      fontSize: 9,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                      color:
                          isActive ? AppColors.accent : AppColors.navInactive,
                      letterSpacing: 0.5,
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
