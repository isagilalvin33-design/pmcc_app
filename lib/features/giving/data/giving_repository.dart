import 'package:flutter/foundation.dart';
import '../../../../core/supabase/supabase_config.dart';

class GivingRecord {
  final String id;
  final String? userId;
  final double amount;
  final String currency;
  final String givingPurpose;
  final String paymentMethod;
  final String paymentReference;
  final String paymentStatus;
  final DateTime createdAt;
  final DateTime? confirmedAt;

  const GivingRecord({
    required this.id,
    this.userId,
    required this.amount,
    this.currency = 'UGX',
    required this.givingPurpose,
    required this.paymentMethod,
    required this.paymentReference,
    this.paymentStatus = 'pending',
    required this.createdAt,
    this.confirmedAt,
  });

  factory GivingRecord.fromJson(Map<String, dynamic> json) {
    return GivingRecord(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String?,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'UGX',
      givingPurpose: json['giving_purpose'] as String? ?? 'Tithe',
      paymentMethod: json['payment_method'] as String? ?? 'Mobile Money',
      paymentReference: json['payment_reference'] as String? ?? '',
      paymentStatus: json['payment_status'] as String? ?? 'pending',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      confirmedAt: DateTime.tryParse(json['confirmed_at']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'amount': amount,
      'currency': currency,
      'giving_purpose': givingPurpose,
      'payment_method': paymentMethod,
      'payment_reference': paymentReference,
      'payment_status': paymentStatus,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class GivingRepository {
  Future<bool> recordGivingTransaction(GivingRecord record) async {
    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        await client.from('giving_records').insert(record.toJson());
        return true;
      } catch (e) {
        debugPrint('Supabase record giving transaction error: $e');
      }
    }
    return true;
  }

  Future<List<GivingRecord>> fetchGivingHistory(String? userId) async {
    final client = SupabaseConfig.client;
    if (client != null && userId != null) {
      try {
        final List<dynamic> response = await client
            .from('giving_records')
            .select()
            .eq('user_id', userId)
            .order('created_at', ascending: false);

        if (response.isNotEmpty) {
          return response
              .whereType<Map<String, dynamic>>()
              .map((data) => GivingRecord.fromJson(data))
              .toList();
        }
      } catch (e) {
        debugPrint('Supabase fetch giving history error: $e');
      }
    }
    return [];
  }
}
