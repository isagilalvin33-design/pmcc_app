import 'package:flutter/foundation.dart';
import '../../../../core/supabase/supabase_config.dart';
import '../domain/models/event_model.dart';

class EventRepository {
  Future<List<EventModel>> fetchEventsFromSupabase() async {
    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        final List<dynamic> response = await client
            .from('events')
            .select()
            .eq('status', 'published')
            .order('event_date', ascending: true);

        if (response.isNotEmpty) {
          final now = DateTime.now();
          return response
              .whereType<Map<String, dynamic>>()
              .map((data) {
                final date = DateTime.tryParse(data['event_date']?.toString() ?? '') ?? DateTime.now();
                return EventModel(
                  id: data['id'] as String? ?? '',
                  title: data['title'] as String? ?? '',
                  date: date,
                  time: '${data['start_time'] ?? '9:00 AM'} - ${data['end_time'] ?? '12:00 PM'}',
                  location: data['location'] as String? ?? 'Main Sanctuary',
                  description: data['description'] as String? ?? '',
                  category: data['category'] as String? ?? 'Conference',
                  imageUrl: data['image_url'] as String?,
                  isPast: date.isBefore(now),
                );
              })
              .toList();
        }
      } catch (e) {
        debugPrint('Supabase fetch events error: $e');
      }
    }
    return getLocalEvents();
  }

  List<EventModel> getLocalEvents() {
    final now = DateTime.now();
    return [
      EventModel(
        id: 'evt_1',
        title: 'International Apostolic Leadership Summit 2024',
        description: 'A global gathering of watchmen, pastors, and church leaders for spiritual empowerment and apostolic direction.',
        date: now.add(const Duration(days: 14)),
        time: '8:00 AM - 5:00 PM',
        location: 'PMCC International Cathedral & Online Stream',
        category: 'Conference',
        imageUrl: 'https://picsum.photos/600/350?random=301',
        isPast: false,
      ),
      EventModel(
        id: 'evt_2',
        title: 'Global Overnight Prayer Rally',
        description: 'Joint intercession across all local and international chapters seeking revival and deliverance.',
        date: now.add(const Duration(days: 21)),
        time: '10:00 PM - 5:00 AM',
        location: 'All PMCC Sanctuary Hubs',
        category: 'Prayer Rally',
        imageUrl: 'https://picsum.photos/600/350?random=302',
        isPast: false,
      ),
    ];
  }
}
