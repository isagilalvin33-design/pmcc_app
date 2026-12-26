import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/pmcc_colors.dart';
import '../../../sermons/presentation/sermon_library_screen.dart';
import '../../../devotions/presentation/devotions_screen.dart';
import '../../../prayer/presentation/prayer_screen.dart';
import '../../../live_tv/presentation/live_tv_screen.dart';
import '../../../radio/presentation/web_radio_screen.dart';
import '../../../events/presentation/events_screen.dart';

class QuickActionsGrid extends ConsumerWidget {
  const QuickActionsGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final List<Map<String, dynamic>> items = [
      {
        'title': 'Sermons',
        'icon': Icons.play_circle_outline_rounded,
        'screen': const SermonLibraryScreen(),
      },
      {
        'title': 'Devotions',
        'icon': Icons.menu_book_rounded,
        'screen': const DevotionsScreen(),
      },
      {
        'title': 'Prayer',
        'icon': Icons.volunteer_activism_rounded,
        'screen': const PrayerScreen(),
      },
      {
        'title': 'Live TV',
        'icon': Icons.tv_rounded,
        'screen': const LiveTvScreen(),
      },
      {
        'title': 'Web Radio',
        'icon': Icons.headphones_rounded,
        'screen': const WebRadioScreen(),
      },
      {
        'title': 'Events',
        'icon': Icons.calendar_month_rounded,
        'screen': const EventsScreen(),
      },
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Text(
              'Quick Access',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary,
                  ),
            ),
          ),
          const SizedBox(height: 4),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.12,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final title = item['title'] as String;
              final icon = item['icon'] as IconData;
              final screen = item['screen'] as Widget;

              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => screen),
                  );
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1D0A30) : PMCCColors.cleanWhite,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: PMCCColors.royalMagenta.withValues(alpha: 0.25),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: PMCCColors.deepAubergine.withValues(alpha: 0.15),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: PMCCColors.royalMagenta.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          icon,
                          color: PMCCColors.royalMagenta,
                          size: 26,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isDark ? PMCCColors.cleanWhite : PMCCColors.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
