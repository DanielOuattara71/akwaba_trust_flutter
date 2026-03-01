import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

// ═══════════════════════════════════════════════════════════
// MODELS
// ═══════════════════════════════════════════════════════════

class OuvrageModel {
  final String id;
  final String category;
  final String name;
  final String materials;
  final String imageUrl;
  final int certificationScore; // out of 100
  final bool isCertified;

  const OuvrageModel({
    required this.id,
    required this.category,
    required this.name,
    required this.materials,
    required this.imageUrl,
    required this.certificationScore,
    this.isCertified = false,
  });
}

// ─── API-backed data model for ouvrages ───────────────────
// ═══════════════════════════════════════════════════════════
// SCREEN 1 — GESTION DES OUVRAGES
// ═══════════════════════════════════════════════════════════

class GestionOuvragesScreen extends StatefulWidget {
  const GestionOuvragesScreen({super.key});

  @override
  State<GestionOuvragesScreen> createState() => _GestionOuvragesScreenState();
}

class _GestionOuvragesScreenState extends State<GestionOuvragesScreen> {
  late Future<List<OuvrageModel>> _ouvragesFuture;

  @override
  void initState() {
    super.initState();
    _ouvragesFuture = _loadOuvrages();
  }

  Future<List<OuvrageModel>> _loadOuvrages() async {
    try {
      final user = AuthService().currentUser;
      final response = user != null
          ? await ApiService().getOeuvresByArtisan(user.id)
          : await ApiService().getOeuvres();
      final items = List<Map<String, dynamic>>.from(response.data['items'] ?? []);
      return items
          .map(
            (o) => OuvrageModel(
              id: o['id'].toString(),
              category: (o['category'] ?? 'ARTISANAL').toString().toUpperCase(),
              name: o['title'] ?? 'Ouvrage',
              materials: o['materials'] ?? 'N/A',
              imageUrl: o['image_url'] ?? '',
              certificationScore: o['is_authentic'] == true ? 95 : 70,
              isCertified: o['is_authentic'] == true,
            ),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _GestionAppBar(),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Header text ──
                  Text(
                    'Mes ouvrages',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF1A2332),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Gérez vos créations authentifiées et certifiées Akwaba.',
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Add new ouvrage CTA ──
                  _AddOuvrageButton(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AjouterOeuvreScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  // ── List of ouvrages ──
                  FutureBuilder<List<OuvrageModel>>(
                    future: _ouvragesFuture,
                    builder: (context, snapshot) {
                      final ouvrages = snapshot.data ?? [];
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (ouvrages.isEmpty) {
                        return Text(
                          'Aucun ouvrage disponible',
                          style: GoogleFonts.dmSans(color: AppColors.textMuted),
                        );
                      }
                      return Column(
                        children: ouvrages
                            .map(
                              (o) => Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: _OuvrageCard(
                                  ouvrage: o,
                                  onModifier: () {},
                                  onMore: () => _showMoreSheet(context, o),
                                ),
                              ),
                            )
                            .toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // ── Bottom nav ──
          _GestionBottomNav(currentIndex: 1),
        ],
      ),
    );
  }

  void _showMoreSheet(BuildContext context, OuvrageModel o) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _MoreOptionsSheet(ouvrage: o),
    );
  }
}

