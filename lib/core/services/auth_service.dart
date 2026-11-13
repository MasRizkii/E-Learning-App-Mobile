import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';
import '../models/user_model.dart';
import 'database_service.dart';

/// Owns the authenticated session and the server-authoritative user role.
class AuthService {
  AuthService._();

  static final instance = AuthService._();

  final ValueNotifier<UserModel?> profileNotifier = ValueNotifier<UserModel?>(null);

  User? get currentUser => SupabaseConfig.client?.auth.currentUser;
  UserModel? get cachedProfile => profileNotifier.value;

  String? resolveAvatarUrl(String? rawPathOrUrl) {
    final val = rawPathOrUrl?.trim();
    if (val == null || val.isEmpty) return null;
    if (val.startsWith('http://') ||
        val.startsWith('https://') ||
        val.startsWith('data:')) {
      return val;
    }
    final client = SupabaseConfig.client;
    if (client == null) return null;
    return client.storage.from('profile-avatars').getPublicUrl(val);
  }

  Future<String> _resolveEmail(SupabaseClient client, String identifier) async {
    final clean = identifier.trim();
    if (clean.contains('@')) return clean;

    final resolved = await client.rpc(
      'resolve_login_email',
      params: {'p_identifier': clean},
    );
    if (resolved is String && resolved.trim().isNotEmpty) {
      return resolved.trim();
    }
    throw StateError(
      'NIM atau NIDN "$clean" tidak ditemukan. Gunakan email kampus atau hubungi admin.',
    );
  }

  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final client = SupabaseConfig.client;
    if (client == null) {
      throw StateError('Layanan autentikasi belum dikonfigurasi.');
    }
    final resolvedEmail = await _resolveEmail(client, email);
    final response = await client.auth.signInWithPassword(
      email: resolvedEmail,
      password: password,
    );
    final user = response.user;
    if (user == null) throw StateError('Sesi autentikasi tidak tersedia.');
    final profile = await _profileFor(user.id);
    profileNotifier.value = profile;
    await DatabaseService.instance.reloadForCurrentUser();
    return profile;
  }

  Future<UserModel?> currentProfile({bool forceRefresh = false}) async {
    final user = currentUser;
    if (user == null) {
      profileNotifier.value = null;
      return null;
    }
    final cached = profileNotifier.value;
    if (!forceRefresh && cached != null && cached.id == user.id) {
      return cached;
    }
    final profile = await _profileFor(user.id);
    profileNotifier.value = profile;
    return profile;
  }

  Future<UserModel?> refreshProfile() => currentProfile(forceRefresh: true);

  void updateCachedProfile(UserModel profile) {
    profileNotifier.value = profile;
  }

  Future<UserModel> _profileFor(String userId) async {
    final client = SupabaseConfig.client!;
    final data = await client.from('profiles').select().eq('id', userId).single();
    final model = UserModel.fromJson(data);
    final authEmail = client.auth.currentUser?.email?.trim() ?? '';
    if (authEmail.isNotEmpty && model.email.trim().toLowerCase() != authEmail.toLowerCase()) {
      try {
        await client.from('profiles').update({'email': authEmail}).eq('id', userId);
      } catch (_) {}
      return model.copyWith(email: authEmail);
    }
    return model;
  }

  Future<void> signOut() async {
    profileNotifier.value = null;
    final client = SupabaseConfig.client;
    if (client != null) {
      try {
        await client.auth.signOut().timeout(const Duration(seconds: 4));
      } catch (_) {
        try {
          await client.auth.signOut(scope: SignOutScope.local);
        } catch (_) {}
      }
    }
    try {
      await DatabaseService.instance.reloadForCurrentUser();
    } catch (_) {}
  }
}
