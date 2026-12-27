import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/pmcc_colors.dart';
import '../../shared/widgets/mini_player.dart';
import '../../shared/widgets/pmcc_app_background.dart';
import '../../shared/widgets/pmcc_drawer.dart';
import '../home/presentation/home_screen.dart';
import '../sermons/presentation/sermon_library_screen.dart';
import '../watch/presentation/watch_screen.dart';
import '../giving/presentation/giving_screen.dart';
import '../bible/presentation/bible_screen.dart';

// Riverpod Provider for Active Tab Index
final activeTabProvider = StateProvider<int>((ref) => 0);

// Riverpod Provider for Live Broadcast Status
final isLiveBroadcastProvider = StateProvider<bool>((ref) => true);

class MainShellScreen extends ConsumerWidget {
  const MainShellScreen({super.key});

  static const List<Widget> _pages = [
    HomeScreen(),
    SermonLibraryScreen(),
    WatchScreen(), // Live Service / Watch in the middle (index 2)
    GivingScreen(), // Digital Giving & Tithes at index 3
    BibleScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeIndex = ref.watch(activeTabProvider);
    final isLive = ref.watch(isLiveBroadcastProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PMCCAppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        drawer: const PMCCDrawer(),
        body: SafeArea(
          top: false, // Pages handle their own app bars / top spacing
          child: IndexedStack(
            index: activeIndex,
            children: _pages,
          ),
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MiniPlayerWidget(),
            NavigationBarTheme(
              data: NavigationBarThemeData(
                backgroundColor: isDark ? const Color(0xEE240A3C) : PMCCColors.cleanWhite,
                indicatorColor: isDark ? PMCCColors.royalMagenta : PMCCColors.softLavender,
                labelTextStyle: WidgetStateProperty.resolveWith((states) {
                  final isSelected = states.contains(WidgetState.selected);
                  if (isDark) {
                    return TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected
                          ? PMCCColors.warmGold
                          : PMCCColors.cleanWhite.withValues(alpha: 0.7),
                    );
                  } else {
                    return TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? PMCCColors.brandPurple : PMCCColors.textSecondary,
                    );
                  }
                }),
                iconTheme: WidgetStateProperty.resolveWith((states) {
                  final isSelected = states.contains(WidgetState.selected);
                  if (isDark) {
                    return IconThemeData(
                      size: 24,
                      color: isSelected
                          ? PMCCColors.warmGold
                          : PMCCColors.cleanWhite.withValues(alpha: 0.7),
                    );
                  } else {
                    return IconThemeData(
                      size: 24,
                      color: isSelected ? PMCCColors.brandPurple : PMCCColors.textSecondary,
                    );
                  }
                }),
              ),
              child: NavigationBar(
                selectedIndex: activeIndex,
                onDestinationSelected: (index) {
                  ref.read(activeTabProvider.notifier).state = index;
                },
                elevation: 8,
                destinations: [
                  const NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded),
                    label: 'Home',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.ondemand_video_outlined),
                    selectedIcon: Icon(Icons.ondemand_video_rounded),
                    label: 'Sermons',
                  ),
                  NavigationDestination(
                    icon: Badge(
                      isLabelVisible: isLive,
                      backgroundColor: PMCCColors.red,
                      label: const Text(
                        'LIVE',
                        style: TextStyle(
                          color: PMCCColors.cleanWhite,
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      child: const Icon(Icons.live_tv_outlined),
                    ),
                    selectedIcon: Badge(
                      isLabelVisible: isLive,
                      backgroundColor: PMCCColors.red,
                      label: const Text(
                        'LIVE',
                        style: TextStyle(
                          color: PMCCColors.cleanWhite,
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      child: const Icon(Icons.live_tv_rounded),
                    ),
                    label: 'Live Service',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.card_giftcard_outlined),
                    selectedIcon: Icon(Icons.card_giftcard_rounded),
                    label: 'Giving',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.menu_book_outlined),
                    selectedIcon: Icon(Icons.menu_book_rounded),
                    label: 'Bible',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
