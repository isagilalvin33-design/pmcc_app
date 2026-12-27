import 'package:flutter/foundation.dart';
import '../../../../core/supabase/supabase_config.dart';
import '../domain/models/testimony_model.dart';

class TestimonyRepository {
  Future<List<TestimonyModel>> fetchTestimoniesFromSupabase() async {
    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        final List<dynamic> response = await client
            .from('testimonies')
            .select()
            .eq('status', 'approved')
            .order('created_at', ascending: false);

        if (response.isNotEmpty) {
          return response
              .whereType<Map<String, dynamic>>()
              .map((data) => TestimonyModel(
                    id: data['id'] as String? ?? '',
                    author: data['author_name'] as String? ?? 'Saints in Faith',
                    location: data['location'] as String? ?? 'PMCC Sanctuary',
                    title: data['title'] as String? ?? '',
                    story: data['story'] as String? ?? '',
                    category: data['category'] as String? ?? 'General',
                    date: DateTime.tryParse(data['created_at']?.toString() ?? '') ?? DateTime.now(),
                    isFeatured: data['is_featured'] == true,
                    imageUrl: data['image_url'] as String?,
                  ))
              .toList();
        }
      } catch (e) {
        debugPrint('Supabase fetch testimonies error: $e');
      }
    }
    return getLocalTestimonies();
  }

  Future<bool> submitTestimony(TestimonyModel testimony, {String? userId}) async {
    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        await client.from('testimonies').insert({
          'id': testimony.id,
          'user_id': userId,
          'author_name': testimony.author,
          'location': testimony.location,
          'title': testimony.title,
          'story': testimony.story,
          'category': testimony.category,
          'image_url': testimony.imageUrl,
          'status': 'approved',
          'created_at': testimony.date.toIso8601String(),
        });
        return true;
      } catch (e) {
        debugPrint('Supabase testimony submit error: $e');
      }
    }
    return true;
  }

  List<TestimonyModel> getLocalTestimonies() {
    return [
      TestimonyModel(
        id: 't_1',
        author: 'Sister Rebecca K.',
        location: 'Kampala, Uganda',
        title: 'Miraculous Healing from Stage 3 Cancer',
        story: 'During the midnight prayer broadcast, Pastor laid hands in prayer and I believed God for complete divine healing. The doctor confirmed total cancer-free clearance!',
        category: 'Healing',
        date: DateTime.now().subtract(const Duration(days: 3)),
        imageUrl: 'https://picsum.photos/600/350?random=401',
        isFeatured: true,
      ),
      TestimonyModel(
        id: 't_2',
        author: 'Brother David M.',
        location: 'Nairobi, Kenya',
        title: 'Supernatural Financial Breakthrough & Job Provision',
        story: 'After 8 months of joblessness, I stayed faithful in tithes and offerings. God opened an international managerial job position beyond my expectations!',
        category: 'Financial',
        date: DateTime.now().subtract(const Duration(days: 7)),
        imageUrl: 'https://picsum.photos/600/350?random=402',
        isFeatured: false,
      ),
    ];
  }
}
