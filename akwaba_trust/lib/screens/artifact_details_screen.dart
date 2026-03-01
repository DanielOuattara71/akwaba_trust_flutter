import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/destination_models.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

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
  final String? voiceNoteUrl;
  final String? voiceSpeaker;
  final String selectedLanguage;
  final List<String> availableLanguages;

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
    this.voiceNoteUrl,
    this.voiceSpeaker,
    required this.selectedLanguage,
    required this.availableLanguages,
  });
}

class ArtifactDetailsScreen extends StatefulWidget {
  const ArtifactDetailsScreen({super.key});

  @override
  State<ArtifactDetailsScreen> createState() => _ArtifactDetailsScreenState();
}

class _ArtifactDetailsScreenState extends State<ArtifactDetailsScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  ArtifactModel? _artifact;
  bool _loading = true;
  bool _isPlaying = false;
  String? _error;

  int? _destinationId;
  Destination? _initialDestination;
  String _selectedLang = 'fr';
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (!mounted) return;
      setState(() {
        _isPlaying = state == PlayerState.playing;
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInitialized) return;
    _isInitialized = true;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic>) {
      _destinationId = args['destinationId'] as int?;
      final rawDestination = args['destination'];
      if (rawDestination is Map<String, dynamic>) {
        try {
          _initialDestination = Destination.fromJson(rawDestination);
        } catch (_) {}
      }
    }

    _loadArtifact();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadArtifact() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      Destination? destination = _initialDestination;

      if (_destinationId != null) {
        try {
          final response = await ApiService().getDestination(_destinationId!);
          destination = Destination.fromJson(
            Map<String, dynamic>.from(response.data),
          );
        } catch (_) {
          destination ??= _initialDestination;
        }
      }

      if (destination == null) {
        final featured = await ApiService().getFeaturedDestinations(limit: 1);
        final list = List<Map<String, dynamic>>.from(featured.data ?? []);
        if (list.isEmpty) {
          throw Exception('No destination available');
        }
        destination = Destination.fromJson(list.first);
        _destinationId = destination.id;
      }

      try {
        await ApiService().trackAiEvent(
          entityType: 'destination',
          entityId: destination.id,
          eventType: 'view',
        );
      } catch (_) {}

      final artifact = await _buildArtifact(destination, _selectedLang);

      if (!mounted) return;
      setState(() {
        _artifact = artifact;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<ArtifactModel> _buildArtifact(Destination destination, String lang) async {
    List<String> paragraphs = [
      destination.description,
      'Explore this heritage location to learn more about its origin and local traditions.',
    ];
    String? voiceUrl;
    String? speaker;
    List<String> availableLanguages = const ['fr', 'en', 'baoule', 'dioula'];

    try {
      final storyResponse = await ApiService().getAiStory(destination.id, lang: lang);
      final data = Map<String, dynamic>.from(storyResponse.data);
      paragraphs = List<String>.from(data['paragraphs'] ?? paragraphs);
      availableLanguages = List<String>.from(data['available_languages'] ?? availableLanguages);
    } catch (_) {}

    try {
      final voiceResponse = await ApiService().getVoiceNote(destination.id, lang: lang);
      final data = Map<String, dynamic>.from(voiceResponse.data);
      voiceUrl = data['audio_url']?.toString();
      speaker = data['speaker_name']?.toString();
      availableLanguages = List<String>.from(data['available_languages'] ?? availableLanguages);
    } catch (_) {}

    final imageUrl = _resolveDestinationImageUrl(
      destination.image_url,
      destination.category,
    );

    return ArtifactModel(
      id: destination.id.toString(),
      category: destination.category.toUpperCase(),
      name: destination.title,
      localName: destination.region,
      imageUrl: imageUrl,
      artisan: 'Community Storyteller',
      created: destination.created_at.year.toString(),
      origin: destination.address,
      regionMapLabel: 'REGION MAP: ${destination.region.toUpperCase()}',
      significanceParagraphs: paragraphs,
      voiceNoteUrl: voiceUrl,
      voiceSpeaker: speaker,
      selectedLanguage: lang,
      availableLanguages: availableLanguages,
    );
  }

  Future<void> _changeLanguage(String lang) async {
    if (_artifact == null || _selectedLang == lang) return;
    setState(() {
      _selectedLang = lang;
      _loading = true;
    });

    try {
      final destinationId = int.parse(_artifact!.id);
      final response = await ApiService().getDestination(destinationId);
      final destination = Destination.fromJson(
        Map<String, dynamic>.from(response.data),
      );
      final rebuilt = await _buildArtifact(destination, lang);

      if (!mounted) return;
      setState(() {
        _artifact = rebuilt;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _toggleAudio() async {
    if (_artifact?.voiceNoteUrl == null || _artifact!.voiceNoteUrl!.isEmpty) return;

    if (_isPlaying) {
      await _audioPlayer.pause();
      return;
    }

    final urlsToTry = <String>[
      _artifact!.voiceNoteUrl!,
      'http://localhost:8000/uploads/voice_notes/fr_demo.wav',
      'http://localhost:8000/uploads/voice_notes/en_demo.wav',
    ];

    bool started = false;
    for (final url in urlsToTry) {
      try {
        await _audioPlayer.play(UrlSource(url));
        started = true;
        break;
      } catch (_) {}
    }

    if (!started) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de lire la note vocale pour le moment.'),
        ),
      );
      return;
    }

    try {
      await ApiService().trackAiEvent(
        entityType: 'destination',
        entityId: int.parse(_artifact!.id),
        eventType: 'audio_play',
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final artifact = _artifact;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _ArtifactAppBar(),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : artifact == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      _error ?? 'Artifact unavailable',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : Stack(
                  children: [
                    SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 110),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _HeroImage(
                            imageUrl: artifact.imageUrl,
                            category: artifact.category.toLowerCase(),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _CategoryBadge(label: artifact.category),
                                const SizedBox(height: 10),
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
                                Text(
                                  artifact.localName,
                                  style: GoogleFonts.dmSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                _LanguageSelector(
                                  selected: _selectedLang,
                                  availableLanguages: artifact.availableLanguages,
                                  onSelected: _changeLanguage,
                                ),
                                const SizedBox(height: 20),
                                _MetaRow(
                                  label: 'STORYTELLER',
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
                                const SizedBox(height: 24),
                                Text(
                                  'IMMERSIVE STORY',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary,
                                    letterSpacing: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                ...artifact.significanceParagraphs.map(
                                  (para) => Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: Text(
                                      para,
                                      style: GoogleFonts.dmSans(
                                        fontSize: 14,
                                        color: AppColors.textSecondary,
                                        height: 1.7,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                _VoiceNoteCard(
                                  speaker: artifact.voiceSpeaker ?? 'Narrateur local (test)',
                                  language: _languageLabel(_selectedLang),
                                  hasAudio: (artifact.voiceNoteUrl ?? '').isNotEmpty,
                                  isPlaying: _isPlaying,
                                  onTap: _toggleAudio,
                                ),
                                const SizedBox(height: 18),
                                _RegionMapCard(label: artifact.regionMapLabel),
                                const SizedBox(height: 18),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: _ListenSoundscapeButton(
                        onTap: () {
                          final id = int.tryParse(artifact.id);
                          Navigator.pushNamed(
                            context,
                            '/oral_story',
                            arguments: {
                              if (id != null) 'destinationId': id,
                              'speaker': artifact.voiceSpeaker,
                              'voiceUrl': artifact.voiceNoteUrl,
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }
}

class _ArtifactAppBar extends StatelessWidget implements PreferredSizeWidget {
  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.primary, size: 22),
        onPressed: () => Navigator.maybePop(context),
      ),
      title: Text(
        'Destination Story',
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

class _HeroImage extends StatelessWidget {
  final String imageUrl;
  final String category;

  const _HeroImage({required this.imageUrl, required this.category});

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
            errorBuilder: (_, __, ___) => Image.network(
              _fallbackImageByCategory(category),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: const Color(0xFFF5ECD8),
                child: const Center(
                  child: Icon(Icons.image_outlined, size: 60, color: Colors.brown),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageSelector extends StatelessWidget {
  final String selected;
  final List<String> availableLanguages;
  final ValueChanged<String> onSelected;

  const _LanguageSelector({
    required this.selected,
    required this.availableLanguages,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final langs = availableLanguages.isEmpty
        ? const ['fr', 'en', 'baoule', 'dioula']
        : availableLanguages;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: langs.map((code) {
        final isActive = code == selected;
        return ChoiceChip(
          label: Text(_languageLabel(code)),
          selected: isActive,
          onSelected: (_) => onSelected(code),
          selectedColor: AppColors.primary.withValues(alpha: 0.15),
          backgroundColor: Colors.white,
          labelStyle: GoogleFonts.dmSans(
            color: isActive ? AppColors.primary : AppColors.textSecondary,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          ),
          side: BorderSide(
            color: isActive ? AppColors.primary : AppColors.textMuted.withValues(alpha: 0.35),
          ),
        );
      }).toList(),
    );
  }
}

class _VoiceNoteCard extends StatelessWidget {
  final String speaker;
  final String language;
  final bool hasAudio;
  final bool isPlaying;
  final VoidCallback onTap;

  const _VoiceNoteCard({
    required this.speaker,
    required this.language,
    required this.hasAudio,
    required this.isPlaying,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: hasAudio ? onTap : null,
            icon: Icon(
              isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded,
              color: hasAudio ? AppColors.primary : AppColors.textMuted,
              size: 34,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasAudio ? 'Voice Note Available' : 'Voice Note Unavailable',
                  style: GoogleFonts.dmSans(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '$speaker • $language',
                  style: GoogleFonts.dmSans(
                    color: AppColors.textSecondary,
                    fontSize: 12,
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

class _CategoryBadge extends StatelessWidget {
  final String label;

  const _CategoryBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.3), width: 1),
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
          Icon(icon, size: 20, color: AppColors.accent.withValues(alpha: 0.5)),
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
      color: AppColors.accent.withValues(alpha: 0.1),
    );
  }
}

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
          CustomPaint(
            size: const Size(double.infinity, 130),
            painter: _MinimalMapPainter(),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.map_outlined, color: AppColors.primary, size: 20),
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
      ..color = const Color(0xFFCCC8BE).withValues(alpha: 0.5)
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
                color: AppColors.primary.withValues(alpha: 0.35),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const _SoundWaveIcon(),
              const SizedBox(width: 12),
              Text(
                'OPEN ORAL STORY PLAYER',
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

class _SoundWaveIcon extends StatefulWidget {
  const _SoundWaveIcon();

  @override
  State<_SoundWaveIcon> createState() => _SoundWaveIconState();
}

class _SoundWaveIconState extends State<_SoundWaveIcon> with SingleTickerProviderStateMixin {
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

String _resolveDestinationImageUrl(String? rawUrl, String category) {
  final value = (rawUrl ?? '').trim();
  if (value.startsWith('http://') || value.startsWith('https://')) {
    return value;
  }
  return _fallbackImageByCategory(category);
}

String _fallbackImageByCategory(String category) {
  switch (category.toLowerCase()) {
    case 'historical':
      return 'https://images.unsplash.com/photo-1575908539614-ff89490f4a78?auto=format&fit=crop&w=1200&q=80';
    case 'natural':
      return 'https://images.unsplash.com/photo-1472396961693-142e6e269027?auto=format&fit=crop&w=1200&q=80';
    case 'artisanal':
      return 'https://images.unsplash.com/photo-1459908676235-d5f02a50184b?auto=format&fit=crop&w=1200&q=80';
    default:
      return 'https://images.unsplash.com/photo-1543353071-10c8ba85a904?auto=format&fit=crop&w=1200&q=80';
  }
}

String _languageLabel(String code) {
  switch (code.toLowerCase()) {
    case 'fr':
      return 'Français';
    case 'en':
      return 'English';
    case 'baoule':
      return 'Baoulé';
    case 'dioula':
      return 'Dioula';
    default:
      return code;
  }
}
