import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

import '../models/rewards_tokens_model.dart';

// ─────────────────────────────────────────────
// RewardsTokensScreen
// ─────────────────────────────────────────────
class RewardsTokensScreen extends StatelessWidget {
  const RewardsTokensScreen({super.key});

  static const _milestones = [
    ProgressMilestoneModel(
      title: 'Cocoa Village Discovery',
      dateLabel: 'Visited June 12, 2023',
      status: MilestoneStatus.completed,
    ),
    ProgressMilestoneModel(
      title: 'Ancient Ruins of Abengourou',
      dateLabel: 'Visited June 14, 2023',
      status: MilestoneStatus.completed,
    ),
    ProgressMilestoneModel(
      title: 'The Cocoa Path Explorer',
      dateLabel: 'IN PROGRESS',
      status: MilestoneStatus.inProgress,
      inProgressSubtitle: 'Complete 3 local workshops to unlock this badge.',
      tasksCompleted: 2,
      totalTasks: 3,
    ),
    ProgressMilestoneModel(
      title: 'Grand Market Legend',
      dateLabel: 'Reach 2,000 Tokens to unlock',
      status: MilestoneStatus.locked,
    ),
  ];

  static const _digitalBadges = [
    DigitalBadgeModel(
        id: 'cocoa_seed',
        label: 'COCOA SEED',
        icon: Icons.eco_outlined,
        isUnlocked: true),
    DigitalBadgeModel(
        id: 'hill_climber',
        label: 'HILL CLIMBER',
        icon: Icons.terrain_outlined,
        isUnlocked: true),
    DigitalBadgeModel(
        id: 'ancient_guide',
        label: 'ANCIENT GUIDE',
        icon: Icons.account_balance_outlined,
        isUnlocked: false),
  ];

  static const _rewards = [
    UnlockableRewardModel(
      id: 'workshop_discount',
      title: '20% Discount at Local Workshop',
      subtitle: 'Available at San-Pédro Artisans',
      icon: Icons.local_offer_outlined,
      isClaimable: true,
    ),
    UnlockableRewardModel(
      id: 'cocoa_tasting',
      title: "Free Tasting: 'Grand Cru' Cocoa",
      subtitle: 'Unlock with 500 more Tokens',
      icon: Icons.restaurant_menu_outlined,
      isClaimable: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _RewardsAppBar(),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),

            // ── Token Wallet Card ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _TokenWalletCard(
                tokenBalance: 1250,
                weeklyGrowth: 50,
              ),
            ),

            const SizedBox(height: 28),

            // ── Progress Journey ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  const Icon(Icons.route_outlined,
                      color: AppColors.textPrimary, size: 22),
                  const SizedBox(width: 8),
                  Text('Progress Journey',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      )),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _ProgressJourney(milestones: _milestones),
            ),

            const SizedBox(height: 28),

            // ── Digital Badges ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Digital Badges',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      )),
                  GestureDetector(
                    onTap: () {},
                    child: Text('View Collection',
                        style: GoogleFonts.dmSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accent,
                        )),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: _digitalBadges
                    .map((b) => Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: _DigitalBadgeTile(badge: b),
                          ),
                        ))
                    .toList(),
              ),
            ),

            const SizedBox(height: 28),

            // ── Unlockable Rewards ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text('Unlockable Rewards',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  )),
            ),
            const SizedBox(height: 14),
            ..._rewards.map((r) => Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: _UnlockableRewardTile(reward: r),
                )),

            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: _RewardsBottomNav(currentIndex: 2),
    );
  }
}

// ─────────────────────────────────────────────
// AppBar
// ─────────────────────────────────────────────
class _RewardsAppBar extends StatelessWidget implements PreferredSizeWidget {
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
      title: Text('Rewards & Tokens',
          style: GoogleFonts.dmSans(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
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
            child: Icon(Icons.help_outline_rounded,
                color: Colors.white, size: 18),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// Token Wallet Card
// ─────────────────────────────────────────────
class _TokenWalletCard extends StatelessWidget {
  final int tokenBalance;
  final int weeklyGrowth;

  const _TokenWalletCard(
      {required this.tokenBalance, required this.weeklyGrowth});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFB8740A),
            Color(0xFF8B5200),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background decoration circles
          Positioned(
            right: -20,
            top: -20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.08),
              ),
            ),
          ),
          Positioned(
            right: 20,
            top: 20,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.08),
              ),
            ),
          ),
          // Content
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Akwaba Token Wallet',
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.8),
                    fontWeight: FontWeight.w500,
                  )),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Token icon
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.black38,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: Colors.white.withOpacity(0.3), width: 2),
                    ),
                    child: const Icon(Icons.toll_rounded,
                        color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${_formatBalance(tokenBalance)} ATE',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.trending_up_rounded,
                      color: Colors.greenAccent, size: 16),
                  const SizedBox(width: 5),
                  Text('+$weeklyGrowth% this week',
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.greenAccent,
                      )),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatBalance(int n) {
    if (n >= 1000) {
      return '${n ~/ 1000},${(n % 1000).toString().padLeft(3, '0')}';
    }
    return n.toString();
  }
}

