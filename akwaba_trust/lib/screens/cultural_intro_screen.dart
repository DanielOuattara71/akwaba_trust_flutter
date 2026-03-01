import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';

import '../theme/app_theme.dart';

class CulturalIntroScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const CulturalIntroScreen({super.key, required this.onComplete});

  @override
  State<CulturalIntroScreen> createState() => _CulturalIntroScreenState();
}

class _CulturalIntroScreenState extends State<CulturalIntroScreen>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _progressController;
  Timer? _completeTimer;
  Timer? _finishTimer;
  int _imageIndex = 0;
  bool _completed = false;
  bool _videoReady = false;
  VideoPlayerController? _videoController;

  static const List<String> _culturalAssetImages = [
    'assets/images/culture_intro_1.jpg',
    'assets/images/culture_intro_2.jpg',
    'assets/images/culture_intro_3.jpg',
  ];

  static const List<String> _fallbackImages = [
    'https://images.unsplash.com/photo-1590490359854-dfba19688d70?auto=format&fit=crop&w=1800&q=80',
    'https://images.unsplash.com/photo-1545239351-1141bd82e8a6?auto=format&fit=crop&w=1800&q=80',
    'https://images.unsplash.com/photo-1617814076668-8dfb8f2f5e07?auto=format&fit=crop&w=1800&q=80',
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..forward();

    _completeTimer = Timer(const Duration(seconds: 7), _completeOnce);

    _finishTimer = Timer.periodic(const Duration(milliseconds: 950), (timer) {
      if (!mounted) return;
      if (_videoReady) return;
      setState(() {
        _imageIndex = (_imageIndex + 1) % _culturalAssetImages.length;
      });
    });

    _initVideoIfAvailable();
  }

  Future<void> _initVideoIfAvailable() async {
    final controller = VideoPlayerController.asset('assets/videos/cultural_intro.mp4');
    try {
      await controller.initialize();
      await controller.setLooping(false);
      await controller.setVolume(0.0);
      if (!mounted) return;
      setState(() {
        _videoController = controller;
        _videoReady = true;
      });
      controller.addListener(() {
        if (!controller.value.isInitialized) return;
        final duration = controller.value.duration;
        final position = controller.value.position;
        if (duration.inMilliseconds > 0) {
          final ratio = position.inMilliseconds / duration.inMilliseconds;
          final clamped = ratio.clamp(0.0, 1.0);
          if (mounted) {
            _progressController.value = clamped;
          }
          if (ratio >= 0.995) {
            _completeOnce();
          }
        }
      });
      await controller.play();
    } catch (_) {
      controller.dispose();
    }
  }

  void _completeOnce() {
    if (_completed || !mounted) return;
    _completed = true;
    widget.onComplete();
  }

  @override
  void dispose() {
    _completeTimer?.cancel();
    _finishTimer?.cancel();
    _videoController?.dispose();
    _pulseController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, _) {
          final pulse = 0.96 + (_pulseController.value * 0.06);
          return Stack(
            fit: StackFit.expand,
            children: [
              _videoReady && _videoController?.value.isInitialized == true
                  ? FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: _videoController!.value.size.width,
                        height: _videoController!.value.size.height,
                        child: VideoPlayer(_videoController!),
                      ),
                    )
                  : AnimatedSwitcher(
                      duration: const Duration(milliseconds: 700),
                      child: Image.asset(
                        _culturalAssetImages[_imageIndex],
                        key: ValueKey(_culturalAssetImages[_imageIndex]),
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Image.network(
                          _fallbackImages[_imageIndex % _fallbackImages.length],
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(color: const Color(0xFF2A231C)),
                        ),
                      ),
                    ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.48),
                      Colors.black.withValues(alpha: 0.28),
                      Colors.black.withValues(alpha: 0.58),
                    ],
                  ),
                ),
              ),
              Positioned.fill(child: CustomPaint(painter: _PatternPainter(_pulseController.value))),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Transform.scale(
                            scale: pulse,
                            child: Image.asset(
                              'assets/images/nexum_logo.png',
                              width: 42,
                              height: 42,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.public, color: Colors.white),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'AKWABA TRUST',
                            style: GoogleFonts.montserrat(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        'Culture Ivoirienne en Mouvement',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Préparation de votre expérience immersive...',
                        style: GoogleFonts.dmSans(
                          fontSize: 15,
                          color: Colors.white.withValues(alpha: 0.95),
                        ),
                      ),
                      const SizedBox(height: 22),
                      AnimatedBuilder(
                        animation: _progressController,
                        builder: (context, _) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: LinearProgressIndicator(
                              minHeight: 8,
                              value: _progressController.value,
                              backgroundColor: Colors.white.withValues(alpha: 0.25),
                              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accentLight),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: List.generate(
                          3,
                          (i) => Container(
                            margin: const EdgeInsets.only(right: 8),
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: (_progressController.value * 3 >= i + 1)
                                  ? AppColors.accentLight
                                  : Colors.white.withValues(alpha: 0.35),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PatternPainter extends CustomPainter {
  final double t;
  _PatternPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = Colors.white.withValues(alpha: 0.09);
    final center = Offset(size.width * 0.8, size.height * 0.2);
    for (int i = 0; i < 6; i++) {
      final r = 30.0 + i * 22.0 + (math.sin((t + i) * math.pi * 2) * 2.0);
      canvas.drawCircle(center, r, p);
    }
  }

  @override
  bool shouldRepaint(covariant _PatternPainter oldDelegate) => oldDelegate.t != t;
}
