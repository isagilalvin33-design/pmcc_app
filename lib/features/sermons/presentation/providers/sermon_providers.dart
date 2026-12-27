import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/sermon_repository.dart';
import '../../domain/models/sermon_model.dart';

final sermonRepositoryProvider = Provider<SermonRepository>((ref) {
  return SermonRepository();
});

final selectedSermonCategoryProvider = StateProvider<String>((ref) => 'All');
final sermonSearchQueryProvider = StateProvider<String>((ref) => '');

final supabaseSermonsFutureProvider = FutureProvider<List<Sermon>>((ref) async {
  final repo = ref.watch(sermonRepositoryProvider);
  return await repo.fetchSermonsFromSupabase();
});

final allSermonsProvider = Provider<List<Sermon>>((ref) {
  final asyncSermons = ref.watch(supabaseSermonsFutureProvider);
  return asyncSermons.maybeWhen(
    data: (sermons) => sermons.isNotEmpty ? sermons : ref.read(sermonRepositoryProvider).getSermons(),
    orElse: () => ref.read(sermonRepositoryProvider).getSermons(),
  );
});

final featuredSermonProvider = Provider<Sermon?>((ref) {
  final sermons = ref.watch(allSermonsProvider);
  if (sermons.isEmpty) return null;
  return sermons.firstWhere((s) => s.isFeatured, orElse: () => sermons.first);
});

final filteredSermonsProvider = Provider<List<Sermon>>((ref) {
  final sermons = ref.watch(allSermonsProvider);
  final category = ref.watch(selectedSermonCategoryProvider);
  final query = ref.watch(sermonSearchQueryProvider).toLowerCase().trim();

  return sermons.where((sermon) {
    final matchesCategory = (category == 'All' || sermon.category == category);
    final matchesSearch = query.isEmpty ||
        sermon.title.toLowerCase().contains(query) ||
        sermon.pastor.toLowerCase().contains(query) ||
        sermon.series.toLowerCase().contains(query) ||
        sermon.category.toLowerCase().contains(query);

    return matchesCategory && matchesSearch;
  }).toList();
});
