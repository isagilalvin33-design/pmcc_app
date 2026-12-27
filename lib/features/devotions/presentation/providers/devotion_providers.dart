import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/devotion_repository.dart';
import '../../domain/models/devotion_model.dart';

final devotionRepositoryProvider = Provider<DevotionRepository>((ref) {
  return DevotionRepository();
});

final selectedDevotionDateProvider = StateProvider<DateTime>((ref) => DateTime.now());

final supabaseDevotionsFutureProvider = FutureProvider<List<DevotionModel>>((ref) async {
  final repo = ref.watch(devotionRepositoryProvider);
  return await repo.fetchDevotionsFromSupabase();
});

final devotionsListProvider = Provider<List<DevotionModel>>((ref) {
  final asyncDevotions = ref.watch(supabaseDevotionsFutureProvider);
  return asyncDevotions.maybeWhen(
    data: (list) => list.isNotEmpty ? list : ref.read(devotionRepositoryProvider).getLocalDevotions(),
    orElse: () => ref.read(devotionRepositoryProvider).getLocalDevotions(),
  );
});

final currentDevotionProvider = Provider<DevotionModel>((ref) {
  final selectedDate = ref.watch(selectedDevotionDateProvider);
  final devotions = ref.watch(devotionsListProvider);

  for (final dev in devotions) {
    if (dev.date.year == selectedDate.year &&
        dev.date.month == selectedDate.month &&
        dev.date.day == selectedDate.day) {
      return dev;
    }
  }
  return devotions.isNotEmpty
      ? devotions.first
      : DevotionModel(
          id: 'dev_default',
          title: 'The Readiness of the Faithful Watchman',
          scriptureRef: 'Luke 12:37',
          scriptureText:
              'Blessed are those servants, whom the lord when he cometh shall find watching.',
          content:
              'In the end times, the call to watchfulness is paramount for every believer.',
          closingPrayer:
              'Heavenly Father, awaken my spirit today. Strengthen my heart to remain steadfast. Amen.',
          author: 'Apostle Arsenio T. Ferriol',
          date: DateTime.now(),
        );
});
