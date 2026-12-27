import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/pmcc_colors.dart';
import '../../../core/theme/pmcc_theme.dart';
import '../../../shared/widgets/pmcc_app_background.dart';
import '../../../shared/widgets/pmcc_image_mockup.dart';
import 'providers/radio_providers.dart';

class WebRadioScreen extends ConsumerStatefulWidget {
  const WebRadioScreen({super.key});

  @override
  ConsumerState<WebRadioScreen> createState() => _WebRadioScreenState();
}

class _WebRadioScreenState extends ConsumerState<WebRadioScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _visualizerController;

  @override
  void initState() {
    super.initState();
    _visualizerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
  }

  @override
  void dispose() {
    _visualizerController.dispose();
    super.dispose();
  }

  void _showSleepTimerModal(BuildContext context, WidgetRef ref) {
    final currentState = ref.read(radioStateProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? PMCCColors.darkSurface : PMCCColors.cleanWhite,
      shape: RoundedRectangleBorder(
        borderRadius: PMCCCorners.sheetRadius,
      ),
      builder: (context) {
        final currentTimer = currentState.sleepTimerMinutes;
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.4),
                  borderRadius: PMCCCorners.badgeRadius,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(Icons.bedtime_rounded, color: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple),
                  const SizedBox(width: 8),
                  Text(
                    'Sleep Timer',
                    style: TextStyle(
                      color: isDark ? PMCCColors.cleanWhite : PMCCColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Automatically stop web radio playback after specified duration.',
                  style: TextStyle(color: isDark ? PMCCColors.softLavender : PMCCColors.textSecondary, fontSize: 13),
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _timerChip(context, ref, 'Turn Off', null, currentTimer == null),
                  _timerChip(context, ref, '15 Minutes', 15, currentTimer == 15),
                  _timerChip(context, ref, '30 Minutes', 30, currentTimer == 30),
                  _timerChip(context, ref, '60 Minutes', 60, currentTimer == 60),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _timerChip(
    BuildContext context,
    WidgetRef ref,
    String label,
    int? minutes,
    bool isSelected,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: PMCCColors.brandPurple,
      backgroundColor: isDark ? PMCCColors.darkCard : PMCCColors.paleLavender,
      shape: RoundedRectangleBorder(borderRadius: PMCCCorners.badgeRadius),
      side: BorderSide(color: isDark ? PMCCColors.borderDark : PMCCColors.borderLight, width: 1),
      labelStyle: TextStyle(
        color: isSelected ? PMCCColors.cleanWhite : (isDark ? PMCCColors.textDarkPrimary : PMCCColors.textPrimary),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
      ),
      onSelected: (selected) {
        if (selected) {
          ref.read(radioStateProvider.notifier).setSleepTimer(minutes);
          Navigator.pop(context);
        }
      },
    );
  }

  String _formatTimerCountdown(int totalSeconds) {
    final mins = totalSeconds ~/ 60;
    final secs = totalSeconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final radioState = ref.watch(radioStateProvider);
    final weeklySchedule = ref.watch(weeklyScheduleProvider);
    final currentProgram = radioState.currentProgram;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (radioState.isPlaying) {
      if (!_visualizerController.isAnimating) {
        _visualizerController.repeat(reverse: true);
      }
    } else {
      if (_visualizerController.isAnimating) {
        _visualizerController.stop();
      }
    }

    return PMCCAppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: isDark ? const Color(0xEE240A3C) : PMCCColors.cleanWhite,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: isDark ? PMCCColors.cleanWhite : PMCCColors.textPrimary),
            onPressed: () => Navigator.maybePop(context),
          ),
          title: Text(
            'PMCC Web Radio',
            style: TextStyle(color: isDark ? PMCCColors.cleanWhite : PMCCColors.textPrimary, fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              icon: Icon(
                Icons.bedtime_rounded,
                color: radioState.sleepTimerMinutes != null
                    ? PMCCColors.warmGold
                    : (isDark ? PMCCColors.cleanWhite : PMCCColors.textPrimary),
              ),
              tooltip: 'Sleep Timer',
              onPressed: () => _showSleepTimerModal(context, ref),
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
            child: Column(
              children: [
                // 1. Current Live Program Info Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark
                          ? [PMCCColors.deepAubergine, PMCCColors.royalMagenta]
                          : [PMCCColors.brandPurple, PMCCColors.royalMagenta],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: PMCCCorners.cardRadius,
                    boxShadow: [
                      BoxShadow(
                        color: PMCCColors.brandPurple.withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: PMCCColors.red,
                              borderRadius: PMCCCorners.badgeRadius,
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.sensors_rounded, color: PMCCColors.cleanWhite, size: 14),
                                SizedBox(width: 4),
                                Text(
                                  '24/7 LIVE',
                                  style: TextStyle(
                                    color: PMCCColors.cleanWhite,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (radioState.sleepTimerMinutes != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: PMCCColors.warmGold.withValues(alpha: 0.25),
                                borderRadius: PMCCCorners.badgeRadius,
                                border: Border.all(color: PMCCColors.warmGold, width: 1),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.timer_outlined,
                                      color: PMCCColors.warmGold, size: 14),
                                  const SizedBox(width: 4),
                                  Text(
                                    _formatTimerCountdown(radioState.remainingSleepTimerSeconds),
                                    style: const TextStyle(
                                      color: PMCCColors.warmGold,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      PMCCImageMockup(
                        width: 110,
                        height: 110,
                        title: 'Voice of Truth',
                        category: '24/7 Radio',
                        icon: Icons.radio_rounded,
                        borderRadius: PMCCCorners.imageRadius,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        currentProgram.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: PMCCColors.cleanWhite,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        currentProgram.presenter,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: PMCCColors.softLavender,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        currentProgram.timeSlot,
                        style: const TextStyle(
                          color: PMCCColors.warmGold,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // 2. 24-Bar Animated Audio Visualizer Waves
                AnimatedBuilder(
                  animation: _visualizerController,
                  builder: (context, child) {
                    final isPlaying = radioState.isPlaying;
                    return SizedBox(
                      height: 50,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(24, (index) {
                          final animVal = isPlaying
                              ? (math.sin((_visualizerController.value * math.pi * 2) + (index * 0.4)).abs())
                              : 0.15;
                          final barHeight = 8.0 + (animVal * 36.0);
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 2.5),
                            width: 4,
                            height: barHeight,
                            decoration: BoxDecoration(
                              color: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple,
                              borderRadius: PMCCCorners.badgeRadius,
                            ),
                          );
                        }),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 28),

                // 3. Play / Pause Control Button
                GestureDetector(
                  onTap: () {
                    ref.read(radioStateProvider.notifier).togglePlayPause();
                  },
                  child: Container(
                    height: 84,
                    width: 84,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [PMCCColors.brandPurple, PMCCColors.royalMagenta],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: PMCCColors.brandPurple.withValues(alpha: 0.4),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Center(
                      child: radioState.isBuffering
                          ? const CircularProgressIndicator(color: PMCCColors.cleanWhite)
                          : Icon(
                              radioState.isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 48,
                              color: PMCCColors.cleanWhite,
                            ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // 4. Volume Control Slider
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: isDark ? PMCCColors.darkCard : PMCCColors.cleanWhite,
                    borderRadius: PMCCCorners.cardRadius,
                    border: Border.all(color: isDark ? PMCCColors.borderDark : PMCCColors.borderLight, width: 1),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        radioState.volume == 0
                            ? Icons.volume_off_rounded
                            : Icons.volume_down_rounded,
                        color: isDark ? PMCCColors.softLavender : PMCCColors.brandPurple,
                      ),
                      Expanded(
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: PMCCColors.brandPurple,
                            inactiveTrackColor: PMCCColors.softLavender,
                            thumbColor: PMCCColors.brandPurple,
                            overlayColor: PMCCColors.brandPurple.withValues(alpha: 0.2),
                          ),
                          child: Slider(
                            value: radioState.volume,
                            min: 0.0,
                            max: 1.0,
                            onChanged: (val) {
                              ref.read(radioStateProvider.notifier).setVolume(val);
                            },
                          ),
                        ),
                      ),
                      Icon(
                        Icons.volume_up_rounded,
                        color: isDark ? PMCCColors.softLavender : PMCCColors.brandPurple,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // 5. Weekly Programme Schedule Header & List
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Weekly Programme Schedule',
                    style: TextStyle(
                      color: isDark ? PMCCColors.cleanWhite : PMCCColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: weeklySchedule.length,
                  itemBuilder: (context, index) {
                    final prog = weeklySchedule[index];
                    final isSelected = currentProgram.id == prog.id;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: isDark ? PMCCColors.darkCard : PMCCColors.cleanWhite,
                        borderRadius: PMCCCorners.cardRadius,
                        border: Border.all(
                          color: isSelected
                              ? PMCCColors.brandPurple
                              : (isDark ? PMCCColors.borderDark : PMCCColors.borderLight),
                          width: isSelected ? 2.0 : 1.0,
                        ),
                      ),
                      child: ListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor: isSelected
                              ? PMCCColors.brandPurple
                              : (isDark ? PMCCColors.deepAubergine : PMCCColors.softLavender),
                          child: Icon(
                            Icons.radio_rounded,
                            color: isSelected ? PMCCColors.cleanWhite : PMCCColors.brandPurple,
                          ),
                        ),
                        title: Text(
                          prog.title,
                          style: TextStyle(
                            color: isDark ? PMCCColors.cleanWhite : PMCCColors.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 2),
                            Text(
                              '${prog.presenter} • ${prog.dayOfWeek}',
                              style: TextStyle(
                                  color: isDark ? PMCCColors.softLavender : PMCCColors.textSecondary, fontSize: 12),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              prog.timeSlot,
                              style: const TextStyle(
                                color: PMCCColors.brandPurple,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: Icon(
                            isSelected && radioState.isPlaying
                                ? Icons.pause_circle_filled_rounded
                                : Icons.play_circle_fill_rounded,
                            color: PMCCColors.brandPurple,
                            size: 32,
                          ),
                          onPressed: () {
                            if (isSelected) {
                              ref.read(radioStateProvider.notifier).setVolume(radioState.volume);
                              ref.read(radioStateProvider.notifier).togglePlayPause();
                            } else {
                              ref.read(radioStateProvider.notifier).selectProgram(prog);
                              if (!radioState.isPlaying) {
                                ref.read(radioStateProvider.notifier).togglePlayPause();
                              }
                            }
                          },
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 36),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
