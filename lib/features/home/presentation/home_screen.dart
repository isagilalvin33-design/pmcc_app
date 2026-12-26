import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/pmcc_colors.dart';
import '../../../shared/widgets/pmcc_app_background.dart';
import '../../../shared/widgets/pmcc_logo_widget.dart';
import '../../authentication/presentation/providers/auth_providers.dart';
import '../../notifications/presentation/notifications_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import 'providers/home_providers.dart';
import 'widgets/hero_banner.dart';
import 'widgets/quick_actions_grid.dart';
import 'widgets/latest_sermon_section.dart';
import 'widgets/service_schedule_card.dart';
import 'widgets/verse_of_the_day_card.dart';
import 'widgets/devotion_teaser_card.dart';
import 'widgets/web_radio_card.dart';
import 'widgets/events_and_testimonies_section.dart';
import 'widgets/announcements_and_giving_card.dart';
import 'widgets/home_shimmer_loading.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _handleRefresh(WidgetRef ref) async {
    ref.read(homeLoadingProvider.notifier).state = true;
    await Future.delayed(const Duration(milliseconds: 1000));
    ref.read(homeLoadingProvider.notifier).state = false;
  }

  void _openNotifications(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NotificationsScreen()),
    );
  }

  void _openProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(homeLoadingProvider);
    final user = ref.watch(authProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PMCCAppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(66),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xEE240A3C) : PMCCColors.cleanWhite,
              border: Border(
                bottom: BorderSide(
                  color: isDark ? Colors.transparent : PMCCColors.borderLight,
                  width: 1,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: PMCCColors.deepAubergine.withValues(alpha: isDark ? 0.3 : 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Builder(
                      builder: (context) => IconButton(
                        icon: Icon(Icons.menu_rounded, color: isDark ? PMCCColors.cleanWhite : PMCCColors.textPrimary),
                        tooltip: 'Side Navigation Menu',
                        onPressed: () => Scaffold.of(context).openDrawer(),
                      ),
                    ),
                    const SizedBox(width: 2),
                    const PMCCLogoWidget(size: 34),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PMCC',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: isDark ? PMCCColors.cleanWhite : PMCCColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.2,
                            ),
                          ),
                          Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Official Mobile App',
                                style: TextStyle(
                                  color: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _openNotifications(context),
                      tooltip: 'Notifications',
                      icon: Badge(
                        backgroundColor: PMCCColors.red,
                        label: const Text(
                          '3',
                          style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                        child: Icon(
                          Icons.notifications_outlined,
                          color: isDark ? PMCCColors.cleanWhite : PMCCColors.textPrimary,
                          size: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: () => _openProfile(context),
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: PMCCColors.warmGold,
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: isDark ? PMCCColors.deepAubergine : PMCCColors.brandPurple,
                          child: Text(
                            user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : 'W',
                            style: const TextStyle(
                              color: PMCCColors.cleanWhite,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: RefreshIndicator(
          onRefresh: () => _handleRefresh(ref),
          color: PMCCColors.royalMagenta,
          backgroundColor: isDark ? PMCCColors.darkSurface : PMCCColors.cleanWhite,
          child: isLoading
              ? const HomeShimmerLoading()
              : SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 850),
                      child: Column(
                        children: [
                          const SizedBox(height: 8),
                          _buildAnimatedSection(const HeroBannerWidget(), delayMs: 0),
                          const SizedBox(height: 4),
                          _buildAnimatedSection(const QuickActionsGrid(), delayMs: 50),
                          const SizedBox(height: 4),
                          _buildAnimatedSection(const LatestSermonSection(), delayMs: 100),
                          const SizedBox(height: 8),
                          _buildAnimatedSection(const ServiceScheduleCard(), delayMs: 150),
                          const SizedBox(height: 8),
                          _buildAnimatedSection(const VerseOfTheDayCard(), delayMs: 200),
                          const SizedBox(height: 8),
                          _buildAnimatedSection(const DevotionTeaserCard(), delayMs: 250),
                          const SizedBox(height: 8),
                          _buildAnimatedSection(const WebRadioCard(), delayMs: 300),
                          const SizedBox(height: 8),
                          _buildAnimatedSection(const EventsAndTestimoniesSection(), delayMs: 350),
                          const SizedBox(height: 8),
                          _buildAnimatedSection(const AnnouncementsAndGivingCard(), delayMs: 400),
                          const SizedBox(height: 48),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildAnimatedSection(Widget child, {required int delayMs}) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 400 + delayMs),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 15),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
