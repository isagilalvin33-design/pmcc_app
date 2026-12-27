import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/pmcc_colors.dart';
import '../../core/theme/pmcc_theme.dart';
import '../../features/authentication/presentation/login_screen.dart';
import '../../features/authentication/presentation/providers/auth_providers.dart';
import '../../features/bible/presentation/widgets/my_bible_screen.dart';
import '../../features/devotions/presentation/devotions_screen.dart';
import '../../features/events/presentation/events_screen.dart';
import '../../features/live_tv/presentation/live_tv_screen.dart';
import '../../features/navigation/main_shell.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/prayer/presentation/prayer_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/profile/presentation/widgets/about_church_sheet.dart';
import '../../features/radio/presentation/web_radio_screen.dart';
import '../../features/testimonies/presentation/testimonies_screen.dart';
import 'pmcc_app_background.dart';
import 'pmcc_logo_widget.dart';

class PMCCDrawer extends ConsumerWidget {
  const PMCCDrawer({super.key});

  void _navigateToTab(BuildContext context, WidgetRef ref, int tabIndex) {
    Navigator.pop(context); // Auto-close drawer
    ref.read(activeTabProvider.notifier).state = tabIndex;
  }

  void _closeAndNavigate(BuildContext context, Widget targetScreen) {
    Navigator.pop(context); // Auto-close drawer on item tap
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => targetScreen),
    );
  }

  void _closeAndShowBottomSheet(BuildContext context, Widget sheetWidget) {
    Navigator.pop(context); // Auto-close drawer
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: PMCCCorners.sheetRadius,
      ),
      builder: (_) => sheetWidget,
    );
  }

  void _showInfoDialog(BuildContext context, String title, String content) {
    Navigator.pop(context); // Auto-close drawer
    showDialog(
      context: context,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark ? PMCCColors.darkCard : PMCCColors.cleanWhite,
          shape: RoundedRectangleBorder(
            borderRadius: PMCCCorners.dialogRadius,
          ),
          title: Row(
            children: [
              Icon(Icons.info_outline_rounded, color: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary,
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Text(
              content,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: isDark ? PMCCColors.textDarkSecondary : PMCCColors.textBody,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Close',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDark ? PMCCColors.softLavender : PMCCColors.brandPurple,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showContactSupportDialog(BuildContext context) {
    Navigator.pop(context);
    showDialog(
      context: context,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark ? PMCCColors.darkCard : PMCCColors.cleanWhite,
          shape: RoundedRectangleBorder(
            borderRadius: PMCCCorners.dialogRadius,
          ),
          title: Row(
            children: [
              Icon(Icons.headset_mic_rounded, color: isDark ? PMCCColors.warmGold : PMCCColors.deepAubergine),
              const SizedBox(width: 8),
              Text(
                'Contact PMCC Support',
                style: TextStyle(
                  color: isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PMCC Mobile Application',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.phone_rounded, size: 16, color: isDark ? PMCCColors.softLavender : PMCCColors.brandPurple),
                  const SizedBox(width: 6),
                  Text(
                    '+256 700 000 000 / +256 770 000 000',
                    style: TextStyle(color: isDark ? PMCCColors.textDarkSecondary : PMCCColors.textBody),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.email_rounded, size: 16, color: isDark ? PMCCColors.softLavender : PMCCColors.brandPurple),
                  const SizedBox(width: 6),
                  Text(
                    'support@pmcc4thwatch.org',
                    style: TextStyle(color: isDark ? PMCCColors.textDarkSecondary : PMCCColors.textBody),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.location_on_rounded, size: 16, color: isDark ? PMCCColors.softLavender : PMCCColors.brandPurple),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Main Sanctuary, Kampala, Uganda',
                      style: TextStyle(color: isDark ? PMCCColors.textDarkSecondary : PMCCColors.textBody),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? PMCCColors.brandPurple : PMCCColors.deepAubergine,
                foregroundColor: PMCCColors.cleanWhite,
                shape: RoundedRectangleBorder(borderRadius: PMCCCorners.buttonRadius),
              ),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final isDarkModeActive = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system && isDark);

    return Drawer(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: PMCCAppBackground(
        overlayOpacity: 0.82,
        child: Column(
          children: [
            // Header Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 48, 20, 24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    PMCCColors.deepAubergine,
                    PMCCColors.royalMagenta,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const PMCCLogoWidget(size: 36),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'PMCC',
                              style: TextStyle(
                                color: PMCCColors.cleanWhite,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'PMCC Mobile',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: PMCCColors.warmGold,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: PMCCColors.cleanWhite),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  if (!user.isGuest) ...[
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: PMCCColors.warmGold,
                          child: CircleAvatar(
                            radius: 24,
                            backgroundColor: PMCCColors.deepAubergine,
                            child: Text(
                              user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : 'M',
                              style: const TextStyle(
                                color: PMCCColors.cleanWhite,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.fullName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: PMCCColors.cleanWhite,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                user.email.isNotEmpty ? user.email : 'ID: PMCC-88421',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: PMCCColors.softLavender,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: PMCCColors.warmGold.withValues(alpha: 0.25),
                                  borderRadius: PMCCCorners.badgeRadius,
                                ),
                                child: Text(
                                  user.memberRole.toUpperCase(),
                                  style: const TextStyle(
                                    color: PMCCColors.warmGold,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _closeAndNavigate(context, const ProfileScreen()),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: PMCCColors.cleanWhite,
                          side: const BorderSide(color: Colors.transparent, width: 0),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: PMCCCorners.buttonRadius),
                        ),
                        icon: const Icon(Icons.person_outline_rounded, size: 16, color: PMCCColors.softLavender),
                        label: const Text('View Profile & Settings', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: PMCCColors.cleanWhite)),
                      ),
                    ),
                  ] else ...[
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 26,
                          backgroundColor: PMCCColors.paleLavender,
                          child: Icon(Icons.person_rounded, size: 30, color: PMCCColors.deepAubergine),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Guest User',
                                style: TextStyle(
                                  color: PMCCColors.cleanWhite,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: PMCCCorners.badgeRadius,
                                ),
                                child: const Text(
                                  'WELCOME WATCHMAN',
                                  style: TextStyle(
                                    color: PMCCColors.warmGold,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _closeAndNavigate(context, const LoginScreen()),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: PMCCColors.warmGold,
                          foregroundColor: PMCCColors.deepAubergine,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: PMCCCorners.buttonRadius),
                        ),
                        icon: const Icon(Icons.login_rounded, size: 18, color: PMCCColors.deepAubergine),
                        label: const Text('Sign In / Register', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: PMCCColors.deepAubergine)),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Categorized Menu Items List
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 12),
                children: [
                  // 1. Personal Category
                  _buildCategoryHeader('Personal', isDark),
                  _buildMenuItem(
                    context,
                    icon: Icons.person_outline_rounded,
                    label: 'My Profile',
                    onTap: () => _closeAndNavigate(context, const ProfileScreen()),
                    isDark: isDark,
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.bookmark_border_rounded,
                    label: 'My Bible Bookmarks',
                    onTap: () => _closeAndNavigate(context, const MyBibleScreen(initialTab: 0)),
                    isDark: isDark,
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.edit_note_rounded,
                    label: 'My Bible Notes',
                    onTap: () => _closeAndNavigate(context, const MyBibleScreen(initialTab: 1)),
                    isDark: isDark,
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.notifications_outlined,
                    label: 'Notifications Center',
                    onTap: () => _closeAndNavigate(context, const NotificationsScreen()),
                    isDark: isDark,
                  ),

                  const Divider(indent: 16, endIndent: 16, height: 24, thickness: 1),

                  // 2. Church & Community Category
                  _buildCategoryHeader('Church & Community', isDark),
                  _buildMenuItem(
                    context,
                    icon: Icons.volunteer_activism_outlined,
                    label: 'Prayer Wall',
                    onTap: () => _closeAndNavigate(context, const PrayerScreen()),
                    isDark: isDark,
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.menu_book_rounded,
                    label: 'Daily Devotional',
                    onTap: () => _closeAndNavigate(context, const DevotionsScreen()),
                    isDark: isDark,
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.card_giftcard_rounded,
                    label: 'Giving & Tithes Portal',
                    onTap: () => _navigateToTab(context, ref, 3),
                    isDark: isDark,
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.event_note_rounded,
                    label: 'Events & Calendar',
                    onTap: () => _closeAndNavigate(context, const EventsScreen()),
                    isDark: isDark,
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.auto_awesome_outlined,
                    label: 'Miracle Testimonies',
                    onTap: () => _closeAndNavigate(context, const TestimoniesScreen()),
                    isDark: isDark,
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.ondemand_video_rounded,
                    label: 'Sermons Library',
                    onTap: () => _navigateToTab(context, ref, 1),
                    isDark: isDark,
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.tv_rounded,
                    label: 'Live TV Broadcast',
                    onTap: () => _closeAndNavigate(context, const LiveTvScreen()),
                    isDark: isDark,
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.headphones_rounded,
                    label: 'PMCC Web Radio',
                    onTap: () => _closeAndNavigate(context, const WebRadioScreen()),
                    isDark: isDark,
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.menu_book_outlined,
                    label: 'Holy Bible',
                    onTap: () => _navigateToTab(context, ref, 4),
                    isDark: isDark,
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.church_rounded,
                    label: 'About PMCC',
                    onTap: () => _closeAndShowBottomSheet(context, const AboutChurchSheet()),
                    isDark: isDark,
                  ),

                  const Divider(indent: 16, endIndent: 16, height: 24, thickness: 1),

                  // 3. Preferences Category
                  _buildCategoryHeader('Preferences', isDark),
                  SwitchListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                    secondary: Icon(
                      isDarkModeActive ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                      color: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple,
                      size: 22,
                    ),
                    title: Text(
                      'Light / Dark Mode',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      isDarkModeActive ? 'Dark Theme active' : 'Light Theme active',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? PMCCColors.textDarkMuted : PMCCColors.textSecondary,
                      ),
                    ),
                    value: isDarkModeActive,
                    activeTrackColor: PMCCColors.brandPurple,
                    onChanged: (bool value) {
                      ref.read(themeModeProvider.notifier).state =
                          value ? ThemeMode.dark : ThemeMode.light;
                    },
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.headset_mic_rounded,
                    label: 'Contact Support',
                    onTap: () => _showContactSupportDialog(context),
                    isDark: isDark,
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.info_outline_rounded,
                    label: 'App Terms & Info',
                    onTap: () => _showInfoDialog(
                      context,
                      'PMCC Mobile App Info',
                      'PMCC Mobile Application.\nVersion 1.0.0+1\n\nDesigned to bring daily spiritual nourishment, live streaming, fellowship, and prayer connection to saints worldwide.',
                    ),
                    isDark: isDark,
                  ),

                  const SizedBox(height: 24),
                  if (!user.isGuest)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: OutlinedButton.icon(
                        onPressed: () {
                          ref.read(authProvider.notifier).signOut();
                          Navigator.pop(context);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: PMCCColors.red,
                          side: const BorderSide(color: PMCCColors.red, width: 1),
                          shape: RoundedRectangleBorder(borderRadius: PMCCCorners.buttonRadius),
                        ),
                        icon: const Icon(Icons.logout_rounded, color: PMCCColors.red, size: 18),
                        label: const Text('Sign Out', style: TextStyle(fontWeight: FontWeight.bold, color: PMCCColors.red)),
                      ),
                    ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
          color: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple,
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: Material(
        color: isDark
            ? PMCCColors.royalMagenta.withValues(alpha: 0.08)
            : PMCCColors.paleLavender.withValues(alpha: 0.5),
        borderRadius: PMCCCorners.cardRadius,
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          dense: true,
          shape: RoundedRectangleBorder(
            borderRadius: PMCCCorners.cardRadius,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          leading: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: isDark
                  ? PMCCColors.brandPurple.withValues(alpha: 0.2)
                  : PMCCColors.softLavender.withValues(alpha: 0.6),
              borderRadius: PMCCCorners.buttonRadius,
            ),
            child: Icon(
              icon,
              color: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple,
              size: 18,
            ),
          ),
          title: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary,
            ),
          ),
          trailing: Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: isDark ? PMCCColors.softLavender : PMCCColors.textSecondary,
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}
