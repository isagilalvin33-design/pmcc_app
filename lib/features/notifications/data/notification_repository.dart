import 'package:flutter/foundation.dart';
import '../../../../core/supabase/supabase_config.dart';
import '../domain/models/notification_model.dart';

class NotificationRepository {
  Future<List<NotificationModel>> fetchNotificationsFromSupabase(String? userId) async {
    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        final query = client.from('notifications').select();
        final List<dynamic> response = userId != null
            ? await query.or('user_id.eq.$userId,user_id.is.null').order('created_at', ascending: false)
            : await query.isFilter('user_id', null).order('created_at', ascending: false);

        if (response.isNotEmpty) {
          return response
              .whereType<Map<String, dynamic>>()
              .map((data) => NotificationModel(
                    id: data['id'] as String? ?? '',
                    title: data['title'] as String? ?? '',
                    body: data['body'] as String? ?? '',
                    category: data['category'] as String? ?? 'General',
                    timestamp: DateTime.tryParse(data['created_at']?.toString() ?? '') ?? DateTime.now(),
                    isRead: data['is_read'] == true,
                  ))
              .toList();
        }
      } catch (e) {
        debugPrint('Supabase fetch notifications error: $e');
      }
    }
    return getLocalNotifications();
  }

  Future<void> markAsRead(String notificationId) async {
    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        await client.from('notifications').update({'is_read': true}).eq('id', notificationId);
      } catch (e) {
        debugPrint('Supabase mark notification read error: $e');
      }
    }
  }

  Future<void> markAllAsRead(String? userId) async {
    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        await client.rpc('mark_all_notifications_read', params: {
          'p_user_id': userId,
        });
      } catch (e) {
        debugPrint('Supabase mark all notifications read error: $e');
      }
    }
  }

  List<NotificationModel> getLocalNotifications() {
    return [
      NotificationModel(
        id: 'notif_1',
        title: 'PMCC Live Broadcast Alert',
        body: 'Apostle Arsenio T. Ferriol is live streaming the Sunday International Celebration Service now.',
        category: 'Live Broadcast',
        timestamp: DateTime.now().subtract(const Duration(minutes: 35)),
        isRead: false,
      ),
      NotificationModel(
        id: 'notif_2',
        title: 'New Daily Devotional Available',
        body: '"The Uncompromising Faith in the Last Days" is now ready for your morning devotion.',
        category: 'Devotion',
        timestamp: DateTime.now().subtract(const Duration(hours: 4)),
        isRead: false,
      ),
      NotificationModel(
        id: 'notif_3',
        title: 'Prayer Answered on the Wall',
        body: '3 believers interceded for your healing prayer request today.',
        category: 'Prayer Wall',
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
        isRead: true,
      ),
    ];
  }
}
