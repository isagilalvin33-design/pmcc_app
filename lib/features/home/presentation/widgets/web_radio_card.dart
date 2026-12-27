import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/pmcc_colors.dart';
import '../../../../core/theme/pmcc_theme.dart';
import '../../../radio/presentation/providers/radio_providers.dart';
import '../../../radio/presentation/web_radio_screen.dart';
import 'radio_wave_visualizer.dart';

class WebRadioCard extends ConsumerWidget {
  const WebRadioCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final radioState = ref.watch(radioStateProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? PMCCColors.darkCard : PMCCColors.cleanWhite,
        borderRadius: PMCCCorners.cardRadius,
        border: Border.all(
          color: isDark ? PMCCColors.borderDark : PMCCColors.borderLight,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: PMCCColors.deepAubergine.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: PMCCColors.brandPurple.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.radio_rounded,
                  color: PMCCColors.brandPurple,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'PMCC WEB RADIO',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                            color: PMCCColors.brandPurple,
                          ),
                        ),
                        const SizedBox(width: 8),
                        RadioWaveVisualizer(
                          isPlaying: radioState.isPlaying,
                          barColor: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      radioState.currentProgram.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),

              // Play / Pause Quick Button synced with Radio State
              IconButton.filled(
                onPressed: () {
                  ref.read(radioStateProvider.notifier).togglePlayPause();
                },
                style: IconButton.styleFrom(
                  backgroundColor: PMCCColors.brandPurple,
                  foregroundColor: PMCCColors.cleanWhite,
                  shape: RoundedRectangleBorder(borderRadius: PMCCCorners.buttonRadius),
                ),
                icon: radioState.isBuffering
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: PMCCColors.cleanWhite,
                        ),
                      )
                    : Icon(
                        radioState.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        size: 26,
                        color: PMCCColors.cleanWhite,
                      ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            radioState.currentProgram.presenter,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? PMCCColors.textSubtleDark : PMCCColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const WebRadioScreen(),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: isDark ? PMCCColors.borderDark : PMCCColors.borderLight,
                  width: 1,
                ),
                foregroundColor: isDark ? PMCCColors.cleanWhite : PMCCColors.brandPurple,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: PMCCCorners.buttonRadius,
                ),
              ),
              icon: Icon(
                Icons.tune_rounded,
                size: 18,
                color: isDark ? PMCCColors.softLavender : PMCCColors.brandPurple,
              ),
              label: Text(
                'Open Full Web Radio Player',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: isDark ? PMCCColors.cleanWhite : PMCCColors.brandPurple,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
