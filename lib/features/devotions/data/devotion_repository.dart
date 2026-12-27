import 'package:flutter/foundation.dart';
import '../../../../core/supabase/supabase_config.dart';
import '../domain/models/devotion_model.dart';

class DevotionRepository {
  Future<List<DevotionModel>> fetchDevotionsFromSupabase() async {
    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        final List<dynamic> response = await client
            .from('devotions')
            .select()
            .eq('status', 'published')
            .order('devotion_date', ascending: false);

        if (response.isNotEmpty) {
          return response
              .whereType<Map<String, dynamic>>()
              .map((data) => DevotionModel(
                    id: data['id'] as String? ?? '',
                    title: data['title'] as String? ?? '',
                    scriptureRef: data['scripture_reference'] as String? ?? '',
                    scriptureText: data['scripture_text'] as String? ?? '',
                    content: data['content'] as String? ?? '',
                    closingPrayer: data['closing_prayer'] as String? ?? '',
                    author: data['author'] as String? ?? 'Apostle Daniel Emaasit Osuret',
                    date: DateTime.tryParse(data['devotion_date']?.toString() ?? '') ?? DateTime.now(),
                    imageUrl: data['image_url'] as String?,
                  ))
              .toList();
        }
      } catch (e) {
        debugPrint('Supabase fetch devotions error: $e');
      }
    }
    return getLocalDevotions();
  }

  List<DevotionModel> getLocalDevotions() {
    return [
      DevotionModel(
        id: 'devotion_1',
        title: 'The Uncompromising Faith in the Last Days',
        scriptureRef: 'Jude 1:3',
        scriptureText:
            'Beloved, when I gave all diligence to write unto you of the common salvation, it was needful for me to write unto you, and exhort you that ye should earnestly contend for the faith which was once delivered unto the saints.',
        content: '''
In an age of compromise, moral relativism, and spiritual lukewarmness, God calls His remnant church to stand immovable on the eternal truth of His Holy Word. Contending for the faith requires unwavering conviction, daily immersion in scripture, and total surrender to the Holy Spirit.

As faithful watchmen, we are tasked with upholding apostolic holiness, preaching Christ crucified, and preparing the bride for the glorious return of our Lord.
''',
        closingPrayer:
            'Heavenly Father, strengthen my spirit today to stand bold and uncompromising. Grant me wisdom, discernment, and holy courage to proclaim Your truth in love. In Jesus\' mighty name, Amen.',
        author: 'Apostle Daniel Emaasit Osuret',
        date: DateTime.now(),
        imageUrl: 'https://picsum.photos/600/350?random=201',
      ),
      DevotionModel(
        id: 'devotion_2',
        title: 'The Power of Perseverance in Trial',
        scriptureRef: 'James 1:12',
        scriptureText:
            'Blessed is the man that endureth temptation: for when he is tried, he shall receive the crown of life, which the Lord hath promised to them that love him.',
        content: '''
Trials are not signs of God's absence, but instruments of His divine refining. Through fiery trials, faith is purified, patience is forged, and character is rendered golden.

Look past the temporary storm to the eternal promise of God.
''',
        closingPrayer:
            "Lord Jesus, anchor my heart in Your unfailing grace whenever trials rage around me. In Jesus' name, Amen.",
        author: 'Pastor Emmanuel Santos',
        date: DateTime.now().subtract(const Duration(days: 1)),
        imageUrl: 'https://picsum.photos/600/350?random=202',
      ),
    ];
  }
}