// ─────────────────────────────────────────────
// AppBar
// ─────────────────────────────────────────────
class _GestionAppBar extends StatelessWidget implements PreferredSizeWidget {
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
        'Gestion des ouvrages',
        style: GoogleFonts.dmSans(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.search_rounded,
              color: AppColors.primary, size: 24),
          onPressed: () {},
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// "Ajouter un nouvel ouvrage" button
// ─────────────────────────────────────────────
class _AddOuvrageButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AddOuvrageButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.3),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 12),
            Text(
              'Ajouter un nouvel ouvrage',
              style: GoogleFonts.dmSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Ouvrage card
// ─────────────────────────────────────────────
class _OuvrageCard extends StatelessWidget {
  final OuvrageModel ouvrage;
  final VoidCallback onModifier;
  final VoidCallback onMore;

  const _OuvrageCard({
    required this.ouvrage,
    required this.onModifier,
    required this.onMore,
  });

  Color get _categoryColor {
    switch (ouvrage.category) {
      case 'PERCUSSIONS':
        return AppColors.primary;
      case 'TEXTILES':
        return const Color(0xFFB85C00);
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Image with optional "CERTIFIÉ" badge ──
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  ouvrage.imageUrl,
                  width: 110,
                  height: 110,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 110,
                    height: 110,
                    color: const Color(0xFFF5ECD8),
                    child: const Icon(Icons.image_outlined,
                        color: Colors.brown, size: 36),
                  ),
                ),
              ),
              if (ouvrage.isCertified)
                Positioned(
                  top: 6,
                  left: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'CERTIFIÉ',
                      style: GoogleFonts.dmSans(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(width: 14),

          // ── Content ──
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category + score row
                Row(
                  children: [
                    Text(
                      ouvrage.category,
                      style: GoogleFonts.dmSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: _categoryColor,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const Spacer(),
                    // Score badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.verified_user_outlined,
                              size: 11, color: AppColors.primary),
                          const SizedBox(width: 3),
                          Text(
                            '${ouvrage.certificationScore}/100',
                            style: GoogleFonts.dmSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                // Name
                Text(
                  ouvrage.name,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1A2332),
                  ),
                ),

                const SizedBox(height: 4),

                // Materials
                Text(
                  ouvrage.materials,
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),

                const SizedBox(height: 12),

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: onModifier,
                        child: Container(
                          height: 38,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF2EFE8),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.edit_outlined,
                                  size: 14,
                                  color: AppColors.textSecondary),
                              const SizedBox(width: 6),
                              Text(
                                'Modifier',
                                style: GoogleFonts.dmSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: onMore,
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2EFE8),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.more_horiz,
                            size: 18, color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// More options bottom sheet
// ─────────────────────────────────────────────
class _MoreOptionsSheet extends StatelessWidget {
  final OuvrageModel ouvrage;
  const _MoreOptionsSheet({required this.ouvrage});

  @override
  Widget build(BuildContext context) {
    final options = [
      _SheetOption(
          icon: Icons.share_outlined, label: 'Partager', onTap: () {}),
      _SheetOption(
          icon: Icons.visibility_outlined,
          label: 'Voir la fiche publique',
          onTap: () {}),
      _SheetOption(
          icon: Icons.verified_user_outlined,
          label: 'Demander une certification',
          onTap: () {}),
      _SheetOption(
          icon: Icons.delete_outline,
          label: 'Supprimer',
          color: Colors.redAccent,
          onTap: () {}),
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppColors.textMuted.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text(ouvrage.name,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                )),
            const SizedBox(height: 16),
            ...options.map((o) => ListTile(
                  leading: Icon(o.icon,
                      color: o.color ?? AppColors.textSecondary, size: 22),
                  title: Text(o.label,
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: o.color ?? AppColors.textPrimary,
                      )),
                  onTap: () {
                    Navigator.pop(context);
                    o.onTap();
                  },
                )),
          ],
        ),
      ),
    );
  }
}

class _SheetOption {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;
  const _SheetOption(
      {required this.icon,
      required this.label,
      this.color,
      required this.onTap});
}

// ─────────────────────────────────────────────
// Bottom nav
// ─────────────────────────────────────────────
class _GestionBottomNav extends StatelessWidget {
  final int currentIndex;
  const _GestionBottomNav({required this.currentIndex});

