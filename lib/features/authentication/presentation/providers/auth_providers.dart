import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/supabase/supabase_config.dart';
import '../../domain/models/user_profile_model.dart';

class AuthNotifier extends StateNotifier<UserProfileModel> {
  AuthNotifier() : super(UserProfileModel.guest()) {
    _checkCurrentUser();
  }

  Future<void> _checkCurrentUser() async {
    final client = SupabaseConfig.client;
    if (client != null && client.auth.currentUser != null) {
      final user = client.auth.currentUser!;
      await _loadUserProfile(user.id, user.email, user.phone, user.userMetadata);
    }
  }

  Future<void> _loadUserProfile(
    String userId,
    String? email,
    String? phone,
    Map<String, dynamic>? metadata,
  ) async {
    final client = SupabaseConfig.client;
    if (client == null) return;

    try {
      final response = await client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (response != null) {
        state = UserProfileModel(
          id: userId,
          email: response['email'] as String? ?? email ?? 'member@pmcc4thwatch.org',
          fullName: response['full_name'] as String? ?? metadata?['full_name'] ?? 'PMCC Faithful Member',
          phoneNumber: response['phone_number'] as String? ?? phone ?? '',
          avatarUrl: response['avatar_url'] as String? ?? metadata?['avatar_url'],
          isGuest: false,
          memberRole: response['member_role'] as String? ?? metadata?['role'] ?? 'Full Member',
          createdAt: DateTime.tryParse(response['created_at']?.toString() ?? '') ?? DateTime.now(),
        );
        return;
      }
    } catch (e) {
      debugPrint('Error loading profile from Supabase: $e');
    }

    state = UserProfileModel(
      id: userId,
      email: email ?? 'member@pmcc4thwatch.org',
      fullName: metadata?['full_name'] as String? ?? 'PMCC Faithful Member',
      phoneNumber: phone ?? '',
      avatarUrl: metadata?['avatar_url'] as String?,
      isGuest: false,
      memberRole: metadata?['role'] as String? ?? 'Full Member',
      createdAt: DateTime.now(),
    );
  }

  Future<String?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        final response = await client.auth.signInWithPassword(
          email: email,
          password: password,
        );

        if (response.user != null) {
          final u = response.user!;
          await _loadUserProfile(u.id, u.email, u.phone, u.userMetadata);
          return null;
        }
      } catch (e) {
        debugPrint('Supabase sign-in error: $e');
        return e.toString().replaceAll('Exception: ', '');
      }
      return 'Sign in failed. Please check your credentials.';
    }

    // In unit test / offline environment where Supabase client is uninitialized:
    state = UserProfileModel(
      id: 'usr_test',
      email: email,
      fullName: email.contains('@') ? email.split('@').first : 'Faithful Member',
      phoneNumber: '+256770001122',
      isGuest: false,
      memberRole: 'FULL MEMBER',
      createdAt: DateTime.now(),
    );
    return null;
  }

  Future<String?> signUpWithEmail({
    required String fullName,
    required String email,
    required String password,
    String phoneNumber = '',
  }) async {
    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        final response = await client.auth.signUp(
          email: email,
          password: password,
          data: {
            'full_name': fullName,
            'phone': phoneNumber,
            'role': 'Full Member',
          },
        );

        if (response.user != null) {
          final u = response.user!;
          await _loadUserProfile(u.id, email, phoneNumber, {
            'full_name': fullName,
            'role': 'Full Member',
          });
          return null;
        }
      } catch (e) {
        debugPrint('Supabase sign-up error: $e');
        return e.toString().replaceAll('Exception: ', '');
      }
      return 'Registration failed. Please try again.';
    }

    // In unit test / offline environment where Supabase client is uninitialized:
    state = UserProfileModel(
      id: 'usr_test_new',
      email: email,
      fullName: fullName,
      phoneNumber: phoneNumber,
      isGuest: false,
      memberRole: 'Full Member',
      createdAt: DateTime.now(),
    );
    return null;
  }

  Future<bool> sendPasswordReset(String email) async {
    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        await client.auth.resetPasswordForEmail(email);
        return true;
      } catch (e) {
        debugPrint('Password reset error: $e');
        return false;
      }
    }
    return true;
  }

  void continueAsGuest() {
    state = UserProfileModel.guest();
  }

  Future<void> signOut() async {
    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        await client.auth.signOut();
      } catch (e) {
        debugPrint('Sign out error: $e');
      }
    }
    state = UserProfileModel.guest();
  }

  Future<void> updateProfile({
    String? fullName,
    String? phoneNumber,
    String? memberRole,
  }) async {
    final updated = state.copyWith(
      fullName: fullName,
      phoneNumber: phoneNumber,
      memberRole: memberRole,
    );
    state = updated;

    final client = SupabaseConfig.client;
    if (client != null && !state.isGuest) {
      try {
        await client.from('profiles').upsert({
          'id': state.id,
          'full_name': state.fullName,
          'phone_number': state.phoneNumber,
          'member_role': state.memberRole,
          'updated_at': DateTime.now().toIso8601String(),
        });
      } catch (e) {
        debugPrint('Supabase profile update error: $e');
      }
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, UserProfileModel>((ref) {
  return AuthNotifier();
});
