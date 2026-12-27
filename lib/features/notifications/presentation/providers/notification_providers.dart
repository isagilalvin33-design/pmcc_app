import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/notification_repository.dart';
import '../../domain/models/notification_model.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository();
});

final selectedNotificationCategoryProvider = StateProvider<String>((ref) => 'All');

final supabaseNotificationsFutureProvider = FutureProvider<List<NotificationModel>>((ref) async {
  final repo = ref.watch(notificationRepositoryProvider);
  final user = ref.watch(authProvider);
  final userId = user.isGuest ? null : user.id;
  return await repo.fetchNotificationsFromSupabase(userId);
});

class NotificationsNotifier extends StateNotifier<List<NotificationModel>> {
  final NotificationRepository _repository;
  final String? _userId;

  NotificationsNotifier(this._repository, this._userId)
      : super(_repository.getLocalNotifications()) {
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    final list = await _repository.fetchNotificationsFromSupabase(_userId);
    if (list.isNotEmpty) {
      state = list;
    }
  }

  void markAsRead(String id) {
    state = [
      for (final n in state)
        if (n.id == id) n.copyWith(isRead: true) else n,
    ];
    _repository.markAsRead(id);
  }

  void markAllAsRead() {
    state = [for (final n in state) n.copyWith(isRead: true)];
    _repository.markAllAsRead(_userId);
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, List<NotificationModel>>((ref) {
  final repo = ref.watch(notificationRepositoryProvider);
  final user = ref.watch(authProvider);
  final userId = user.isGuest ? null : user.id;
  return NotificationsNotifier(repo, userId);
});

final filteredNotificationsProvider = Provider<List<NotificationModel>>((ref) {
  final category = ref.watch(selectedNotificationCategoryProvider);
  final list = ref.watch(notificationsProvider);

  if (category == 'All') return list;
  return list.where((n) => n.category == category).toList();
});

final unreadNotificationsCountProvider = Provider<int>((ref) {
  final list = ref.watch(notificationsProvider);
  return list.where((n) => !n.isRead).length;
});
