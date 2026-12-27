import 'package:flutter/foundation.dart';
import '../../../../core/supabase/supabase_config.dart';

class AnnouncementItem {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final DateTime createdAt;

  const AnnouncementItem({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl = '',
    required this.createdAt,
  });

  factory AnnouncementItem.fromJson(Map<String, dynamic> json) {
    return AnnouncementItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Church Announcement',
      description: json['description'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

class AnnouncementRepository {
  Future<List<AnnouncementItem>> fetchAnnouncementsFromSupabase() async {
    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        final List<dynamic> response = await client
            .from('announcements')
            .select()
            .eq('is_published', true)
            .order('created_at', ascending: false);

        if (response.isNotEmpty) {
          return response
              .whereType<Map<String, dynamic>>()
              .map((data) => AnnouncementItem.fromJson(data))
              .toList();
        }
      } catch (e) {
        debugPrint('Supabase fetch announcements error: $e');
      }
    }
    return getLocalAnnouncements();
  }

  List<AnnouncementItem> getLocalAnnouncements() {
    return [
      AnnouncementItem(
        id: 'ann_1',
        title: 'Global Fasting & Prayer Week',
        description: 'Join all branches across the globe as we observe 7 days of fasting, consecration, and midnight prayer.',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      AnnouncementItem(
        id: 'ann_2',
        title: 'New PMCC Media Center Launched',
        description: 'Stream 24/7 web radio, video sermons, and live TV broadcasts seamlessly in HD.',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
    ];
  }
}