// ─────────────────────────────────────────────
// Progress Journey timeline
// ─────────────────────────────────────────────
class _ProgressJourney extends StatelessWidget {
  final List<ProgressMilestoneModel> milestones;
  const _ProgressJourney({required this.milestones});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: milestones.asMap().entries.map((e) {
        return _ProgressMilestoneRow(
          milestone: e.value,
          isLast: e.key == milestones.length - 1,
        );
      }).toList(),
    );
  }
}

class _ProgressMilestoneRow extends StatelessWidget {
  final ProgressMilestoneModel milestone;
  final bool isLast;
  const _ProgressMilestoneRow(
      {required this.milestone, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final isCompleted =
        milestone.status == MilestoneStatus.completed;
    final isInProgress =
        milestone.status == MilestoneStatus.inProgress;
    final isLocked = milestone.status == MilestoneStatus.locked;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline dot + line
          Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: isCompleted
                      ? AppColors.accent
                      : isInProgress
                          ? AppColors.accent.withOpacity(0.15)
                          : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isLocked
                        ? AppColors.textMuted.withOpacity(0.3)
                        : AppColors.accent,
                    width: 2,
                  ),
                ),
                child: Icon(
                  isCompleted
                      ? Icons.check_rounded
                      : isInProgress
                          ? Icons.radio_button_checked
                          : Icons.lock_outline_rounded,
                  size: 14,
                  color: isCompleted
                      ? Colors.white
                      : isLocked
                          ? AppColors.textMuted.withOpacity(0.4)
                          : AppColors.accent,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: AppColors.accent.withOpacity(0.2),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          // Content
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
              child: isInProgress
                  ? _InProgressCard(milestone: milestone)
                  : Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            milestone.title,
                            style: GoogleFonts.dmSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: isLocked
                                  ? AppColors.textMuted
                                  : AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            milestone.dateLabel,
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InProgressCard extends StatelessWidget {
  final ProgressMilestoneModel milestone;
  const _InProgressCard({required this.milestone});

  @override
  Widget build(BuildContext context) {
    final progress =
        (milestone.tasksCompleted ?? 0) / (milestone.totalTasks ?? 1);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: AppColors.accent.withOpacity(0.3), width: 1),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  milestone.title,
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text('IN PROGRESS',
                    style: GoogleFonts.dmSans(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accent,
                      letterSpacing: 0.8,
                    )),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            milestone.inProgressSubtitle ?? '',
            style: GoogleFonts.dmSans(
                fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: AppColors.accent.withOpacity(0.15),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.accent),
            ),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${milestone.tasksCompleted} OF ${milestone.totalTasks} TASKS DONE',
              style: GoogleFonts.dmSans(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Digital badge tile
// ─────────────────────────────────────────────
class _DigitalBadgeTile extends StatelessWidget {
  final DigitalBadgeModel badge;
  const _DigitalBadgeTile({required this.badge});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: badge.isUnlocked
            ? Border.all(color: AppColors.accent, width: 1.5)
            : null,
      ),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: badge.isUnlocked
                  ? AppColors.accent.withOpacity(0.1)
                  : AppColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              badge.icon,
              size: 24,
              color: badge.isUnlocked
                  ? AppColors.accent
                  : AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            badge.label,
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: badge.isUnlocked
                  ? AppColors.textPrimary
                  : AppColors.textMuted,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Unlockable reward tile
// ─────────────────────────────────────────────
class _UnlockableRewardTile extends StatelessWidget {
  final UnlockableRewardModel reward;
  const _UnlockableRewardTile({required this.reward});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(reward.icon, color: AppColors.accent, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reward.title,
                    style: GoogleFonts.dmSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    )),
                const SizedBox(height: 3),
                Text(reward.subtitle,
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    )),
              ],
            ),
          ),
          const SizedBox(width: 10),
          reward.isClaimable
              ? GestureDetector(
                  onTap: () {},
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text('Claim',
                        style: GoogleFonts.dmSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        )),
                  ),
                )
              : const Icon(Icons.lock_outline_rounded,
                  color: AppColors.textMuted, size: 22),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Bottom Nav
// ─────────────────────────────────────────────
class _RewardsBottomNav extends StatelessWidget {
  final int currentIndex;
  const _RewardsBottomNav({required this.currentIndex});

  static const _items = [
    _NavEntry(icon: Icons.menu_book_outlined, label: 'Explore'),
    _NavEntry(icon: Icons.map_outlined, label: 'Map'),
    _NavEntry(icon: Icons.emoji_events_outlined, label: 'Rewards'),
    _NavEntry(icon: Icons.group_outlined, label: 'Social'),
    _NavEntry(icon: Icons.person_outline_rounded, label: 'Profile'),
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
