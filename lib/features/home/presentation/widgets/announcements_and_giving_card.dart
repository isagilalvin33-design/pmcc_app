import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/pmcc_colors.dart';
import '../../../../core/theme/pmcc_theme.dart';
import '../../../navigation/main_shell.dart';

class AnnouncementsAndGivingCard extends ConsumerWidget {
  const AnnouncementsAndGivingCard({super.key});

  void _openGivingScreen(BuildContext context, WidgetRef ref) {
    ref.read(activeTabProvider.notifier).state = 3;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _showAnnouncementModal(BuildContext context, String title, String date, String details) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: PMCCCorners.sheetRadius,
      ),
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          decoration: BoxDecoration(
            color: isDark ? PMCCColors.darkSurface : PMCCColors.cleanWhite,
            borderRadius: PMCCCorners.sheetRadius,
          ),
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: PMCCColors.brandPurple.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.campaign_rounded, color: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple, size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'OFFICIAL ANNOUNCEMENT',
                    style: TextStyle(
                      color: PMCCColors.brandPurple,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: PMCCTypography.inspirational(
                  fontSize: 20,
                  color: isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'October 15 - 20, 2025 | International Cathedral',
                style: TextStyle(
                  color: PMCCColors.brandPurple,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                details,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: isDark ? PMCCColors.textDarkSecondary : PMCCColors.textBody,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PMCCColors.brandPurple,
                    foregroundColor: PMCCColors.cleanWhite,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: PMCCCorners.buttonRadius),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          // 1. Church Announcements Banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [PMCCColors.deepAubergine, PMCCColors.darkCard]
                    : [PMCCColors.brandPurple, PMCCColors.royalMagenta],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: PMCCCorners.cardRadius,
              boxShadow: [
                BoxShadow(
                  color: PMCCColors.brandPurple.withValues(alpha: 0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.campaign_rounded,
                          color: PMCCColors.warmGold,
                          size: 24,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'CHURCH ANNOUNCEMENT',
                          style: TextStyle(
                            color: PMCCColors.warmGold,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: PMCCColors.warmGold,
                        borderRadius: PMCCCorners.badgeRadius,
                      ),
                      child: const Text(
                        'IMPORTANT',
                        style: TextStyle(
                          color: PMCCColors.deepAubergine,
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Annual World Convention 2025',
                  style: TextStyle(
                    color: PMCCColors.cleanWhite,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Gathering of all saints worldwide for divine empowerment and spiritual revival.',
                  style: TextStyle(
                    color: PMCCColors.softLavender,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => _showAnnouncementModal(
                      context,
                      'Annual World Convention 2025',
                      'October 15 - 20, 2025 | International Cathedral',
                      'Registration is now open for delegates, pastors, and church members. Join workshops, night vigils, and international choir celebrations under the anointed leadership of Apostle Arsenio T. Ferriol.',
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: PMCCColors.warmGold,
                      shape: RoundedRectangleBorder(borderRadius: PMCCCorners.buttonRadius),
                    ),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 16, color: PMCCColors.warmGold),
                    label: const Text(
                      'Read Details',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: PMCCColors.warmGold),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 2. Digital Giving & Tithes Portal Banner
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [PMCCColors.deepAubergine, PMCCColors.darkSurface]
                    : [PMCCColors.brandPurple, PMCCColors.royalMagenta],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: PMCCCorners.cardRadius,
              boxShadow: [
                BoxShadow(
                  color: PMCCColors.brandPurple.withValues(alpha: 0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.volunteer_activism_rounded,
                          color: PMCCColors.warmGold,
                          size: 26,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'DIGITAL GIVING & TITHES',
                          style: TextStyle(
                            color: PMCCColors.warmGold,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: PMCCCorners.badgeRadius,
                      ),
                      child: const Text(
                        'SECURE PORTAL',
                        style: TextStyle(
                          color: PMCCColors.cleanWhite,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  'Support God\'s Work & End-Time Gospel Expansion',
                  style: TextStyle(
                    color: PMCCColors.cleanWhite,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Easily give your tithes, general offerings, and missions pledge via Mobile Money USSD or Card.',
                  style: TextStyle(
                    color: PMCCColors.softLavender,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 16),

                // USSD Quick Merchant Tags
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _buildMerchantBadge('*165# MTN'),
                    _buildMerchantBadge('*185# Airtel'),
                    _buildMerchantBadge('Visa / MasterCard'),
                  ],
                ),
                const SizedBox(height: 18),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _openGivingScreen(context, ref),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: PMCCColors.warmGold,
                      foregroundColor: PMCCColors.deepAubergine,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: PMCCCorners.buttonRadius,
                      ),
                      elevation: 2,
                    ),
                    icon: const Icon(Icons.card_giftcard_rounded, size: 20, color: PMCCColors.deepAubergine),
                    label: const Text(
                      'Give Tithe & Offerings Now',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: PMCCColors.deepAubergine,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMerchantBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.25),
        borderRadius: PMCCCorners.badgeRadius,
        border: Border.all(color: PMCCColors.warmGold.withValues(alpha: 0.6)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: PMCCColors.cleanWhite,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
