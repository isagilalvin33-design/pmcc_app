import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/theme/pmcc_colors.dart';
import '../../../core/theme/pmcc_theme.dart';
import '../../../shared/widgets/pmcc_app_background.dart';
import '../../../shared/widgets/pmcc_image_mockup.dart';
import 'providers/live_tv_providers.dart';

class LiveTvScreen extends ConsumerStatefulWidget {
  const LiveTvScreen({super.key});

  @override
  ConsumerState<LiveTvScreen> createState() => _LiveTvScreenState();
}

class _LiveTvScreenState extends ConsumerState<LiveTvScreen> {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  bool _isPlayerInitialized = false;
  bool _isPlayerError = false;

  @override
  void initState() {
    super.initState();
    _initVideoPlayer();
  }

  Future<void> _initVideoPlayer() async {
    final streamUrl = ref.read(liveTvStreamUrlProvider);
    try {
      _videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(streamUrl));
      await _videoPlayerController!.initialize();
      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController!,
        autoPlay: true,
        looping: true,
        isLive: true,
        aspectRatio: 16 / 9,
        allowFullScreen: true,
        allowPlaybackSpeedChanging: false,
        errorBuilder: (context, errorMessage) {
          return Center(
            child: Text(
              'Live Stream Buffering: $errorMessage',
              style: const TextStyle(color: PMCCColors.cleanWhite),
            ),
          );
        },
      );
      if (mounted) {
        setState(() {
          _isPlayerInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('Video player init error: $e');
      if (mounted) {
        setState(() {
          _isPlayerError = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _chewieController?.dispose();
    _videoPlayerController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final broadcast = ref.watch(currentLiveBroadcastProvider);
    final upcomingList = ref.watch(upcomingScheduleProvider);
    final isLiveActive = ref.watch(isLiveTvActiveProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PMCCAppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: isDark ? const Color(0xEE240A3C) : PMCCColors.cleanWhite,
          title: Row(
            children: [
              Icon(Icons.live_tv_rounded, color: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple),
              const SizedBox(width: 8),
              Text('PMCC Live TV', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? PMCCColors.cleanWhite : PMCCColors.textPrimary)),
            ],
          ),
          actions: [
            IconButton(
              icon: Icon(
                isLiveActive ? Icons.sensors_rounded : Icons.sensors_off_rounded,
                color: isLiveActive ? PMCCColors.red : (isDark ? PMCCColors.softLavender : PMCCColors.textSecondary),
              ),
              tooltip: isLiveActive ? 'Simulate Offline' : 'Simulate Live Stream',
              onPressed: () {
                ref.read(isLiveTvActiveProvider.notifier).state = !isLiveActive;
              },
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Video Player Container / Fallback
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: ClipRRect(
                  borderRadius: PMCCCorners.cardRadius,
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Container(
                      color: Colors.black,
                      child: isLiveActive
                          ? (_isPlayerInitialized && _chewieController != null
                              ? Chewie(controller: _chewieController!)
                              : Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    PMCCImageMockup(
                                      imageUrl: 'https://picsum.photos/800/450?random=1',
                                      width: double.infinity,
                                      height: double.infinity,
                                      icon: Icons.live_tv_rounded,
                                      borderRadius: PMCCCorners.cardRadius,
                                    ),
                                    Container(color: Colors.black.withValues(alpha: 0.5)),
                                    Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const CircularProgressIndicator(color: PMCCColors.warmGold),
                                        const SizedBox(height: 12),
                                        Text(
                                          _isPlayerError
                                              ? 'Connecting to PMCC Live TV Server...'
                                              : 'Loading HD Broadcast Stream...',
                                          style: const TextStyle(
                                            color: PMCCColors.cleanWhite,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ))
                          : Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [PMCCColors.deepAubergine, PMCCColors.royalMagenta],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                  ),
                                ),
                                const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.tv_off_rounded,
                                      size: 56,
                                      color: PMCCColors.warmGold,
                                    ),
                                    SizedBox(height: 12),
                                    Text(
                                      'PMCC Live TV is Currently Offline',
                                      style: TextStyle(
                                        color: PMCCColors.cleanWhite,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 6),
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 32.0),
                                      child: Text(
                                        'Tune in during scheduled service hours or browse the Sermon Library archive below.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: PMCCColors.softLavender,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),

              // 2. Dynamic Status Bar (LIVE Badge & Viewers)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 12.0),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isDark ? PMCCColors.darkCard : PMCCColors.cleanWhite,
                  borderRadius: PMCCCorners.cardRadius,
                  border: Border.all(color: isDark ? PMCCColors.borderDark : PMCCColors.borderLight, width: 1),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isLiveActive ? PMCCColors.red : PMCCColors.softLavender,
                        borderRadius: PMCCCorners.badgeRadius,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: isLiveActive ? PMCCColors.cleanWhite : Colors.grey,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isLiveActive ? 'LIVE BROADCAST' : 'OFFLINE',
                            style: TextStyle(
                              color: isLiveActive ? PMCCColors.cleanWhite : PMCCColors.textPrimary,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (isLiveActive)
                      Row(
                        children: [
                          const Icon(Icons.remove_red_eye_rounded,
                              color: PMCCColors.warmGold, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            '1,248 Watching Live',
                            style: TextStyle(
                              color: isDark ? PMCCColors.softLavender : PMCCColors.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    const Spacer(),
                    IconButton(
                      icon: Icon(Icons.share_rounded, color: isDark ? PMCCColors.warmGold : PMCCColors.brandPurple),
                      tooltip: 'Share Live Broadcast',
                      onPressed: () {
                        Share.share(
                          'Watch PMCC Live TV: ${broadcast.title} with ${broadcast.speaker}.\nTune in now on the PMCC App!',
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // 3. Fallback Banner for Offline States
              if (!isLiveActive)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: isDark ? PMCCColors.darkCard : PMCCColors.softLavender.withValues(alpha: 0.5),
                    borderRadius: PMCCCorners.cardRadius,
                    border: Border.all(color: isDark ? PMCCColors.borderDark : PMCCColors.borderLight, width: 1),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.schedule_rounded, color: PMCCColors.warmGold, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Next Live Service Broadcast',
                              style: TextStyle(
                                color: isDark ? PMCCColors.cleanWhite : PMCCColors.textPrimary,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Sunday Celebration Service • 9:00 AM PST',
                              style: TextStyle(
                                color: isDark ? PMCCColors.softLavender : PMCCColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              // 4. Current Broadcast Details Card
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Container(
                  padding: const EdgeInsets.all(18.0),
                  decoration: BoxDecoration(
                    color: isDark ? PMCCColors.darkCard : PMCCColors.cleanWhite,
                    borderRadius: PMCCCorners.cardRadius,
                    border: Border.all(color: isDark ? PMCCColors.borderDark : PMCCColors.borderLight, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SUNDAY WORSHIP & HEALING SERVICE',
                        style: TextStyle(
                          color: PMCCColors.warmGold,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        broadcast.title,
                        style: TextStyle(
                          color: isDark ? PMCCColors.cleanWhite : PMCCColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: isDark ? PMCCColors.deepAubergine : PMCCColors.softLavender,
                            child: const Icon(Icons.person_rounded,
                                color: PMCCColors.brandPurple, size: 16),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            broadcast.speaker,
                            style: const TextStyle(
                              color: PMCCColors.brandPurple,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            broadcast.startTime,
                            style: TextStyle(
                              color: isDark ? PMCCColors.softLavender : PMCCColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24, thickness: 1),
                      Text(
                        broadcast.description,
                        style: TextStyle(
                          color: isDark ? PMCCColors.softLavender : PMCCColors.textBody,
                          fontSize: 13,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 5. Upcoming Live Broadcast Schedule Cards
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Upcoming Live Broadcasts',
                      style: TextStyle(
                        color: isDark ? PMCCColors.cleanWhite : PMCCColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: upcomingList.length,
                      itemBuilder: (context, index) {
                        final item = upcomingList[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: isDark ? PMCCColors.darkCard : PMCCColors.cleanWhite,
                            borderRadius: PMCCCorners.cardRadius,
                            border: Border.all(color: isDark ? PMCCColors.borderDark : PMCCColors.borderLight, width: 1),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(14),
                            leading: ClipRRect(
                              borderRadius: PMCCCorners.imageRadius,
                              child: Container(
                                width: 54,
                                height: 54,
                                color: isDark ? PMCCColors.deepAubergine : PMCCColors.softLavender,
                                child: const Icon(
                                  Icons.event_available_rounded,
                                  color: PMCCColors.brandPurple,
                                  size: 28,
                                ),
                              ),
                            ),
                            title: Text(
                              item.title,
                              style: TextStyle(
                                color: isDark ? PMCCColors.cleanWhite : PMCCColors.textPrimary,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  '${item.speaker} • ${item.date}',
                                  style: TextStyle(
                                      color: isDark ? PMCCColors.softLavender : PMCCColors.textSecondary, fontSize: 12),
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  '9:00 AM PST',
                                  style: TextStyle(
                                    color: PMCCColors.brandPurple,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.notifications_active_outlined,
                                  color: PMCCColors.brandPurple),
                              tooltip: 'Set Reminder',
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Reminder set for ${item.title}'),
                                    backgroundColor: PMCCColors.brandPurple,
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 36),
            ],
          ),
        ),
      ),
    );
  }
}
