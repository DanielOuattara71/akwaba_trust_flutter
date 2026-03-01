import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

import '../models/oral_story_model.dart';
import '../services/api_service.dart';

// ─────────────────────────────────────────────
// OralHeritagePlayerScreen
// ─────────────────────────────────────────────
class OralHeritagePlayerScreen extends StatefulWidget {
  final OralStoryModel? story;

  const OralHeritagePlayerScreen({super.key, this.story});

  @override
  State<OralHeritagePlayerScreen> createState() =>
      _OralHeritagePlayerScreenState();
}

class _OralHeritagePlayerScreenState extends State<OralHeritagePlayerScreen>
    with SingleTickerProviderStateMixin {
  bool _isPlaying = false;
  late Future<OralStoryModel> _storyFuture;
  late String _selectedLanguage;
  late Duration _position;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _storyFuture = _loadStory();
    _selectedLanguage = widget.story?.selectedLanguage ?? 'Français';
    _position = widget.story?.currentPosition ?? Duration.zero;
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  Future<OralStoryModel> _loadStory() async {
    if (widget.story != null) {
      return widget.story!;
    }
    final response = await ApiService().getFeaturedOralStory();
    final data = Map<String, dynamic>.from(response.data);
    return OralStoryModel(
      id: data['id'] ?? 'story_1',
      title: data['title'] ?? 'Oral Story',
      storytellerName: data['storytellerName'] ?? 'Storyteller',
      storytellerSubtitle: data['storytellerSubtitle'] ?? '',
      storytellerImageUrl: data['storytellerImageUrl'] ?? '',
      locationImageUrl: data['locationImageUrl'] ?? '',
      totalDuration: Duration(seconds: data['totalDurationSeconds'] ?? 900),
      currentPosition: Duration(seconds: data['currentPositionSeconds'] ?? 0),
      tokenCost: ((data['tokenCost'] ?? 0) as num).toDouble(),
      availableLanguages: List<String>.from(data['availableLanguages'] ?? const ['Français']),
      selectedLanguage: data['selectedLanguage'] ?? 'Français',
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(1, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  double _progressFor(OralStoryModel story) =>
      _position.inSeconds / story.totalDuration.inSeconds;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _PlayerAppBar(),
      body: FutureBuilder<OralStoryModel>(
        future: _storyFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final story = snapshot.data;
          if (story == null) {
            return const Center(child: Text('No story available'));
          }
          if (_selectedLanguage.isEmpty) {
            _selectedLanguage = story.selectedLanguage;
          }
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                  const SizedBox(height: 32),

                  // ── Storyteller Avatar ──
                  _StorytellerAvatar(
                    imageUrl: story.storytellerImageUrl,
                    tokenCost: story.tokenCost,
                    isPulsing: _isPlaying,
                    pulseController: _pulseController,
                  ),

                  const SizedBox(height: 28),

                  // ── Title & Author ──
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      story.title,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        height: 1.25,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    story.storytellerName,
                    style: GoogleFonts.dmSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent,
                    ),
                  ),

                  const SizedBox(height: 32),

                  // ── Progress bar ──
                  _ProgressBar(
                    progress: _progressFor(story),
                    currentLabel: _formatDuration(_position),
                    totalLabel: _formatDuration(story.totalDuration),
                    onChanged: (value) {
                      setState(() {
                        _position = Duration(
                            seconds:
                                (value * story.totalDuration.inSeconds)
                                    .round());
                      });
                    },
                  ),

                  const SizedBox(height: 24),

                  // ── Controls ──
                  _PlayerControls(
                    isPlaying: _isPlaying,
                    onPlayPause: () => setState(() => _isPlaying = !_isPlaying),
                    onRewind: () => setState(() {
                      _position = Duration(
                          seconds: (_position.inSeconds - 10)
                              .clamp(0, double.infinity)
                              .round());
                    }),
                    onFastForward: () => setState(() {
                      _position = Duration(
                          seconds: (_position.inSeconds + 10)
                              .clamp(0, story.totalDuration.inSeconds));
                    }),
                    onPrevious: () {},
                    onNext: () {},
                  ),

                  const SizedBox(height: 24),

                  // ── Language selector ──
                  _LanguageSelector(
                    languages: story.availableLanguages,
                    selected: _selectedLanguage,
                    onSelect: (lang) =>
                        setState(() => _selectedLanguage = lang),
                  ),

                  const SizedBox(height: 20),

                  // ── Storyteller info tile ──
                  _StorytellerInfoTile(
                    name: story.storytellerName,
                    subtitle: story.storytellerSubtitle,
                    locationImageUrl: story.locationImageUrl,
                  ),

                  const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              // ── Bottom Nav ──
              _OralHeritageBottomNav(currentIndex: 2),
            ],
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────
// AppBar
// ─────────────────────────────────────────────
class _PlayerAppBar extends StatelessWidget implements PreferredSizeWidget {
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
        'Oral Heritage',
        style: GoogleFonts.dmSans(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.share_outlined, color: AppColors.textPrimary),
          onPressed: () {},
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// Storyteller Avatar with pulse ring
// ─────────────────────────────────────────────
class _StorytellerAvatar extends StatelessWidget {
  final String imageUrl;
  final double tokenCost;
  final bool isPulsing;
  final AnimationController pulseController;

  const _StorytellerAvatar({
    required this.imageUrl,
    required this.tokenCost,
    required this.isPulsing,
    required this.pulseController,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        AnimatedBuilder(
          animation: pulseController,
          builder: (context, child) {
            final ringWidth =
                isPulsing ? 3.0 + (pulseController.value * 3.0) : 3.0;
            return Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.accent.withOpacity(
                      isPulsing ? 0.5 + pulseController.value * 0.5 : 0.5),
                  width: ringWidth,
                ),
                boxShadow: isPulsing
                    ? [
                        BoxShadow(
                          color: AppColors.accent.withOpacity(0.2),
                          blurRadius: 20 + pulseController.value * 10,
                          spreadRadius: pulseController.value * 5,
                        )
                      ]
                    : [],
              ),
              child: child,
            );
          },
          child: ClipOval(
            child: Image.network(
              imageUrl,
              width: 200,
              height: 200,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 200,
                height: 200,
                color: const Color(0xFF5C3A1E),
                child:
                    const Icon(Icons.person, size: 80, color: Colors.white54),
              ),
            ),
          ),
        ),
        // Token cost badge
        Positioned(
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFF3A2A10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '+${tokenCost.toStringAsFixed(2)} ATE',
              style: GoogleFonts.dmMono(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.accent,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// Progress bar
// ─────────────────────────────────────────────
class _ProgressBar extends StatelessWidget {
  final double progress;
  final String currentLabel;
  final String totalLabel;
  final ValueChanged<double> onChanged;

  const _ProgressBar({
    required this.progress,
    required this.currentLabel,
    required this.totalLabel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 4,
              activeTrackColor: AppColors.accent,
              inactiveTrackColor: AppColors.accent.withOpacity(0.2),
              thumbColor: AppColors.accent,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
              overlayColor: AppColors.accent.withOpacity(0.15),
            ),
            child: Slider(
              value: progress.clamp(0.0, 1.0),
              onChanged: onChanged,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(currentLabel,
                    style: GoogleFonts.dmMono(
                        fontSize: 12, color: AppColors.textMuted)),
                Text(totalLabel,
                    style: GoogleFonts.dmMono(
                        fontSize: 12, color: AppColors.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Player controls
// ─────────────────────────────────────────────
class _PlayerControls extends StatelessWidget {
  final bool isPlaying;
  final VoidCallback onPlayPause;
  final VoidCallback onRewind;
  final VoidCallback onFastForward;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const _PlayerControls({
    required this.isPlaying,
    required this.onPlayPause,
    required this.onRewind,
    required this.onFastForward,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Rewind 10s
        _ControlButton(
          icon: Icons.replay_10_rounded,
          size: 28,
          onTap: onRewind,
        ),
        const SizedBox(width: 16),
        // Previous
        _ControlButton(
          icon: Icons.skip_previous_rounded,
          size: 28,
          onTap: onPrevious,
        ),
        const SizedBox(width: 20),
        // Play / Pause FAB
        GestureDetector(
          onTap: onPlayPause,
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
            child: Icon(
              isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: Colors.white,
              size: 36,
            ),
          ),
        ),
        const SizedBox(width: 20),
        // Next
        _ControlButton(
          icon: Icons.skip_next_rounded,
          size: 28,
          onTap: onNext,
        ),
        const SizedBox(width: 16),
        // Fast forward 10s
        _ControlButton(
          icon: Icons.forward_10_rounded,
          size: 28,
          onTap: onFastForward,
        ),
      ],
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final double size;
  final VoidCallback onTap;

  const _ControlButton(
      {required this.icon, required this.size, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Icon(icon, size: size, color: AppColors.textSecondary),
    );
  }
}

// ─────────────────────────────────────────────
// Language selector pill tabs
// ─────────────────────────────────────────────
class _LanguageSelector extends StatelessWidget {
  final List<String> languages;
  final String selected;
  final ValueChanged<String> onSelect;

  const _LanguageSelector({
    required this.languages,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFFE0D8CC),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: languages.map((lang) {
            final isSelected = lang == selected;
            return Expanded(
              child: GestureDetector(
                onTap: () => onSelect(lang),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.accent : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      lang,
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color:
                            isSelected ? Colors.white : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Storyteller info tile
// ─────────────────────────────────────────────
class _StorytellerInfoTile extends StatelessWidget {
  final String name;
  final String subtitle;
  final String locationImageUrl;

  const _StorytellerInfoTile({
    required this.name,
    required this.subtitle,
    required this.locationImageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                locationImageUrl,
                width: 68,
                height: 68,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 68,
                  height: 68,
                  color: const Color(0xFF5B8FA8),
                  child: const Icon(Icons.location_city,
                      color: Colors.white54, size: 28),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: GoogleFonts.dmSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      )),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                        color: AppColors.textMuted,
                      )),
                ],
              ),
            ),
            Icon(Icons.verified_outlined,
                color: AppColors.accent.withOpacity(0.6), size: 20),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Bottom Nav (Oral Heritage variant)
// ─────────────────────────────────────────────
class _OralHeritageBottomNav extends StatelessWidget {
  final int currentIndex;
  const _OralHeritageBottomNav({required this.currentIndex});

  static const _items = [
    _NavEntry(icon: Icons.explore_outlined, label: 'EXPLORE'),
    _NavEntry(icon: Icons.menu_book_outlined, label: 'HERITAGE'),
    _NavEntry(icon: Icons.mic_none_rounded, label: 'LISTEN'),
    _NavEntry(icon: Icons.account_balance_wallet_outlined, label: 'WALLET'),
    _NavEntry(icon: Icons.person_outline_rounded, label: 'PROFILE'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.08),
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
                i == 2
                    ? Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppColors.accent
                              : AppColors.accent.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(_items[i].icon,
                            size: 22,
                            color: isActive ? Colors.white : AppColors.accent),
                      )
                    : Icon(_items[i].icon,
                        size: 22,
                        color: isActive
                            ? AppColors.accent
                            : AppColors.navInactive),
                const SizedBox(height: 3),
                Text(
                  _items[i].label,
                  style: GoogleFonts.dmSans(
                    fontSize: 9,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                    color: isActive ? AppColors.accent : AppColors.navInactive,
                    letterSpacing: 0.5,
                  ),
                ),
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
