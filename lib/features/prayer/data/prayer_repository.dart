import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/supabase/supabase_config.dart';
import '../domain/models/prayer_request_model.dart';

class PrayerRepository {
  final DatabaseHelper _dbHelper;

  PrayerRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  // Sync with Supabase remote backend
  Future<void> syncWithSupabase(String? currentUserId) async {
    final client = SupabaseConfig.client;
    if (client == null) return;

    try {
      // 1. Fetch remote approved prayer requests
      final List<dynamic> response = await client
          .from('prayer_requests')
          .select()
          .eq('status', 'approved')
          .order('created_at', ascending: false);

      if (response.isNotEmpty) {
        for (final item in response.whereType<Map<String, dynamic>>()) {
          final req = PrayerRequestModel(
            id: item['id'] as String,
            authorName: item['is_anonymous'] == true
                ? 'Anonymous Watchman'
                : (item['author_name'] as String? ?? 'Saints in Faith'),
            category: item['category'] as String? ?? 'General',
            requestText: item['body'] as String? ?? item['request_text'] as String? ?? '',
            prayedCount: (item['prayed_count'] as int?) ?? 0,
            hasUserPrayed: false,
            createdAt: DateTime.tryParse(item['created_at']?.toString() ?? '') ?? DateTime.now(),
            isAnonymous: item['is_anonymous'] == true,
          );

          await _dbHelper.insert(
            'prayer_requests',
            req.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }

      // 2. Upload pending local submissions
      final pendingList = await getPendingSyncRequests();
      for (final pendingReq in pendingList) {
        try {
          await client.from('prayer_requests').insert({
            'id': pendingReq.id,
            'user_id': currentUserId,
            'category': pendingReq.category,
            'body': pendingReq.requestText,
            'is_anonymous': pendingReq.isAnonymous,
            'status': 'approved',
            'prayed_count': pendingReq.prayedCount,
            'created_at': pendingReq.createdAt.toIso8601String(),
          });
          await updateSyncStatus(pendingReq.id, 'synced');
        } catch (e) {
          debugPrint('Error uploading pending prayer request ${pendingReq.id}: $e');
        }
      }
    } catch (e) {
      debugPrint('Supabase prayer sync error: $e');
    }
  }

  // Create prayer request locally and push to Supabase if connected
  Future<void> createPrayerRequest(PrayerRequestModel request, {String? userId}) async {
    await _dbHelper.insert(
      'prayer_requests',
      request.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        await client.from('prayer_requests').insert({
          'id': request.id,
          'user_id': userId,
          'category': request.category,
          'body': request.requestText,
          'is_anonymous': request.isAnonymous,
          'status': 'approved',
          'prayed_count': request.prayedCount,
          'created_at': request.createdAt.toIso8601String(),
        });
        await updateSyncStatus(request.id, 'synced');
      } catch (e) {
        debugPrint('Supabase prayer creation error: $e');
      }
    }
  }

  // Fetch list of prayer requests
  Future<List<PrayerRequestModel>> getPrayerRequests({String? category}) async {
    final List<Map<String, dynamic>> maps;

    if (category != null && category.isNotEmpty && category != 'All') {
      maps = await _dbHelper.query(
        'prayer_requests',
        where: 'category = ?',
        whereArgs: [category],
        orderBy: 'created_at DESC',
      );
    } else {
      maps = await _dbHelper.query(
        'prayer_requests',
        orderBy: 'created_at DESC',
      );
    }

    return maps.map((m) => PrayerRequestModel.fromMap(m)).toList();
  }

  // Fetch pending sync requests
  Future<List<PrayerRequestModel>> getPendingSyncRequests() async {
    final maps = await _dbHelper.query(
      'prayer_requests',
      where: 'sync_status = ?',
      whereArgs: ['pending'],
    );

    return maps.map((m) => PrayerRequestModel.fromMap(m)).toList();
  }

  // Increment prayed count
  Future<void> incrementPrayedCount(String id) async {
    final list = await _dbHelper.query(
      'prayer_requests',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (list.isNotEmpty) {
      final req = PrayerRequestModel.fromMap(list.first);
      final newCount = req.prayedCount + 1;
      final now = DateTime.now();

      await _dbHelper.update(
        'prayer_requests',
        {
          'prayed_count': newCount,
          'has_user_prayed': 1,
          'updated_at': now.toIso8601String(),
          'sync_status': 'pending',
        },
        where: 'id = ?',
        whereArgs: [id],
      );
    }
  }

  // Toggle user prayed status locally and remote RPC
  Future<void> togglePrayed(String id, {String? userId}) async {
    final list = await _dbHelper.query(
      'prayer_requests',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (list.isNotEmpty) {
      final req = PrayerRequestModel.fromMap(list.first);
      final newHasPrayed = !req.hasUserPrayed;
      final newCount = newHasPrayed ? req.prayedCount + 1 : (req.prayedCount > 0 ? req.prayedCount - 1 : 0);
      final now = DateTime.now();

      await _dbHelper.update(
        'prayer_requests',
        {
          'prayed_count': newCount,
          'has_user_prayed': newHasPrayed ? 1 : 0,
          'updated_at': now.toIso8601String(),
          'sync_status': 'pending',
        },
        where: 'id = ?',
        whereArgs: [id],
      );

      final client = SupabaseConfig.client;
      if (client != null && userId != null) {
        try {
          await client.rpc('toggle_prayer_interaction', params: {
            'p_prayer_request_id': id,
            'p_user_id': userId,
          });
          await updateSyncStatus(id, 'synced');
        } catch (e) {
          debugPrint('Supabase prayer interaction toggle error: $e');
        }
      }
    }
  }

  Future<void> updateSyncStatus(String id, String status) async {
    await _dbHelper.update(
      'prayer_requests',
      {'sync_status': status, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deletePrayerRequest(String id) async {
    await _dbHelper.delete(
      'prayer_requests',
      where: 'id = ?',
      whereArgs: [id],
    );

    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        await client.from('prayer_requests').delete().eq('id', id);
      } catch (e) {
        debugPrint('Supabase prayer delete error: $e');
      }
    }
  }
}