  static const _items = [
    _NavEntry(icon: Icons.home_outlined, label: 'ACCUEIL'),
    _NavEntry(icon: Icons.category_outlined, label: 'OUVRAGES'),
    _NavEntry(icon: Icons.verified_outlined, label: 'CERTIFICATS'),
    _NavEntry(icon: Icons.person_outline_rounded, label: 'PROFIL'),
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
                        ? AppColors.primary
                        : AppColors.navInactive),
                if (isActive)
                  Container(
                    margin: const EdgeInsets.only(top: 3),
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  )
                else
                  const SizedBox(height: 3),
                Text(
                  _items[i].label,
                  style: GoogleFonts.dmSans(
                    fontSize: 9,
                    fontWeight: isActive
                        ? FontWeight.w700
                        : FontWeight.w400,
                    color: isActive
                        ? AppColors.primary
                        : AppColors.navInactive,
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

// ═══════════════════════════════════════════════════════════
// SCREEN 2 — AJOUTER UNE ŒUVRE
// ═══════════════════════════════════════════════════════════

class AjouterOeuvreScreen extends StatefulWidget {
  const AjouterOeuvreScreen({super.key});

  @override
  State<AjouterOeuvreScreen> createState() => _AjouterOeuvreScreenState();
}

class _AjouterOeuvreScreenState extends State<AjouterOeuvreScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _materiauxController = TextEditingController();
  final _anneeController = TextEditingController();
  final _origineController = TextEditingController();

  String? _selectedCategory;
  bool _hasImage = false;
  bool _hasAudio = false;

  static const List<String> _categories = [
    'Percussions',
    'Textiles',
    'Sculpture',
    'Peinture',
    'Bijouterie',
    'Poterie',
    'Vannerie',
  ];

  @override
  void dispose() {
    _nomController.dispose();
    _descriptionController.dispose();
    _materiauxController.dispose();
    _anneeController.dispose();
    _origineController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (_formKey.currentState?.validate() ?? false) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Artefact enregistré avec succès !',
              style: GoogleFonts.dmSans(
                  fontWeight: FontWeight.w600, color: Colors.white)),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _AjouterAppBar(),
      body: Stack(
        children: [
          // ── Scrollable form ──
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Image upload zone ──
                  _SectionTitle(title: "Aperçu de l'œuvre"),
                  const SizedBox(height: 12),
                  _ImageUploadZone(
                    hasImage: _hasImage,
                    onTap: () => setState(() => _hasImage = !_hasImage),
                  ),

                  const SizedBox(height: 28),

                  // ── Informations générales ──
                  _SectionTitle(title: 'Informations générales'),
                  const SizedBox(height: 16),

                  // Nom de l'artefact
                  _FormField(
                    label: "Nom de l'artefact",
                    hint: 'Ex: Masque de Danse Traditionnel',
                    controller: _nomController,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Champ requis'
                        : null,
                  ),

                  const SizedBox(height: 16),

                  // Catégorie dropdown
                  _CategoryDropdown(
                    categories: _categories,
                    selected: _selectedCategory,
                    onChanged: (v) =>
                        setState(() => _selectedCategory = v),
                  ),

                  const SizedBox(height: 16),

                  // Description
                  _FormField(
                    label: 'Description (Brève Bio)',
                    hint:
                        "Décrivez l'histoire et l'importance de cette œuvre...",
                    controller: _descriptionController,
                    maxLines: 4,
                  ),

                  const SizedBox(height: 16),

                  // Matériaux
                  _FormField(
                    label: 'Matériaux utilisés',
                    hint: "Ex: Bois d'ébène, ivoire végétal",
                    controller: _materiauxController,
                  ),

                  const SizedBox(height: 16),

                  // Année
                  _FormField(
                    label: 'Année de création',
                    hint: 'Ex: 2023 ou XIXème siècle',
                    controller: _anneeController,
                  ),

                  const SizedBox(height: 16),

                  // Origine / Localité
                  _FormField(
                    label: 'Origine / Localité',
                    hint: 'Ville, Région ou Pays',
                    controller: _origineController,
                    prefixIcon: Icons.location_on_outlined,
                  ),

                  const SizedBox(height: 24),

                  // ── Patrimoine oral card ──
                  _PatrimoineOralCard(
                    hasAudio: _hasAudio,
                    onRecord: () =>
                        setState(() => _hasAudio = !_hasAudio),
                  ),
                ],
              ),
            ),
          ),

