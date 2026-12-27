import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/event_repository.dart';
import '../../domain/models/event_model.dart';

final eventRepositoryProvider = Provider<EventRepository>((ref) {
  return EventRepository();
});

final supabaseEventsFutureProvider = FutureProvider<List<EventModel>>((ref) async {
  final repo = ref.watch(eventRepositoryProvider);
  return await repo.fetchEventsFromSupabase();
});

final eventsListProvider = Provider<List<EventModel>>((ref) {
  final asyncEvents = ref.watch(supabaseEventsFutureProvider);
  return asyncEvents.maybeWhen(
    data: (list) => list.isNotEmpty ? list : ref.read(eventRepositoryProvider).getLocalEvents(),
    orElse: () => ref.read(eventRepositoryProvider).getLocalEvents(),
  );
});

final upcomingEventsListProvider = Provider<List<EventModel>>((ref) {
  final events = ref.watch(eventsListProvider);
  return events.where((e) => !e.isPast).toList();
});

final pastEventsListProvider = Provider<List<EventModel>>((ref) {
  final events = ref.watch(eventsListProvider);
  return events.where((e) => e.isPast).toList();
});
