import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/testimony_repository.dart';
import '../../domain/models/testimony_model.dart';

final testimonyRepositoryProvider = Provider<TestimonyRepository>((ref) {
  return TestimonyRepository();
});

final selectedTestimonyCategoryProvider = StateProvider<String>((ref) => 'All');
final testimonySearchQueryProvider = StateProvider<String>((ref) => '');

final supabaseTestimoniesFutureProvider = FutureProvider<List<TestimonyModel>>((ref) async {
  final repo = ref.watch(testimonyRepositoryProvider);
  return await repo.fetchTestimoniesFromSupabase();
});

final testimoniesListProvider = Provider<List<TestimonyModel>>((ref) {
  final asyncTestimonies = ref.watch(supabaseTestimoniesFutureProvider);
  return asyncTestimonies.maybeWhen(
    data: (list) => list.isNotEmpty ? list : ref.read(testimonyRepositoryProvider).getLocalTestimonies(),
    orElse: () => ref.read(testimonyRepositoryProvider).getLocalTestimonies(),
  );
});

final featuredTestimonyProvider = Provider<TestimonyModel?>((ref) {
  final testimonies = ref.watch(testimoniesListProvider);
  for (final t in testimonies) {
    if (t.isFeatured) return t;
  }
  return testimonies.isNotEmpty ? testimonies.first : null;
});

final filteredTestimoniesProvider = Provider<List<TestimonyModel>>((ref) {
  final category = ref.watch(selectedTestimonyCategoryProvider);
  final query = ref.watch(testimonySearchQueryProvider).toLowerCase().trim();
  final testimonies = ref.watch(testimoniesListProvider);

  return testimonies.where((t) {
    final matchesCategory = category == 'All' || t.category == category;
    final matchesQuery = query.isEmpty ||
        t.title.toLowerCase().contains(query) ||
        t.story.toLowerCase().contains(query) ||
        t.author.toLowerCase().contains(query) ||
        t.location.toLowerCase().contains(query);
    return matchesCategory && matchesQuery;
  }).toList();
});