          // ── Sticky bottom CTA ──
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _EnregistrerButton(onTap: _handleSubmit),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// AppBar
// ─────────────────────────────────────────────
class _AjouterAppBar extends StatelessWidget implements PreferredSizeWidget {
  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back,
            color: AppColors.textPrimary, size: 22),
        onPressed: () => Navigator.maybePop(context),
      ),
      title: Text(
        'Ajouter une œuvre',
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
// Section title
// ─────────────────────────────────────────────
class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: GoogleFonts.playfairDisplay(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: const Color(0xFF1A2332),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Image upload zone (dashed border)
// ─────────────────────────────────────────────
class _ImageUploadZone extends StatelessWidget {
  final bool hasImage;
  final VoidCallback onTap;

  const _ImageUploadZone({required this.hasImage, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 140,
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.04),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.primary.withOpacity(0.35),
            width: 1.5,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: hasImage
            ? Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      color: const Color(0xFFF5ECD8),
                      child: const Center(
                        child: Icon(Icons.check_circle_outline_rounded,
                            size: 48, color: AppColors.primary),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle),
                      child: const Icon(Icons.close,
                          color: Colors.white, size: 14),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(Icons.camera_alt_outlined,
                          color: AppColors.primary, size: 38),
                      Positioned(
                        top: -4,
                        right: -8,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.add,
                              color: Colors.white, size: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Télécharger une image',
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    "PNG, JPG jusqu'à 10MB",
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Generic form field
// ─────────────────────────────────────────────
class _FormField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final int maxLines;
  final IconData? prefixIcon;
  final String? Function(String?)? validator;

  const _FormField({
    required this.label,
    required this.hint,
    required this.controller,
    this.maxLines = 1,
    this.prefixIcon,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          validator: validator,
          style: GoogleFonts.dmSans(
            fontSize: 14,
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.dmSans(
                fontSize: 14, color: AppColors.textMuted),
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon,
                    color: AppColors.textMuted, size: 18)
                : null,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
                vertical: 14, horizontal: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                  color: AppColors.textMuted.withOpacity(0.15),
                  width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                  color: AppColors.textMuted.withOpacity(0.15),
                  width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// Category dropdown
// ─────────────────────────────────────────────
class _CategoryDropdown extends StatelessWidget {
  final List<String> categories;
  final String? selected;
  final ValueChanged<String?> onChanged;

  const _CategoryDropdown({
    required this.categories,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Catégorie',
          style: GoogleFonts.dmSans(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: AppColors.textMuted.withOpacity(0.15), width: 1),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selected,
              isExpanded: true,
              hint: Text('Choisir une catégorie',
                  style: GoogleFonts.dmSans(
                      fontSize: 14, color: AppColors.textMuted)),
              icon: const Icon(Icons.keyboard_arrow_down_rounded,
                  color: AppColors.textMuted),
              style: GoogleFonts.dmSans(
                  fontSize: 14, color: AppColors.textPrimary),
              items: categories
                  .map((c) => DropdownMenuItem(
                        value: c,
                        child: Text(c),
                      ))
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// Patrimoine Oral section card
// ─────────────────────────────────────────────
class _PatrimoineOralCard extends StatelessWidget {
  final bool hasAudio;
  final VoidCallback onRecord;

  const _PatrimoineOralCard(
      {required this.hasAudio, required this.onRecord});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.mic_rounded,
                    color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Patrimoine Oral',
                      style: GoogleFonts.dmSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      "Enregistrez l'histoire contée de cet objet",
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Record button
          GestureDetector(
            onTap: onRecord,
            child: Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppColors.primary.withOpacity(0.4), width: 1.5),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    hasAudio
                        ? Icons.check_circle_outline_rounded
                        : Icons.record_voice_over_outlined,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    hasAudio
                        ? 'Audio enregistré ✓'
                        : "Enregistrer l'histoire",
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 8),

          Center(
            child: Text(
              'FORMAT AUDIO SUPPORTÉ: WAV, MP3',
              style: GoogleFonts.dmSans(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
                letterSpacing: 1.0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// "Enregistrer l'artefact" sticky button
// ─────────────────────────────────────────────
class _EnregistrerButton extends StatelessWidget {
  final VoidCallback onTap;
  const _EnregistrerButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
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
              const Icon(Icons.save_outlined,
                  color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Text(
                "Enregistrer l'artefact",
                style: GoogleFonts.dmSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
